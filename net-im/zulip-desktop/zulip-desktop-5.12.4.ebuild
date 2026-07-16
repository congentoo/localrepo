# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

ELECTRON_SLOT=42
# pnpm CLI pin (upstream package.json "packageManager"), vendored as a distfile
# and run with the in-sandbox node so the offline build needs no corepack
# download. scripts/zulip-desktop-pnpm.py keeps this and the PNPM_TARBALLS block
# below in sync with the lockfile on each bump.
PNPM_PV=11.9.0
PYTHON_COMPAT=( python3_{11..15} )

inherit desktop python-any-r1 wrapper xdg

DESCRIPTION="Desktop client for Zulip team chat (from source, system Electron)"
HOMEPAGE="https://zulip.com/ https://github.com/zulip/zulip-desktop"
# Upstream TypeScript/JS source, plus every pnpm dependency fetched individually
# from registry.npmjs.org (like Rust CRATES) -- no self-hosted node_modules blob.
# src_prepare rewrites pnpm-lock.yaml so each dep resolves to its local distfile,
# then runs the vendored pnpm `install --offline`. scripts/zulip-desktop-pnpm.py
# regenerates the PNPM_TARBALLS block, the pnpm-CLI line, and the LICENSE below
# on each bump. (full write-up: plans/2026-07-16-zulip-desktop-pnpm-srcuri-design.md)
PNPM_TARBALLS="
	https://registry.npmjs.org/abbrev/-/abbrev-4.0.0.tgz
	https://registry.npmjs.org/acorn/-/acorn-8.17.0.tgz
	https://registry.npmjs.org/acorn-import-attributes/-/acorn-import-attributes-1.9.5.tgz
	https://registry.npmjs.org/acorn-jsx/-/acorn-jsx-5.3.2.tgz
	https://registry.npmjs.org/adm-zip/-/adm-zip-0.5.17.tgz
	https://registry.npmjs.org/agent-base/-/agent-base-7.1.4.tgz
	https://registry.npmjs.org/ajv/-/ajv-6.15.0.tgz
	https://registry.npmjs.org/ajv/-/ajv-8.20.0.tgz
	https://registry.npmjs.org/ansi-escapes/-/ansi-escapes-7.3.0.tgz
	https://registry.npmjs.org/ansi-regex/-/ansi-regex-5.0.1.tgz
	https://registry.npmjs.org/ansi-regex/-/ansi-regex-6.2.2.tgz
	https://registry.npmjs.org/ansi-styles/-/ansi-styles-4.3.0.tgz
	https://registry.npmjs.org/@apm-js-collab/code-transformer/-/code-transformer-0.15.0.tgz -> apm-js-collab-code-transformer-0.15.0.tgz
	https://registry.npmjs.org/@apm-js-collab/code-transformer-bundler-plugins/-/code-transformer-bundler-plugins-0.5.0.tgz -> apm-js-collab-code-transformer-bundler-plugins-0.5.0.tgz
	https://registry.npmjs.org/@apm-js-collab/tracing-hooks/-/tracing-hooks-0.10.0.tgz -> apm-js-collab-tracing-hooks-0.10.0.tgz
	https://registry.npmjs.org/app-builder-lib/-/app-builder-lib-26.15.5.tgz
	https://registry.npmjs.org/applescript/-/applescript-1.0.0.tgz
	https://registry.npmjs.org/are-docs-informative/-/are-docs-informative-0.0.2.tgz
	https://registry.npmjs.org/argparse/-/argparse-2.0.1.tgz
	https://registry.npmjs.org/array-buffer-byte-length/-/array-buffer-byte-length-1.0.2.tgz
	https://registry.npmjs.org/array.prototype.every/-/array.prototype.every-1.1.7.tgz
	https://registry.npmjs.org/array.prototype.flatmap/-/array.prototype.flatmap-1.3.3.tgz
	https://registry.npmjs.org/arraybuffer.prototype.slice/-/arraybuffer.prototype.slice-1.0.4.tgz
	https://registry.npmjs.org/arrify/-/arrify-3.0.0.tgz
	https://registry.npmjs.org/asn1js/-/asn1js-3.0.10.tgz
	https://registry.npmjs.org/astral-regex/-/astral-regex-2.0.0.tgz
	https://registry.npmjs.org/astring/-/astring-1.9.0.tgz
	https://registry.npmjs.org/async/-/async-3.2.6.tgz
	https://registry.npmjs.org/async-exit-hook/-/async-exit-hook-2.0.1.tgz
	https://registry.npmjs.org/async-function/-/async-function-1.0.0.tgz
	https://registry.npmjs.org/asynckit/-/asynckit-0.4.0.tgz
	https://registry.npmjs.org/at-least-node/-/at-least-node-1.0.0.tgz
	https://registry.npmjs.org/auto-launch/-/auto-launch-5.0.6.tgz
	https://registry.npmjs.org/available-typed-arrays/-/available-typed-arrays-1.0.7.tgz
	https://registry.npmjs.org/aws4/-/aws4-1.13.2.tgz
	https://registry.npmjs.org/@babel/code-frame/-/code-frame-7.29.7.tgz -> babel-code-frame-7.29.7.tgz
	https://registry.npmjs.org/@babel/compat-data/-/compat-data-7.29.7.tgz -> babel-compat-data-7.29.7.tgz
	https://registry.npmjs.org/@babel/core/-/core-7.29.7.tgz -> babel-core-7.29.7.tgz
	https://registry.npmjs.org/@babel/generator/-/generator-7.29.7.tgz -> babel-generator-7.29.7.tgz
	https://registry.npmjs.org/@babel/helper-compilation-targets/-/helper-compilation-targets-7.29.7.tgz -> babel-helper-compilation-targets-7.29.7.tgz
	https://registry.npmjs.org/@babel/helper-globals/-/helper-globals-7.29.7.tgz -> babel-helper-globals-7.29.7.tgz
	https://registry.npmjs.org/@babel/helper-module-imports/-/helper-module-imports-7.29.7.tgz -> babel-helper-module-imports-7.29.7.tgz
	https://registry.npmjs.org/@babel/helper-module-transforms/-/helper-module-transforms-7.29.7.tgz -> babel-helper-module-transforms-7.29.7.tgz
	https://registry.npmjs.org/@babel/helper-plugin-utils/-/helper-plugin-utils-7.29.7.tgz -> babel-helper-plugin-utils-7.29.7.tgz
	https://registry.npmjs.org/@babel/helper-string-parser/-/helper-string-parser-7.29.7.tgz -> babel-helper-string-parser-7.29.7.tgz
	https://registry.npmjs.org/@babel/helper-validator-identifier/-/helper-validator-identifier-7.29.7.tgz -> babel-helper-validator-identifier-7.29.7.tgz
	https://registry.npmjs.org/@babel/helper-validator-option/-/helper-validator-option-7.29.7.tgz -> babel-helper-validator-option-7.29.7.tgz
	https://registry.npmjs.org/@babel/helpers/-/helpers-7.29.7.tgz -> babel-helpers-7.29.7.tgz
	https://registry.npmjs.org/@babel/parser/-/parser-7.29.7.tgz -> babel-parser-7.29.7.tgz
	https://registry.npmjs.org/@babel/plugin-transform-arrow-functions/-/plugin-transform-arrow-functions-7.29.7.tgz -> babel-plugin-transform-arrow-functions-7.29.7.tgz
	https://registry.npmjs.org/@babel/runtime/-/runtime-7.29.7.tgz -> babel-runtime-7.29.7.tgz
	https://registry.npmjs.org/@babel/template/-/template-7.29.7.tgz -> babel-template-7.29.7.tgz
	https://registry.npmjs.org/@babel/traverse/-/traverse-7.29.7.tgz -> babel-traverse-7.29.7.tgz
	https://registry.npmjs.org/@babel/types/-/types-7.29.7.tgz -> babel-types-7.29.7.tgz
	https://registry.npmjs.org/backoff/-/backoff-2.5.0.tgz
	https://registry.npmjs.org/balanced-match/-/balanced-match-1.0.2.tgz
	https://registry.npmjs.org/balanced-match/-/balanced-match-4.0.4.tgz
	https://registry.npmjs.org/base64-js/-/base64-js-1.5.1.tgz
	https://registry.npmjs.org/baseline-browser-mapping/-/baseline-browser-mapping-2.10.38.tgz
	https://registry.npmjs.org/bluebird/-/bluebird-3.7.2.tgz
	https://registry.npmjs.org/boolean/-/boolean-3.2.0.tgz
	https://registry.npmjs.org/brace-expansion/-/brace-expansion-1.1.15.tgz
	https://registry.npmjs.org/brace-expansion/-/brace-expansion-2.1.1.tgz
	https://registry.npmjs.org/brace-expansion/-/brace-expansion-5.0.6.tgz
	https://registry.npmjs.org/braces/-/braces-3.0.3.tgz
	https://registry.npmjs.org/browserslist/-/browserslist-4.28.4.tgz
	https://registry.npmjs.org/buffer-from/-/buffer-from-1.1.2.tgz
	https://registry.npmjs.org/builder-util/-/builder-util-26.15.3.tgz
	https://registry.npmjs.org/builder-util-runtime/-/builder-util-runtime-9.7.0.tgz
	https://registry.npmjs.org/builtin-modules/-/builtin-modules-5.2.0.tgz
	https://registry.npmjs.org/bundle-name/-/bundle-name-4.1.0.tgz
	https://registry.npmjs.org/bytestreamjs/-/bytestreamjs-2.0.1.tgz
	https://registry.npmjs.org/cac/-/cac-7.0.0.tgz
	https://registry.npmjs.org/cacheable/-/cacheable-2.3.5.tgz
	https://registry.npmjs.org/cacheable-lookup/-/cacheable-lookup-5.0.4.tgz
	https://registry.npmjs.org/@cacheable/memory/-/memory-2.0.9.tgz -> cacheable-memory-2.0.9.tgz
	https://registry.npmjs.org/cacheable-request/-/cacheable-request-7.0.4.tgz
	https://registry.npmjs.org/@cacheable/utils/-/utils-2.4.1.tgz -> cacheable-utils-2.4.1.tgz
	https://registry.npmjs.org/call-bind/-/call-bind-1.0.9.tgz
	https://registry.npmjs.org/call-bind-apply-helpers/-/call-bind-apply-helpers-1.0.2.tgz
	https://registry.npmjs.org/call-bound/-/call-bound-1.0.4.tgz
	https://registry.npmjs.org/callsites/-/callsites-3.1.0.tgz
	https://registry.npmjs.org/caniuse-lite/-/caniuse-lite-1.0.30001799.tgz
	https://registry.npmjs.org/ccount/-/ccount-2.0.1.tgz
	https://registry.npmjs.org/chalk/-/chalk-4.1.2.tgz
	https://registry.npmjs.org/chalk/-/chalk-5.6.2.tgz
	https://registry.npmjs.org/change-case/-/change-case-5.4.4.tgz
	https://registry.npmjs.org/character-entities/-/character-entities-2.0.2.tgz
	https://registry.npmjs.org/chardet/-/chardet-2.2.0.tgz
	https://registry.npmjs.org/chokidar/-/chokidar-5.0.0.tgz
	https://registry.npmjs.org/chownr/-/chownr-3.0.0.tgz
	https://registry.npmjs.org/chromium-pickle-js/-/chromium-pickle-js-0.2.0.tgz
	https://registry.npmjs.org/ci-info/-/ci-info-4.3.1.tgz
	https://registry.npmjs.org/ci-info/-/ci-info-4.4.0.tgz
	https://registry.npmjs.org/cjs-module-lexer/-/cjs-module-lexer-2.2.0.tgz
	https://registry.npmjs.org/cli-cursor/-/cli-cursor-5.0.0.tgz
	https://registry.npmjs.org/cli-spinners/-/cli-spinners-3.4.0.tgz
	https://registry.npmjs.org/cli-width/-/cli-width-4.1.0.tgz
	https://registry.npmjs.org/cliui/-/cliui-8.0.1.tgz
	https://registry.npmjs.org/clone-response/-/clone-response-1.0.3.tgz
	https://registry.npmjs.org/color-convert/-/color-convert-2.0.1.tgz
	https://registry.npmjs.org/color-name/-/color-name-1.1.4.tgz
	https://registry.npmjs.org/colord/-/colord-2.9.3.tgz
	https://registry.npmjs.org/combined-stream/-/combined-stream-1.0.8.tgz
	https://registry.npmjs.org/commander/-/commander-11.1.0.tgz
	https://registry.npmjs.org/commander/-/commander-14.0.3.tgz
	https://registry.npmjs.org/commander/-/commander-5.1.0.tgz
	https://registry.npmjs.org/commander/-/commander-8.3.0.tgz
	https://registry.npmjs.org/commander/-/commander-9.5.0.tgz
	https://registry.npmjs.org/comment-parser/-/comment-parser-1.4.7.tgz
	https://registry.npmjs.org/common-path-prefix/-/common-path-prefix-3.0.0.tgz
	https://registry.npmjs.org/compare-version/-/compare-version-0.1.2.tgz
	https://registry.npmjs.org/concat-map/-/concat-map-0.0.1.tgz
	https://registry.npmjs.org/confusing-browser-globals/-/confusing-browser-globals-1.0.11.tgz
	https://registry.npmjs.org/convert-source-map/-/convert-source-map-2.0.0.tgz
	https://registry.npmjs.org/core-js-compat/-/core-js-compat-3.49.0.tgz
	https://registry.npmjs.org/core-util-is/-/core-util-is-1.0.3.tgz
	https://registry.npmjs.org/cosmiconfig/-/cosmiconfig-9.0.2.tgz
	https://registry.npmjs.org/@croct/json/-/json-2.1.0.tgz -> croct-json-2.1.0.tgz
	https://registry.npmjs.org/@croct/json5-parser/-/json5-parser-0.2.2.tgz -> croct-json5-parser-0.2.2.tgz
	https://registry.npmjs.org/cross-dirname/-/cross-dirname-0.1.0.tgz
	https://registry.npmjs.org/cross-spawn/-/cross-spawn-7.0.6.tgz
	https://registry.npmjs.org/css-functions-list/-/css-functions-list-3.3.3.tgz
	https://registry.npmjs.org/css-tree/-/css-tree-3.2.1.tgz
	https://registry.npmjs.org/cssesc/-/cssesc-3.0.0.tgz
	https://registry.npmjs.org/@csstools/css-calc/-/css-calc-3.2.1.tgz -> csstools-css-calc-3.2.1.tgz
	https://registry.npmjs.org/@csstools/css-parser-algorithms/-/css-parser-algorithms-4.0.0.tgz -> csstools-css-parser-algorithms-4.0.0.tgz
	https://registry.npmjs.org/@csstools/css-syntax-patches-for-csstree/-/css-syntax-patches-for-csstree-1.1.5.tgz -> csstools-css-syntax-patches-for-csstree-1.1.5.tgz
	https://registry.npmjs.org/@csstools/css-tokenizer/-/css-tokenizer-4.0.0.tgz -> csstools-css-tokenizer-4.0.0.tgz
	https://registry.npmjs.org/@csstools/media-query-list-parser/-/media-query-list-parser-5.0.0.tgz -> csstools-media-query-list-parser-5.0.0.tgz
	https://registry.npmjs.org/@csstools/selector-resolve-nested/-/selector-resolve-nested-4.0.0.tgz -> csstools-selector-resolve-nested-4.0.0.tgz
	https://registry.npmjs.org/@csstools/selector-specificity/-/selector-specificity-6.0.0.tgz -> csstools-selector-specificity-6.0.0.tgz
	https://registry.npmjs.org/csstype/-/csstype-3.2.3.tgz
	https://registry.npmjs.org/data-view-buffer/-/data-view-buffer-1.0.2.tgz
	https://registry.npmjs.org/data-view-byte-length/-/data-view-byte-length-1.0.2.tgz
	https://registry.npmjs.org/data-view-byte-offset/-/data-view-byte-offset-1.0.1.tgz
	https://registry.npmjs.org/debug/-/debug-4.4.3.tgz
	https://registry.npmjs.org/decimal.js/-/decimal.js-10.6.0.tgz
	https://registry.npmjs.org/decode-named-character-reference/-/decode-named-character-reference-1.3.0.tgz
	https://registry.npmjs.org/decompress-response/-/decompress-response-6.0.0.tgz
	https://registry.npmjs.org/deep-equal/-/deep-equal-2.2.3.tgz
	https://registry.npmjs.org/deep-is/-/deep-is-0.1.4.tgz
	https://registry.npmjs.org/default-browser/-/default-browser-5.5.0.tgz
	https://registry.npmjs.org/default-browser-id/-/default-browser-id-5.0.1.tgz
	https://registry.npmjs.org/defer-to-connect/-/defer-to-connect-2.0.1.tgz
	https://registry.npmjs.org/define-data-property/-/define-data-property-1.1.4.tgz
	https://registry.npmjs.org/define-lazy-prop/-/define-lazy-prop-3.0.0.tgz
	https://registry.npmjs.org/define-properties/-/define-properties-1.2.1.tgz
	https://registry.npmjs.org/defined/-/defined-1.0.1.tgz
	https://registry.npmjs.org/delayed-stream/-/delayed-stream-1.0.0.tgz
	https://registry.npmjs.org/dequal/-/dequal-2.0.3.tgz
	https://registry.npmjs.org/detect-indent/-/detect-indent-7.0.2.tgz
	https://registry.npmjs.org/detect-libc/-/detect-libc-2.1.2.tgz
	https://registry.npmjs.org/detect-node/-/detect-node-2.1.0.tgz
	https://registry.npmjs.org/devlop/-/devlop-1.1.0.tgz
	https://registry.npmjs.org/dir-compare/-/dir-compare-4.2.0.tgz
	https://registry.npmjs.org/dmg-builder/-/dmg-builder-26.15.5.tgz
	https://registry.npmjs.org/dotenv/-/dotenv-16.6.1.tgz
	https://registry.npmjs.org/dotenv-expand/-/dotenv-expand-11.0.7.tgz
	https://registry.npmjs.org/dotignore/-/dotignore-0.1.2.tgz
	https://registry.npmjs.org/dunder-proto/-/dunder-proto-1.0.1.tgz
	https://registry.npmjs.org/duplexer2/-/duplexer2-0.1.4.tgz
	https://registry.npmjs.org/ejs/-/ejs-3.1.10.tgz
	https://registry.npmjs.org/electron/-/electron-42.5.0.tgz
	https://registry.npmjs.org/@electron/asar/-/asar-3.4.1.tgz -> electron-asar-3.4.1.tgz
	https://registry.npmjs.org/electron-builder/-/electron-builder-26.15.5.tgz
	https://registry.npmjs.org/electron-builder-squirrel-windows/-/electron-builder-squirrel-windows-26.15.5.tgz
	https://registry.npmjs.org/@electron/fuses/-/fuses-1.8.0.tgz -> electron-fuses-1.8.0.tgz
	https://registry.npmjs.org/@electron/get/-/get-3.1.0.tgz -> electron-get-3.1.0.tgz
	https://registry.npmjs.org/@electron/get/-/get-5.0.0.tgz -> electron-get-5.0.0.tgz
	https://registry.npmjs.org/@electron-internal/extract-zip/-/extract-zip-1.0.4.tgz -> electron-internal-extract-zip-1.0.4.tgz
	https://registry.npmjs.org/electron-log/-/electron-log-5.4.4.tgz
	https://registry.npmjs.org/@electron/notarize/-/notarize-2.5.0.tgz -> electron-notarize-2.5.0.tgz
	https://registry.npmjs.org/@electron/osx-sign/-/osx-sign-1.3.3.tgz -> electron-osx-sign-1.3.3.tgz
	https://registry.npmjs.org/electron-publish/-/electron-publish-26.15.3.tgz
	https://registry.npmjs.org/@electron/rebuild/-/rebuild-4.0.4.tgz -> electron-rebuild-4.0.4.tgz
	https://registry.npmjs.org/@electron/remote/-/remote-2.1.3.tgz -> electron-remote-2.1.3.tgz
	https://registry.npmjs.org/electron-to-chromium/-/electron-to-chromium-1.5.378.tgz
	https://registry.npmjs.org/@electron/universal/-/universal-2.0.3.tgz -> electron-universal-2.0.3.tgz
	https://registry.npmjs.org/electron-updater/-/electron-updater-6.8.9.tgz
	https://registry.npmjs.org/electron-vite/-/electron-vite-6.0.0-beta.1.tgz
	https://registry.npmjs.org/electron-window-state/-/electron-window-state-5.0.3.tgz
	https://registry.npmjs.org/@electron/windows-sign/-/windows-sign-1.2.2.tgz -> electron-windows-sign-1.2.2.tgz
	https://registry.npmjs.org/electron-winstaller/-/electron-winstaller-5.4.0.tgz
	https://registry.npmjs.org/@emnapi/core/-/core-1.10.0.tgz -> emnapi-core-1.10.0.tgz
	https://registry.npmjs.org/@emnapi/core/-/core-1.11.1.tgz -> emnapi-core-1.11.1.tgz
	https://registry.npmjs.org/@emnapi/runtime/-/runtime-1.10.0.tgz -> emnapi-runtime-1.10.0.tgz
	https://registry.npmjs.org/@emnapi/runtime/-/runtime-1.11.1.tgz -> emnapi-runtime-1.11.1.tgz
	https://registry.npmjs.org/@emnapi/wasi-threads/-/wasi-threads-1.2.1.tgz -> emnapi-wasi-threads-1.2.1.tgz
	https://registry.npmjs.org/@emnapi/wasi-threads/-/wasi-threads-1.2.2.tgz -> emnapi-wasi-threads-1.2.2.tgz
	https://registry.npmjs.org/emoji-regex/-/emoji-regex-8.0.0.tgz
	https://registry.npmjs.org/end-of-stream/-/end-of-stream-1.4.5.tgz
	https://registry.npmjs.org/enhanced-resolve/-/enhanced-resolve-5.24.1.tgz
	https://registry.npmjs.org/env-editor/-/env-editor-1.3.0.tgz
	https://registry.npmjs.org/env-paths/-/env-paths-2.2.1.tgz
	https://registry.npmjs.org/env-paths/-/env-paths-3.0.0.tgz
	https://registry.npmjs.org/environment/-/environment-1.1.0.tgz
	https://registry.npmjs.org/err-code/-/err-code-2.0.3.tgz
	https://registry.npmjs.org/error-ex/-/error-ex-1.3.4.tgz
	https://registry.npmjs.org/es-abstract/-/es-abstract-1.24.2.tgz
	https://registry.npmjs.org/es-abstract-get/-/es-abstract-get-1.0.0.tgz
	https://registry.npmjs.org/es-define-property/-/es-define-property-1.0.1.tgz
	https://registry.npmjs.org/es-errors/-/es-errors-1.3.0.tgz
	https://registry.npmjs.org/es-get-iterator/-/es-get-iterator-1.1.3.tgz
	https://registry.npmjs.org/es-html-parser/-/es-html-parser-0.3.1.tgz
	https://registry.npmjs.org/@es-joy/jsdoccomment/-/jsdoccomment-0.87.0.tgz -> es-joy-jsdoccomment-0.87.0.tgz
	https://registry.npmjs.org/@es-joy/resolve.exports/-/resolve.exports-1.2.0.tgz -> es-joy-resolve.exports-1.2.0.tgz
	https://registry.npmjs.org/es-module-lexer/-/es-module-lexer-2.1.0.tgz
	https://registry.npmjs.org/es-object-atoms/-/es-object-atoms-1.1.2.tgz
	https://registry.npmjs.org/es-set-tostringtag/-/es-set-tostringtag-2.1.0.tgz
	https://registry.npmjs.org/es-shim-unscopables/-/es-shim-unscopables-1.1.0.tgz
	https://registry.npmjs.org/es-to-primitive/-/es-to-primitive-1.3.1.tgz
	https://registry.npmjs.org/es6-error/-/es6-error-4.1.1.tgz
	https://registry.npmjs.org/esbuild/-/esbuild-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/aix-ppc64/-/aix-ppc64-0.25.12.tgz -> esbuild-aix-ppc64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/android-arm/-/android-arm-0.25.12.tgz -> esbuild-android-arm-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/android-arm64/-/android-arm64-0.25.12.tgz -> esbuild-android-arm64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/android-x64/-/android-x64-0.25.12.tgz -> esbuild-android-x64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/darwin-arm64/-/darwin-arm64-0.25.12.tgz -> esbuild-darwin-arm64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/darwin-x64/-/darwin-x64-0.25.12.tgz -> esbuild-darwin-x64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/freebsd-arm64/-/freebsd-arm64-0.25.12.tgz -> esbuild-freebsd-arm64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/freebsd-x64/-/freebsd-x64-0.25.12.tgz -> esbuild-freebsd-x64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/linux-arm/-/linux-arm-0.25.12.tgz -> esbuild-linux-arm-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/linux-arm64/-/linux-arm64-0.25.12.tgz -> esbuild-linux-arm64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/linux-ia32/-/linux-ia32-0.25.12.tgz -> esbuild-linux-ia32-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/linux-loong64/-/linux-loong64-0.25.12.tgz -> esbuild-linux-loong64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/linux-mips64el/-/linux-mips64el-0.25.12.tgz -> esbuild-linux-mips64el-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/linux-ppc64/-/linux-ppc64-0.25.12.tgz -> esbuild-linux-ppc64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/linux-riscv64/-/linux-riscv64-0.25.12.tgz -> esbuild-linux-riscv64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/linux-s390x/-/linux-s390x-0.25.12.tgz -> esbuild-linux-s390x-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/linux-x64/-/linux-x64-0.25.12.tgz -> esbuild-linux-x64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/netbsd-arm64/-/netbsd-arm64-0.25.12.tgz -> esbuild-netbsd-arm64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/netbsd-x64/-/netbsd-x64-0.25.12.tgz -> esbuild-netbsd-x64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/openbsd-arm64/-/openbsd-arm64-0.25.12.tgz -> esbuild-openbsd-arm64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/openbsd-x64/-/openbsd-x64-0.25.12.tgz -> esbuild-openbsd-x64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/openharmony-arm64/-/openharmony-arm64-0.25.12.tgz -> esbuild-openharmony-arm64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/sunos-x64/-/sunos-x64-0.25.12.tgz -> esbuild-sunos-x64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/win32-arm64/-/win32-arm64-0.25.12.tgz -> esbuild-win32-arm64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/win32-ia32/-/win32-ia32-0.25.12.tgz -> esbuild-win32-ia32-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/win32-x64/-/win32-x64-0.25.12.tgz -> esbuild-win32-x64-0.25.12.tgz
	https://registry.npmjs.org/escalade/-/escalade-3.2.0.tgz
	https://registry.npmjs.org/escape-goat/-/escape-goat-4.0.0.tgz
	https://registry.npmjs.org/escape-string-regexp/-/escape-string-regexp-4.0.0.tgz
	https://registry.npmjs.org/escape-string-regexp/-/escape-string-regexp-5.0.0.tgz
	https://registry.npmjs.org/eslint/-/eslint-10.5.0.tgz
	https://registry.npmjs.org/@eslint-community/eslint-plugin-eslint-comments/-/eslint-plugin-eslint-comments-4.7.2.tgz -> eslint-community-eslint-plugin-eslint-comments-4.7.2.tgz
	https://registry.npmjs.org/@eslint-community/eslint-utils/-/eslint-utils-4.9.1.tgz -> eslint-community-eslint-utils-4.9.1.tgz
	https://registry.npmjs.org/@eslint-community/regexpp/-/regexpp-4.12.2.tgz -> eslint-community-regexpp-4.12.2.tgz
	https://registry.npmjs.org/@eslint/compat/-/compat-2.1.0.tgz -> eslint-compat-2.1.0.tgz
	https://registry.npmjs.org/eslint-compat-utils/-/eslint-compat-utils-0.5.1.tgz
	https://registry.npmjs.org/@eslint/config-array/-/config-array-0.23.5.tgz -> eslint-config-array-0.23.5.tgz
	https://registry.npmjs.org/@eslint/config-helpers/-/config-helpers-0.6.0.tgz -> eslint-config-helpers-0.6.0.tgz
	https://registry.npmjs.org/eslint-config-prettier/-/eslint-config-prettier-10.1.8.tgz
	https://registry.npmjs.org/eslint-config-xo/-/eslint-config-xo-0.55.0.tgz
	https://registry.npmjs.org/@eslint/core/-/core-0.17.0.tgz -> eslint-core-0.17.0.tgz
	https://registry.npmjs.org/@eslint/core/-/core-1.2.1.tgz -> eslint-core-1.2.1.tgz
	https://registry.npmjs.org/@eslint/css/-/css-1.3.0.tgz -> eslint-css-1.3.0.tgz
	https://registry.npmjs.org/@eslint/css-tree/-/css-tree-4.0.4.tgz -> eslint-css-tree-4.0.4.tgz
	https://registry.npmjs.org/eslint-formatter-pretty/-/eslint-formatter-pretty-7.1.0.tgz
	https://registry.npmjs.org/eslint-import-context/-/eslint-import-context-0.1.9.tgz
	https://registry.npmjs.org/eslint-import-resolver-typescript/-/eslint-import-resolver-typescript-4.4.5.tgz
	https://registry.npmjs.org/@eslint/json/-/json-2.0.0.tgz -> eslint-json-2.0.0.tgz
	https://registry.npmjs.org/@eslint/markdown/-/markdown-8.0.2.tgz -> eslint-markdown-8.0.2.tgz
	https://registry.npmjs.org/@eslint/object-schema/-/object-schema-3.0.5.tgz -> eslint-object-schema-3.0.5.tgz
	https://registry.npmjs.org/eslint-plugin-ava/-/eslint-plugin-ava-17.0.1.tgz
	https://registry.npmjs.org/eslint-plugin-es-x/-/eslint-plugin-es-x-7.8.0.tgz
	https://registry.npmjs.org/eslint-plugin-import-x/-/eslint-plugin-import-x-4.17.0.tgz
	https://registry.npmjs.org/eslint-plugin-jsdoc/-/eslint-plugin-jsdoc-63.0.7.tgz
	https://registry.npmjs.org/@eslint/plugin-kit/-/plugin-kit-0.4.1.tgz -> eslint-plugin-kit-0.4.1.tgz
	https://registry.npmjs.org/@eslint/plugin-kit/-/plugin-kit-0.7.2.tgz -> eslint-plugin-kit-0.7.2.tgz
	https://registry.npmjs.org/eslint-plugin-n/-/eslint-plugin-n-18.1.0.tgz
	https://registry.npmjs.org/eslint-plugin-prettier/-/eslint-plugin-prettier-5.5.6.tgz
	https://registry.npmjs.org/eslint-plugin-regexp/-/eslint-plugin-regexp-3.1.0.tgz
	https://registry.npmjs.org/eslint-plugin-unicorn/-/eslint-plugin-unicorn-69.0.0.tgz
	https://registry.npmjs.org/eslint-rule-docs/-/eslint-rule-docs-1.1.235.tgz
	https://registry.npmjs.org/eslint-scope/-/eslint-scope-9.1.2.tgz
	https://registry.npmjs.org/eslint-visitor-keys/-/eslint-visitor-keys-3.4.3.tgz
	https://registry.npmjs.org/eslint-visitor-keys/-/eslint-visitor-keys-4.2.1.tgz
	https://registry.npmjs.org/eslint-visitor-keys/-/eslint-visitor-keys-5.0.1.tgz
	https://registry.npmjs.org/espree/-/espree-10.4.0.tgz
	https://registry.npmjs.org/espree/-/espree-11.2.0.tgz
	https://registry.npmjs.org/espurify/-/espurify-3.2.0.tgz
	https://registry.npmjs.org/esquery/-/esquery-1.7.0.tgz
	https://registry.npmjs.org/esrecurse/-/esrecurse-4.3.0.tgz
	https://registry.npmjs.org/estraverse/-/estraverse-5.3.0.tgz
	https://registry.npmjs.org/esutils/-/esutils-2.0.3.tgz
	https://registry.npmjs.org/execa/-/execa-9.6.1.tgz
	https://registry.npmjs.org/exponential-backoff/-/exponential-backoff-3.1.3.tgz
	https://registry.npmjs.org/fast-deep-equal/-/fast-deep-equal-3.1.3.tgz
	https://registry.npmjs.org/fast-diff/-/fast-diff-1.3.0.tgz
	https://registry.npmjs.org/fast-fifo/-/fast-fifo-1.3.2.tgz
	https://registry.npmjs.org/fast-glob/-/fast-glob-3.3.3.tgz
	https://registry.npmjs.org/fast-json-stable-stringify/-/fast-json-stable-stringify-2.1.0.tgz
	https://registry.npmjs.org/fast-levenshtein/-/fast-levenshtein-2.0.6.tgz
	https://registry.npmjs.org/fast-printf/-/fast-printf-1.6.10.tgz
	https://registry.npmjs.org/fast-string-truncated-width/-/fast-string-truncated-width-3.0.3.tgz
	https://registry.npmjs.org/fast-string-width/-/fast-string-width-3.0.2.tgz
	https://registry.npmjs.org/fast-uri/-/fast-uri-3.1.2.tgz
	https://registry.npmjs.org/fast-wrap-ansi/-/fast-wrap-ansi-0.2.2.tgz
	https://registry.npmjs.org/fastest-levenshtein/-/fastest-levenshtein-1.0.16.tgz
	https://registry.npmjs.org/fastq/-/fastq-1.20.1.tgz
	https://registry.npmjs.org/fault/-/fault-2.0.1.tgz
	https://registry.npmjs.org/fdir/-/fdir-6.5.0.tgz
	https://registry.npmjs.org/figures/-/figures-6.1.0.tgz
	https://registry.npmjs.org/file-entry-cache/-/file-entry-cache-11.1.3.tgz
	https://registry.npmjs.org/file-entry-cache/-/file-entry-cache-8.0.0.tgz
	https://registry.npmjs.org/filelist/-/filelist-1.0.6.tgz
	https://registry.npmjs.org/fill-range/-/fill-range-7.1.1.tgz
	https://registry.npmjs.org/find-cache-directory/-/find-cache-directory-6.0.0.tgz
	https://registry.npmjs.org/find-up/-/find-up-5.0.0.tgz
	https://registry.npmjs.org/find-up-simple/-/find-up-simple-1.0.1.tgz
	https://registry.npmjs.org/flat-cache/-/flat-cache-4.0.1.tgz
	https://registry.npmjs.org/flat-cache/-/flat-cache-6.1.22.tgz
	https://registry.npmjs.org/flatted/-/flatted-3.4.2.tgz
	https://registry.npmjs.org/for-each/-/for-each-0.3.5.tgz
	https://registry.npmjs.org/form-data/-/form-data-4.0.6.tgz
	https://registry.npmjs.org/format/-/format-0.2.2.tgz
	https://registry.npmjs.org/@formatjs/ecma402-abstract/-/ecma402-abstract-2.3.6.tgz -> formatjs-ecma402-abstract-2.3.6.tgz
	https://registry.npmjs.org/@formatjs/fast-memoize/-/fast-memoize-2.2.7.tgz -> formatjs-fast-memoize-2.2.7.tgz
	https://registry.npmjs.org/@formatjs/icu-messageformat-parser/-/icu-messageformat-parser-2.11.4.tgz -> formatjs-icu-messageformat-parser-2.11.4.tgz
	https://registry.npmjs.org/@formatjs/icu-skeleton-parser/-/icu-skeleton-parser-1.8.16.tgz -> formatjs-icu-skeleton-parser-1.8.16.tgz
	https://registry.npmjs.org/@formatjs/intl-localematcher/-/intl-localematcher-0.6.2.tgz -> formatjs-intl-localematcher-0.6.2.tgz
	https://registry.npmjs.org/fs-extra/-/fs-extra-10.1.0.tgz
	https://registry.npmjs.org/fs-extra/-/fs-extra-11.3.1.tgz
	https://registry.npmjs.org/fs-extra/-/fs-extra-11.3.5.tgz
	https://registry.npmjs.org/fs-extra/-/fs-extra-7.0.1.tgz
	https://registry.npmjs.org/fs-extra/-/fs-extra-8.1.0.tgz
	https://registry.npmjs.org/fs-extra/-/fs-extra-9.1.0.tgz
	https://registry.npmjs.org/fs-xattr/-/fs-xattr-0.3.1.tgz
	https://registry.npmjs.org/fs.realpath/-/fs.realpath-1.0.0.tgz
	https://registry.npmjs.org/fsevents/-/fsevents-2.3.3.tgz
	https://registry.npmjs.org/function-bind/-/function-bind-1.1.2.tgz
	https://registry.npmjs.org/function.prototype.name/-/function.prototype.name-1.2.0.tgz
	https://registry.npmjs.org/functions-have-names/-/functions-have-names-1.2.3.tgz
	https://registry.npmjs.org/gatemaker/-/gatemaker-1.0.0.tgz
	https://registry.npmjs.org/generator-function/-/generator-function-2.0.1.tgz
	https://registry.npmjs.org/gensync/-/gensync-1.0.0-beta.2.tgz
	https://registry.npmjs.org/get-caller-file/-/get-caller-file-2.0.5.tgz
	https://registry.npmjs.org/get-east-asian-width/-/get-east-asian-width-1.6.0.tgz
	https://registry.npmjs.org/get-intrinsic/-/get-intrinsic-1.3.0.tgz
	https://registry.npmjs.org/get-package-type/-/get-package-type-0.1.0.tgz
	https://registry.npmjs.org/get-proto/-/get-proto-1.0.1.tgz
	https://registry.npmjs.org/get-stdin/-/get-stdin-10.0.0.tgz
	https://registry.npmjs.org/get-stream/-/get-stream-5.2.0.tgz
	https://registry.npmjs.org/get-stream/-/get-stream-9.0.1.tgz
	https://registry.npmjs.org/get-symbol-description/-/get-symbol-description-1.1.0.tgz
	https://registry.npmjs.org/get-tsconfig/-/get-tsconfig-4.14.0.tgz
	https://registry.npmjs.org/github-slugger/-/github-slugger-2.0.0.tgz
	https://registry.npmjs.org/glob/-/glob-13.0.6.tgz
	https://registry.npmjs.org/glob/-/glob-7.2.3.tgz
	https://registry.npmjs.org/glob-parent/-/glob-parent-5.1.2.tgz
	https://registry.npmjs.org/glob-parent/-/glob-parent-6.0.2.tgz
	https://registry.npmjs.org/global-agent/-/global-agent-3.0.0.tgz
	https://registry.npmjs.org/global-modules/-/global-modules-2.0.0.tgz
	https://registry.npmjs.org/global-prefix/-/global-prefix-3.0.0.tgz
	https://registry.npmjs.org/globals/-/globals-15.15.0.tgz
	https://registry.npmjs.org/globals/-/globals-17.7.0.tgz
	https://registry.npmjs.org/globalthis/-/globalthis-1.0.4.tgz
	https://registry.npmjs.org/globby/-/globby-16.2.0.tgz
	https://registry.npmjs.org/globjoin/-/globjoin-0.1.4.tgz
	https://registry.npmjs.org/globrex/-/globrex-0.1.2.tgz
	https://registry.npmjs.org/gopd/-/gopd-1.2.0.tgz
	https://registry.npmjs.org/got/-/got-11.8.6.tgz
	https://registry.npmjs.org/graceful-fs/-/graceful-fs-4.2.11.tgz
	https://registry.npmjs.org/has-bigints/-/has-bigints-1.1.0.tgz
	https://registry.npmjs.org/has-dynamic-import/-/has-dynamic-import-2.1.1.tgz
	https://registry.npmjs.org/has-flag/-/has-flag-4.0.0.tgz
	https://registry.npmjs.org/has-flag/-/has-flag-5.0.1.tgz
	https://registry.npmjs.org/has-property-descriptors/-/has-property-descriptors-1.0.2.tgz
	https://registry.npmjs.org/has-proto/-/has-proto-1.2.0.tgz
	https://registry.npmjs.org/has-symbols/-/has-symbols-1.1.0.tgz
	https://registry.npmjs.org/has-tostringtag/-/has-tostringtag-1.0.2.tgz
	https://registry.npmjs.org/hashery/-/hashery-1.5.1.tgz
	https://registry.npmjs.org/hasown/-/hasown-2.0.4.tgz
	https://registry.npmjs.org/hookified/-/hookified-1.15.1.tgz
	https://registry.npmjs.org/hookified/-/hookified-2.2.0.tgz
	https://registry.npmjs.org/hosted-git-info/-/hosted-git-info-4.1.0.tgz
	https://registry.npmjs.org/html-entities/-/html-entities-2.6.0.tgz
	https://registry.npmjs.org/@html-eslint/core/-/core-0.62.0.tgz -> html-eslint-core-0.62.0.tgz
	https://registry.npmjs.org/@html-eslint/eslint-plugin/-/eslint-plugin-0.62.0.tgz -> html-eslint-eslint-plugin-0.62.0.tgz
	https://registry.npmjs.org/@html-eslint/parser/-/parser-0.62.0.tgz -> html-eslint-parser-0.62.0.tgz
	https://registry.npmjs.org/@html-eslint/template-parser/-/template-parser-0.62.0.tgz -> html-eslint-template-parser-0.62.0.tgz
	https://registry.npmjs.org/@html-eslint/template-syntax-parser/-/template-syntax-parser-0.62.0.tgz -> html-eslint-template-syntax-parser-0.62.0.tgz
	https://registry.npmjs.org/@html-eslint/types/-/types-0.62.0.tgz -> html-eslint-types-0.62.0.tgz
	https://registry.npmjs.org/html-parse-stringify/-/html-parse-stringify-3.0.1.tgz
	https://registry.npmjs.org/html-standard/-/html-standard-0.0.13.tgz
	https://registry.npmjs.org/html-tags/-/html-tags-5.1.0.tgz
	https://registry.npmjs.org/htmlhint/-/htmlhint-1.9.2.tgz
	https://registry.npmjs.org/http-cache-semantics/-/http-cache-semantics-4.2.0.tgz
	https://registry.npmjs.org/http-proxy-agent/-/http-proxy-agent-7.0.2.tgz
	https://registry.npmjs.org/http2-wrapper/-/http2-wrapper-1.0.3.tgz
	https://registry.npmjs.org/https-proxy-agent/-/https-proxy-agent-7.0.6.tgz
	https://registry.npmjs.org/human-signals/-/human-signals-8.0.1.tgz
	https://registry.npmjs.org/@humanfs/core/-/core-0.19.2.tgz -> humanfs-core-0.19.2.tgz
	https://registry.npmjs.org/@humanfs/node/-/node-0.16.8.tgz -> humanfs-node-0.16.8.tgz
	https://registry.npmjs.org/@humanfs/types/-/types-0.15.0.tgz -> humanfs-types-0.15.0.tgz
	https://registry.npmjs.org/@humanwhocodes/module-importer/-/module-importer-1.0.1.tgz -> humanwhocodes-module-importer-1.0.1.tgz
	https://registry.npmjs.org/@humanwhocodes/momoa/-/momoa-3.3.10.tgz -> humanwhocodes-momoa-3.3.10.tgz
	https://registry.npmjs.org/@humanwhocodes/retry/-/retry-0.4.3.tgz -> humanwhocodes-retry-0.4.3.tgz
	https://registry.npmjs.org/i18n/-/i18n-0.15.3.tgz
	https://registry.npmjs.org/i18next/-/i18next-26.3.2.tgz
	https://registry.npmjs.org/i18next-cli/-/i18next-cli-1.64.2.tgz
	https://registry.npmjs.org/i18next-resources-for-ts/-/i18next-resources-for-ts-2.1.0.tgz
	https://registry.npmjs.org/iconv-lite/-/iconv-lite-0.7.2.tgz
	https://registry.npmjs.org/ignore/-/ignore-5.3.2.tgz
	https://registry.npmjs.org/ignore/-/ignore-7.0.5.tgz
	https://registry.npmjs.org/import-fresh/-/import-fresh-3.3.1.tgz
	https://registry.npmjs.org/import-in-the-middle/-/import-in-the-middle-3.2.0.tgz
	https://registry.npmjs.org/import-meta-resolve/-/import-meta-resolve-4.2.0.tgz
	https://registry.npmjs.org/imurmurhash/-/imurmurhash-0.1.4.tgz
	https://registry.npmjs.org/indent-string/-/indent-string-5.0.0.tgz
	https://registry.npmjs.org/inflight/-/inflight-1.0.6.tgz
	https://registry.npmjs.org/inherits/-/inherits-2.0.4.tgz
	https://registry.npmjs.org/ini/-/ini-1.3.8.tgz
	https://registry.npmjs.org/inquirer/-/inquirer-14.0.2.tgz
	https://registry.npmjs.org/@inquirer/ansi/-/ansi-2.0.7.tgz -> inquirer-ansi-2.0.7.tgz
	https://registry.npmjs.org/@inquirer/checkbox/-/checkbox-5.2.1.tgz -> inquirer-checkbox-5.2.1.tgz
	https://registry.npmjs.org/@inquirer/confirm/-/confirm-6.1.1.tgz -> inquirer-confirm-6.1.1.tgz
	https://registry.npmjs.org/@inquirer/core/-/core-11.2.1.tgz -> inquirer-core-11.2.1.tgz
	https://registry.npmjs.org/@inquirer/editor/-/editor-5.2.2.tgz -> inquirer-editor-5.2.2.tgz
	https://registry.npmjs.org/@inquirer/expand/-/expand-5.1.1.tgz -> inquirer-expand-5.1.1.tgz
	https://registry.npmjs.org/@inquirer/external-editor/-/external-editor-3.0.3.tgz -> inquirer-external-editor-3.0.3.tgz
	https://registry.npmjs.org/@inquirer/figures/-/figures-2.0.7.tgz -> inquirer-figures-2.0.7.tgz
	https://registry.npmjs.org/@inquirer/input/-/input-5.1.2.tgz -> inquirer-input-5.1.2.tgz
	https://registry.npmjs.org/@inquirer/number/-/number-4.1.1.tgz -> inquirer-number-4.1.1.tgz
	https://registry.npmjs.org/@inquirer/password/-/password-5.1.1.tgz -> inquirer-password-5.1.1.tgz
	https://registry.npmjs.org/@inquirer/prompts/-/prompts-8.5.2.tgz -> inquirer-prompts-8.5.2.tgz
	https://registry.npmjs.org/@inquirer/rawlist/-/rawlist-5.3.1.tgz -> inquirer-rawlist-5.3.1.tgz
	https://registry.npmjs.org/@inquirer/search/-/search-4.2.1.tgz -> inquirer-search-4.2.1.tgz
	https://registry.npmjs.org/@inquirer/select/-/select-5.2.1.tgz -> inquirer-select-5.2.1.tgz
	https://registry.npmjs.org/@inquirer/type/-/type-4.0.7.tgz -> inquirer-type-4.0.7.tgz
	https://registry.npmjs.org/internal-slot/-/internal-slot-1.1.0.tgz
	https://registry.npmjs.org/intl-messageformat/-/intl-messageformat-10.7.18.tgz
	https://registry.npmjs.org/irregular-plurals/-/irregular-plurals-3.5.0.tgz
	https://registry.npmjs.org/is-arguments/-/is-arguments-1.2.0.tgz
	https://registry.npmjs.org/is-array-buffer/-/is-array-buffer-3.0.5.tgz
	https://registry.npmjs.org/is-arrayish/-/is-arrayish-0.2.1.tgz
	https://registry.npmjs.org/is-async-function/-/is-async-function-2.1.1.tgz
	https://registry.npmjs.org/is-bigint/-/is-bigint-1.1.0.tgz
	https://registry.npmjs.org/is-boolean-object/-/is-boolean-object-1.2.2.tgz
	https://registry.npmjs.org/is-builtin-module/-/is-builtin-module-5.0.0.tgz
	https://registry.npmjs.org/is-bun-module/-/is-bun-module-2.0.0.tgz
	https://registry.npmjs.org/is-callable/-/is-callable-1.2.7.tgz
	https://registry.npmjs.org/is-core-module/-/is-core-module-2.16.2.tgz
	https://registry.npmjs.org/is-data-view/-/is-data-view-1.0.2.tgz
	https://registry.npmjs.org/is-date-object/-/is-date-object-1.1.0.tgz
	https://registry.npmjs.org/is-docker/-/is-docker-3.0.0.tgz
	https://registry.npmjs.org/is-document.all/-/is-document.all-1.0.0.tgz
	https://registry.npmjs.org/is-extglob/-/is-extglob-2.1.1.tgz
	https://registry.npmjs.org/is-finalizationregistry/-/is-finalizationregistry-1.1.1.tgz
	https://registry.npmjs.org/is-fullwidth-code-point/-/is-fullwidth-code-point-3.0.0.tgz
	https://registry.npmjs.org/is-generator-function/-/is-generator-function-1.1.2.tgz
	https://registry.npmjs.org/is-glob/-/is-glob-4.0.3.tgz
	https://registry.npmjs.org/is-in-ssh/-/is-in-ssh-1.0.0.tgz
	https://registry.npmjs.org/is-inside-container/-/is-inside-container-1.0.0.tgz
	https://registry.npmjs.org/is-interactive/-/is-interactive-2.0.0.tgz
	https://registry.npmjs.org/is-map/-/is-map-2.0.3.tgz
	https://registry.npmjs.org/is-negative-zero/-/is-negative-zero-2.0.3.tgz
	https://registry.npmjs.org/is-number/-/is-number-7.0.0.tgz
	https://registry.npmjs.org/is-number-object/-/is-number-object-1.1.1.tgz
	https://registry.npmjs.org/is-path-inside/-/is-path-inside-4.0.0.tgz
	https://registry.npmjs.org/is-plain-obj/-/is-plain-obj-4.1.0.tgz
	https://registry.npmjs.org/is-regex/-/is-regex-1.2.1.tgz
	https://registry.npmjs.org/is-set/-/is-set-2.0.3.tgz
	https://registry.npmjs.org/is-shared-array-buffer/-/is-shared-array-buffer-1.0.4.tgz
	https://registry.npmjs.org/is-stream/-/is-stream-4.0.1.tgz
	https://registry.npmjs.org/is-string/-/is-string-1.1.1.tgz
	https://registry.npmjs.org/is-symbol/-/is-symbol-1.1.1.tgz
	https://registry.npmjs.org/is-typed-array/-/is-typed-array-1.1.15.tgz
	https://registry.npmjs.org/is-unicode-supported/-/is-unicode-supported-2.1.0.tgz
	https://registry.npmjs.org/is-weakmap/-/is-weakmap-2.0.2.tgz
	https://registry.npmjs.org/is-weakref/-/is-weakref-1.1.1.tgz
	https://registry.npmjs.org/is-weakset/-/is-weakset-2.0.4.tgz
	https://registry.npmjs.org/is-wsl/-/is-wsl-3.1.1.tgz
	https://registry.npmjs.org/@isaacs/fs-minipass/-/fs-minipass-4.0.1.tgz -> isaacs-fs-minipass-4.0.1.tgz
	https://registry.npmjs.org/isarray/-/isarray-1.0.0.tgz
	https://registry.npmjs.org/isarray/-/isarray-2.0.5.tgz
	https://registry.npmjs.org/isbinaryfile/-/isbinaryfile-4.0.10.tgz
	https://registry.npmjs.org/isbinaryfile/-/isbinaryfile-5.0.7.tgz
	https://registry.npmjs.org/isexe/-/isexe-2.0.0.tgz
	https://registry.npmjs.org/isexe/-/isexe-3.1.5.tgz
	https://registry.npmjs.org/isexe/-/isexe-4.0.0.tgz
	https://registry.npmjs.org/jake/-/jake-10.9.4.tgz
	https://registry.npmjs.org/jiti/-/jiti-2.7.0.tgz
	https://registry.npmjs.org/@jridgewell/gen-mapping/-/gen-mapping-0.3.13.tgz -> jridgewell-gen-mapping-0.3.13.tgz
	https://registry.npmjs.org/@jridgewell/remapping/-/remapping-2.3.5.tgz -> jridgewell-remapping-2.3.5.tgz
	https://registry.npmjs.org/@jridgewell/resolve-uri/-/resolve-uri-3.1.2.tgz -> jridgewell-resolve-uri-3.1.2.tgz
	https://registry.npmjs.org/@jridgewell/sourcemap-codec/-/sourcemap-codec-1.5.5.tgz -> jridgewell-sourcemap-codec-1.5.5.tgz
	https://registry.npmjs.org/@jridgewell/trace-mapping/-/trace-mapping-0.3.31.tgz -> jridgewell-trace-mapping-0.3.31.tgz
	https://registry.npmjs.org/js-tokens/-/js-tokens-4.0.0.tgz
	https://registry.npmjs.org/js-yaml/-/js-yaml-4.2.0.tgz
	https://registry.npmjs.org/jsdoc-type-pratt-parser/-/jsdoc-type-pratt-parser-7.2.0.tgz
	https://registry.npmjs.org/jsesc/-/jsesc-3.1.0.tgz
	https://registry.npmjs.org/json-buffer/-/json-buffer-3.0.1.tgz
	https://registry.npmjs.org/json-parse-even-better-errors/-/json-parse-even-better-errors-2.3.1.tgz
	https://registry.npmjs.org/json-schema-traverse/-/json-schema-traverse-0.4.1.tgz
	https://registry.npmjs.org/json-schema-traverse/-/json-schema-traverse-1.0.0.tgz
	https://registry.npmjs.org/json-stable-stringify-without-jsonify/-/json-stable-stringify-without-jsonify-1.0.1.tgz
	https://registry.npmjs.org/json-stringify-safe/-/json-stringify-safe-5.0.1.tgz
	https://registry.npmjs.org/json5/-/json5-2.2.3.tgz
	https://registry.npmjs.org/jsonc-parser/-/jsonc-parser-3.3.1.tgz
	https://registry.npmjs.org/jsonfile/-/jsonfile-4.0.0.tgz
	https://registry.npmjs.org/jsonfile/-/jsonfile-6.2.1.tgz
	https://registry.npmjs.org/katex/-/katex-0.16.47.tgz
	https://registry.npmjs.org/keyv/-/keyv-4.5.4.tgz
	https://registry.npmjs.org/keyv/-/keyv-5.6.0.tgz
	https://registry.npmjs.org/@keyv/bigmap/-/bigmap-1.3.1.tgz -> keyv-bigmap-1.3.1.tgz
	https://registry.npmjs.org/@keyv/serialize/-/serialize-1.1.1.tgz -> keyv-serialize-1.1.1.tgz
	https://registry.npmjs.org/kind-of/-/kind-of-6.0.3.tgz
	https://registry.npmjs.org/lazy-val/-/lazy-val-1.0.5.tgz
	https://registry.npmjs.org/levn/-/levn-0.4.1.tgz
	https://registry.npmjs.org/lightningcss/-/lightningcss-1.32.0.tgz
	https://registry.npmjs.org/lightningcss-android-arm64/-/lightningcss-android-arm64-1.32.0.tgz
	https://registry.npmjs.org/lightningcss-darwin-arm64/-/lightningcss-darwin-arm64-1.32.0.tgz
	https://registry.npmjs.org/lightningcss-darwin-x64/-/lightningcss-darwin-x64-1.32.0.tgz
	https://registry.npmjs.org/lightningcss-freebsd-x64/-/lightningcss-freebsd-x64-1.32.0.tgz
	https://registry.npmjs.org/lightningcss-linux-arm-gnueabihf/-/lightningcss-linux-arm-gnueabihf-1.32.0.tgz
	https://registry.npmjs.org/lightningcss-linux-arm64-gnu/-/lightningcss-linux-arm64-gnu-1.32.0.tgz
	https://registry.npmjs.org/lightningcss-linux-arm64-musl/-/lightningcss-linux-arm64-musl-1.32.0.tgz
	https://registry.npmjs.org/lightningcss-linux-x64-gnu/-/lightningcss-linux-x64-gnu-1.32.0.tgz
	https://registry.npmjs.org/lightningcss-linux-x64-musl/-/lightningcss-linux-x64-musl-1.32.0.tgz
	https://registry.npmjs.org/lightningcss-win32-arm64-msvc/-/lightningcss-win32-arm64-msvc-1.32.0.tgz
	https://registry.npmjs.org/lightningcss-win32-x64-msvc/-/lightningcss-win32-x64-msvc-1.32.0.tgz
	https://registry.npmjs.org/line-column-path/-/line-column-path-4.0.0.tgz
	https://registry.npmjs.org/lines-and-columns/-/lines-and-columns-1.2.4.tgz
	https://registry.npmjs.org/@ljharb/now/-/now-1.0.1.tgz -> ljharb-now-1.0.1.tgz
	https://registry.npmjs.org/@ljharb/resumer/-/resumer-0.1.3.tgz -> ljharb-resumer-0.1.3.tgz
	https://registry.npmjs.org/@ljharb/through/-/through-2.3.14.tgz -> ljharb-through-2.3.14.tgz
	https://registry.npmjs.org/locate-path/-/locate-path-6.0.0.tgz
	https://registry.npmjs.org/lodash/-/lodash-4.18.1.tgz
	https://registry.npmjs.org/lodash.escaperegexp/-/lodash.escaperegexp-4.1.2.tgz
	https://registry.npmjs.org/lodash.isequal/-/lodash.isequal-4.5.0.tgz
	https://registry.npmjs.org/lodash.truncate/-/lodash.truncate-4.4.2.tgz
	https://registry.npmjs.org/log-symbols/-/log-symbols-7.0.1.tgz
	https://registry.npmjs.org/longest-streak/-/longest-streak-3.1.0.tgz
	https://registry.npmjs.org/loose-envify/-/loose-envify-1.4.0.tgz
	https://registry.npmjs.org/lowercase-keys/-/lowercase-keys-2.0.0.tgz
	https://registry.npmjs.org/lru-cache/-/lru-cache-11.5.1.tgz
	https://registry.npmjs.org/lru-cache/-/lru-cache-5.1.1.tgz
	https://registry.npmjs.org/lru-cache/-/lru-cache-6.0.0.tgz
	https://registry.npmjs.org/magic-string/-/magic-string-0.30.21.tgz
	https://registry.npmjs.org/make-plural/-/make-plural-7.5.0.tgz
	https://registry.npmjs.org/@malept/cross-spawn-promise/-/cross-spawn-promise-2.0.0.tgz -> malept-cross-spawn-promise-2.0.0.tgz
	https://registry.npmjs.org/@malept/flatpak-bundler/-/flatpak-bundler-0.4.0.tgz -> malept-flatpak-bundler-0.4.0.tgz
	https://registry.npmjs.org/markdown-table/-/markdown-table-3.0.4.tgz
	https://registry.npmjs.org/matcher/-/matcher-3.0.0.tgz
	https://registry.npmjs.org/math-interval-parser/-/math-interval-parser-2.0.1.tgz
	https://registry.npmjs.org/math-intrinsics/-/math-intrinsics-1.1.0.tgz
	https://registry.npmjs.org/mathml-tag-names/-/mathml-tag-names-4.0.0.tgz
	https://registry.npmjs.org/mdast-util-find-and-replace/-/mdast-util-find-and-replace-3.0.2.tgz
	https://registry.npmjs.org/mdast-util-from-markdown/-/mdast-util-from-markdown-2.0.3.tgz
	https://registry.npmjs.org/mdast-util-frontmatter/-/mdast-util-frontmatter-2.0.1.tgz
	https://registry.npmjs.org/mdast-util-gfm/-/mdast-util-gfm-3.1.0.tgz
	https://registry.npmjs.org/mdast-util-gfm-autolink-literal/-/mdast-util-gfm-autolink-literal-2.0.1.tgz
	https://registry.npmjs.org/mdast-util-gfm-footnote/-/mdast-util-gfm-footnote-2.1.0.tgz
	https://registry.npmjs.org/mdast-util-gfm-strikethrough/-/mdast-util-gfm-strikethrough-2.0.0.tgz
	https://registry.npmjs.org/mdast-util-gfm-table/-/mdast-util-gfm-table-2.0.0.tgz
	https://registry.npmjs.org/mdast-util-gfm-task-list-item/-/mdast-util-gfm-task-list-item-2.0.0.tgz
	https://registry.npmjs.org/mdast-util-math/-/mdast-util-math-3.0.0.tgz
	https://registry.npmjs.org/mdast-util-phrasing/-/mdast-util-phrasing-4.1.0.tgz
	https://registry.npmjs.org/mdast-util-to-markdown/-/mdast-util-to-markdown-2.1.2.tgz
	https://registry.npmjs.org/mdast-util-to-string/-/mdast-util-to-string-4.0.0.tgz
	https://registry.npmjs.org/mdn-data/-/mdn-data-2.27.1.tgz
	https://registry.npmjs.org/mdn-data/-/mdn-data-2.28.1.tgz
	https://registry.npmjs.org/meow/-/meow-14.1.0.tgz
	https://registry.npmjs.org/merge2/-/merge2-1.4.1.tgz
	https://registry.npmjs.org/meriyah/-/meriyah-6.1.4.tgz
	https://registry.npmjs.org/micro-spelling-correcter/-/micro-spelling-correcter-1.1.1.tgz
	https://registry.npmjs.org/micromark/-/micromark-4.0.2.tgz
	https://registry.npmjs.org/micromark-core-commonmark/-/micromark-core-commonmark-2.0.3.tgz
	https://registry.npmjs.org/micromark-extension-frontmatter/-/micromark-extension-frontmatter-2.0.0.tgz
	https://registry.npmjs.org/micromark-extension-gfm/-/micromark-extension-gfm-3.0.0.tgz
	https://registry.npmjs.org/micromark-extension-gfm-autolink-literal/-/micromark-extension-gfm-autolink-literal-2.1.0.tgz
	https://registry.npmjs.org/micromark-extension-gfm-footnote/-/micromark-extension-gfm-footnote-2.1.0.tgz
	https://registry.npmjs.org/micromark-extension-gfm-strikethrough/-/micromark-extension-gfm-strikethrough-2.1.0.tgz
	https://registry.npmjs.org/micromark-extension-gfm-table/-/micromark-extension-gfm-table-2.1.1.tgz
	https://registry.npmjs.org/micromark-extension-gfm-tagfilter/-/micromark-extension-gfm-tagfilter-2.0.0.tgz
	https://registry.npmjs.org/micromark-extension-gfm-task-list-item/-/micromark-extension-gfm-task-list-item-2.1.0.tgz
	https://registry.npmjs.org/micromark-extension-math/-/micromark-extension-math-3.1.0.tgz
	https://registry.npmjs.org/micromark-factory-destination/-/micromark-factory-destination-2.0.1.tgz
	https://registry.npmjs.org/micromark-factory-label/-/micromark-factory-label-2.0.1.tgz
	https://registry.npmjs.org/micromark-factory-space/-/micromark-factory-space-2.0.1.tgz
	https://registry.npmjs.org/micromark-factory-title/-/micromark-factory-title-2.0.1.tgz
	https://registry.npmjs.org/micromark-factory-whitespace/-/micromark-factory-whitespace-2.0.1.tgz
	https://registry.npmjs.org/micromark-util-character/-/micromark-util-character-2.1.1.tgz
	https://registry.npmjs.org/micromark-util-chunked/-/micromark-util-chunked-2.0.1.tgz
	https://registry.npmjs.org/micromark-util-classify-character/-/micromark-util-classify-character-2.0.1.tgz
	https://registry.npmjs.org/micromark-util-combine-extensions/-/micromark-util-combine-extensions-2.0.1.tgz
	https://registry.npmjs.org/micromark-util-decode-numeric-character-reference/-/micromark-util-decode-numeric-character-reference-2.0.2.tgz
	https://registry.npmjs.org/micromark-util-decode-string/-/micromark-util-decode-string-2.0.1.tgz
	https://registry.npmjs.org/micromark-util-encode/-/micromark-util-encode-2.0.1.tgz
	https://registry.npmjs.org/micromark-util-html-tag-name/-/micromark-util-html-tag-name-2.0.1.tgz
	https://registry.npmjs.org/micromark-util-normalize-identifier/-/micromark-util-normalize-identifier-2.0.1.tgz
	https://registry.npmjs.org/micromark-util-resolve-all/-/micromark-util-resolve-all-2.0.1.tgz
	https://registry.npmjs.org/micromark-util-sanitize-uri/-/micromark-util-sanitize-uri-2.0.1.tgz
	https://registry.npmjs.org/micromark-util-subtokenize/-/micromark-util-subtokenize-2.1.0.tgz
	https://registry.npmjs.org/micromark-util-symbol/-/micromark-util-symbol-2.0.1.tgz
	https://registry.npmjs.org/micromark-util-types/-/micromark-util-types-2.0.2.tgz
	https://registry.npmjs.org/micromatch/-/micromatch-4.0.8.tgz
	https://registry.npmjs.org/mime/-/mime-2.6.0.tgz
	https://registry.npmjs.org/mime-db/-/mime-db-1.52.0.tgz
	https://registry.npmjs.org/mime-types/-/mime-types-2.1.35.tgz
	https://registry.npmjs.org/mimic-function/-/mimic-function-5.0.1.tgz
	https://registry.npmjs.org/mimic-response/-/mimic-response-1.0.1.tgz
	https://registry.npmjs.org/mimic-response/-/mimic-response-3.1.0.tgz
	https://registry.npmjs.org/minimalistic-assert/-/minimalistic-assert-1.0.1.tgz
	https://registry.npmjs.org/minimatch/-/minimatch-10.2.5.tgz
	https://registry.npmjs.org/minimatch/-/minimatch-3.1.5.tgz
	https://registry.npmjs.org/minimatch/-/minimatch-5.1.9.tgz
	https://registry.npmjs.org/minimatch/-/minimatch-9.0.9.tgz
	https://registry.npmjs.org/minimist/-/minimist-1.2.8.tgz
	https://registry.npmjs.org/minipass/-/minipass-7.1.3.tgz
	https://registry.npmjs.org/minizlib/-/minizlib-3.1.0.tgz
	https://registry.npmjs.org/mkdirp/-/mkdirp-0.5.6.tgz
	https://registry.npmjs.org/mkdirp/-/mkdirp-1.0.4.tgz
	https://registry.npmjs.org/mock-property/-/mock-property-1.1.2.tgz
	https://registry.npmjs.org/module-details-from-path/-/module-details-from-path-1.0.4.tgz
	https://registry.npmjs.org/ms/-/ms-2.1.3.tgz
	https://registry.npmjs.org/mustache/-/mustache-4.2.0.tgz
	https://registry.npmjs.org/mute-stream/-/mute-stream-3.0.0.tgz
	https://registry.npmjs.org/nanoid/-/nanoid-3.3.15.tgz
	https://registry.npmjs.org/napi-postinstall/-/napi-postinstall-0.3.4.tgz
	https://registry.npmjs.org/@napi-rs/wasm-runtime/-/wasm-runtime-1.1.6.tgz -> napi-rs-wasm-runtime-1.1.6.tgz
	https://registry.npmjs.org/natural-compare/-/natural-compare-1.4.0.tgz
	https://registry.npmjs.org/@noble/hashes/-/hashes-1.4.0.tgz -> noble-hashes-1.4.0.tgz
	https://registry.npmjs.org/@noble/hashes/-/hashes-2.2.0.tgz -> noble-hashes-2.2.0.tgz
	https://registry.npmjs.org/node-abi/-/node-abi-4.31.0.tgz
	https://registry.npmjs.org/node-api-version/-/node-api-version-0.2.1.tgz
	https://registry.npmjs.org/node-exports-info/-/node-exports-info-1.6.2.tgz
	https://registry.npmjs.org/node-gyp/-/node-gyp-12.4.0.tgz
	https://registry.npmjs.org/node-int64/-/node-int64-0.4.0.tgz
	https://registry.npmjs.org/node-json-db/-/node-json-db-1.6.0.tgz
	https://registry.npmjs.org/node-releases/-/node-releases-2.0.49.tgz
	https://registry.npmjs.org/node-sarif-builder/-/node-sarif-builder-3.2.0.tgz
	https://registry.npmjs.org/@nodelib/fs.scandir/-/fs.scandir-2.1.5.tgz -> nodelib-fs.scandir-2.1.5.tgz
	https://registry.npmjs.org/@nodelib/fs.stat/-/fs.stat-2.0.5.tgz -> nodelib-fs.stat-2.0.5.tgz
	https://registry.npmjs.org/@nodelib/fs.walk/-/fs.walk-1.2.8.tgz -> nodelib-fs.walk-1.2.8.tgz
	https://registry.npmjs.org/nopt/-/nopt-9.0.0.tgz
	https://registry.npmjs.org/normalize-path/-/normalize-path-3.0.0.tgz
	https://registry.npmjs.org/normalize-url/-/normalize-url-6.1.0.tgz
	https://registry.npmjs.org/npm-run-path/-/npm-run-path-6.0.0.tgz
	https://registry.npmjs.org/object-assign/-/object-assign-4.1.1.tgz
	https://registry.npmjs.org/object-deep-merge/-/object-deep-merge-2.0.1.tgz
	https://registry.npmjs.org/object-inspect/-/object-inspect-1.13.4.tgz
	https://registry.npmjs.org/object-is/-/object-is-1.1.6.tgz
	https://registry.npmjs.org/object-keys/-/object-keys-1.1.1.tgz
	https://registry.npmjs.org/object.assign/-/object.assign-4.1.7.tgz
	https://registry.npmjs.org/object.entries/-/object.entries-1.1.9.tgz
	https://registry.npmjs.org/once/-/once-1.4.0.tgz
	https://registry.npmjs.org/onetime/-/onetime-7.0.0.tgz
	https://registry.npmjs.org/open/-/open-11.0.0.tgz
	https://registry.npmjs.org/open-editor/-/open-editor-6.0.0.tgz
	https://registry.npmjs.org/@opentelemetry/api/-/api-1.9.1.tgz -> opentelemetry-api-1.9.1.tgz
	https://registry.npmjs.org/@opentelemetry/api-logs/-/api-logs-0.214.0.tgz -> opentelemetry-api-logs-0.214.0.tgz
	https://registry.npmjs.org/@opentelemetry/core/-/core-2.8.0.tgz -> opentelemetry-core-2.8.0.tgz
	https://registry.npmjs.org/@opentelemetry/instrumentation/-/instrumentation-0.214.0.tgz -> opentelemetry-instrumentation-0.214.0.tgz
	https://registry.npmjs.org/@opentelemetry/resources/-/resources-2.8.0.tgz -> opentelemetry-resources-2.8.0.tgz
	https://registry.npmjs.org/@opentelemetry/sdk-trace-base/-/sdk-trace-base-2.8.0.tgz -> opentelemetry-sdk-trace-base-2.8.0.tgz
	https://registry.npmjs.org/@opentelemetry/semantic-conventions/-/semantic-conventions-1.41.1.tgz -> opentelemetry-semantic-conventions-1.41.1.tgz
	https://registry.npmjs.org/optionator/-/optionator-0.9.4.tgz
	https://registry.npmjs.org/ora/-/ora-9.4.1.tgz
	https://registry.npmjs.org/own-keys/-/own-keys-1.0.1.tgz
	https://registry.npmjs.org/@oxc-project/types/-/types-0.137.0.tgz -> oxc-project-types-0.137.0.tgz
	https://registry.npmjs.org/p-cancelable/-/p-cancelable-2.1.1.tgz
	https://registry.npmjs.org/p-defer/-/p-defer-3.0.0.tgz
	https://registry.npmjs.org/p-fifo/-/p-fifo-1.0.0.tgz
	https://registry.npmjs.org/p-limit/-/p-limit-3.1.0.tgz
	https://registry.npmjs.org/p-locate/-/p-locate-5.0.0.tgz
	https://registry.npmjs.org/parent-module/-/parent-module-1.0.1.tgz
	https://registry.npmjs.org/parse-imports-exports/-/parse-imports-exports-0.2.4.tgz
	https://registry.npmjs.org/parse-json/-/parse-json-5.2.0.tgz
	https://registry.npmjs.org/parse-ms/-/parse-ms-4.0.0.tgz
	https://registry.npmjs.org/parse-statements/-/parse-statements-1.0.11.tgz
	https://registry.npmjs.org/path-exists/-/path-exists-4.0.0.tgz
	https://registry.npmjs.org/path-exists/-/path-exists-5.0.0.tgz
	https://registry.npmjs.org/path-is-absolute/-/path-is-absolute-1.0.1.tgz
	https://registry.npmjs.org/path-key/-/path-key-3.1.1.tgz
	https://registry.npmjs.org/path-key/-/path-key-4.0.0.tgz
	https://registry.npmjs.org/path-parse/-/path-parse-1.0.7.tgz
	https://registry.npmjs.org/path-scurry/-/path-scurry-2.0.2.tgz
	https://registry.npmjs.org/pe-library/-/pe-library-0.4.1.tgz
	https://registry.npmjs.org/@peculiar/asn1-schema/-/asn1-schema-2.8.0.tgz -> peculiar-asn1-schema-2.8.0.tgz
	https://registry.npmjs.org/@peculiar/json-schema/-/json-schema-1.1.12.tgz -> peculiar-json-schema-1.1.12.tgz
	https://registry.npmjs.org/@peculiar/utils/-/utils-2.0.3.tgz -> peculiar-utils-2.0.3.tgz
	https://registry.npmjs.org/@peculiar/webcrypto/-/webcrypto-1.7.1.tgz -> peculiar-webcrypto-1.7.1.tgz
	https://registry.npmjs.org/picocolors/-/picocolors-1.1.1.tgz
	https://registry.npmjs.org/picomatch/-/picomatch-2.3.2.tgz
	https://registry.npmjs.org/picomatch/-/picomatch-4.0.4.tgz
	https://registry.npmjs.org/pkg-dir/-/pkg-dir-8.0.0.tgz
	https://registry.npmjs.org/@pkgr/core/-/core-0.3.6.tgz -> pkgr-core-0.3.6.tgz
	https://registry.npmjs.org/pkijs/-/pkijs-3.4.0.tgz
	https://registry.npmjs.org/playwright-core/-/playwright-core-1.61.1.tgz
	https://registry.npmjs.org/plist/-/plist-3.1.0.tgz
	https://registry.npmjs.org/plur/-/plur-5.1.0.tgz
	https://registry.npmjs.org/pluralize/-/pluralize-8.0.0.tgz
	https://registry.npmjs.org/possible-typed-array-names/-/possible-typed-array-names-1.1.0.tgz
	https://registry.npmjs.org/postcss/-/postcss-8.5.15.tgz
	https://registry.npmjs.org/postcss-safe-parser/-/postcss-safe-parser-7.0.1.tgz
	https://registry.npmjs.org/postcss-selector-parser/-/postcss-selector-parser-7.1.4.tgz
	https://registry.npmjs.org/postcss-value-parser/-/postcss-value-parser-4.2.0.tgz
	https://registry.npmjs.org/postject/-/postject-1.0.0-alpha.6.tgz
	https://registry.npmjs.org/powershell-utils/-/powershell-utils-0.1.0.tgz
	https://registry.npmjs.org/precond/-/precond-0.2.3.tgz
	https://registry.npmjs.org/prelude-ls/-/prelude-ls-1.2.1.tgz
	https://registry.npmjs.org/prettier/-/prettier-3.8.4.tgz
	https://registry.npmjs.org/prettier-linter-helpers/-/prettier-linter-helpers-1.0.1.tgz
	https://registry.npmjs.org/pretty-ms/-/pretty-ms-9.3.0.tgz
	https://registry.npmjs.org/proc-log/-/proc-log-6.1.0.tgz
	https://registry.npmjs.org/process-nextick-args/-/process-nextick-args-2.0.1.tgz
	https://registry.npmjs.org/progress/-/progress-2.0.3.tgz
	https://registry.npmjs.org/promise-retry/-/promise-retry-2.0.1.tgz
	https://registry.npmjs.org/prop-types/-/prop-types-15.8.1.tgz
	https://registry.npmjs.org/proper-lockfile/-/proper-lockfile-4.1.2.tgz
	https://registry.npmjs.org/pump/-/pump-3.0.4.tgz
	https://registry.npmjs.org/punycode/-/punycode-2.3.1.tgz
	https://registry.npmjs.org/pvtsutils/-/pvtsutils-1.3.6.tgz
	https://registry.npmjs.org/pvutils/-/pvutils-1.1.5.tgz
	https://registry.npmjs.org/qified/-/qified-0.10.1.tgz
	https://registry.npmjs.org/queue-microtask/-/queue-microtask-1.2.3.tgz
	https://registry.npmjs.org/quick-lru/-/quick-lru-5.1.1.tgz
	https://registry.npmjs.org/react/-/react-19.2.7.tgz
	https://registry.npmjs.org/react-dom/-/react-dom-19.2.7.tgz
	https://registry.npmjs.org/react-i18next/-/react-i18next-17.0.8.tgz
	https://registry.npmjs.org/react-is/-/react-is-16.13.1.tgz
	https://registry.npmjs.org/read-binary-file-arch/-/read-binary-file-arch-1.0.6.tgz
	https://registry.npmjs.org/readable-stream/-/readable-stream-2.3.8.tgz
	https://registry.npmjs.org/readdirp/-/readdirp-5.0.0.tgz
	https://registry.npmjs.org/refa/-/refa-0.12.1.tgz
	https://registry.npmjs.org/reflect.getprototypeof/-/reflect.getprototypeof-1.0.10.tgz
	https://registry.npmjs.org/regexp-ast-analysis/-/regexp-ast-analysis-0.7.1.tgz
	https://registry.npmjs.org/regexp.prototype.flags/-/regexp.prototype.flags-1.5.4.tgz
	https://registry.npmjs.org/regjsparser/-/regjsparser-0.13.2.tgz
	https://registry.npmjs.org/require-directory/-/require-directory-2.1.1.tgz
	https://registry.npmjs.org/require-from-string/-/require-from-string-2.0.2.tgz
	https://registry.npmjs.org/require-in-the-middle/-/require-in-the-middle-8.0.1.tgz
	https://registry.npmjs.org/resedit/-/resedit-1.7.2.tgz
	https://registry.npmjs.org/reserved-identifiers/-/reserved-identifiers-1.2.0.tgz
	https://registry.npmjs.org/resolve/-/resolve-2.0.0-next.7.tgz
	https://registry.npmjs.org/resolve-alpn/-/resolve-alpn-1.2.1.tgz
	https://registry.npmjs.org/resolve-from/-/resolve-from-4.0.0.tgz
	https://registry.npmjs.org/resolve-from/-/resolve-from-5.0.0.tgz
	https://registry.npmjs.org/resolve-pkg-maps/-/resolve-pkg-maps-1.0.0.tgz
	https://registry.npmjs.org/responselike/-/responselike-2.0.1.tgz
	https://registry.npmjs.org/restore-cursor/-/restore-cursor-5.1.0.tgz
	https://registry.npmjs.org/retry/-/retry-0.12.0.tgz
	https://registry.npmjs.org/reusify/-/reusify-1.1.0.tgz
	https://registry.npmjs.org/rimraf/-/rimraf-2.6.3.tgz
	https://registry.npmjs.org/roarr/-/roarr-2.15.4.tgz
	https://registry.npmjs.org/rolldown/-/rolldown-1.1.3.tgz
	https://registry.npmjs.org/@rolldown/binding-android-arm64/-/binding-android-arm64-1.1.3.tgz -> rolldown-binding-android-arm64-1.1.3.tgz
	https://registry.npmjs.org/@rolldown/binding-darwin-arm64/-/binding-darwin-arm64-1.1.3.tgz -> rolldown-binding-darwin-arm64-1.1.3.tgz
	https://registry.npmjs.org/@rolldown/binding-darwin-x64/-/binding-darwin-x64-1.1.3.tgz -> rolldown-binding-darwin-x64-1.1.3.tgz
	https://registry.npmjs.org/@rolldown/binding-freebsd-x64/-/binding-freebsd-x64-1.1.3.tgz -> rolldown-binding-freebsd-x64-1.1.3.tgz
	https://registry.npmjs.org/@rolldown/binding-linux-arm-gnueabihf/-/binding-linux-arm-gnueabihf-1.1.3.tgz -> rolldown-binding-linux-arm-gnueabihf-1.1.3.tgz
	https://registry.npmjs.org/@rolldown/binding-linux-arm64-gnu/-/binding-linux-arm64-gnu-1.1.3.tgz -> rolldown-binding-linux-arm64-gnu-1.1.3.tgz
	https://registry.npmjs.org/@rolldown/binding-linux-arm64-musl/-/binding-linux-arm64-musl-1.1.3.tgz -> rolldown-binding-linux-arm64-musl-1.1.3.tgz
	https://registry.npmjs.org/@rolldown/binding-linux-ppc64-gnu/-/binding-linux-ppc64-gnu-1.1.3.tgz -> rolldown-binding-linux-ppc64-gnu-1.1.3.tgz
	https://registry.npmjs.org/@rolldown/binding-linux-s390x-gnu/-/binding-linux-s390x-gnu-1.1.3.tgz -> rolldown-binding-linux-s390x-gnu-1.1.3.tgz
	https://registry.npmjs.org/@rolldown/binding-linux-x64-gnu/-/binding-linux-x64-gnu-1.1.3.tgz -> rolldown-binding-linux-x64-gnu-1.1.3.tgz
	https://registry.npmjs.org/@rolldown/binding-linux-x64-musl/-/binding-linux-x64-musl-1.1.3.tgz -> rolldown-binding-linux-x64-musl-1.1.3.tgz
	https://registry.npmjs.org/@rolldown/binding-openharmony-arm64/-/binding-openharmony-arm64-1.1.3.tgz -> rolldown-binding-openharmony-arm64-1.1.3.tgz
	https://registry.npmjs.org/@rolldown/binding-wasm32-wasi/-/binding-wasm32-wasi-1.1.3.tgz -> rolldown-binding-wasm32-wasi-1.1.3.tgz
	https://registry.npmjs.org/@rolldown/binding-win32-arm64-msvc/-/binding-win32-arm64-msvc-1.1.3.tgz -> rolldown-binding-win32-arm64-msvc-1.1.3.tgz
	https://registry.npmjs.org/@rolldown/binding-win32-x64-msvc/-/binding-win32-x64-msvc-1.1.3.tgz -> rolldown-binding-win32-x64-msvc-1.1.3.tgz
	https://registry.npmjs.org/@rolldown/pluginutils/-/pluginutils-1.0.1.tgz -> rolldown-pluginutils-1.0.1.tgz
	https://registry.npmjs.org/run-applescript/-/run-applescript-7.1.0.tgz
	https://registry.npmjs.org/run-async/-/run-async-4.0.6.tgz
	https://registry.npmjs.org/run-parallel/-/run-parallel-1.2.0.tgz
	https://registry.npmjs.org/@rviscomi/capo.js/-/capo.js-2.1.0.tgz -> rviscomi-capo.js-2.1.0.tgz
	https://registry.npmjs.org/safe-array-concat/-/safe-array-concat-1.1.4.tgz
	https://registry.npmjs.org/safe-buffer/-/safe-buffer-5.1.2.tgz
	https://registry.npmjs.org/safe-push-apply/-/safe-push-apply-1.0.0.tgz
	https://registry.npmjs.org/safe-regex-test/-/safe-regex-test-1.1.0.tgz
	https://registry.npmjs.org/safer-buffer/-/safer-buffer-2.1.2.tgz
	https://registry.npmjs.org/sanitize-filename/-/sanitize-filename-1.6.4.tgz
	https://registry.npmjs.org/sax/-/sax-1.6.0.tgz
	https://registry.npmjs.org/scheduler/-/scheduler-0.27.0.tgz
	https://registry.npmjs.org/scslre/-/scslre-0.3.0.tgz
	https://registry.npmjs.org/@sec-ant/readable-stream/-/readable-stream-0.4.1.tgz -> sec-ant-readable-stream-0.4.1.tgz
	https://registry.npmjs.org/semifies/-/semifies-1.0.0.tgz
	https://registry.npmjs.org/semver/-/semver-5.7.2.tgz
	https://registry.npmjs.org/semver/-/semver-6.3.1.tgz
	https://registry.npmjs.org/semver/-/semver-7.7.4.tgz
	https://registry.npmjs.org/semver/-/semver-7.8.5.tgz
	https://registry.npmjs.org/semver-compare/-/semver-compare-1.0.0.tgz
	https://registry.npmjs.org/@sentry/browser/-/browser-10.60.0.tgz -> sentry-browser-10.60.0.tgz
	https://registry.npmjs.org/@sentry/browser-utils/-/browser-utils-10.60.0.tgz -> sentry-browser-utils-10.60.0.tgz
	https://registry.npmjs.org/@sentry/conventions/-/conventions-0.12.0.tgz -> sentry-conventions-0.12.0.tgz
	https://registry.npmjs.org/@sentry/core/-/core-10.60.0.tgz -> sentry-core-10.60.0.tgz
	https://registry.npmjs.org/@sentry/electron/-/electron-7.14.0.tgz -> sentry-electron-7.14.0.tgz
	https://registry.npmjs.org/@sentry/feedback/-/feedback-10.60.0.tgz -> sentry-feedback-10.60.0.tgz
	https://registry.npmjs.org/@sentry/node/-/node-10.60.0.tgz -> sentry-node-10.60.0.tgz
	https://registry.npmjs.org/@sentry/node-core/-/node-core-10.60.0.tgz -> sentry-node-core-10.60.0.tgz
	https://registry.npmjs.org/@sentry/opentelemetry/-/opentelemetry-10.60.0.tgz -> sentry-opentelemetry-10.60.0.tgz
	https://registry.npmjs.org/@sentry/replay/-/replay-10.60.0.tgz -> sentry-replay-10.60.0.tgz
	https://registry.npmjs.org/@sentry/replay-canvas/-/replay-canvas-10.60.0.tgz -> sentry-replay-canvas-10.60.0.tgz
	https://registry.npmjs.org/@sentry/server-utils/-/server-utils-10.60.0.tgz -> sentry-server-utils-10.60.0.tgz
	https://registry.npmjs.org/serialize-error/-/serialize-error-7.0.1.tgz
	https://registry.npmjs.org/set-function-length/-/set-function-length-1.2.2.tgz
	https://registry.npmjs.org/set-function-name/-/set-function-name-2.0.2.tgz
	https://registry.npmjs.org/set-proto/-/set-proto-1.0.0.tgz
	https://registry.npmjs.org/shebang-command/-/shebang-command-2.0.0.tgz
	https://registry.npmjs.org/shebang-regex/-/shebang-regex-3.0.0.tgz
	https://registry.npmjs.org/side-channel/-/side-channel-1.1.1.tgz
	https://registry.npmjs.org/side-channel-list/-/side-channel-list-1.0.1.tgz
	https://registry.npmjs.org/side-channel-map/-/side-channel-map-1.0.1.tgz
	https://registry.npmjs.org/side-channel-weakmap/-/side-channel-weakmap-1.0.2.tgz
	https://registry.npmjs.org/signal-exit/-/signal-exit-3.0.7.tgz
	https://registry.npmjs.org/signal-exit/-/signal-exit-4.1.0.tgz
	https://registry.npmjs.org/simple-update-notifier/-/simple-update-notifier-2.0.0.tgz
	https://registry.npmjs.org/@sindresorhus/base62/-/base62-1.0.0.tgz -> sindresorhus-base62-1.0.0.tgz
	https://registry.npmjs.org/@sindresorhus/is/-/is-4.6.0.tgz -> sindresorhus-is-4.6.0.tgz
	https://registry.npmjs.org/@sindresorhus/merge-streams/-/merge-streams-4.0.0.tgz -> sindresorhus-merge-streams-4.0.0.tgz
	https://registry.npmjs.org/@sindresorhus/tsconfig/-/tsconfig-8.1.0.tgz -> sindresorhus-tsconfig-8.1.0.tgz
	https://registry.npmjs.org/slash/-/slash-5.1.0.tgz
	https://registry.npmjs.org/slice-ansi/-/slice-ansi-4.0.0.tgz
	https://registry.npmjs.org/source-map/-/source-map-0.6.1.tgz
	https://registry.npmjs.org/source-map-js/-/source-map-js-1.2.1.tgz
	https://registry.npmjs.org/source-map-support/-/source-map-support-0.5.21.tgz
	https://registry.npmjs.org/spdx-exceptions/-/spdx-exceptions-2.5.0.tgz
	https://registry.npmjs.org/spdx-expression-parse/-/spdx-expression-parse-4.0.0.tgz
	https://registry.npmjs.org/spdx-license-ids/-/spdx-license-ids-3.0.23.tgz
	https://registry.npmjs.org/sprintf-js/-/sprintf-js-1.1.3.tgz
	https://registry.npmjs.org/stable-hash-x/-/stable-hash-x-0.2.0.tgz
	https://registry.npmjs.org/stat-mode/-/stat-mode-1.0.0.tgz
	https://registry.npmjs.org/stdin-discarder/-/stdin-discarder-0.3.2.tgz
	https://registry.npmjs.org/stop-iteration-iterator/-/stop-iteration-iterator-1.1.0.tgz
	https://registry.npmjs.org/string-width/-/string-width-4.2.3.tgz
	https://registry.npmjs.org/string-width/-/string-width-8.2.1.tgz
	https://registry.npmjs.org/string.prototype.trim/-/string.prototype.trim-1.2.11.tgz
	https://registry.npmjs.org/string.prototype.trimend/-/string.prototype.trimend-1.0.10.tgz
	https://registry.npmjs.org/string.prototype.trimstart/-/string.prototype.trimstart-1.0.8.tgz
	https://registry.npmjs.org/string_decoder/-/string_decoder-1.1.1.tgz
	https://registry.npmjs.org/strip-ansi/-/strip-ansi-6.0.1.tgz
	https://registry.npmjs.org/strip-ansi/-/strip-ansi-7.2.0.tgz
	https://registry.npmjs.org/strip-final-newline/-/strip-final-newline-4.0.0.tgz
	https://registry.npmjs.org/strip-indent/-/strip-indent-4.1.1.tgz
	https://registry.npmjs.org/strip-json-comments/-/strip-json-comments-3.1.1.tgz
	https://registry.npmjs.org/stylelint/-/stylelint-17.13.0.tgz
	https://registry.npmjs.org/stylelint-config-recommended/-/stylelint-config-recommended-18.0.0.tgz
	https://registry.npmjs.org/stylelint-config-standard/-/stylelint-config-standard-40.0.0.tgz
	https://registry.npmjs.org/@stylistic/eslint-plugin/-/eslint-plugin-5.10.0.tgz -> stylistic-eslint-plugin-5.10.0.tgz
	https://registry.npmjs.org/sumchecker/-/sumchecker-3.0.1.tgz
	https://registry.npmjs.org/supports-color/-/supports-color-10.2.2.tgz
	https://registry.npmjs.org/supports-color/-/supports-color-7.2.0.tgz
	https://registry.npmjs.org/supports-hyperlinks/-/supports-hyperlinks-4.5.0.tgz
	https://registry.npmjs.org/supports-preserve-symlinks-flag/-/supports-preserve-symlinks-flag-1.0.0.tgz
	https://registry.npmjs.org/svg-tags/-/svg-tags-1.0.0.tgz
	https://registry.npmjs.org/@swc/core/-/core-1.15.43.tgz -> swc-core-1.15.43.tgz
	https://registry.npmjs.org/@swc/core-darwin-arm64/-/core-darwin-arm64-1.15.43.tgz -> swc-core-darwin-arm64-1.15.43.tgz
	https://registry.npmjs.org/@swc/core-darwin-x64/-/core-darwin-x64-1.15.43.tgz -> swc-core-darwin-x64-1.15.43.tgz
	https://registry.npmjs.org/@swc/core-linux-arm-gnueabihf/-/core-linux-arm-gnueabihf-1.15.43.tgz -> swc-core-linux-arm-gnueabihf-1.15.43.tgz
	https://registry.npmjs.org/@swc/core-linux-arm64-gnu/-/core-linux-arm64-gnu-1.15.43.tgz -> swc-core-linux-arm64-gnu-1.15.43.tgz
	https://registry.npmjs.org/@swc/core-linux-arm64-musl/-/core-linux-arm64-musl-1.15.43.tgz -> swc-core-linux-arm64-musl-1.15.43.tgz
	https://registry.npmjs.org/@swc/core-linux-ppc64-gnu/-/core-linux-ppc64-gnu-1.15.43.tgz -> swc-core-linux-ppc64-gnu-1.15.43.tgz
	https://registry.npmjs.org/@swc/core-linux-s390x-gnu/-/core-linux-s390x-gnu-1.15.43.tgz -> swc-core-linux-s390x-gnu-1.15.43.tgz
	https://registry.npmjs.org/@swc/core-linux-x64-gnu/-/core-linux-x64-gnu-1.15.43.tgz -> swc-core-linux-x64-gnu-1.15.43.tgz
	https://registry.npmjs.org/@swc/core-linux-x64-musl/-/core-linux-x64-musl-1.15.43.tgz -> swc-core-linux-x64-musl-1.15.43.tgz
	https://registry.npmjs.org/@swc/core-win32-arm64-msvc/-/core-win32-arm64-msvc-1.15.43.tgz -> swc-core-win32-arm64-msvc-1.15.43.tgz
	https://registry.npmjs.org/@swc/core-win32-ia32-msvc/-/core-win32-ia32-msvc-1.15.43.tgz -> swc-core-win32-ia32-msvc-1.15.43.tgz
	https://registry.npmjs.org/@swc/core-win32-x64-msvc/-/core-win32-x64-msvc-1.15.43.tgz -> swc-core-win32-x64-msvc-1.15.43.tgz
	https://registry.npmjs.org/@swc/counter/-/counter-0.1.3.tgz -> swc-counter-0.1.3.tgz
	https://registry.npmjs.org/@swc/types/-/types-0.1.27.tgz -> swc-types-0.1.27.tgz
	https://registry.npmjs.org/synckit/-/synckit-0.11.13.tgz
	https://registry.npmjs.org/@szmarczak/http-timer/-/http-timer-4.0.6.tgz -> szmarczak-http-timer-4.0.6.tgz
	https://registry.npmjs.org/table/-/table-6.9.0.tgz
	https://registry.npmjs.org/tagged-tag/-/tagged-tag-1.0.0.tgz
	https://registry.npmjs.org/tapable/-/tapable-2.3.3.tgz
	https://registry.npmjs.org/tape/-/tape-5.10.2.tgz
	https://registry.npmjs.org/tar/-/tar-7.5.16.tgz
	https://registry.npmjs.org/temp/-/temp-0.9.4.tgz
	https://registry.npmjs.org/temp-file/-/temp-file-3.4.0.tgz
	https://registry.npmjs.org/tiny-async-pool/-/tiny-async-pool-1.3.0.tgz
	https://registry.npmjs.org/tiny-typed-emitter/-/tiny-typed-emitter-2.1.0.tgz
	https://registry.npmjs.org/tinyglobby/-/tinyglobby-0.2.17.tgz
	https://registry.npmjs.org/tmp/-/tmp-0.2.7.tgz
	https://registry.npmjs.org/tmp-promise/-/tmp-promise-3.0.3.tgz
	https://registry.npmjs.org/to-regex-range/-/to-regex-range-5.0.1.tgz
	https://registry.npmjs.org/to-valid-identifier/-/to-valid-identifier-1.0.0.tgz
	https://registry.npmjs.org/truncate-utf8-bytes/-/truncate-utf8-bytes-1.0.2.tgz
	https://registry.npmjs.org/ts-api-utils/-/ts-api-utils-2.5.0.tgz
	https://registry.npmjs.org/tslib/-/tslib-2.8.1.tgz
	https://registry.npmjs.org/@tybys/wasm-util/-/wasm-util-0.10.3.tgz -> tybys-wasm-util-0.10.3.tgz
	https://registry.npmjs.org/type-check/-/type-check-0.4.0.tgz
	https://registry.npmjs.org/type-fest/-/type-fest-0.13.1.tgz
	https://registry.npmjs.org/type-fest/-/type-fest-5.7.0.tgz
	https://registry.npmjs.org/typed-array-buffer/-/typed-array-buffer-1.0.3.tgz
	https://registry.npmjs.org/typed-array-byte-length/-/typed-array-byte-length-1.0.3.tgz
	https://registry.npmjs.org/typed-array-byte-offset/-/typed-array-byte-offset-1.0.4.tgz
	https://registry.npmjs.org/typed-array-length/-/typed-array-length-1.0.8.tgz
	https://registry.npmjs.org/@types/adm-zip/-/adm-zip-0.5.8.tgz -> types-adm-zip-0.5.8.tgz
	https://registry.npmjs.org/@types/auto-launch/-/auto-launch-5.0.5.tgz -> types-auto-launch-5.0.5.tgz
	https://registry.npmjs.org/@types/backoff/-/backoff-2.5.5.tgz -> types-backoff-2.5.5.tgz
	https://registry.npmjs.org/@types/cacheable-request/-/cacheable-request-6.0.3.tgz -> types-cacheable-request-6.0.3.tgz
	https://registry.npmjs.org/@types/css-tree/-/css-tree-2.3.11.tgz -> types-css-tree-2.3.11.tgz
	https://registry.npmjs.org/@types/debug/-/debug-4.1.13.tgz -> types-debug-4.1.13.tgz
	https://registry.npmjs.org/@types/eslint/-/eslint-9.6.1.tgz -> types-eslint-9.6.1.tgz
	https://registry.npmjs.org/@types/esrecurse/-/esrecurse-4.3.1.tgz -> types-esrecurse-4.3.1.tgz
	https://registry.npmjs.org/@types/estree/-/estree-1.0.9.tgz -> types-estree-1.0.9.tgz
	https://registry.npmjs.org/@types/fs-extra/-/fs-extra-9.0.13.tgz -> types-fs-extra-9.0.13.tgz
	https://registry.npmjs.org/@types/hast/-/hast-3.0.4.tgz -> types-hast-3.0.4.tgz
	https://registry.npmjs.org/@types/http-cache-semantics/-/http-cache-semantics-4.2.0.tgz -> types-http-cache-semantics-4.2.0.tgz
	https://registry.npmjs.org/@types/i18n/-/i18n-0.13.12.tgz -> types-i18n-0.13.12.tgz
	https://registry.npmjs.org/@types/json-schema/-/json-schema-7.0.15.tgz -> types-json-schema-7.0.15.tgz
	https://registry.npmjs.org/@types/katex/-/katex-0.16.8.tgz -> types-katex-0.16.8.tgz
	https://registry.npmjs.org/@types/keyv/-/keyv-3.1.4.tgz -> types-keyv-3.1.4.tgz
	https://registry.npmjs.org/@types/mdast/-/mdast-4.0.4.tgz -> types-mdast-4.0.4.tgz
	https://registry.npmjs.org/@types/minimalistic-assert/-/minimalistic-assert-1.0.3.tgz -> types-minimalistic-assert-1.0.3.tgz
	https://registry.npmjs.org/@types/ms/-/ms-2.1.0.tgz -> types-ms-2.1.0.tgz
	https://registry.npmjs.org/@types/node/-/node-24.13.2.tgz -> types-node-24.13.2.tgz
	https://registry.npmjs.org/@types/p-fifo/-/p-fifo-1.0.2.tgz -> types-p-fifo-1.0.2.tgz
	https://registry.npmjs.org/@types/react/-/react-19.2.17.tgz -> types-react-19.2.17.tgz
	https://registry.npmjs.org/@types/requestidlecallback/-/requestidlecallback-0.3.7.tgz -> types-requestidlecallback-0.3.7.tgz
	https://registry.npmjs.org/@types/responselike/-/responselike-1.0.3.tgz -> types-responselike-1.0.3.tgz
	https://registry.npmjs.org/@types/sarif/-/sarif-2.1.7.tgz -> types-sarif-2.1.7.tgz
	https://registry.npmjs.org/@types/semver/-/semver-7.7.1.tgz -> types-semver-7.7.1.tgz
	https://registry.npmjs.org/@types/tape/-/tape-5.8.1.tgz -> types-tape-5.8.1.tgz
	https://registry.npmjs.org/@types/unist/-/unist-3.0.3.tgz -> types-unist-3.0.3.tgz
	https://registry.npmjs.org/@types/yaireo__tagify/-/yaireo__tagify-4.27.0.tgz -> types-yaireo__tagify-4.27.0.tgz
	https://registry.npmjs.org/typescript/-/typescript-6.0.3.tgz
	https://registry.npmjs.org/typescript-eslint/-/typescript-eslint-8.62.0.tgz
	https://registry.npmjs.org/@typescript-eslint/eslint-plugin/-/eslint-plugin-8.62.0.tgz -> typescript-eslint-eslint-plugin-8.62.0.tgz
	https://registry.npmjs.org/@typescript-eslint/parser/-/parser-8.62.0.tgz -> typescript-eslint-parser-8.62.0.tgz
	https://registry.npmjs.org/@typescript-eslint/project-service/-/project-service-8.62.0.tgz -> typescript-eslint-project-service-8.62.0.tgz
	https://registry.npmjs.org/@typescript-eslint/scope-manager/-/scope-manager-8.62.0.tgz -> typescript-eslint-scope-manager-8.62.0.tgz
	https://registry.npmjs.org/@typescript-eslint/tsconfig-utils/-/tsconfig-utils-8.62.0.tgz -> typescript-eslint-tsconfig-utils-8.62.0.tgz
	https://registry.npmjs.org/@typescript-eslint/type-utils/-/type-utils-8.62.0.tgz -> typescript-eslint-type-utils-8.62.0.tgz
	https://registry.npmjs.org/@typescript-eslint/types/-/types-8.62.0.tgz -> typescript-eslint-types-8.62.0.tgz
	https://registry.npmjs.org/@typescript-eslint/typescript-estree/-/typescript-estree-8.62.0.tgz -> typescript-eslint-typescript-estree-8.62.0.tgz
	https://registry.npmjs.org/@typescript-eslint/utils/-/utils-8.62.0.tgz -> typescript-eslint-utils-8.62.0.tgz
	https://registry.npmjs.org/@typescript-eslint/visitor-keys/-/visitor-keys-8.62.0.tgz -> typescript-eslint-visitor-keys-8.62.0.tgz
	https://registry.npmjs.org/unbox-primitive/-/unbox-primitive-1.1.0.tgz
	https://registry.npmjs.org/undici/-/undici-6.27.0.tgz
	https://registry.npmjs.org/undici/-/undici-7.28.0.tgz
	https://registry.npmjs.org/undici-types/-/undici-types-7.18.2.tgz
	https://registry.npmjs.org/unicorn-magic/-/unicorn-magic-0.3.0.tgz
	https://registry.npmjs.org/unicorn-magic/-/unicorn-magic-0.4.0.tgz
	https://registry.npmjs.org/unist-util-is/-/unist-util-is-6.0.1.tgz
	https://registry.npmjs.org/unist-util-remove-position/-/unist-util-remove-position-5.0.0.tgz
	https://registry.npmjs.org/unist-util-stringify-position/-/unist-util-stringify-position-4.0.0.tgz
	https://registry.npmjs.org/unist-util-visit/-/unist-util-visit-5.1.0.tgz
	https://registry.npmjs.org/unist-util-visit-parents/-/unist-util-visit-parents-6.0.2.tgz
	https://registry.npmjs.org/universalify/-/universalify-0.1.2.tgz
	https://registry.npmjs.org/universalify/-/universalify-2.0.1.tgz
	https://registry.npmjs.org/unrs-resolver/-/unrs-resolver-1.12.2.tgz
	https://registry.npmjs.org/@unrs/resolver-binding-android-arm-eabi/-/resolver-binding-android-arm-eabi-1.12.2.tgz -> unrs-resolver-binding-android-arm-eabi-1.12.2.tgz
	https://registry.npmjs.org/@unrs/resolver-binding-android-arm64/-/resolver-binding-android-arm64-1.12.2.tgz -> unrs-resolver-binding-android-arm64-1.12.2.tgz
	https://registry.npmjs.org/@unrs/resolver-binding-darwin-arm64/-/resolver-binding-darwin-arm64-1.12.2.tgz -> unrs-resolver-binding-darwin-arm64-1.12.2.tgz
	https://registry.npmjs.org/@unrs/resolver-binding-darwin-x64/-/resolver-binding-darwin-x64-1.12.2.tgz -> unrs-resolver-binding-darwin-x64-1.12.2.tgz
	https://registry.npmjs.org/@unrs/resolver-binding-freebsd-x64/-/resolver-binding-freebsd-x64-1.12.2.tgz -> unrs-resolver-binding-freebsd-x64-1.12.2.tgz
	https://registry.npmjs.org/@unrs/resolver-binding-linux-arm-gnueabihf/-/resolver-binding-linux-arm-gnueabihf-1.12.2.tgz -> unrs-resolver-binding-linux-arm-gnueabihf-1.12.2.tgz
	https://registry.npmjs.org/@unrs/resolver-binding-linux-arm-musleabihf/-/resolver-binding-linux-arm-musleabihf-1.12.2.tgz -> unrs-resolver-binding-linux-arm-musleabihf-1.12.2.tgz
	https://registry.npmjs.org/@unrs/resolver-binding-linux-arm64-gnu/-/resolver-binding-linux-arm64-gnu-1.12.2.tgz -> unrs-resolver-binding-linux-arm64-gnu-1.12.2.tgz
	https://registry.npmjs.org/@unrs/resolver-binding-linux-arm64-musl/-/resolver-binding-linux-arm64-musl-1.12.2.tgz -> unrs-resolver-binding-linux-arm64-musl-1.12.2.tgz
	https://registry.npmjs.org/@unrs/resolver-binding-linux-loong64-gnu/-/resolver-binding-linux-loong64-gnu-1.12.2.tgz -> unrs-resolver-binding-linux-loong64-gnu-1.12.2.tgz
	https://registry.npmjs.org/@unrs/resolver-binding-linux-loong64-musl/-/resolver-binding-linux-loong64-musl-1.12.2.tgz -> unrs-resolver-binding-linux-loong64-musl-1.12.2.tgz
	https://registry.npmjs.org/@unrs/resolver-binding-linux-ppc64-gnu/-/resolver-binding-linux-ppc64-gnu-1.12.2.tgz -> unrs-resolver-binding-linux-ppc64-gnu-1.12.2.tgz
	https://registry.npmjs.org/@unrs/resolver-binding-linux-riscv64-gnu/-/resolver-binding-linux-riscv64-gnu-1.12.2.tgz -> unrs-resolver-binding-linux-riscv64-gnu-1.12.2.tgz
	https://registry.npmjs.org/@unrs/resolver-binding-linux-riscv64-musl/-/resolver-binding-linux-riscv64-musl-1.12.2.tgz -> unrs-resolver-binding-linux-riscv64-musl-1.12.2.tgz
	https://registry.npmjs.org/@unrs/resolver-binding-linux-s390x-gnu/-/resolver-binding-linux-s390x-gnu-1.12.2.tgz -> unrs-resolver-binding-linux-s390x-gnu-1.12.2.tgz
	https://registry.npmjs.org/@unrs/resolver-binding-linux-x64-gnu/-/resolver-binding-linux-x64-gnu-1.12.2.tgz -> unrs-resolver-binding-linux-x64-gnu-1.12.2.tgz
	https://registry.npmjs.org/@unrs/resolver-binding-linux-x64-musl/-/resolver-binding-linux-x64-musl-1.12.2.tgz -> unrs-resolver-binding-linux-x64-musl-1.12.2.tgz
	https://registry.npmjs.org/@unrs/resolver-binding-openharmony-arm64/-/resolver-binding-openharmony-arm64-1.12.2.tgz -> unrs-resolver-binding-openharmony-arm64-1.12.2.tgz
	https://registry.npmjs.org/@unrs/resolver-binding-wasm32-wasi/-/resolver-binding-wasm32-wasi-1.12.2.tgz -> unrs-resolver-binding-wasm32-wasi-1.12.2.tgz
	https://registry.npmjs.org/@unrs/resolver-binding-win32-arm64-msvc/-/resolver-binding-win32-arm64-msvc-1.12.2.tgz -> unrs-resolver-binding-win32-arm64-msvc-1.12.2.tgz
	https://registry.npmjs.org/@unrs/resolver-binding-win32-ia32-msvc/-/resolver-binding-win32-ia32-msvc-1.12.2.tgz -> unrs-resolver-binding-win32-ia32-msvc-1.12.2.tgz
	https://registry.npmjs.org/@unrs/resolver-binding-win32-x64-msvc/-/resolver-binding-win32-x64-msvc-1.12.2.tgz -> unrs-resolver-binding-win32-x64-msvc-1.12.2.tgz
	https://registry.npmjs.org/untildify/-/untildify-3.0.3.tgz
	https://registry.npmjs.org/unzipper/-/unzipper-0.12.5.tgz
	https://registry.npmjs.org/update-browserslist-db/-/update-browserslist-db-1.2.3.tgz
	https://registry.npmjs.org/uri-js/-/uri-js-4.4.1.tgz
	https://registry.npmjs.org/use-sync-external-store/-/use-sync-external-store-1.6.0.tgz
	https://registry.npmjs.org/utf8-byte-length/-/utf8-byte-length-1.0.5.tgz
	https://registry.npmjs.org/util-deprecate/-/util-deprecate-1.0.2.tgz
	https://registry.npmjs.org/uuid/-/uuid-8.3.2.tgz
	https://registry.npmjs.org/vite/-/vite-8.1.0.tgz
	https://registry.npmjs.org/void-elements/-/void-elements-3.1.0.tgz
	https://registry.npmjs.org/vscode-css-languageservice/-/vscode-css-languageservice-6.3.10.tgz
	https://registry.npmjs.org/@vscode/l10n/-/l10n-0.0.18.tgz -> vscode-l10n-0.0.18.tgz
	https://registry.npmjs.org/vscode-languageserver-textdocument/-/vscode-languageserver-textdocument-1.0.12.tgz
	https://registry.npmjs.org/vscode-languageserver-types/-/vscode-languageserver-types-3.17.5.tgz
	https://registry.npmjs.org/vscode-uri/-/vscode-uri-3.1.0.tgz
	https://registry.npmjs.org/webcrypto-core/-/webcrypto-core-1.9.2.tgz
	https://registry.npmjs.org/which/-/which-1.3.1.tgz
	https://registry.npmjs.org/which/-/which-2.0.2.tgz
	https://registry.npmjs.org/which/-/which-5.0.0.tgz
	https://registry.npmjs.org/which/-/which-6.0.1.tgz
	https://registry.npmjs.org/which-boxed-primitive/-/which-boxed-primitive-1.1.1.tgz
	https://registry.npmjs.org/which-builtin-type/-/which-builtin-type-1.2.1.tgz
	https://registry.npmjs.org/which-collection/-/which-collection-1.0.2.tgz
	https://registry.npmjs.org/which-typed-array/-/which-typed-array-1.1.22.tgz
	https://registry.npmjs.org/winreg/-/winreg-1.2.4.tgz
	https://registry.npmjs.org/word-wrap/-/word-wrap-1.2.5.tgz
	https://registry.npmjs.org/wrap-ansi/-/wrap-ansi-7.0.0.tgz
	https://registry.npmjs.org/wrappy/-/wrappy-1.0.2.tgz
	https://registry.npmjs.org/write-file-atomic/-/write-file-atomic-7.0.1.tgz
	https://registry.npmjs.org/wsl-utils/-/wsl-utils-0.3.1.tgz
	https://registry.npmjs.org/xml/-/xml-1.0.1.tgz
	https://registry.npmjs.org/xmlbuilder/-/xmlbuilder-15.1.1.tgz
	https://registry.npmjs.org/@xmldom/xmldom/-/xmldom-0.8.13.tgz -> xmldom-xmldom-0.8.13.tgz
	https://registry.npmjs.org/xo/-/xo-3.0.2.tgz
	https://registry.npmjs.org/y18n/-/y18n-5.0.8.tgz
	https://registry.npmjs.org/@yaireo/tagify/-/tagify-4.37.1.tgz -> yaireo-tagify-4.37.1.tgz
	https://registry.npmjs.org/yallist/-/yallist-3.1.1.tgz
	https://registry.npmjs.org/yallist/-/yallist-4.0.0.tgz
	https://registry.npmjs.org/yallist/-/yallist-5.0.0.tgz
	https://registry.npmjs.org/yaml/-/yaml-2.9.0.tgz
	https://registry.npmjs.org/yargs/-/yargs-17.7.3.tgz
	https://registry.npmjs.org/yargs-parser/-/yargs-parser-21.1.1.tgz
	https://registry.npmjs.org/yocto-queue/-/yocto-queue-0.1.0.tgz
	https://registry.npmjs.org/yoctocolors/-/yoctocolors-2.1.2.tgz
	https://registry.npmjs.org/zod/-/zod-4.4.3.tgz
	https://registry.npmjs.org/zwitch/-/zwitch-2.0.4.tgz
