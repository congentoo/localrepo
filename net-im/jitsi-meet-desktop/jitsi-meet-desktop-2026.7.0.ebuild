# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

ELECTRON_SLOT=43
PYTHON_COMPAT=( python3_{11..15} )
# For USE=clang only: slots whose clang can build the addon (needs C++20).
# LLVM_OPTIONAL keeps the slot USE flags / REQUIRED_USE / pkg_setup dormant
# unless USE=clang is actually selected.
LLVM_COMPAT=( {18..22} )
LLVM_OPTIONAL=1

inherit desktop llvm-r2 python-any-r1 wrapper xdg

DESCRIPTION="Jitsi Meet desktop client (from source, system Electron)"
HOMEPAGE="https://jitsi.org/ https://github.com/jitsi/jitsi-meet-electron"
# Upstream TypeScript/JS source, plus every npm dependency fetched individually
# from registry.npmjs.org (like Rust CRATES) -- no self-hosted node_modules blob.
# src_prepare rewrites package-lock.json so each dep resolves to its local
# distfile, then runs `npm ci --offline`. scripts/jitsi-meet-desktop-npm.py
# regenerates the NPM_TARBALLS block, the fix patchset, and the LICENSE below on
# each bump. (full write-up: plans/2026-07-16-jitsi-meet-desktop-npm-srcuri-design.md)
NPM_TARBALLS="
	https://registry.npmjs.org/abbrev/-/abbrev-4.0.0.tgz
	https://registry.npmjs.org/acorn/-/acorn-8.16.0.tgz
	https://registry.npmjs.org/acorn-jsx/-/acorn-jsx-5.3.2.tgz
	https://registry.npmjs.org/agent-base/-/agent-base-7.1.4.tgz
	https://registry.npmjs.org/ajv/-/ajv-6.14.0.tgz
	https://registry.npmjs.org/ajv/-/ajv-8.20.0.tgz
	https://registry.npmjs.org/ansi-regex/-/ansi-regex-4.1.1.tgz
	https://registry.npmjs.org/ansi-regex/-/ansi-regex-5.0.1.tgz
	https://registry.npmjs.org/ansi-styles/-/ansi-styles-3.2.1.tgz
	https://registry.npmjs.org/ansi-styles/-/ansi-styles-4.3.0.tgz
	https://registry.npmjs.org/anymatch/-/anymatch-3.1.2.tgz
	https://registry.npmjs.org/app-builder-lib/-/app-builder-lib-26.15.3.tgz
	https://registry.npmjs.org/are-docs-informative/-/are-docs-informative-0.0.2.tgz
	https://registry.npmjs.org/argparse/-/argparse-2.0.1.tgz
	https://registry.npmjs.org/array-buffer-byte-length/-/array-buffer-byte-length-1.0.2.tgz
	https://registry.npmjs.org/array-includes/-/array-includes-3.1.9.tgz
	https://registry.npmjs.org/array-union/-/array-union-2.1.0.tgz
	https://registry.npmjs.org/array.prototype.findlast/-/array.prototype.findlast-1.2.5.tgz
	https://registry.npmjs.org/array.prototype.findlastindex/-/array.prototype.findlastindex-1.2.6.tgz
	https://registry.npmjs.org/array.prototype.flat/-/array.prototype.flat-1.3.3.tgz
	https://registry.npmjs.org/array.prototype.flatmap/-/array.prototype.flatmap-1.3.3.tgz
	https://registry.npmjs.org/array.prototype.tosorted/-/array.prototype.tosorted-1.1.4.tgz
	https://registry.npmjs.org/arraybuffer.prototype.slice/-/arraybuffer.prototype.slice-1.0.4.tgz
	https://registry.npmjs.org/asap/-/asap-2.0.6.tgz
	https://registry.npmjs.org/asn1js/-/asn1js-3.0.10.tgz
	https://registry.npmjs.org/astral-regex/-/astral-regex-2.0.0.tgz
	https://registry.npmjs.org/async/-/async-3.2.6.tgz
	https://registry.npmjs.org/async-exit-hook/-/async-exit-hook-2.0.1.tgz
	https://registry.npmjs.org/async-function/-/async-function-1.0.0.tgz
	https://registry.npmjs.org/asynckit/-/asynckit-0.4.0.tgz
	https://registry.npmjs.org/at-least-node/-/at-least-node-1.0.0.tgz
	https://registry.npmjs.org/available-typed-arrays/-/available-typed-arrays-1.0.7.tgz
	https://registry.npmjs.org/aws4/-/aws4-1.13.2.tgz
	https://registry.npmjs.org/@babel/code-frame/-/code-frame-7.29.7.tgz -> babel-code-frame-7.29.7.tgz
	https://registry.npmjs.org/@babel/compat-data/-/compat-data-7.29.7.tgz -> babel-compat-data-7.29.7.tgz
	https://registry.npmjs.org/@babel/core/-/core-7.29.7.tgz -> babel-core-7.29.7.tgz
	https://registry.npmjs.org/babel-eslint/-/babel-eslint-10.0.3.tgz
	https://registry.npmjs.org/@babel/eslint-parser/-/eslint-parser-7.28.0.tgz -> babel-eslint-parser-7.28.0.tgz
	https://registry.npmjs.org/@babel/generator/-/generator-7.29.7.tgz -> babel-generator-7.29.7.tgz
	https://registry.npmjs.org/@babel/helper-annotate-as-pure/-/helper-annotate-as-pure-7.16.7.tgz -> babel-helper-annotate-as-pure-7.16.7.tgz
	https://registry.npmjs.org/@babel/helper-compilation-targets/-/helper-compilation-targets-7.29.7.tgz -> babel-helper-compilation-targets-7.29.7.tgz
	https://registry.npmjs.org/@babel/helper-globals/-/helper-globals-7.29.7.tgz -> babel-helper-globals-7.29.7.tgz
	https://registry.npmjs.org/@babel/helper-module-imports/-/helper-module-imports-7.29.7.tgz -> babel-helper-module-imports-7.29.7.tgz
	https://registry.npmjs.org/@babel/helper-module-transforms/-/helper-module-transforms-7.29.7.tgz -> babel-helper-module-transforms-7.29.7.tgz
	https://registry.npmjs.org/@babel/helper-plugin-utils/-/helper-plugin-utils-7.28.6.tgz -> babel-helper-plugin-utils-7.28.6.tgz
	https://registry.npmjs.org/@babel/helper-string-parser/-/helper-string-parser-7.29.7.tgz -> babel-helper-string-parser-7.29.7.tgz
	https://registry.npmjs.org/@babel/helper-validator-identifier/-/helper-validator-identifier-7.29.7.tgz -> babel-helper-validator-identifier-7.29.7.tgz
	https://registry.npmjs.org/@babel/helper-validator-option/-/helper-validator-option-7.29.7.tgz -> babel-helper-validator-option-7.29.7.tgz
	https://registry.npmjs.org/@babel/helpers/-/helpers-7.29.7.tgz -> babel-helpers-7.29.7.tgz
	https://registry.npmjs.org/@babel/parser/-/parser-7.29.7.tgz -> babel-parser-7.29.7.tgz
	https://registry.npmjs.org/@babel/plugin-syntax-jsx/-/plugin-syntax-jsx-7.16.7.tgz -> babel-plugin-syntax-jsx-7.16.7.tgz
	https://registry.npmjs.org/@babel/plugin-transform-react-display-name/-/plugin-transform-react-display-name-7.16.7.tgz -> babel-plugin-transform-react-display-name-7.16.7.tgz
	https://registry.npmjs.org/@babel/plugin-transform-react-jsx/-/plugin-transform-react-jsx-7.17.3.tgz -> babel-plugin-transform-react-jsx-7.17.3.tgz
	https://registry.npmjs.org/@babel/plugin-transform-react-jsx-development/-/plugin-transform-react-jsx-development-7.16.7.tgz -> babel-plugin-transform-react-jsx-development-7.16.7.tgz
	https://registry.npmjs.org/@babel/plugin-transform-react-pure-annotations/-/plugin-transform-react-pure-annotations-7.16.7.tgz -> babel-plugin-transform-react-pure-annotations-7.16.7.tgz
	https://registry.npmjs.org/@babel/preset-react/-/preset-react-7.16.7.tgz -> babel-preset-react-7.16.7.tgz
	https://registry.npmjs.org/@babel/runtime/-/runtime-7.28.3.tgz -> babel-runtime-7.28.3.tgz
	https://registry.npmjs.org/@babel/template/-/template-7.29.7.tgz -> babel-template-7.29.7.tgz
	https://registry.npmjs.org/@babel/traverse/-/traverse-7.29.7.tgz -> babel-traverse-7.29.7.tgz
	https://registry.npmjs.org/@babel/types/-/types-7.29.7.tgz -> babel-types-7.29.7.tgz
	https://registry.npmjs.org/balanced-match/-/balanced-match-1.0.2.tgz
	https://registry.npmjs.org/balanced-match/-/balanced-match-4.0.4.tgz
	https://registry.npmjs.org/base64-js/-/base64-js-1.5.1.tgz
	https://registry.npmjs.org/baseline-browser-mapping/-/baseline-browser-mapping-2.9.19.tgz
	https://registry.npmjs.org/binary-extensions/-/binary-extensions-2.2.0.tgz
	https://registry.npmjs.org/bluebird/-/bluebird-3.7.2.tgz
	https://registry.npmjs.org/boolean/-/boolean-3.2.0.tgz
	https://registry.npmjs.org/bowser/-/bowser-2.7.0.tgz
	https://registry.npmjs.org/brace-expansion/-/brace-expansion-1.1.14.tgz
	https://registry.npmjs.org/brace-expansion/-/brace-expansion-2.1.0.tgz
	https://registry.npmjs.org/brace-expansion/-/brace-expansion-2.1.1.tgz
	https://registry.npmjs.org/brace-expansion/-/brace-expansion-5.0.6.tgz
	https://registry.npmjs.org/braces/-/braces-3.0.3.tgz
	https://registry.npmjs.org/browserslist/-/browserslist-4.28.1.tgz
	https://registry.npmjs.org/buffer/-/buffer-5.7.1.tgz
	https://registry.npmjs.org/buffer-from/-/buffer-from-1.1.2.tgz
	https://registry.npmjs.org/builder-util/-/builder-util-26.15.3.tgz
	https://registry.npmjs.org/builder-util-runtime/-/builder-util-runtime-9.7.0.tgz
	https://registry.npmjs.org/bytestreamjs/-/bytestreamjs-2.0.1.tgz
	https://registry.npmjs.org/cacheable-lookup/-/cacheable-lookup-5.0.4.tgz
	https://registry.npmjs.org/cacheable-request/-/cacheable-request-7.0.4.tgz
	https://registry.npmjs.org/call-bind/-/call-bind-1.0.8.tgz
	https://registry.npmjs.org/call-bind-apply-helpers/-/call-bind-apply-helpers-1.0.2.tgz
	https://registry.npmjs.org/call-bound/-/call-bound-1.0.4.tgz
	https://registry.npmjs.org/callsites/-/callsites-3.1.0.tgz
	https://registry.npmjs.org/camelcase/-/camelcase-5.3.1.tgz
	https://registry.npmjs.org/camelcase/-/camelcase-6.3.0.tgz
	https://registry.npmjs.org/camelize/-/camelize-1.0.1.tgz
	https://registry.npmjs.org/caniuse-lite/-/caniuse-lite-1.0.30001769.tgz
	https://registry.npmjs.org/chalk/-/chalk-2.4.2.tgz
	https://registry.npmjs.org/chalk/-/chalk-4.1.2.tgz
	https://registry.npmjs.org/chokidar/-/chokidar-3.5.3.tgz
	https://registry.npmjs.org/chownr/-/chownr-3.0.0.tgz
	https://registry.npmjs.org/chromium-pickle-js/-/chromium-pickle-js-0.2.0.tgz
	https://registry.npmjs.org/ci-info/-/ci-info-3.9.0.tgz
	https://registry.npmjs.org/ci-info/-/ci-info-4.3.1.tgz
	https://registry.npmjs.org/ci-info/-/ci-info-4.4.0.tgz
	https://registry.npmjs.org/cli-truncate/-/cli-truncate-2.1.0.tgz
	https://registry.npmjs.org/cliui/-/cliui-5.0.0.tgz
	https://registry.npmjs.org/cliui/-/cliui-8.0.1.tgz
	https://registry.npmjs.org/clone-response/-/clone-response-1.0.3.tgz
	https://registry.npmjs.org/color-convert/-/color-convert-1.9.3.tgz
	https://registry.npmjs.org/color-convert/-/color-convert-2.0.1.tgz
	https://registry.npmjs.org/color-name/-/color-name-1.1.3.tgz
	https://registry.npmjs.org/color-name/-/color-name-1.1.4.tgz
	https://registry.npmjs.org/combined-stream/-/combined-stream-1.0.8.tgz
	https://registry.npmjs.org/commander/-/commander-5.1.0.tgz
	https://registry.npmjs.org/comment-parser/-/comment-parser-1.4.1.tgz
	https://registry.npmjs.org/compare-version/-/compare-version-0.1.2.tgz
	https://registry.npmjs.org/concat-map/-/concat-map-0.0.1.tgz
	https://registry.npmjs.org/concurrently/-/concurrently-5.1.0.tgz
	https://registry.npmjs.org/convert-source-map/-/convert-source-map-2.0.0.tgz
	https://registry.npmjs.org/core-util-is/-/core-util-is-1.0.3.tgz
	https://registry.npmjs.org/cosmiconfig/-/cosmiconfig-8.3.6.tgz
	https://registry.npmjs.org/cross-fetch/-/cross-fetch-3.2.0.tgz
	https://registry.npmjs.org/cross-spawn/-/cross-spawn-7.0.6.tgz
	https://registry.npmjs.org/css-color-keywords/-/css-color-keywords-1.0.0.tgz
	https://registry.npmjs.org/css-to-react-native/-/css-to-react-native-2.3.2.tgz
	https://registry.npmjs.org/csstype/-/csstype-3.2.3.tgz
	https://registry.npmjs.org/data-view-buffer/-/data-view-buffer-1.0.2.tgz
	https://registry.npmjs.org/data-view-byte-length/-/data-view-byte-length-1.0.2.tgz
	https://registry.npmjs.org/data-view-byte-offset/-/data-view-byte-offset-1.0.1.tgz
	https://registry.npmjs.org/date-fns/-/date-fns-2.28.0.tgz
	https://registry.npmjs.org/debug/-/debug-3.2.7.tgz
	https://registry.npmjs.org/debug/-/debug-4.4.1.tgz
	https://registry.npmjs.org/decamelize/-/decamelize-1.2.0.tgz
	https://registry.npmjs.org/decompress-response/-/decompress-response-6.0.0.tgz
	https://registry.npmjs.org/deep-diff/-/deep-diff-0.3.8.tgz
	https://registry.npmjs.org/deep-is/-/deep-is-0.1.4.tgz
	https://registry.npmjs.org/defer-to-connect/-/defer-to-connect-2.0.1.tgz
	https://registry.npmjs.org/define-data-property/-/define-data-property-1.1.4.tgz
	https://registry.npmjs.org/define-properties/-/define-properties-1.2.1.tgz
	https://registry.npmjs.org/delayed-stream/-/delayed-stream-1.0.0.tgz
	https://registry.npmjs.org/detect-node/-/detect-node-2.1.0.tgz
	https://registry.npmjs.org/dir-compare/-/dir-compare-4.2.0.tgz
	https://registry.npmjs.org/dir-glob/-/dir-glob-3.0.1.tgz
	https://registry.npmjs.org/dmg-builder/-/dmg-builder-26.15.3.tgz
	https://registry.npmjs.org/doctrine/-/doctrine-2.1.0.tgz
	https://registry.npmjs.org/doctrine/-/doctrine-3.0.0.tgz
	https://registry.npmjs.org/dot-case/-/dot-case-3.0.4.tgz
	https://registry.npmjs.org/dotenv/-/dotenv-16.6.1.tgz
	https://registry.npmjs.org/dotenv-expand/-/dotenv-expand-11.0.7.tgz
	https://registry.npmjs.org/dunder-proto/-/dunder-proto-1.0.1.tgz
	https://registry.npmjs.org/duplexer2/-/duplexer2-0.1.4.tgz
	https://registry.npmjs.org/ejs/-/ejs-3.1.10.tgz
	https://registry.npmjs.org/electron/-/electron-43.1.0.tgz
	https://registry.npmjs.org/@electron/asar/-/asar-3.4.1.tgz -> electron-asar-3.4.1.tgz
	https://registry.npmjs.org/electron-builder/-/electron-builder-26.15.3.tgz
	https://registry.npmjs.org/electron-context-menu/-/electron-context-menu-2.5.2.tgz
	https://registry.npmjs.org/electron-debug/-/electron-debug-3.2.0.tgz
	https://registry.npmjs.org/electron-dl/-/electron-dl-3.3.0.tgz
	https://registry.npmjs.org/@electron/fuses/-/fuses-1.8.0.tgz -> electron-fuses-1.8.0.tgz
	https://registry.npmjs.org/@electron/get/-/get-3.1.0.tgz -> electron-get-3.1.0.tgz
	https://registry.npmjs.org/@electron/get/-/get-5.0.0.tgz -> electron-get-5.0.0.tgz
	https://registry.npmjs.org/@electron-internal/extract-zip/-/extract-zip-1.0.4.tgz -> electron-internal-extract-zip-1.0.4.tgz
	https://registry.npmjs.org/electron-is-accelerator/-/electron-is-accelerator-0.1.2.tgz
	https://registry.npmjs.org/electron-is-dev/-/electron-is-dev-1.2.0.tgz
	https://registry.npmjs.org/electron-localshortcut/-/electron-localshortcut-3.2.1.tgz
	https://registry.npmjs.org/electron-log/-/electron-log-4.4.6.tgz
	https://registry.npmjs.org/@electron/notarize/-/notarize-2.5.0.tgz -> electron-notarize-2.5.0.tgz
	https://registry.npmjs.org/@electron/osx-sign/-/osx-sign-1.3.3.tgz -> electron-osx-sign-1.3.3.tgz
	https://registry.npmjs.org/electron-publish/-/electron-publish-26.15.3.tgz
	https://registry.npmjs.org/electron-react-devtools/-/electron-react-devtools-0.5.3.tgz
	https://registry.npmjs.org/@electron/rebuild/-/rebuild-4.0.4.tgz -> electron-rebuild-4.0.4.tgz
	https://registry.npmjs.org/electron-reload/-/electron-reload-1.5.0.tgz
	https://registry.npmjs.org/electron-to-chromium/-/electron-to-chromium-1.5.364.tgz
	https://registry.npmjs.org/@electron/universal/-/universal-2.0.3.tgz -> electron-universal-2.0.3.tgz
	https://registry.npmjs.org/electron-updater/-/electron-updater-6.8.9.tgz
	https://registry.npmjs.org/electron-window-state/-/electron-window-state-5.0.3.tgz
	https://registry.npmjs.org/emoji-regex/-/emoji-regex-7.0.3.tgz
	https://registry.npmjs.org/emoji-regex/-/emoji-regex-8.0.0.tgz
	https://registry.npmjs.org/end-of-stream/-/end-of-stream-1.4.4.tgz
	https://registry.npmjs.org/entities/-/entities-4.5.0.tgz
	https://registry.npmjs.org/env-paths/-/env-paths-2.2.1.tgz
	https://registry.npmjs.org/env-paths/-/env-paths-3.0.0.tgz
	https://registry.npmjs.org/err-code/-/err-code-2.0.3.tgz
	https://registry.npmjs.org/error-ex/-/error-ex-1.3.2.tgz
	https://registry.npmjs.org/es-abstract/-/es-abstract-1.24.0.tgz
	https://registry.npmjs.org/es-define-property/-/es-define-property-1.0.1.tgz
	https://registry.npmjs.org/es-errors/-/es-errors-1.3.0.tgz
	https://registry.npmjs.org/es-iterator-helpers/-/es-iterator-helpers-1.2.1.tgz
	https://registry.npmjs.org/@es-joy/jsdoccomment/-/jsdoccomment-0.50.2.tgz -> es-joy-jsdoccomment-0.50.2.tgz
	https://registry.npmjs.org/es-object-atoms/-/es-object-atoms-1.1.1.tgz
	https://registry.npmjs.org/es-set-tostringtag/-/es-set-tostringtag-2.1.0.tgz
	https://registry.npmjs.org/es-shim-unscopables/-/es-shim-unscopables-1.1.0.tgz
	https://registry.npmjs.org/es-to-primitive/-/es-to-primitive-1.3.0.tgz
	https://registry.npmjs.org/es6-error/-/es6-error-4.1.1.tgz
	https://registry.npmjs.org/esbuild/-/esbuild-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/aix-ppc64/-/aix-ppc64-0.28.1.tgz -> esbuild-aix-ppc64-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/android-arm/-/android-arm-0.28.1.tgz -> esbuild-android-arm-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/android-arm64/-/android-arm64-0.28.1.tgz -> esbuild-android-arm64-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/android-x64/-/android-x64-0.28.1.tgz -> esbuild-android-x64-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/darwin-arm64/-/darwin-arm64-0.28.1.tgz -> esbuild-darwin-arm64-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/darwin-x64/-/darwin-x64-0.28.1.tgz -> esbuild-darwin-x64-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/freebsd-arm64/-/freebsd-arm64-0.28.1.tgz -> esbuild-freebsd-arm64-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/freebsd-x64/-/freebsd-x64-0.28.1.tgz -> esbuild-freebsd-x64-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/linux-arm/-/linux-arm-0.28.1.tgz -> esbuild-linux-arm-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/linux-arm64/-/linux-arm64-0.28.1.tgz -> esbuild-linux-arm64-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/linux-ia32/-/linux-ia32-0.28.1.tgz -> esbuild-linux-ia32-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/linux-loong64/-/linux-loong64-0.28.1.tgz -> esbuild-linux-loong64-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/linux-mips64el/-/linux-mips64el-0.28.1.tgz -> esbuild-linux-mips64el-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/linux-ppc64/-/linux-ppc64-0.28.1.tgz -> esbuild-linux-ppc64-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/linux-riscv64/-/linux-riscv64-0.28.1.tgz -> esbuild-linux-riscv64-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/linux-s390x/-/linux-s390x-0.28.1.tgz -> esbuild-linux-s390x-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/linux-x64/-/linux-x64-0.28.1.tgz -> esbuild-linux-x64-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/netbsd-arm64/-/netbsd-arm64-0.28.1.tgz -> esbuild-netbsd-arm64-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/netbsd-x64/-/netbsd-x64-0.28.1.tgz -> esbuild-netbsd-x64-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/openbsd-arm64/-/openbsd-arm64-0.28.1.tgz -> esbuild-openbsd-arm64-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/openbsd-x64/-/openbsd-x64-0.28.1.tgz -> esbuild-openbsd-x64-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/openharmony-arm64/-/openharmony-arm64-0.28.1.tgz -> esbuild-openharmony-arm64-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/sunos-x64/-/sunos-x64-0.28.1.tgz -> esbuild-sunos-x64-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/win32-arm64/-/win32-arm64-0.28.1.tgz -> esbuild-win32-arm64-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/win32-ia32/-/win32-ia32-0.28.1.tgz -> esbuild-win32-ia32-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/win32-x64/-/win32-x64-0.28.1.tgz -> esbuild-win32-x64-0.28.1.tgz
	https://registry.npmjs.org/escalade/-/escalade-3.2.0.tgz
	https://registry.npmjs.org/escape-goat/-/escape-goat-2.1.1.tgz
	https://registry.npmjs.org/escape-string-regexp/-/escape-string-regexp-1.0.5.tgz
	https://registry.npmjs.org/escape-string-regexp/-/escape-string-regexp-4.0.0.tgz
	https://registry.npmjs.org/eslint/-/eslint-8.57.1.tgz
	https://registry.npmjs.org/@eslint-community/eslint-utils/-/eslint-utils-4.7.0.tgz -> eslint-community-eslint-utils-4.7.0.tgz
	https://registry.npmjs.org/@eslint-community/regexpp/-/regexpp-4.12.1.tgz -> eslint-community-regexpp-4.12.1.tgz
	https://registry.npmjs.org/@eslint/eslintrc/-/eslintrc-2.1.4.tgz -> eslint-eslintrc-2.1.4.tgz
	https://registry.npmjs.org/eslint-import-resolver-node/-/eslint-import-resolver-node-0.3.9.tgz
	https://registry.npmjs.org/@eslint/js/-/js-8.57.1.tgz -> eslint-js-8.57.1.tgz
	https://registry.npmjs.org/eslint-module-utils/-/eslint-module-utils-2.12.1.tgz
	https://registry.npmjs.org/eslint-plugin-import/-/eslint-plugin-import-2.32.0.tgz
	https://registry.npmjs.org/eslint-plugin-jsdoc/-/eslint-plugin-jsdoc-50.8.0.tgz
	https://registry.npmjs.org/eslint-plugin-react/-/eslint-plugin-react-7.37.5.tgz
	https://registry.npmjs.org/eslint-plugin-typescript-sort-keys/-/eslint-plugin-typescript-sort-keys-3.3.0.tgz
	https://registry.npmjs.org/eslint-scope/-/eslint-scope-5.1.1.tgz
	https://registry.npmjs.org/eslint-scope/-/eslint-scope-7.2.2.tgz
	https://registry.npmjs.org/eslint-visitor-keys/-/eslint-visitor-keys-1.3.0.tgz
	https://registry.npmjs.org/eslint-visitor-keys/-/eslint-visitor-keys-2.1.0.tgz
	https://registry.npmjs.org/eslint-visitor-keys/-/eslint-visitor-keys-3.4.3.tgz
	https://registry.npmjs.org/eslint-visitor-keys/-/eslint-visitor-keys-4.2.1.tgz
	https://registry.npmjs.org/espree/-/espree-10.4.0.tgz
	https://registry.npmjs.org/espree/-/espree-9.6.1.tgz
	https://registry.npmjs.org/esquery/-/esquery-1.6.0.tgz
	https://registry.npmjs.org/esrecurse/-/esrecurse-4.3.0.tgz
	https://registry.npmjs.org/estraverse/-/estraverse-4.3.0.tgz
	https://registry.npmjs.org/estraverse/-/estraverse-5.3.0.tgz
	https://registry.npmjs.org/esutils/-/esutils-2.0.3.tgz
	https://registry.npmjs.org/exponential-backoff/-/exponential-backoff-3.1.3.tgz
	https://registry.npmjs.org/ext-list/-/ext-list-2.2.2.tgz
	https://registry.npmjs.org/ext-name/-/ext-name-5.0.0.tgz
	https://registry.npmjs.org/fast-deep-equal/-/fast-deep-equal-3.1.3.tgz
	https://registry.npmjs.org/fast-glob/-/fast-glob-3.3.3.tgz
	https://registry.npmjs.org/fast-json-stable-stringify/-/fast-json-stable-stringify-2.1.0.tgz
	https://registry.npmjs.org/fast-levenshtein/-/fast-levenshtein-2.0.6.tgz
	https://registry.npmjs.org/fast-uri/-/fast-uri-3.1.2.tgz
	https://registry.npmjs.org/fastq/-/fastq-1.19.1.tgz
	https://registry.npmjs.org/fbjs/-/fbjs-3.0.5.tgz
	https://registry.npmjs.org/fbjs-css-vars/-/fbjs-css-vars-1.0.2.tgz
	https://registry.npmjs.org/fdir/-/fdir-6.5.0.tgz
	https://registry.npmjs.org/file-entry-cache/-/file-entry-cache-6.0.1.tgz
	https://registry.npmjs.org/filelist/-/filelist-1.0.6.tgz
	https://registry.npmjs.org/fill-range/-/fill-range-7.1.1.tgz
	https://registry.npmjs.org/find-up/-/find-up-3.0.0.tgz
	https://registry.npmjs.org/find-up/-/find-up-5.0.0.tgz
	https://registry.npmjs.org/find-yarn-workspace-root/-/find-yarn-workspace-root-2.0.0.tgz
	https://registry.npmjs.org/flat-cache/-/flat-cache-3.2.0.tgz
	https://registry.npmjs.org/flatted/-/flatted-3.4.2.tgz
	https://registry.npmjs.org/for-each/-/for-each-0.3.5.tgz
	https://registry.npmjs.org/form-data/-/form-data-4.0.6.tgz
	https://registry.npmjs.org/fs-extra/-/fs-extra-10.1.0.tgz
	https://registry.npmjs.org/fs-extra/-/fs-extra-11.3.5.tgz
	https://registry.npmjs.org/fs-extra/-/fs-extra-8.1.0.tgz
	https://registry.npmjs.org/fs-extra/-/fs-extra-9.1.0.tgz
	https://registry.npmjs.org/fs.realpath/-/fs.realpath-1.0.0.tgz
	https://registry.npmjs.org/fsevents/-/fsevents-2.3.2.tgz
	https://registry.npmjs.org/function-bind/-/function-bind-1.1.2.tgz
	https://registry.npmjs.org/function.prototype.name/-/function.prototype.name-1.1.8.tgz
	https://registry.npmjs.org/functions-have-names/-/functions-have-names-1.2.3.tgz
	https://registry.npmjs.org/gensync/-/gensync-1.0.0-beta.2.tgz
	https://registry.npmjs.org/get-caller-file/-/get-caller-file-2.0.5.tgz
	https://registry.npmjs.org/get-intrinsic/-/get-intrinsic-1.3.0.tgz
	https://registry.npmjs.org/get-proto/-/get-proto-1.0.1.tgz
	https://registry.npmjs.org/get-stream/-/get-stream-5.2.0.tgz
	https://registry.npmjs.org/get-symbol-description/-/get-symbol-description-1.1.0.tgz
	https://registry.npmjs.org/glob/-/glob-7.2.0.tgz
	https://registry.npmjs.org/glob-parent/-/glob-parent-5.1.2.tgz
	https://registry.npmjs.org/glob-parent/-/glob-parent-6.0.2.tgz
	https://registry.npmjs.org/global-agent/-/global-agent-3.0.0.tgz
	https://registry.npmjs.org/globals/-/globals-13.24.0.tgz
	https://registry.npmjs.org/globalthis/-/globalthis-1.0.4.tgz
	https://registry.npmjs.org/globby/-/globby-11.1.0.tgz
	https://registry.npmjs.org/gopd/-/gopd-1.2.0.tgz
	https://registry.npmjs.org/got/-/got-11.8.6.tgz
	https://registry.npmjs.org/graceful-fs/-/graceful-fs-4.2.11.tgz
	https://registry.npmjs.org/graphemer/-/graphemer-1.4.0.tgz
	https://registry.npmjs.org/@hapi/bourne/-/bourne-3.0.0.tgz -> hapi-bourne-3.0.0.tgz
	https://registry.npmjs.org/has-bigints/-/has-bigints-1.1.0.tgz
	https://registry.npmjs.org/has-flag/-/has-flag-1.0.0.tgz
	https://registry.npmjs.org/has-flag/-/has-flag-3.0.0.tgz
	https://registry.npmjs.org/has-flag/-/has-flag-4.0.0.tgz
	https://registry.npmjs.org/has-property-descriptors/-/has-property-descriptors-1.0.2.tgz
	https://registry.npmjs.org/has-proto/-/has-proto-1.2.0.tgz
	https://registry.npmjs.org/has-symbols/-/has-symbols-1.1.0.tgz
	https://registry.npmjs.org/has-tostringtag/-/has-tostringtag-1.0.2.tgz
	https://registry.npmjs.org/hasown/-/hasown-2.0.4.tgz
	https://registry.npmjs.org/history/-/history-4.10.1.tgz
	https://registry.npmjs.org/hoist-non-react-statics/-/hoist-non-react-statics-2.5.5.tgz
	https://registry.npmjs.org/hoist-non-react-statics/-/hoist-non-react-statics-3.3.2.tgz
	https://registry.npmjs.org/hosted-git-info/-/hosted-git-info-2.8.9.tgz
	https://registry.npmjs.org/hosted-git-info/-/hosted-git-info-4.1.0.tgz
	https://registry.npmjs.org/html-escaper/-/html-escaper-2.0.2.tgz
	https://registry.npmjs.org/html-parse-stringify/-/html-parse-stringify-3.0.1.tgz
	https://registry.npmjs.org/http-cache-semantics/-/http-cache-semantics-4.2.0.tgz
	https://registry.npmjs.org/http-proxy-agent/-/http-proxy-agent-7.0.2.tgz
	https://registry.npmjs.org/http2-wrapper/-/http2-wrapper-1.0.3.tgz
	https://registry.npmjs.org/https-proxy-agent/-/https-proxy-agent-7.0.6.tgz
	https://registry.npmjs.org/@humanwhocodes/config-array/-/config-array-0.13.0.tgz -> humanwhocodes-config-array-0.13.0.tgz
	https://registry.npmjs.org/@humanwhocodes/module-importer/-/module-importer-1.0.1.tgz -> humanwhocodes-module-importer-1.0.1.tgz
	https://registry.npmjs.org/@humanwhocodes/object-schema/-/object-schema-2.0.3.tgz -> humanwhocodes-object-schema-2.0.3.tgz
	https://registry.npmjs.org/i18next/-/i18next-19.9.2.tgz
	https://registry.npmjs.org/ieee754/-/ieee754-1.2.1.tgz
	https://registry.npmjs.org/ignore/-/ignore-5.3.2.tgz
	https://registry.npmjs.org/ignore/-/ignore-7.0.5.tgz
	https://registry.npmjs.org/import-fresh/-/import-fresh-3.3.0.tgz
	https://registry.npmjs.org/imurmurhash/-/imurmurhash-0.1.4.tgz
	https://registry.npmjs.org/inflight/-/inflight-1.0.6.tgz
	https://registry.npmjs.org/inherits/-/inherits-2.0.4.tgz
	https://registry.npmjs.org/internal-slot/-/internal-slot-1.1.0.tgz
	https://registry.npmjs.org/invariant/-/invariant-2.2.4.tgz
	https://registry.npmjs.org/is-array-buffer/-/is-array-buffer-3.0.5.tgz
	https://registry.npmjs.org/is-arrayish/-/is-arrayish-0.2.1.tgz
	https://registry.npmjs.org/is-async-function/-/is-async-function-2.1.1.tgz
	https://registry.npmjs.org/is-bigint/-/is-bigint-1.1.0.tgz
	https://registry.npmjs.org/is-binary-path/-/is-binary-path-2.1.0.tgz
	https://registry.npmjs.org/is-boolean-object/-/is-boolean-object-1.2.2.tgz
	https://registry.npmjs.org/is-callable/-/is-callable-1.2.7.tgz
	https://registry.npmjs.org/is-core-module/-/is-core-module-2.16.1.tgz
	https://registry.npmjs.org/is-data-view/-/is-data-view-1.0.2.tgz
	https://registry.npmjs.org/is-date-object/-/is-date-object-1.1.0.tgz
	https://registry.npmjs.org/is-docker/-/is-docker-2.2.1.tgz
	https://registry.npmjs.org/is-extglob/-/is-extglob-2.1.1.tgz
	https://registry.npmjs.org/is-finalizationregistry/-/is-finalizationregistry-1.1.1.tgz
	https://registry.npmjs.org/is-fullwidth-code-point/-/is-fullwidth-code-point-2.0.0.tgz
	https://registry.npmjs.org/is-fullwidth-code-point/-/is-fullwidth-code-point-3.0.0.tgz
	https://registry.npmjs.org/is-generator-function/-/is-generator-function-1.1.0.tgz
	https://registry.npmjs.org/is-glob/-/is-glob-4.0.3.tgz
	https://registry.npmjs.org/is-map/-/is-map-2.0.3.tgz
	https://registry.npmjs.org/is-negative-zero/-/is-negative-zero-2.0.3.tgz
	https://registry.npmjs.org/is-number/-/is-number-7.0.0.tgz
	https://registry.npmjs.org/is-number-object/-/is-number-object-1.1.1.tgz
	https://registry.npmjs.org/is-path-inside/-/is-path-inside-3.0.3.tgz
	https://registry.npmjs.org/is-plain-obj/-/is-plain-obj-1.1.0.tgz
	https://registry.npmjs.org/is-regex/-/is-regex-1.2.1.tgz
	https://registry.npmjs.org/is-set/-/is-set-2.0.3.tgz
	https://registry.npmjs.org/is-shared-array-buffer/-/is-shared-array-buffer-1.0.4.tgz
	https://registry.npmjs.org/is-string/-/is-string-1.1.1.tgz
	https://registry.npmjs.org/is-symbol/-/is-symbol-1.1.1.tgz
	https://registry.npmjs.org/is-typed-array/-/is-typed-array-1.1.15.tgz
	https://registry.npmjs.org/is-weakmap/-/is-weakmap-2.0.2.tgz
	https://registry.npmjs.org/is-weakref/-/is-weakref-1.1.1.tgz
	https://registry.npmjs.org/is-weakset/-/is-weakset-2.0.4.tgz
	https://registry.npmjs.org/is-wsl/-/is-wsl-2.2.0.tgz
	https://registry.npmjs.org/@isaacs/fs-minipass/-/fs-minipass-4.0.1.tgz -> isaacs-fs-minipass-4.0.1.tgz
	https://registry.npmjs.org/isarray/-/isarray-1.0.0.tgz
	https://registry.npmjs.org/isarray/-/isarray-2.0.5.tgz
	https://registry.npmjs.org/isbinaryfile/-/isbinaryfile-4.0.10.tgz
	https://registry.npmjs.org/isbinaryfile/-/isbinaryfile-5.0.7.tgz
	https://registry.npmjs.org/isexe/-/isexe-2.0.0.tgz
	https://registry.npmjs.org/isexe/-/isexe-3.1.5.tgz
	https://registry.npmjs.org/isexe/-/isexe-4.0.0.tgz
	https://registry.npmjs.org/iterator.prototype/-/iterator.prototype-1.1.5.tgz
	https://registry.npmjs.org/jake/-/jake-10.9.4.tgz
	https://registry.npmjs.org/jiti/-/jiti-2.7.0.tgz
	https://registry.npmjs.org/@jitsi/electron-sdk/-/electron-sdk-9.1.3.tgz -> jitsi-electron-sdk-9.1.3.tgz
	https://registry.npmjs.org/@jitsi/eslint-config/-/eslint-config-6.0.4.tgz -> jitsi-eslint-config-6.0.4.tgz
	https://registry.npmjs.org/@jitsi/js-utils/-/js-utils-2.0.5.tgz -> jitsi-js-utils-2.0.5.tgz
	https://registry.npmjs.org/@jitsi/logger/-/logger-2.0.2.tgz -> jitsi-logger-2.0.2.tgz
	https://registry.npmjs.org/@jitsi/robotjs/-/robotjs-0.6.16.tgz -> jitsi-robotjs-0.6.16.tgz
	https://registry.npmjs.org/@jridgewell/gen-mapping/-/gen-mapping-0.3.13.tgz -> jridgewell-gen-mapping-0.3.13.tgz
	https://registry.npmjs.org/@jridgewell/remapping/-/remapping-2.3.5.tgz -> jridgewell-remapping-2.3.5.tgz
	https://registry.npmjs.org/@jridgewell/resolve-uri/-/resolve-uri-3.1.1.tgz -> jridgewell-resolve-uri-3.1.1.tgz
	https://registry.npmjs.org/@jridgewell/sourcemap-codec/-/sourcemap-codec-1.5.5.tgz -> jridgewell-sourcemap-codec-1.5.5.tgz
	https://registry.npmjs.org/@jridgewell/trace-mapping/-/trace-mapping-0.3.31.tgz -> jridgewell-trace-mapping-0.3.31.tgz
	https://registry.npmjs.org/js-md5/-/js-md5-0.7.3.tgz
	https://registry.npmjs.org/js-tokens/-/js-tokens-4.0.0.tgz
	https://registry.npmjs.org/js-yaml/-/js-yaml-4.2.0.tgz
	https://registry.npmjs.org/jsdoc-type-pratt-parser/-/jsdoc-type-pratt-parser-4.1.0.tgz
	https://registry.npmjs.org/jsesc/-/jsesc-3.1.0.tgz
	https://registry.npmjs.org/json-buffer/-/json-buffer-3.0.1.tgz
	https://registry.npmjs.org/json-parse-better-errors/-/json-parse-better-errors-1.0.2.tgz
	https://registry.npmjs.org/json-parse-even-better-errors/-/json-parse-even-better-errors-2.3.1.tgz
	https://registry.npmjs.org/json-schema/-/json-schema-0.4.0.tgz
	https://registry.npmjs.org/json-schema-traverse/-/json-schema-traverse-0.4.1.tgz
	https://registry.npmjs.org/json-schema-traverse/-/json-schema-traverse-1.0.0.tgz
	https://registry.npmjs.org/json-stable-stringify/-/json-stable-stringify-1.3.0.tgz
	https://registry.npmjs.org/json-stable-stringify-without-jsonify/-/json-stable-stringify-without-jsonify-1.0.1.tgz
	https://registry.npmjs.org/json-stringify-safe/-/json-stringify-safe-5.0.1.tgz
	https://registry.npmjs.org/json5/-/json5-1.0.2.tgz
	https://registry.npmjs.org/json5/-/json5-2.2.3.tgz
	https://registry.npmjs.org/jsonfile/-/jsonfile-4.0.0.tgz
	https://registry.npmjs.org/jsonfile/-/jsonfile-6.2.1.tgz
	https://registry.npmjs.org/jsonify/-/jsonify-0.0.1.tgz
	https://registry.npmjs.org/jsx-ast-utils/-/jsx-ast-utils-2.4.1.tgz
	https://registry.npmjs.org/keyboardevent-from-electron-accelerator/-/keyboardevent-from-electron-accelerator-2.0.0.tgz
	https://registry.npmjs.org/keyboardevents-areequal/-/keyboardevents-areequal-0.2.2.tgz
	https://registry.npmjs.org/keyv/-/keyv-4.5.3.tgz
	https://registry.npmjs.org/klaw-sync/-/klaw-sync-6.0.0.tgz
	https://registry.npmjs.org/lazy-val/-/lazy-val-1.0.5.tgz
	https://registry.npmjs.org/levn/-/levn-0.4.1.tgz
	https://registry.npmjs.org/lines-and-columns/-/lines-and-columns-1.2.4.tgz
	https://registry.npmjs.org/locate-path/-/locate-path-3.0.0.tgz
	https://registry.npmjs.org/locate-path/-/locate-path-6.0.0.tgz
	https://registry.npmjs.org/lodash/-/lodash-4.18.1.tgz
	https://registry.npmjs.org/lodash.escaperegexp/-/lodash.escaperegexp-4.1.2.tgz
	https://registry.npmjs.org/lodash.isequal/-/lodash.isequal-4.5.0.tgz
	https://registry.npmjs.org/lodash.merge/-/lodash.merge-4.6.2.tgz
	https://registry.npmjs.org/loose-envify/-/loose-envify-1.4.0.tgz
	https://registry.npmjs.org/lower-case/-/lower-case-2.0.2.tgz
	https://registry.npmjs.org/lowercase-keys/-/lowercase-keys-2.0.0.tgz
	https://registry.npmjs.org/lru-cache/-/lru-cache-5.1.1.tgz
	https://registry.npmjs.org/lru-cache/-/lru-cache-6.0.0.tgz
	https://registry.npmjs.org/@malept/cross-spawn-promise/-/cross-spawn-promise-2.0.0.tgz -> malept-cross-spawn-promise-2.0.0.tgz
	https://registry.npmjs.org/@malept/flatpak-bundler/-/flatpak-bundler-0.4.0.tgz -> malept-flatpak-bundler-0.4.0.tgz
	https://registry.npmjs.org/matcher/-/matcher-3.0.0.tgz
	https://registry.npmjs.org/math-intrinsics/-/math-intrinsics-1.1.0.tgz
	https://registry.npmjs.org/merge2/-/merge2-1.4.1.tgz
	https://registry.npmjs.org/micromatch/-/micromatch-4.0.8.tgz
	https://registry.npmjs.org/mime/-/mime-2.6.0.tgz
	https://registry.npmjs.org/mime-db/-/mime-db-1.52.0.tgz
	https://registry.npmjs.org/mime-types/-/mime-types-2.1.35.tgz
	https://registry.npmjs.org/mimic-response/-/mimic-response-1.0.1.tgz
	https://registry.npmjs.org/mimic-response/-/mimic-response-3.1.0.tgz
	https://registry.npmjs.org/minimatch/-/minimatch-10.2.5.tgz
	https://registry.npmjs.org/minimatch/-/minimatch-3.1.5.tgz
	https://registry.npmjs.org/minimatch/-/minimatch-5.1.9.tgz
	https://registry.npmjs.org/minimatch/-/minimatch-9.0.9.tgz
	https://registry.npmjs.org/minimist/-/minimist-1.2.6.tgz
	https://registry.npmjs.org/minipass/-/minipass-7.1.3.tgz
	https://registry.npmjs.org/minizlib/-/minizlib-3.1.0.tgz
	https://registry.npmjs.org/mkdirp/-/mkdirp-0.5.5.tgz
	https://registry.npmjs.org/modify-filename/-/modify-filename-1.1.0.tgz
	https://registry.npmjs.org/mousetrap/-/mousetrap-1.6.5.tgz
	https://registry.npmjs.org/ms/-/ms-2.1.3.tgz
	https://registry.npmjs.org/natural-compare/-/natural-compare-1.4.0.tgz
	https://registry.npmjs.org/natural-compare-lite/-/natural-compare-lite-1.4.0.tgz
	https://registry.npmjs.org/@nicolo-ribaudo/eslint-scope-5-internals/-/eslint-scope-5-internals-5.1.1-v1.tgz -> nicolo-ribaudo-eslint-scope-5-internals-5.1.1-v1.tgz
	https://registry.npmjs.org/no-case/-/no-case-3.0.4.tgz
	https://registry.npmjs.org/@noble/hashes/-/hashes-1.4.0.tgz -> noble-hashes-1.4.0.tgz
	https://registry.npmjs.org/@noble/hashes/-/hashes-2.2.0.tgz -> noble-hashes-2.2.0.tgz
	https://registry.npmjs.org/node-abi/-/node-abi-4.31.0.tgz
	https://registry.npmjs.org/node-addon-api/-/node-addon-api-8.3.0.tgz
	https://registry.npmjs.org/node-api-version/-/node-api-version-0.2.1.tgz
	https://registry.npmjs.org/node-fetch/-/node-fetch-2.7.0.tgz
	https://registry.npmjs.org/node-gyp/-/node-gyp-12.4.0.tgz
	https://registry.npmjs.org/node-gyp-build/-/node-gyp-build-4.8.4.tgz
	https://registry.npmjs.org/node-int64/-/node-int64-0.4.0.tgz
	https://registry.npmjs.org/node-releases/-/node-releases-2.0.27.tgz
	https://registry.npmjs.org/@nodelib/fs.scandir/-/fs.scandir-2.1.5.tgz -> nodelib-fs.scandir-2.1.5.tgz
	https://registry.npmjs.org/@nodelib/fs.stat/-/fs.stat-2.0.5.tgz -> nodelib-fs.stat-2.0.5.tgz
	https://registry.npmjs.org/@nodelib/fs.walk/-/fs.walk-1.2.8.tgz -> nodelib-fs.walk-1.2.8.tgz
	https://registry.npmjs.org/nopt/-/nopt-9.0.0.tgz
	https://registry.npmjs.org/normalize-package-data/-/normalize-package-data-2.5.0.tgz
	https://registry.npmjs.org/normalize-path/-/normalize-path-3.0.0.tgz
	https://registry.npmjs.org/normalize-url/-/normalize-url-6.1.0.tgz
	https://registry.npmjs.org/object-assign/-/object-assign-4.1.1.tgz
	https://registry.npmjs.org/object-inspect/-/object-inspect-1.13.4.tgz
	https://registry.npmjs.org/object-keys/-/object-keys-1.1.1.tgz
	https://registry.npmjs.org/object.assign/-/object.assign-4.1.7.tgz
	https://registry.npmjs.org/object.entries/-/object.entries-1.1.9.tgz
	https://registry.npmjs.org/object.fromentries/-/object.fromentries-2.0.8.tgz
	https://registry.npmjs.org/object.groupby/-/object.groupby-1.0.3.tgz
	https://registry.npmjs.org/object.values/-/object.values-1.2.1.tgz
	https://registry.npmjs.org/once/-/once-1.4.0.tgz
	https://registry.npmjs.org/open/-/open-7.4.2.tgz
	https://registry.npmjs.org/optionator/-/optionator-0.9.4.tgz
	https://registry.npmjs.org/own-keys/-/own-keys-1.0.1.tgz
	https://registry.npmjs.org/p-cancelable/-/p-cancelable-2.1.1.tgz
	https://registry.npmjs.org/p-limit/-/p-limit-2.3.0.tgz
	https://registry.npmjs.org/p-limit/-/p-limit-3.1.0.tgz
	https://registry.npmjs.org/p-locate/-/p-locate-3.0.0.tgz
	https://registry.npmjs.org/p-locate/-/p-locate-5.0.0.tgz
	https://registry.npmjs.org/p-try/-/p-try-2.2.0.tgz
	https://registry.npmjs.org/parent-module/-/parent-module-1.0.1.tgz
	https://registry.npmjs.org/parse-imports-exports/-/parse-imports-exports-0.2.4.tgz
	https://registry.npmjs.org/parse-json/-/parse-json-4.0.0.tgz
	https://registry.npmjs.org/parse-json/-/parse-json-5.2.0.tgz
	https://registry.npmjs.org/parse-statements/-/parse-statements-1.0.11.tgz
	https://registry.npmjs.org/patch-package/-/patch-package-8.0.1.tgz
	https://registry.npmjs.org/path-exists/-/path-exists-3.0.0.tgz
	https://registry.npmjs.org/path-exists/-/path-exists-4.0.0.tgz
	https://registry.npmjs.org/path-is-absolute/-/path-is-absolute-1.0.1.tgz
	https://registry.npmjs.org/path-key/-/path-key-3.1.1.tgz
	https://registry.npmjs.org/path-parse/-/path-parse-1.0.7.tgz
	https://registry.npmjs.org/path-type/-/path-type-4.0.0.tgz
	https://registry.npmjs.org/pe-library/-/pe-library-0.4.1.tgz
	https://registry.npmjs.org/@peculiar/asn1-schema/-/asn1-schema-2.8.0.tgz -> peculiar-asn1-schema-2.8.0.tgz
	https://registry.npmjs.org/@peculiar/json-schema/-/json-schema-1.1.12.tgz -> peculiar-json-schema-1.1.12.tgz
	https://registry.npmjs.org/@peculiar/utils/-/utils-2.0.3.tgz -> peculiar-utils-2.0.3.tgz
	https://registry.npmjs.org/@peculiar/webcrypto/-/webcrypto-1.7.1.tgz -> peculiar-webcrypto-1.7.1.tgz
	https://registry.npmjs.org/picocolors/-/picocolors-1.1.1.tgz
	https://registry.npmjs.org/picomatch/-/picomatch-2.3.2.tgz
	https://registry.npmjs.org/picomatch/-/picomatch-4.0.4.tgz
	https://registry.npmjs.org/pify/-/pify-3.0.0.tgz
	https://registry.npmjs.org/pkijs/-/pkijs-3.4.0.tgz
	https://registry.npmjs.org/plist/-/plist-3.1.0.tgz
	https://registry.npmjs.org/possible-typed-array-names/-/possible-typed-array-names-1.1.0.tgz
	https://registry.npmjs.org/postcss-value-parser/-/postcss-value-parser-3.3.1.tgz
	https://registry.npmjs.org/postis/-/postis-2.2.0.tgz
	https://registry.npmjs.org/prelude-ls/-/prelude-ls-1.2.1.tgz
	https://registry.npmjs.org/proc-log/-/proc-log-6.1.0.tgz
	https://registry.npmjs.org/process-nextick-args/-/process-nextick-args-2.0.1.tgz
	https://registry.npmjs.org/progress/-/progress-2.0.3.tgz
	https://registry.npmjs.org/promise/-/promise-7.3.1.tgz
	https://registry.npmjs.org/promise-retry/-/promise-retry-2.0.1.tgz
	https://registry.npmjs.org/prop-types/-/prop-types-15.8.1.tgz
	https://registry.npmjs.org/proper-lockfile/-/proper-lockfile-4.1.2.tgz
	https://registry.npmjs.org/pump/-/pump-3.0.0.tgz
	https://registry.npmjs.org/punycode/-/punycode-2.1.1.tgz
	https://registry.npmjs.org/pupa/-/pupa-2.1.1.tgz
	https://registry.npmjs.org/pvtsutils/-/pvtsutils-1.3.6.tgz
	https://registry.npmjs.org/pvutils/-/pvutils-1.1.5.tgz
	https://registry.npmjs.org/queue-microtask/-/queue-microtask-1.2.3.tgz
	https://registry.npmjs.org/quick-lru/-/quick-lru-5.1.1.tgz
	https://registry.npmjs.org/react/-/react-17.0.2.tgz
	https://registry.npmjs.org/react-dom/-/react-dom-17.0.2.tgz
	https://registry.npmjs.org/react-i18next/-/react-i18next-11.16.1.tgz
	https://registry.npmjs.org/react-is/-/react-is-16.13.1.tgz
	https://registry.npmjs.org/react-lifecycles-compat/-/react-lifecycles-compat-3.0.4.tgz
	https://registry.npmjs.org/react-redux/-/react-redux-5.1.2.tgz
	https://registry.npmjs.org/read-binary-file-arch/-/read-binary-file-arch-1.0.6.tgz
	https://registry.npmjs.org/read-pkg/-/read-pkg-4.0.1.tgz
	https://registry.npmjs.org/readable-stream/-/readable-stream-2.3.8.tgz
	https://registry.npmjs.org/readdirp/-/readdirp-3.6.0.tgz
	https://registry.npmjs.org/redux/-/redux-4.1.2.tgz
	https://registry.npmjs.org/redux/-/redux-5.0.1.tgz
	https://registry.npmjs.org/redux-logger/-/redux-logger-3.0.6.tgz
	https://registry.npmjs.org/redux-persist/-/redux-persist-5.10.0.tgz
	https://registry.npmjs.org/reflect.getprototypeof/-/reflect.getprototypeof-1.0.10.tgz
	https://registry.npmjs.org/regexp.prototype.flags/-/regexp.prototype.flags-1.5.4.tgz
	https://registry.npmjs.org/require-directory/-/require-directory-2.1.1.tgz
	https://registry.npmjs.org/require-from-string/-/require-from-string-2.0.2.tgz
	https://registry.npmjs.org/require-main-filename/-/require-main-filename-2.0.0.tgz
	https://registry.npmjs.org/resedit/-/resedit-1.7.2.tgz
	https://registry.npmjs.org/resolve/-/resolve-1.22.10.tgz
	https://registry.npmjs.org/resolve/-/resolve-2.0.0-next.5.tgz
	https://registry.npmjs.org/resolve-alpn/-/resolve-alpn-1.2.1.tgz
	https://registry.npmjs.org/resolve-from/-/resolve-from-4.0.0.tgz
	https://registry.npmjs.org/resolve-pathname/-/resolve-pathname-3.0.0.tgz
	https://registry.npmjs.org/responselike/-/responselike-2.0.1.tgz
	https://registry.npmjs.org/retry/-/retry-0.12.0.tgz
	https://registry.npmjs.org/reusify/-/reusify-1.1.0.tgz
	https://registry.npmjs.org/rimraf/-/rimraf-3.0.2.tgz
	https://registry.npmjs.org/roarr/-/roarr-2.15.4.tgz
	https://registry.npmjs.org/@rtsao/scc/-/scc-1.1.0.tgz -> rtsao-scc-1.1.0.tgz
	https://registry.npmjs.org/run-parallel/-/run-parallel-1.2.0.tgz
	https://registry.npmjs.org/rxjs/-/rxjs-6.6.7.tgz
	https://registry.npmjs.org/safe-array-concat/-/safe-array-concat-1.1.3.tgz
	https://registry.npmjs.org/safe-buffer/-/safe-buffer-5.1.2.tgz
	https://registry.npmjs.org/safe-push-apply/-/safe-push-apply-1.0.0.tgz
	https://registry.npmjs.org/safe-regex-test/-/safe-regex-test-1.1.0.tgz
	https://registry.npmjs.org/sanitize-filename/-/sanitize-filename-1.6.4.tgz
	https://registry.npmjs.org/sax/-/sax-1.5.0.tgz
	https://registry.npmjs.org/scheduler/-/scheduler-0.20.2.tgz
	https://registry.npmjs.org/semver/-/semver-5.7.2.tgz
	https://registry.npmjs.org/semver/-/semver-6.3.1.tgz
	https://registry.npmjs.org/semver/-/semver-7.6.0.tgz
	https://registry.npmjs.org/semver/-/semver-7.7.2.tgz
	https://registry.npmjs.org/semver/-/semver-7.7.4.tgz
	https://registry.npmjs.org/semver/-/semver-7.8.1.tgz
	https://registry.npmjs.org/semver/-/semver-7.8.5.tgz
	https://registry.npmjs.org/semver-compare/-/semver-compare-1.0.0.tgz
	https://registry.npmjs.org/serialize-error/-/serialize-error-7.0.1.tgz
	https://registry.npmjs.org/set-blocking/-/set-blocking-2.0.0.tgz
	https://registry.npmjs.org/set-function-length/-/set-function-length-1.2.2.tgz
	https://registry.npmjs.org/set-function-name/-/set-function-name-2.0.2.tgz
	https://registry.npmjs.org/set-proto/-/set-proto-1.0.0.tgz
	https://registry.npmjs.org/setimmediate/-/setimmediate-1.0.5.tgz
	https://registry.npmjs.org/shebang-command/-/shebang-command-2.0.0.tgz
	https://registry.npmjs.org/shebang-regex/-/shebang-regex-3.0.0.tgz
	https://registry.npmjs.org/side-channel/-/side-channel-1.1.0.tgz
	https://registry.npmjs.org/side-channel-list/-/side-channel-list-1.0.0.tgz
	https://registry.npmjs.org/side-channel-map/-/side-channel-map-1.0.1.tgz
	https://registry.npmjs.org/side-channel-weakmap/-/side-channel-weakmap-1.0.2.tgz
	https://registry.npmjs.org/signal-exit/-/signal-exit-3.0.7.tgz
	https://registry.npmjs.org/simple-update-notifier/-/simple-update-notifier-2.0.0.tgz
	https://registry.npmjs.org/@sindresorhus/is/-/is-4.6.0.tgz -> sindresorhus-is-4.6.0.tgz
	https://registry.npmjs.org/slash/-/slash-2.0.0.tgz
	https://registry.npmjs.org/slash/-/slash-3.0.0.tgz
	https://registry.npmjs.org/slice-ansi/-/slice-ansi-3.0.0.tgz
	https://registry.npmjs.org/snake-case/-/snake-case-3.0.4.tgz
	https://registry.npmjs.org/sort-keys/-/sort-keys-1.1.2.tgz
	https://registry.npmjs.org/sort-keys-length/-/sort-keys-length-1.0.1.tgz
	https://registry.npmjs.org/source-map/-/source-map-0.6.1.tgz
	https://registry.npmjs.org/source-map-support/-/source-map-support-0.5.21.tgz
	https://registry.npmjs.org/spawn-command/-/spawn-command-0.0.2-1.tgz
	https://registry.npmjs.org/spdx-correct/-/spdx-correct-3.1.1.tgz
	https://registry.npmjs.org/spdx-exceptions/-/spdx-exceptions-2.3.0.tgz
	https://registry.npmjs.org/spdx-expression-parse/-/spdx-expression-parse-3.0.1.tgz
	https://registry.npmjs.org/spdx-expression-parse/-/spdx-expression-parse-4.0.0.tgz
	https://registry.npmjs.org/spdx-license-ids/-/spdx-license-ids-3.0.11.tgz
	https://registry.npmjs.org/sprintf-js/-/sprintf-js-1.1.3.tgz
	https://registry.npmjs.org/stat-mode/-/stat-mode-1.0.0.tgz
	https://registry.npmjs.org/stop-iteration-iterator/-/stop-iteration-iterator-1.1.0.tgz
	https://registry.npmjs.org/string-width/-/string-width-3.1.0.tgz
	https://registry.npmjs.org/string-width/-/string-width-4.2.3.tgz
	https://registry.npmjs.org/string.prototype.matchall/-/string.prototype.matchall-4.0.12.tgz
	https://registry.npmjs.org/string.prototype.repeat/-/string.prototype.repeat-1.0.0.tgz
	https://registry.npmjs.org/string.prototype.trim/-/string.prototype.trim-1.2.10.tgz
	https://registry.npmjs.org/string.prototype.trimend/-/string.prototype.trimend-1.0.9.tgz
	https://registry.npmjs.org/string.prototype.trimstart/-/string.prototype.trimstart-1.0.8.tgz
	https://registry.npmjs.org/string_decoder/-/string_decoder-1.1.1.tgz
	https://registry.npmjs.org/strip-ansi/-/strip-ansi-5.2.0.tgz
	https://registry.npmjs.org/strip-ansi/-/strip-ansi-6.0.1.tgz
	https://registry.npmjs.org/strip-bom/-/strip-bom-3.0.0.tgz
	https://registry.npmjs.org/strip-json-comments/-/strip-json-comments-3.1.1.tgz
	https://registry.npmjs.org/styled-components/-/styled-components-3.4.10.tgz
	https://registry.npmjs.org/stylis/-/stylis-3.5.4.tgz
	https://registry.npmjs.org/stylis-rule-sheet/-/stylis-rule-sheet-0.0.10.tgz
	https://registry.npmjs.org/@stylistic/eslint-plugin/-/eslint-plugin-2.13.0.tgz -> stylistic-eslint-plugin-2.13.0.tgz
	https://registry.npmjs.org/sumchecker/-/sumchecker-3.0.1.tgz
	https://registry.npmjs.org/supports-color/-/supports-color-3.2.3.tgz
	https://registry.npmjs.org/supports-color/-/supports-color-5.5.0.tgz
	https://registry.npmjs.org/supports-color/-/supports-color-6.1.0.tgz
	https://registry.npmjs.org/supports-color/-/supports-color-7.2.0.tgz
	https://registry.npmjs.org/supports-preserve-symlinks-flag/-/supports-preserve-symlinks-flag-1.0.0.tgz
	https://registry.npmjs.org/svg-parser/-/svg-parser-2.0.4.tgz
	https://registry.npmjs.org/@svgr/babel-plugin-add-jsx-attribute/-/babel-plugin-add-jsx-attribute-8.0.0.tgz -> svgr-babel-plugin-add-jsx-attribute-8.0.0.tgz
	https://registry.npmjs.org/@svgr/babel-plugin-remove-jsx-attribute/-/babel-plugin-remove-jsx-attribute-8.0.0.tgz -> svgr-babel-plugin-remove-jsx-attribute-8.0.0.tgz
	https://registry.npmjs.org/@svgr/babel-plugin-remove-jsx-empty-expression/-/babel-plugin-remove-jsx-empty-expression-8.0.0.tgz -> svgr-babel-plugin-remove-jsx-empty-expression-8.0.0.tgz
	https://registry.npmjs.org/@svgr/babel-plugin-replace-jsx-attribute-value/-/babel-plugin-replace-jsx-attribute-value-8.0.0.tgz -> svgr-babel-plugin-replace-jsx-attribute-value-8.0.0.tgz
	https://registry.npmjs.org/@svgr/babel-plugin-svg-dynamic-title/-/babel-plugin-svg-dynamic-title-8.0.0.tgz -> svgr-babel-plugin-svg-dynamic-title-8.0.0.tgz
	https://registry.npmjs.org/@svgr/babel-plugin-svg-em-dimensions/-/babel-plugin-svg-em-dimensions-8.0.0.tgz -> svgr-babel-plugin-svg-em-dimensions-8.0.0.tgz
	https://registry.npmjs.org/@svgr/babel-plugin-transform-react-native-svg/-/babel-plugin-transform-react-native-svg-8.1.0.tgz -> svgr-babel-plugin-transform-react-native-svg-8.1.0.tgz
	https://registry.npmjs.org/@svgr/babel-plugin-transform-svg-component/-/babel-plugin-transform-svg-component-8.0.0.tgz -> svgr-babel-plugin-transform-svg-component-8.0.0.tgz
	https://registry.npmjs.org/@svgr/babel-preset/-/babel-preset-8.1.0.tgz -> svgr-babel-preset-8.1.0.tgz
	https://registry.npmjs.org/@svgr/core/-/core-8.1.0.tgz -> svgr-core-8.1.0.tgz
	https://registry.npmjs.org/@svgr/hast-util-to-babel-ast/-/hast-util-to-babel-ast-8.0.0.tgz -> svgr-hast-util-to-babel-ast-8.0.0.tgz
	https://registry.npmjs.org/@svgr/plugin-jsx/-/plugin-jsx-8.1.0.tgz -> svgr-plugin-jsx-8.1.0.tgz
	https://registry.npmjs.org/@szmarczak/http-timer/-/http-timer-4.0.6.tgz -> szmarczak-http-timer-4.0.6.tgz
	https://registry.npmjs.org/tar/-/tar-7.5.16.tgz
	https://registry.npmjs.org/temp-file/-/temp-file-3.4.0.tgz
	https://registry.npmjs.org/text-table/-/text-table-0.2.0.tgz
	https://registry.npmjs.org/tiny-async-pool/-/tiny-async-pool-1.3.0.tgz
	https://registry.npmjs.org/tiny-invariant/-/tiny-invariant-1.2.0.tgz
	https://registry.npmjs.org/tiny-typed-emitter/-/tiny-typed-emitter-2.1.0.tgz
	https://registry.npmjs.org/tiny-warning/-/tiny-warning-1.0.3.tgz
	https://registry.npmjs.org/tinyglobby/-/tinyglobby-0.2.17.tgz
	https://registry.npmjs.org/tmp/-/tmp-0.2.7.tgz
	https://registry.npmjs.org/tmp-promise/-/tmp-promise-3.0.3.tgz
	https://registry.npmjs.org/to-regex-range/-/to-regex-range-5.0.1.tgz
	https://registry.npmjs.org/tr46/-/tr46-0.0.3.tgz
	https://registry.npmjs.org/tree-kill/-/tree-kill-1.2.2.tgz
	https://registry.npmjs.org/truncate-utf8-bytes/-/truncate-utf8-bytes-1.0.2.tgz
	https://registry.npmjs.org/ts-api-utils/-/ts-api-utils-2.1.0.tgz
	https://registry.npmjs.org/tsconfig-paths/-/tsconfig-paths-3.15.0.tgz
	https://registry.npmjs.org/tslib/-/tslib-1.14.1.tgz
	https://registry.npmjs.org/tslib/-/tslib-2.3.1.tgz
	https://registry.npmjs.org/tslib/-/tslib-2.8.1.tgz
	https://registry.npmjs.org/tsutils/-/tsutils-3.21.0.tgz
	https://registry.npmjs.org/type-check/-/type-check-0.4.0.tgz
	https://registry.npmjs.org/type-fest/-/type-fest-0.13.1.tgz
	https://registry.npmjs.org/type-fest/-/type-fest-0.20.2.tgz
	https://registry.npmjs.org/typed-array-buffer/-/typed-array-buffer-1.0.3.tgz
	https://registry.npmjs.org/typed-array-byte-length/-/typed-array-byte-length-1.0.3.tgz
	https://registry.npmjs.org/typed-array-byte-offset/-/typed-array-byte-offset-1.0.4.tgz
	https://registry.npmjs.org/typed-array-length/-/typed-array-length-1.0.7.tgz
	https://registry.npmjs.org/@types/cacheable-request/-/cacheable-request-6.0.3.tgz -> types-cacheable-request-6.0.3.tgz
	https://registry.npmjs.org/@types/debug/-/debug-4.1.13.tgz -> types-debug-4.1.13.tgz
	https://registry.npmjs.org/@types/estree/-/estree-1.0.8.tgz -> types-estree-1.0.8.tgz
	https://registry.npmjs.org/@types/fs-extra/-/fs-extra-9.0.13.tgz -> types-fs-extra-9.0.13.tgz
	https://registry.npmjs.org/@types/hoist-non-react-statics/-/hoist-non-react-statics-3.3.7.tgz -> types-hoist-non-react-statics-3.3.7.tgz
	https://registry.npmjs.org/@types/http-cache-semantics/-/http-cache-semantics-4.2.0.tgz -> types-http-cache-semantics-4.2.0.tgz
	https://registry.npmjs.org/@types/json-schema/-/json-schema-7.0.15.tgz -> types-json-schema-7.0.15.tgz
	https://registry.npmjs.org/@types/json5/-/json5-0.0.29.tgz -> types-json5-0.0.29.tgz
	https://registry.npmjs.org/@types/keyv/-/keyv-3.1.4.tgz -> types-keyv-3.1.4.tgz
	https://registry.npmjs.org/@types/mousetrap/-/mousetrap-1.6.15.tgz -> types-mousetrap-1.6.15.tgz
	https://registry.npmjs.org/@types/ms/-/ms-2.1.0.tgz -> types-ms-2.1.0.tgz
	https://registry.npmjs.org/@types/node/-/node-24.12.0.tgz -> types-node-24.12.0.tgz
	https://registry.npmjs.org/@types/prop-types/-/prop-types-15.7.15.tgz -> types-prop-types-15.7.15.tgz
	https://registry.npmjs.org/@types/react/-/react-17.0.92.tgz -> types-react-17.0.92.tgz
	https://registry.npmjs.org/@types/react-dom/-/react-dom-17.0.26.tgz -> types-react-dom-17.0.26.tgz
	https://registry.npmjs.org/@types/react-redux/-/react-redux-7.1.34.tgz -> types-react-redux-7.1.34.tgz
	https://registry.npmjs.org/@types/redux-logger/-/redux-logger-3.0.13.tgz -> types-redux-logger-3.0.13.tgz
	https://registry.npmjs.org/@types/responselike/-/responselike-1.0.3.tgz -> types-responselike-1.0.3.tgz
	https://registry.npmjs.org/@types/scheduler/-/scheduler-0.16.8.tgz -> types-scheduler-0.16.8.tgz
	https://registry.npmjs.org/@types/semver/-/semver-7.7.0.tgz -> types-semver-7.7.0.tgz
	https://registry.npmjs.org/@types/styled-components/-/styled-components-5.1.36.tgz -> types-styled-components-5.1.36.tgz
	https://registry.npmjs.org/typescript/-/typescript-6.0.3.tgz
	https://registry.npmjs.org/@typescript-eslint/eslint-plugin/-/eslint-plugin-8.39.1.tgz -> typescript-eslint-eslint-plugin-8.39.1.tgz
	https://registry.npmjs.org/@typescript-eslint/experimental-utils/-/experimental-utils-5.62.0.tgz -> typescript-eslint-experimental-utils-5.62.0.tgz
	https://registry.npmjs.org/@typescript-eslint/parser/-/parser-8.39.1.tgz -> typescript-eslint-parser-8.39.1.tgz
	https://registry.npmjs.org/@typescript-eslint/project-service/-/project-service-8.39.1.tgz -> typescript-eslint-project-service-8.39.1.tgz
	https://registry.npmjs.org/@typescript-eslint/scope-manager/-/scope-manager-5.62.0.tgz -> typescript-eslint-scope-manager-5.62.0.tgz
	https://registry.npmjs.org/@typescript-eslint/scope-manager/-/scope-manager-8.39.1.tgz -> typescript-eslint-scope-manager-8.39.1.tgz
	https://registry.npmjs.org/@typescript-eslint/tsconfig-utils/-/tsconfig-utils-8.39.1.tgz -> typescript-eslint-tsconfig-utils-8.39.1.tgz
	https://registry.npmjs.org/@typescript-eslint/type-utils/-/type-utils-8.39.1.tgz -> typescript-eslint-type-utils-8.39.1.tgz
	https://registry.npmjs.org/@typescript-eslint/types/-/types-5.62.0.tgz -> typescript-eslint-types-5.62.0.tgz
	https://registry.npmjs.org/@typescript-eslint/types/-/types-8.39.1.tgz -> typescript-eslint-types-8.39.1.tgz
	https://registry.npmjs.org/@typescript-eslint/typescript-estree/-/typescript-estree-5.62.0.tgz -> typescript-eslint-typescript-estree-5.62.0.tgz
	https://registry.npmjs.org/@typescript-eslint/typescript-estree/-/typescript-estree-8.39.1.tgz -> typescript-eslint-typescript-estree-8.39.1.tgz
	https://registry.npmjs.org/@typescript-eslint/utils/-/utils-5.62.0.tgz -> typescript-eslint-utils-5.62.0.tgz
	https://registry.npmjs.org/@typescript-eslint/utils/-/utils-8.39.1.tgz -> typescript-eslint-utils-8.39.1.tgz
	https://registry.npmjs.org/@typescript-eslint/visitor-keys/-/visitor-keys-5.62.0.tgz -> typescript-eslint-visitor-keys-5.62.0.tgz
	https://registry.npmjs.org/@typescript-eslint/visitor-keys/-/visitor-keys-8.39.1.tgz -> typescript-eslint-visitor-keys-8.39.1.tgz
	https://registry.npmjs.org/ua-parser-js/-/ua-parser-js-1.0.41.tgz
	https://registry.npmjs.org/unbox-primitive/-/unbox-primitive-1.1.0.tgz
	https://registry.npmjs.org/undici/-/undici-6.27.0.tgz
	https://registry.npmjs.org/undici/-/undici-7.28.0.tgz
	https://registry.npmjs.org/undici-types/-/undici-types-7.16.0.tgz
	https://registry.npmjs.org/@ungap/structured-clone/-/structured-clone-1.3.0.tgz -> ungap-structured-clone-1.3.0.tgz
	https://registry.npmjs.org/universalify/-/universalify-0.1.2.tgz
	https://registry.npmjs.org/universalify/-/universalify-2.0.1.tgz
	https://registry.npmjs.org/unused-filename/-/unused-filename-2.1.0.tgz
	https://registry.npmjs.org/unzipper/-/unzipper-0.12.3.tgz
	https://registry.npmjs.org/update-browserslist-db/-/update-browserslist-db-1.2.3.tgz
	https://registry.npmjs.org/uri-js/-/uri-js-4.4.1.tgz
	https://registry.npmjs.org/utf8-byte-length/-/utf8-byte-length-1.0.5.tgz
	https://registry.npmjs.org/util-deprecate/-/util-deprecate-1.0.2.tgz
	https://registry.npmjs.org/validate-npm-package-license/-/validate-npm-package-license-3.0.4.tgz
	https://registry.npmjs.org/value-equal/-/value-equal-1.0.1.tgz
	https://registry.npmjs.org/void-elements/-/void-elements-3.1.0.tgz
	https://registry.npmjs.org/webcrypto-core/-/webcrypto-core-1.9.2.tgz
	https://registry.npmjs.org/webidl-conversions/-/webidl-conversions-3.0.1.tgz
	https://registry.npmjs.org/whatwg-url/-/whatwg-url-5.0.0.tgz
	https://registry.npmjs.org/which/-/which-2.0.2.tgz
	https://registry.npmjs.org/which/-/which-5.0.0.tgz
	https://registry.npmjs.org/which/-/which-6.0.1.tgz
	https://registry.npmjs.org/which-boxed-primitive/-/which-boxed-primitive-1.1.1.tgz
	https://registry.npmjs.org/which-builtin-type/-/which-builtin-type-1.2.1.tgz
	https://registry.npmjs.org/which-collection/-/which-collection-1.0.2.tgz
	https://registry.npmjs.org/which-module/-/which-module-2.0.0.tgz
	https://registry.npmjs.org/which-typed-array/-/which-typed-array-1.1.19.tgz
	https://registry.npmjs.org/word-wrap/-/word-wrap-1.2.5.tgz
	https://registry.npmjs.org/wrap-ansi/-/wrap-ansi-5.1.0.tgz
	https://registry.npmjs.org/wrap-ansi/-/wrap-ansi-7.0.0.tgz
	https://registry.npmjs.org/wrappy/-/wrappy-1.0.2.tgz
	https://registry.npmjs.org/xmlbuilder/-/xmlbuilder-15.1.1.tgz
	https://registry.npmjs.org/@xmldom/xmldom/-/xmldom-0.8.13.tgz -> xmldom-xmldom-0.8.13.tgz
	https://registry.npmjs.org/y18n/-/y18n-4.0.3.tgz
	https://registry.npmjs.org/y18n/-/y18n-5.0.8.tgz
	https://registry.npmjs.org/yallist/-/yallist-3.1.1.tgz
	https://registry.npmjs.org/yallist/-/yallist-4.0.0.tgz
	https://registry.npmjs.org/yallist/-/yallist-5.0.0.tgz
	https://registry.npmjs.org/yaml/-/yaml-2.8.4.tgz
	https://registry.npmjs.org/yargs/-/yargs-13.3.2.tgz
	https://registry.npmjs.org/yargs/-/yargs-17.7.2.tgz
	https://registry.npmjs.org/yargs-parser/-/yargs-parser-13.1.2.tgz
	https://registry.npmjs.org/yargs-parser/-/yargs-parser-21.1.1.tgz
	https://registry.npmjs.org/@yarnpkg/lockfile/-/lockfile-1.1.0.tgz -> yarnpkg-lockfile-1.1.0.tgz
	https://registry.npmjs.org/yocto-queue/-/yocto-queue-0.1.0.tgz
