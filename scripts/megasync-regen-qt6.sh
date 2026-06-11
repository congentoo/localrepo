#!/bin/bash
# Regenerate net-misc/megasync's Qt6 port patch from a clean upstream tree.
#
# The Qt6 port is currently expressed as one big patch
# (files/megasync-${PV}-qt6.patch) on top of the structural cmake patch.
# To add a new fix, edit the transformation block in step 4 below and
# re-run this script; it'll snapshot a fresh post-cmake-patch tree, apply
# every transform deterministically, diff, and write the new patch.
#
# Usage:
#   localrepo/scripts/megasync-regen-qt6.sh [WORKDIR]
# WORKDIR defaults to ~/src/gentoo/work/megasync-src and must be a clone of
# https://github.com/meganz/MEGAsync that contains commit $COMMIT.

set -euo pipefail

PV=6.3.1.0
COMMIT=f5d9c8a  # upstream v6.3.1 tag commit

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PATCHDIR="$REPO_ROOT/net-misc/megasync/files"
WORKDIR="${1:-$HOME/src/gentoo/work/megasync-src}"

if [[ ! -d "$WORKDIR/.git" ]]; then
    echo "FAIL: $WORKDIR is not a git checkout" >&2
    echo "Hint: git clone https://github.com/meganz/MEGAsync $WORKDIR" >&2
    exit 1
fi

cd "$WORKDIR"

# Files we modify in the Qt6 patch — anchored here so step 3 and step 5 stay
# in sync. Order matters: it determines hunk order in the generated patch.
FILES=(
    src/MEGASync/CMakeLists.txt
    src/MEGAAutoTests/UnitTests/CMakeLists.txt
    src/MEGAShellExtDolphin/CMakeLists.txt
    src/MEGASync/gui/InfoDialog.cpp
    src/MEGASync/gui/gui.cmake
    src/MEGASync/platform/platform.cmake
    src/MEGASync/platform/linux/PlatformImplementation.cpp
    src/MEGASync/transfers/gui/TransferWidgetHeaderItem.h
    src/MEGASync/transfers/gui/TransferWidgetHeaderItem.cpp
    src/MEGASync/control/Utilities.h
    src/MEGASync/MegaApplication.cpp
    src/MEGASync/control/Preferences/EncryptedSettings.cpp
    src/MEGASync/control/state_machines/DiscountStateMachine.cpp
    src/MEGASync/gui/ImportMegaLinksDialog.cpp
    src/MEGASync/gui/qml/QmlManager.cpp
    src/MEGASync/notifications/linux/Notificator.cpp
    src/MEGASync/node_selector/gui/NodeSelectorTreeView.cpp
    src/MEGASync/syncs/control/MegaIgnoreManager.cpp
)

clean_orig() { find src -name '*.orig' -delete; }

# 1) reset to upstream v6.3.1
git reset --hard "$COMMIT" >/dev/null
clean_orig

# 2) apply structural cmake patch (Gentoo install layout, third_party drops, etc.)
patch -p1 <"$PATCHDIR/megasync-${PV}-cmake.patch" >/dev/null

# 3) snapshot post-cmake state to diff against later
for f in "${FILES[@]}"; do cp "$f" "$f.orig"; done

# 4) Qt6 transforms ---------------------------------------------------------

# 4a) Mechanical Qt5 → Qt6 in CMake files
sed -i \
    -e 's/find_package(Qt5 REQUIRED COMPONENTS/find_package(Qt6 REQUIRED COMPONENTS/g' \
    -e 's/find_package(Qt5LinguistTools REQUIRED)/find_package(Qt6LinguistTools REQUIRED)/g' \
    -e 's/qt5_create_translation/qt6_create_translation/g' \
    -e 's/qt5_add_binary_resources/qt6_add_binary_resources/g' \
    -e 's/qt5_add_translation/qt6_add_translation/g' \
    -e 's/\${Qt5_VERSION}/\${Qt6_VERSION}/g' \
    -e 's/\${Qt5_DIR}/\${Qt6_DIR}/g' \
    -e 's/Qt5::/Qt6::/g' \
    src/MEGASync/CMakeLists.txt \
    src/MEGAAutoTests/UnitTests/CMakeLists.txt \
    src/MEGASync/gui/gui.cmake