"
SRC_URI="
	https://github.com/zulip/zulip-desktop/archive/refs/tags/v${PV}.tar.gz
		-> ${P}.tar.gz
	${PNPM_TARBALLS}
	https://registry.npmjs.org/pnpm/-/pnpm-${PNPM_PV}.tgz
"

S="${WORKDIR}/${P}"

# Upstream Zulip Desktop is Apache-2.0. The bundled npm dependencies carry their
# own (upstream-compatible) licenses; we take the head project's license and
# don't enumerate the vendored tree -- that's upstream's concern, not ours.
LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64"
# debug drives electron-is-dev: without it the wrapper pins ELECTRON_IS_DEV=0 so the
# unpackaged from-source app runs as a release rather than dev mode; with it, dev
# mode is restored. (Window loading keys off app.isPackaged, not this, so pinning
# it off only trims dev extras -- it can't break the renderer.)
IUSE="debug"

# System Electron 42 supplies the runtime. gatemaker + uuid are the only
# externalized node deps; everything else is bundled into out/ by electron-vite.
RDEPEND="dev-util/electron-bin:${ELECTRON_SLOT}"
# node runs the vendored pnpm + electron-vite; python runs the lock-rewrite
# helper (python-any-r1). pnpm/electron are never fetched in-sandbox -- deps are
# pre-fetched distfiles and Electron is a system dep, so no network is needed.
BDEPEND="
	net-libs/nodejs
	${PYTHON_DEPS}