"
SRC_URI="
	https://github.com/jitsi/jitsi-meet-electron/archive/refs/tags/v${PV}.tar.gz
		-> ${P}.tar.gz
	${NPM_TARBALLS}
"

# The source archive unpacks to the upstream package name, not ${P}.
S="${WORKDIR}/jitsi-meet-electron-${PV}"

# Upstream jitsi-meet-electron is Apache-2.0. The bundled npm dependencies carry
# their own (upstream-compatible) licenses; we take the head project's license
# and don't enumerate the vendored tree -- that's upstream's concern, not ours.
LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64"
# Both flags speed up @jitsi/robotjs's pixel-search kernels and are off by default,
# since those kernels aren't on this app's hot path (it uses robotjs for keys/shortcuts):
#   clang       - build the addon with LLVM/clang instead of gcc (~15-30% faster on
#                 the early-exit search loops via tighter instruction scheduling).
#   fast-color  - squared-distance colour matching: drops the per-pixel sqrt from every
#                 tolerant colour/bitmap search (~20-33% faster, and marginally more
#                 accurate). Edits vendored robotjs source; see the patch header.
# debug drives electron-is-dev: without it the wrapper pins ELECTRON_IS_DEV=0 so the
# unpackaged from-source app runs as a release (no electron-reload "no hard resets"
# spam, no auto devtools, no WebRTC-Internals window); with it, dev mode is restored.
IUSE="clang debug fast-color"
# clang needs exactly one LLVM slot picked (llvm-r2 provides the constraint).
REQUIRED_USE="clang? ( ${LLVM_REQUIRED_USE} )"