# 4b) StateMachine component (Qt6 moved QStateMachine to dev-qt/qtscxml)
sed -i 's/find_package(Qt6 REQUIRED COMPONENTS Widgets Core Gui Network Qml Quick QuickWidgets)/find_package(Qt6 REQUIRED COMPONENTS Widgets Core Gui Network Qml Quick QuickWidgets StateMachine)/' \
    src/MEGASync/CMakeLists.txt
sed -i 's/    Qt6::QuickWidgets/    Qt6::QuickWidgets\n    Qt6::StateMachine/' \
    src/MEGASync/CMakeLists.txt

# 4c) Dolphin shell extension: default KF/Qt version to 6
sed -i 's/^set(KF_VER "5"/set(KF_VER "6"/' src/MEGAShellExtDolphin/CMakeLists.txt

# 4d) QSignalMapper: include is unused; in Qt6 it'd require dev-qt/qt5compat
sed -i '/^#include <QSignalMapper>$/d' src/MEGASync/gui/InfoDialog.cpp

# 4e) Linux platform: X11Extras was folded back into qtbase in Qt6
sed -i \
    -e 's/find_package(Qt5 REQUIRED COMPONENTS X11Extras DBus)/find_package(Qt6 REQUIRED COMPONENTS DBus)/' \
    -e '/Qt5::X11Extras/d' \
    -e 's/Qt5::DBus/Qt6::DBus/' \
    src/MEGASync/platform/platform.cmake

# 4f) QX11Info → QNativeInterface::QX11Application; derive root window from xcb setup
python3 - <<'PY'
p = 'src/MEGASync/platform/linux/PlatformImplementation.cpp'
s = open(p).read()
s = s.replace('#include <QX11Info>', '#include <QGuiApplication>')
old = '''        if (QX11Info::isPlatformX11())
        {
            const int maxLen = 1024;
            const auto connection = QX11Info::connection();
            const auto appRootWindow = static_cast<xcb_window_t>(QX11Info::appRootWindow());

            if (connection != nullptr)
            {'''
new = '''        if (QGuiApplication::platformName() == QLatin1String("xcb"))
        {
            const int maxLen = 1024;
            auto *x11app = qApp->nativeInterface<QNativeInterface::QX11Application>();
            xcb_connection_t *connection = x11app ? x11app->connection() : nullptr;
            xcb_window_t appRootWindow = 0;
            if (connection != nullptr)
            {
                const xcb_setup_t *setup = xcb_get_setup(connection);
                xcb_screen_iterator_t iter = xcb_setup_roots_iterator(setup);
                appRootWindow = iter.data ? iter.data->root : 0;'''
assert old in s, 'PlatformImplementation X11 block not found'
open(p, 'w').write(s.replace(old, new, 1))
PY

# 4g) QWidget::enterEvent signature: QEvent* → QEnterEvent* in Qt6
sed -i 's|void enterEvent(QEvent\* event) override;|void enterEvent(QEnterEvent* event) override;|' \
    src/MEGASync/transfers/gui/TransferWidgetHeaderItem.h
sed -i 's|void TransferWidgetHeaderItem::enterEvent(QEvent\* event)|void TransferWidgetHeaderItem::enterEvent(QEnterEvent* event)|' \
    src/MEGASync/transfers/gui/TransferWidgetHeaderItem.cpp
sed -i 's|void enterEvent(QEvent\*)$|void enterEvent(QEnterEvent*)|' \
    src/MEGASync/control/Utilities.h

# 4h) AA_DisableWindowContextHelpButton was removed in Qt6 (it's the default).
#     Upstream's own TODO comment says to drop the line; honor it.
python3 - <<'PY'
p = 'src/MEGASync/MegaApplication.cpp'
s = open(p).read()
old = '''    // TODO Qt6: In Qt6 this is the default, so we can remove the following line
    setAttribute(Qt::AA_DisableWindowContextHelpButton);

'''
assert old in s, 'AA_DisableWindowContextHelpButton block not found'
open(p, 'w').write(s.replace(old, '', 1))
PY

# 4i) Silence CMake 3.31+ CMP0177 install-path-normalization warnings.
#     gui.cmake's "${CMAKE_INSTALL_BINDIR}/../share/..." paths trip the policy.
python3 - <<'PY'
p = 'src/MEGASync/CMakeLists.txt'
s = open(p).read()
old = '''#
# MEGA Desktop App
#

if (WIN32)'''
new = '''#
# MEGA Desktop App
#

if(POLICY CMP0177)
    cmake_policy(SET CMP0177 NEW)
endif()

if (WIN32)'''
assert old in s, 'CMP0177 anchor block not found'
open(p, 'w').write(s.replace(old, new, 1))
PY