"

pkg_setup() {
	python-any-r1_pkg_setup
}

src_unpack() {
	# Only the upstream source and the pnpm CLI are unpacked; the pnpm dependency
	# tarballs stay in DISTDIR and are consumed by `pnpm install` in src_prepare.
	unpack "${P}.tar.gz"
	unpack "pnpm-${PNPM_PV}.tgz"
}

src_prepare() {
	default

	# Assemble node_modules offline from the per-dependency SRC_URI tarballs:
	# rewrite every pnpm-lock resolution to point at its local distfile, then let
	# the vendored pnpm install from those with no network.
	#   --frozen-lockfile  install exactly the committed lockfile (no re-resolve)
	#   --trust-lockfile   skip pnpm's supply-chain re-check, which rejects the
	#                      file:// tarball resolutions and would otherwise need
	#                      the network for minimumReleaseAge
	#   --offline          turn any un-rewritten dep into an error, not a fetch
	#   --node-linker=hoisted  flat, symlink-free node_modules so src_install can
	#                      copy real dirs (gatemaker/uuid)
	#   --ignore-scripts   skip the postinstall (electron-builder install-app-deps)
	#                      and the electron package's binary download; patches are
	#                      not scripts and still apply
	# The source ships pnpm's patchedDependencies (gatemaker, i18n) under patches/,
	# applied here automatically.
	"${PYTHON}" "${FILESDIR}"/pnpm-vendor-lock.py pnpm-lock.yaml "${DISTDIR}" || die
	local -x HOME="${T}"
	local -x npm_config_update_notifier="false"
	node "${WORKDIR}/package/bin/pnpm.cjs" install \
		--frozen-lockfile --trust-lockfile --offline \
		--node-linker=hoisted --ignore-scripts \
		--store-dir "${T}/pnpm-store" || die "pnpm install failed"
}