# System Electron 43 supplies the runtime. The @jitsi/robotjs N-API addon is
# compiled from source (see src_compile) and links these at build and run time.
RDEPEND="
	dev-util/electron-bin:${ELECTRON_SLOT}
	media-libs/libpng:=
	virtual/zlib:=
	x11-libs/libX11
	x11-libs/libXtst
"
DEPEND="${RDEPEND}"
# npm assembles node_modules from the SRC_URI tarballs (npm ci --offline) and
# drives node-gyp for robotjs; python runs the lock-rewrite helper and gyp
# (python-any-r1). Electron is a system dep, so the sandbox needs no network.
BDEPEND="
	net-libs/nodejs[npm]
	${PYTHON_DEPS}
	clang? ( $(llvm_gen_dep 'llvm-core/clang:${LLVM_SLOT}') )
"

# robotjs is built from source below; nothing here is a shipped prebuilt binary.

# Only the upstream-source (main.ts) patches go here -- default applies them
# before node_modules exists. The node_modules fixes are eapply'd in src_prepare
# after `npm ci`. All patches are regenerated by scripts/jitsi-meet-desktop-npm.py.
PATCHES=(
	# Route the in-app Google sign-in to the system browser (its OAuth 403s in an
	# embedded Electron popup); the flow returns via the jitsi-meet:// callback
	# registered by the .desktop entry below. Upstream ships no workaround.
	"${FILESDIR}"/${P}-google-auth-external.patch
	# Drop electron-updater's launch-time self-update check -- pointless for a
	# distro build, and it only spams the log.
	"${FILESDIR}"/${P}-disable-updater.patch
	# Suppress the 8x8 JaaS promotional close page (interfaceConfigOverwrite ->
	# SHOW_PROMOTIONAL_CLOSE_PAGE) -- post-meeting upsell spam.
	"${FILESDIR}"/${P}-disable-promo-close-page.patch
	# Guest-bypass for OIDC-gated deployments (EF's au.meet.ethereum.org): append
	# ?oidc=unauthorized to the room document request so the server skips its
	# login page, which the iframe external API can otherwise never get past
	# (meeting window hangs on a black spinner). Hosts via JITSI_OIDC_GUEST_HOSTS.
	"${FILESDIR}"/${P}-oidc-guest.patch
)