# 4j) EncryptedSettings::XOR: `auto i = 0, j = rotation` deduces int and then
#     qsizetype under Qt6 (QByteArray::length() became qsizetype). Pin both to
#     qsizetype so joint auto-deduction stops failing.
sed -i 's|for (auto i = 0, j = rotation;|for (qsizetype i = 0, j = rotation;|' \
    src/MEGASync/control/Preferences/EncryptedSettings.cpp

# 4k) DiscountStateMachine.cpp: in Qt5 <QStateMachine> dragged in the full
#     QFinalState/QSignalTransition definitions; in Qt6 they are only
#     forward-declared. Add explicit includes for the types we instantiate.
sed -i 's|#include <QAbstractTransition>|#include <QAbstractTransition>\n#include <QFinalState>\n#include <QSignalTransition>|' \
    src/MEGASync/control/state_machines/DiscountStateMachine.cpp

# 4l) ImportMegaLinksDialog: std::min between `int MAX_ITEMS_DISPLAYED` and
#     `qsizetype linkList.size()` fails template deduction under Qt6. Force
#     both sides into the same type by giving std::min an explicit qsizetype.
sed -i 's|std::min(MAX_ITEMS_DISPLAYED, nbItems)|std::min<qsizetype>(MAX_ITEMS_DISPLAYED, nbItems)|' \
    src/MEGASync/gui/ImportMegaLinksDialog.cpp

# 4m) qRegisterMetaTypeStreamOperators was removed in Qt6. qRegisterMetaType
#     auto-detects stream operators on the type, so the rename is enough.
sed -i 's|qRegisterMetaTypeStreamOperators<|qRegisterMetaType<|' \
    src/MEGASync/gui/qml/QmlManager.cpp

# 4n) Notificator.cpp: in Qt6 qDBusRegisterMetaType<T>() returns QMetaType
#     (was int) and the QVariant(int, void*) constructor is gone in favour
#     of QVariant(QMetaType, const void*). Change FreedesktopImage::metaType
#     to return QMetaType so both the registration call and the QVariant
#     construction type-check.
sed -i \
    -e 's|static int metaType();|static QMetaType metaType();|' \
    -e 's|^int FreedesktopImage::metaType()|QMetaType FreedesktopImage::metaType()|' \
    src/MEGASync/notifications/linux/Notificator.cpp

# 4o) QAbstractItemView::viewOptions() was removed in Qt6 in favour of the
#     protected initViewItemOption(QStyleOptionViewItem*) method.
sed -i 's|QStyleOptionViewItem opt = viewOptions();|QStyleOptionViewItem opt;\n    initViewItemOption(\&opt);|' \
    src/MEGASync/node_selector/gui/NodeSelectorTreeView.cpp

# 4p) QTextStream::setCodec was removed in Qt6 — the replacement is
#     setEncoding(QStringConverter::Utf8). Two call sites in
#     MegaIgnoreManager.
sed -i 's|setCodec("UTF-8")|setEncoding(QStringConverter::Utf8)|g' \
    src/MEGASync/syncs/control/MegaIgnoreManager.cpp

# 5) Diff snapshots → new patch
OUT="$PATCHDIR/megasync-${PV}-qt6.patch"
{
    for f in "${FILES[@]}"; do
        diff -u --label "a/$f" --label "b/$f" "$f.orig" "$f" || true
    done
} >"$OUT"
echo "Wrote $OUT ($(wc -l <"$OUT") lines, $(grep -c ^--- "$OUT") files)"

# 6) Verify the new patch applies cleanly on top of cmake.patch
git reset --hard "$COMMIT" >/dev/null
clean_orig
patch -p1 <"$PATCHDIR/megasync-${PV}-cmake.patch" >/dev/null
if patch -p1 --dry-run <"$OUT" >/dev/null 2>&1; then
    echo "OK: patch applies cleanly on cmake-patched source"
else
    echo "FAIL: patch does not apply cleanly" >&2
    patch -p1 --dry-run <"$OUT" >&2 || true
    exit 1
fi

# 7) Remind to refresh Manifest
cat <<EOF

Next steps:
  cd $REPO_ROOT/net-misc/megasync
  DISTDIR=/var/cache/distfiles ebuild megasync-${PV}-r*.ebuild manifest
  cd $REPO_ROOT && pkgdev manifest
EOF