src_compile() {
	# Bundle main/preload/renderer into out/. Fully offline: no install-electron,
	# no network, no Electron binary needed at build time.
	local -x HOME="${T}"
	node_modules/.bin/electron-vite build || die "electron-vite build failed"
}

src_install() {
	local dest="/usr/lib/${PN}"
	insinto "${dest}"
	doins package.json
	doins -r out
	# Ship only the runtime node deps under node_modules/ so node resolves them:
	# gatemaker is externalized and pulls uuid. (@electron/remote is bundled into
	# out/; fs-xattr is darwin-only, unused here.)
	insinto "${dest}/node_modules"
	doins -r node_modules/gatemaker
	doins -r node_modules/uuid

	# Launch under system Electron 42; electron reads package.json -> out/main.
	# ELECTRON_IS_DEV=0 unless USE=debug: the app is unpackaged (app.isPackaged is
	# false), which electron-is-dev otherwise reads as dev mode.
	make_wrapper "${PN}" "env ELECTRON_IS_DEV=$(usex debug 1 0) electron-${ELECTRON_SLOT} ${dest}"

	newicon -s 512 build/zulip.png "${PN}.png"
	# StartupWMClass must equal the app_id Electron emits so GNOME/Xfce tie the
	# running window (and grouped task-list button) to this .desktop for its icon
	# and name. Electron has no package.json "desktopName" here, so the app_id
	# falls back to productName "Zulip" -> "zulip"; revisit if that changes.
	make_desktop_entry "${PN}" "Zulip" "${PN}" "Network;InstantMessaging;Chat;" \
		"StartupWMClass=zulip"
}