pkg_setup() {
	python-any-r1_pkg_setup
	# Put the selected LLVM slot's clang on PATH for the addon build. Guarded by
	# USE=clang because LLVM_OPTIONAL leaves llvm-r2_pkg_setup unexported.
	use clang && llvm-r2_pkg_setup
}

src_unpack() {
	# Only the upstream source is unpacked; the npm dependency tarballs stay in
	# DISTDIR and are consumed by `npm ci` in src_prepare.
	unpack "${P}.tar.gz"
}

src_prepare() {
	default

	# Assemble node_modules offline from the per-dependency SRC_URI tarballs:
	# rewrite every package-lock resolved URL to its local distfile, then let
	# `npm ci` install from those with no network. .npmrc (legacy-peer-deps=true)
	# ships in the source and is required or npm's peer-dep resolution fails.
	"${PYTHON}" "${FILESDIR}"/npm-vendor-lock.py package-lock.json "${DISTDIR}" || die
	local -x npm_config_offline="true"
	local -x npm_config_cache="${T}/npm-cache"
	local -x npm_config_update_notifier="false"
	npm ci --offline --ignore-scripts --no-audit --no-fund || die "npm ci failed"
	# --ignore-scripts skipped the root postinstall (patch-package) and robotjs's
	# node-gyp-build install; apply upstream's dev patches explicitly (robotjs is
	# compiled from source in src_compile, so its install script stays skipped).
	node_modules/.bin/patch-package || die "patch-package failed"

	# node_modules fixes (node_modules exists only now, after npm ci). All are
	# regenerated by scripts/jitsi-meet-desktop-npm.py.
	eapply "${FILESDIR}"/${P}-robotjs-warnings.patch
	eapply "${FILESDIR}"/${P}-screenshare-catch.patch
	# Optional squared-distance colour matching (drops the per-pixel sqrt); the
	# transform is algebraically equivalent, so it's opt-in only for the speedup.
	use fast-color && eapply "${FILESDIR}"/${P}-robotjs-squared-distance.patch

	local robotjs="node_modules/@jitsi/robotjs"
	# Compile @jitsi/robotjs from source (src_compile); drop upstream's prebuilt
	# binaries so node-gyp-build resolves the freshly built build/Release/*.node.
	rm -rf "${robotjs}"/prebuilds || die

	# robotjs's xdisplay.c calls strdup() but never includes <string.h>, so with
	# GCC 14+ (implicit function declarations are errors) the addon fails to
	# build. Add the missing include and define _GNU_SOURCE so glibc exposes
	# strdup regardless of the compiler's default -std.
	sed -i '/#include <stdlib.h>/a #include <string.h> /* for strdup() */' \
		"${robotjs}"/src/xdisplay.c || die
	sed -i "s/'target_name': 'robotjs',/'target_name': 'robotjs',\n    'defines': [ '_GNU_SOURCE' ],/" \
		"${robotjs}"/binding.gyp || die
}

src_compile() {
	# Bundle main/preload/renderer into build/. Fully offline: esbuild needs no
	# network and no Electron binary (verified upstream).
	node esbuild.js || die "esbuild build failed"

	einfo "Building the @jitsi/robotjs N-API addon from source"
	# Pure N-API v3 module: compiling against the system Node headers yields a
	# binary that loads under Electron ${ELECTRON_SLOT} unmodified. Point node-gyp
	# at the installed headers and keep npm fully offline (no header download, no
	# registry) so the sandbox needs no network.
	#
	# node-gyp's own gyp flags carry no -O/-march (Gentoo's nodejs strips
	# upstream's baked-in -O3 so distro CFLAGS govern addon builds instead). Its
	# make generator appends the environment CC/CXX and CFLAGS/CXXFLAGS/LDFLAGS
	# after its own, so what we export here wins -- verified: the addon picks up
	# this compiler and these flags. Export them explicitly so the build is as
	# intended even if npm/node-gyp scrubs the inherited environment.
	#
	# -O3: benchmarked ~25% faster than the system -O2 on robotjs's pixel-search
	# kernels (last -O on the command line wins). USE=clang additionally swaps in
	# LLVM, ~15-30% faster again on the same early-exit loops.
	use clang && local -x CC=clang CXX=clang++
	local -x CFLAGS="${CFLAGS} -O3"
	local -x CXXFLAGS="${CXXFLAGS} -O3"
	local -x LDFLAGS="${LDFLAGS}"
	local -x npm_config_nodedir="${EPREFIX}/usr"
	local -x npm_config_python="${PYTHON}"
	local -x npm_config_offline="true"
	local -x npm_config_cache="${T}/npm-cache"
	local -x npm_config_update_notifier="false"
	npm rebuild --foreground-scripts @jitsi/robotjs \
		|| die "robotjs native build failed"
}

src_install() {
	# esbuild already bundled every devDependency into build/; ship only the
	# runtime closure (the four esbuild externals) under node_modules/.
	local -x npm_config_offline="true"
	local -x npm_config_cache="${T}/npm-cache"
	npm prune --omit=dev --no-audit --no-fund || die "npm prune failed"
	# npm's .bin/ holds symlinks into now-pruned devDeps; electron requires
	# modules by name, so drop them to avoid dangling-symlink QA failures.
	rm -rf node_modules/.bin || die

	local dest="/usr/lib/${PN}"
	insinto "${dest}"
	doins package.json
	doins -r build
	doins -r resources
	doins -r node_modules

	# Launch under system Electron 43; electron reads package.json -> build/main.js.
	# ELECTRON_IS_DEV=0 unless USE=debug: the app is unpackaged (app.isPackaged is
	# false), which electron-is-dev otherwise reads as dev mode.
	make_wrapper "${PN}" "env ELECTRON_IS_DEV=$(usex debug 1 0) electron-${ELECTRON_SLOT} ${dest}"

	newicon -s 512 resources/icon.png "${PN}.png"
	# %u + the jitsi-meet:// scheme handler let the browser hand OAuth callbacks
	# (and jitsi-meet:// links) back to the app. StartupWMClass must equal the
	# app_id Electron emits so GNOME/Xfce tie the running window (and grouped
	# task-list button) to this .desktop for its icon and name. Electron takes the
	# app_id from package.json "desktopName" -> "org.jitsi.jitsi-meet"; revisit if
	# that field changes.
	make_desktop_entry "${PN} %u" "Jitsi Meet" "${PN}" \
		"Network;VideoConference;AudioVideo;Audio;Video;" \
		$'MimeType=x-scheme-handler/jitsi-meet;\nStartupWMClass=org.jitsi.jitsi-meet'
}
