# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

ELECTRON_SLOT=43
PYTHON_COMPAT=( python3_{11..15} )

inherit desktop python-any-r1 wrapper xdg

DESCRIPTION="Gmail desktop client (from source, system Electron)"
HOMEPAGE="https://meru.so/ https://github.com/zoidsh/meru"
# Upstream TypeScript/JS source, plus every bun dependency fetched individually.
# src_prepare materializes node_modules straight from these tarballs -- bun's
# lockfile keys are already node_modules paths, so no package manager runs.
# scripts/meru-bun.py regenerates the block below on each bump.
# (full write-up: plans/2026-07-24-meru-source-ebuild-design.md)
BUN_TARBALLS="
	https://registry.npmjs.org/7zip-bin/-/7zip-bin-5.2.0.tgz
	https://registry.npmjs.org/@alloc/quick-lru/-/quick-lru-5.2.0.tgz
		-> alloc-quick-lru-5.2.0.tgz
	https://registry.npmjs.org/@babel/code-frame/-/code-frame-7.29.0.tgz
		-> babel-code-frame-7.29.0.tgz
	https://registry.npmjs.org/@babel/compat-data/-/compat-data-7.29.0.tgz
		-> babel-compat-data-7.29.0.tgz
	https://registry.npmjs.org/@babel/core/-/core-7.29.0.tgz
		-> babel-core-7.29.0.tgz
	https://registry.npmjs.org/@babel/generator/-/generator-7.29.1.tgz
		-> babel-generator-7.29.1.tgz
	https://registry.npmjs.org/@babel/helper-annotate-as-pure/-/helper-annotate-as-pure-7.27.3.tgz
		-> babel-helper-annotate-as-pure-7.27.3.tgz
	https://registry.npmjs.org/@babel/helper-compilation-targets/-/helper-compilation-targets-7.28.6.tgz
		-> babel-helper-compilation-targets-7.28.6.tgz
	https://registry.npmjs.org/@babel/helper-create-class-features-plugin/-/helper-create-class-features-plugin-7.28.6.tgz
		-> babel-helper-create-class-features-plugin-7.28.6.tgz
	https://registry.npmjs.org/@babel/helper-globals/-/helper-globals-7.28.0.tgz
		-> babel-helper-globals-7.28.0.tgz
	https://registry.npmjs.org/@babel/helper-member-expression-to-functions/-/helper-member-expression-to-functions-7.28.5.tgz
		-> babel-helper-member-expression-to-functions-7.28.5.tgz
	https://registry.npmjs.org/@babel/helper-module-imports/-/helper-module-imports-7.28.6.tgz
		-> babel-helper-module-imports-7.28.6.tgz
	https://registry.npmjs.org/@babel/helper-module-transforms/-/helper-module-transforms-7.28.6.tgz
		-> babel-helper-module-transforms-7.28.6.tgz
	https://registry.npmjs.org/@babel/helper-optimise-call-expression/-/helper-optimise-call-expression-7.27.1.tgz
		-> babel-helper-optimise-call-expression-7.27.1.tgz
	https://registry.npmjs.org/@babel/helper-plugin-utils/-/helper-plugin-utils-7.28.6.tgz
		-> babel-helper-plugin-utils-7.28.6.tgz
	https://registry.npmjs.org/@babel/helper-replace-supers/-/helper-replace-supers-7.28.6.tgz
		-> babel-helper-replace-supers-7.28.6.tgz
	https://registry.npmjs.org/@babel/helper-skip-transparent-expression-wrappers/-/helper-skip-transparent-expression-wrappers-7.27.1.tgz
		-> babel-helper-skip-transparent-expression-wrappers-7.27.1.tgz
	https://registry.npmjs.org/@babel/helper-string-parser/-/helper-string-parser-7.27.1.tgz
		-> babel-helper-string-parser-7.27.1.tgz
	https://registry.npmjs.org/@babel/helper-validator-identifier/-/helper-validator-identifier-7.28.5.tgz
		-> babel-helper-validator-identifier-7.28.5.tgz
	https://registry.npmjs.org/@babel/helper-validator-option/-/helper-validator-option-7.27.1.tgz
		-> babel-helper-validator-option-7.27.1.tgz
	https://registry.npmjs.org/@babel/helpers/-/helpers-7.29.2.tgz
		-> babel-helpers-7.29.2.tgz
	https://registry.npmjs.org/@babel/parser/-/parser-7.29.2.tgz
		-> babel-parser-7.29.2.tgz
	https://registry.npmjs.org/@babel/plugin-syntax-jsx/-/plugin-syntax-jsx-7.28.6.tgz
		-> babel-plugin-syntax-jsx-7.28.6.tgz
	https://registry.npmjs.org/@babel/plugin-syntax-typescript/-/plugin-syntax-typescript-7.28.6.tgz
		-> babel-plugin-syntax-typescript-7.28.6.tgz
	https://registry.npmjs.org/@babel/plugin-transform-modules-commonjs/-/plugin-transform-modules-commonjs-7.28.6.tgz
		-> babel-plugin-transform-modules-commonjs-7.28.6.tgz
	https://registry.npmjs.org/@babel/plugin-transform-typescript/-/plugin-transform-typescript-7.28.6.tgz
		-> babel-plugin-transform-typescript-7.28.6.tgz
	https://registry.npmjs.org/@babel/preset-typescript/-/preset-typescript-7.28.5.tgz
		-> babel-preset-typescript-7.28.5.tgz
	https://registry.npmjs.org/@babel/runtime/-/runtime-7.29.2.tgz
		-> babel-runtime-7.29.2.tgz
	https://registry.npmjs.org/@babel/template/-/template-7.28.6.tgz
		-> babel-template-7.28.6.tgz
	https://registry.npmjs.org/@babel/traverse/-/traverse-7.29.0.tgz
		-> babel-traverse-7.29.0.tgz
	https://registry.npmjs.org/@babel/types/-/types-7.29.0.tgz
		-> babel-types-7.29.0.tgz
	https://registry.npmjs.org/@base-ui/react/-/react-1.4.0.tgz
		-> base-ui-react-1.4.0.tgz
	https://registry.npmjs.org/@base-ui/utils/-/utils-0.2.7.tgz
		-> base-ui-utils-0.2.7.tgz
	https://registry.npmjs.org/@date-fns/tz/-/tz-1.4.1.tgz
		-> date-fns-tz-1.4.1.tgz
	https://registry.npmjs.org/@develar/schema-utils/-/schema-utils-2.6.5.tgz
		-> develar-schema-utils-2.6.5.tgz
	https://registry.npmjs.org/@dnd-kit/abstract/-/abstract-0.5.0.tgz
		-> dnd-kit-abstract-0.5.0.tgz
	https://registry.npmjs.org/@dnd-kit/collision/-/collision-0.5.0.tgz
		-> dnd-kit-collision-0.5.0.tgz
	https://registry.npmjs.org/@dnd-kit/dom/-/dom-0.5.0.tgz
		-> dnd-kit-dom-0.5.0.tgz
	https://registry.npmjs.org/@dnd-kit/geometry/-/geometry-0.5.0.tgz
		-> dnd-kit-geometry-0.5.0.tgz
	https://registry.npmjs.org/@dnd-kit/helpers/-/helpers-0.5.0.tgz
		-> dnd-kit-helpers-0.5.0.tgz
	https://registry.npmjs.org/@dnd-kit/react/-/react-0.5.0.tgz
		-> dnd-kit-react-0.5.0.tgz
	https://registry.npmjs.org/@dnd-kit/state/-/state-0.5.0.tgz
		-> dnd-kit-state-0.5.0.tgz
	https://registry.npmjs.org/@dotenvx/dotenvx/-/dotenvx-1.57.1.tgz
		-> dotenvx-dotenvx-1.57.1.tgz
	https://registry.npmjs.org/@ecies/ciphers/-/ciphers-0.2.5.tgz
		-> ecies-ciphers-0.2.5.tgz
	https://registry.npmjs.org/@electron-internal/extract-zip/-/extract-zip-1.0.3.tgz
		-> electron-internal-extract-zip-1.0.3.tgz
	https://registry.npmjs.org/@electron-toolkit/preload/-/preload-3.0.2.tgz
		-> electron-toolkit-preload-3.0.2.tgz
	https://registry.npmjs.org/@electron-toolkit/typed-ipc/-/typed-ipc-1.0.2.tgz
		-> electron-toolkit-typed-ipc-1.0.2.tgz
	https://registry.npmjs.org/@electron-toolkit/utils/-/utils-4.0.0.tgz
		-> electron-toolkit-utils-4.0.0.tgz
	https://registry.npmjs.org/@electron/asar/-/asar-3.2.18.tgz
		-> electron-asar-3.2.18.tgz
	https://registry.npmjs.org/@electron/asar/-/asar-3.4.1.tgz
		-> electron-asar-3.4.1.tgz
	https://registry.npmjs.org/@electron/fuses/-/fuses-1.8.0.tgz
		-> electron-fuses-1.8.0.tgz
	https://registry.npmjs.org/@electron/get/-/get-3.1.0.tgz
		-> electron-get-3.1.0.tgz
	https://registry.npmjs.org/@electron/get/-/get-5.0.0.tgz
		-> electron-get-5.0.0.tgz
	https://registry.npmjs.org/@electron/notarize/-/notarize-2.5.0.tgz
		-> electron-notarize-2.5.0.tgz
	https://registry.npmjs.org/@electron/osx-sign/-/osx-sign-1.3.1.tgz
		-> electron-osx-sign-1.3.1.tgz
	https://registry.npmjs.org/@electron/osx-sign/-/osx-sign-1.3.3.tgz
		-> electron-osx-sign-1.3.3.tgz
	https://registry.npmjs.org/@electron/rebuild/-/rebuild-3.7.0.tgz
		-> electron-rebuild-3.7.0.tgz
	https://registry.npmjs.org/@electron/rebuild/-/rebuild-4.0.4.tgz
		-> electron-rebuild-4.0.4.tgz
	https://registry.npmjs.org/@electron/universal/-/universal-2.0.1.tgz
		-> electron-universal-2.0.1.tgz
	https://registry.npmjs.org/@electron/universal/-/universal-2.0.3.tgz
		-> electron-universal-2.0.3.tgz
	https://registry.npmjs.org/@electron/windows-sign/-/windows-sign-1.2.2.tgz
		-> electron-windows-sign-1.2.2.tgz
	https://registry.npmjs.org/@emnapi/core/-/core-1.8.1.tgz
		-> emnapi-core-1.8.1.tgz
	https://registry.npmjs.org/@emnapi/runtime/-/runtime-1.8.1.tgz
		-> emnapi-runtime-1.8.1.tgz
	https://registry.npmjs.org/@emnapi/wasi-threads/-/wasi-threads-1.1.0.tgz
		-> emnapi-wasi-threads-1.1.0.tgz
	https://registry.npmjs.org/@esbuild/linux-x64/-/linux-x64-0.27.4.tgz
		-> esbuild-linux-x64-0.27.4.tgz
	https://registry.npmjs.org/@floating-ui/core/-/core-1.7.5.tgz
		-> floating-ui-core-1.7.5.tgz
	https://registry.npmjs.org/@floating-ui/dom/-/dom-1.7.6.tgz
		-> floating-ui-dom-1.7.6.tgz
	https://registry.npmjs.org/@floating-ui/react-dom/-/react-dom-2.1.8.tgz
		-> floating-ui-react-dom-2.1.8.tgz
	https://registry.npmjs.org/@floating-ui/utils/-/utils-0.2.11.tgz
		-> floating-ui-utils-0.2.11.tgz
	https://registry.npmjs.org/@fontsource-variable/inter/-/inter-5.2.6.tgz
		-> fontsource-variable-inter-5.2.6.tgz
	https://registry.npmjs.org/@gar/promisify/-/promisify-1.1.3.tgz
		-> gar-promisify-1.1.3.tgz
	https://registry.npmjs.org/@hono/node-server/-/node-server-1.19.11.tgz
		-> hono-node-server-1.19.11.tgz
	https://registry.npmjs.org/@inquirer/ansi/-/ansi-1.0.2.tgz
		-> inquirer-ansi-1.0.2.tgz
	https://registry.npmjs.org/@inquirer/confirm/-/confirm-5.1.21.tgz
		-> inquirer-confirm-5.1.21.tgz
	https://registry.npmjs.org/@inquirer/core/-/core-10.3.2.tgz
		-> inquirer-core-10.3.2.tgz
	https://registry.npmjs.org/@inquirer/figures/-/figures-1.0.15.tgz
		-> inquirer-figures-1.0.15.tgz
	https://registry.npmjs.org/@inquirer/type/-/type-3.0.10.tgz
		-> inquirer-type-3.0.10.tgz
	https://registry.npmjs.org/@isaacs/balanced-match/-/balanced-match-4.0.1.tgz
		-> isaacs-balanced-match-4.0.1.tgz
	https://registry.npmjs.org/@isaacs/brace-expansion/-/brace-expansion-5.0.0.tgz
		-> isaacs-brace-expansion-5.0.0.tgz
	https://registry.npmjs.org/@isaacs/cliui/-/cliui-8.0.2.tgz
		-> isaacs-cliui-8.0.2.tgz
	https://registry.npmjs.org/@isaacs/fs-minipass/-/fs-minipass-4.0.1.tgz
		-> isaacs-fs-minipass-4.0.1.tgz
	https://registry.npmjs.org/@jridgewell/gen-mapping/-/gen-mapping-0.3.12.tgz
		-> jridgewell-gen-mapping-0.3.12.tgz
	https://registry.npmjs.org/@jridgewell/remapping/-/remapping-2.3.5.tgz
		-> jridgewell-remapping-2.3.5.tgz
	https://registry.npmjs.org/@jridgewell/resolve-uri/-/resolve-uri-3.1.2.tgz
		-> jridgewell-resolve-uri-3.1.2.tgz
	https://registry.npmjs.org/@jridgewell/sourcemap-codec/-/sourcemap-codec-1.5.4.tgz
		-> jridgewell-sourcemap-codec-1.5.4.tgz
	https://registry.npmjs.org/@jridgewell/sourcemap-codec/-/sourcemap-codec-1.5.5.tgz
		-> jridgewell-sourcemap-codec-1.5.5.tgz
	https://registry.npmjs.org/@jridgewell/trace-mapping/-/trace-mapping-0.3.29.tgz
		-> jridgewell-trace-mapping-0.3.29.tgz
	https://registry.npmjs.org/@leichtgewicht/ip-codec/-/ip-codec-2.0.5.tgz
		-> leichtgewicht-ip-codec-2.0.5.tgz
	https://registry.npmjs.org/@malept/cross-spawn-promise/-/cross-spawn-promise-2.0.0.tgz
		-> malept-cross-spawn-promise-2.0.0.tgz
	https://registry.npmjs.org/@malept/flatpak-bundler/-/flatpak-bundler-0.4.0.tgz
		-> malept-flatpak-bundler-0.4.0.tgz
	https://registry.npmjs.org/@modelcontextprotocol/sdk/-/sdk-1.27.1.tgz
		-> modelcontextprotocol-sdk-1.27.1.tgz
	https://registry.npmjs.org/@mswjs/interceptors/-/interceptors-0.41.3.tgz
		-> mswjs-interceptors-0.41.3.tgz
	https://registry.npmjs.org/@napi-rs/wasm-runtime/-/wasm-runtime-1.1.1.tgz
		-> napi-rs-wasm-runtime-1.1.1.tgz
	https://registry.npmjs.org/@noble/ciphers/-/ciphers-1.3.0.tgz
		-> noble-ciphers-1.3.0.tgz
	https://registry.npmjs.org/@noble/curves/-/curves-1.9.7.tgz
		-> noble-curves-1.9.7.tgz
	https://registry.npmjs.org/@noble/hashes/-/hashes-1.4.0.tgz
		-> noble-hashes-1.4.0.tgz
	https://registry.npmjs.org/@noble/hashes/-/hashes-1.8.0.tgz
		-> noble-hashes-1.8.0.tgz
	https://registry.npmjs.org/@noble/hashes/-/hashes-2.2.0.tgz
		-> noble-hashes-2.2.0.tgz
	https://registry.npmjs.org/@nodelib/fs.scandir/-/fs.scandir-2.1.5.tgz
		-> nodelib-fs.scandir-2.1.5.tgz
	https://registry.npmjs.org/@nodelib/fs.stat/-/fs.stat-2.0.5.tgz
		-> nodelib-fs.stat-2.0.5.tgz
	https://registry.npmjs.org/@nodelib/fs.walk/-/fs.walk-1.2.8.tgz
		-> nodelib-fs.walk-1.2.8.tgz
	https://registry.npmjs.org/@npmcli/fs/-/fs-2.1.2.tgz
		-> npmcli-fs-2.1.2.tgz
	https://registry.npmjs.org/@npmcli/move-file/-/move-file-2.0.1.tgz
		-> npmcli-move-file-2.0.1.tgz
	https://registry.npmjs.org/@open-draft/deferred-promise/-/deferred-promise-2.2.0.tgz
		-> open-draft-deferred-promise-2.2.0.tgz
	https://registry.npmjs.org/@open-draft/logger/-/logger-0.3.0.tgz
		-> open-draft-logger-0.3.0.tgz
	https://registry.npmjs.org/@open-draft/until/-/until-2.1.0.tgz
		-> open-draft-until-2.1.0.tgz
	https://registry.npmjs.org/@orpc/client/-/client-1.13.6.tgz
		-> orpc-client-1.13.6.tgz
	https://registry.npmjs.org/@orpc/contract/-/contract-1.13.6.tgz
		-> orpc-contract-1.13.6.tgz
	https://registry.npmjs.org/@orpc/shared/-/shared-1.13.6.tgz
		-> orpc-shared-1.13.6.tgz
	https://registry.npmjs.org/@orpc/standard-server/-/standard-server-1.13.6.tgz
		-> orpc-standard-server-1.13.6.tgz
	https://registry.npmjs.org/@orpc/standard-server-fetch/-/standard-server-fetch-1.13.6.tgz
		-> orpc-standard-server-fetch-1.13.6.tgz
	https://registry.npmjs.org/@orpc/standard-server-peer/-/standard-server-peer-1.13.6.tgz
		-> orpc-standard-server-peer-1.13.6.tgz
	https://registry.npmjs.org/@oxc-project/types/-/types-0.120.0.tgz
		-> oxc-project-types-0.120.0.tgz
	https://registry.npmjs.org/@oxfmt/binding-linux-x64-gnu/-/binding-linux-x64-gnu-0.57.0.tgz
		-> oxfmt-binding-linux-x64-gnu-0.57.0.tgz
	https://registry.npmjs.org/@oxfmt/binding-linux-x64-musl/-/binding-linux-x64-musl-0.57.0.tgz
		-> oxfmt-binding-linux-x64-musl-0.57.0.tgz
	https://registry.npmjs.org/@oxlint/binding-linux-x64-gnu/-/binding-linux-x64-gnu-1.72.0.tgz
		-> oxlint-binding-linux-x64-gnu-1.72.0.tgz
	https://registry.npmjs.org/@oxlint/binding-linux-x64-musl/-/binding-linux-x64-musl-1.72.0.tgz
		-> oxlint-binding-linux-x64-musl-1.72.0.tgz
	https://registry.npmjs.org/@peculiar/asn1-schema/-/asn1-schema-2.7.0.tgz
		-> peculiar-asn1-schema-2.7.0.tgz
	https://registry.npmjs.org/@peculiar/json-schema/-/json-schema-1.1.12.tgz
		-> peculiar-json-schema-1.1.12.tgz
	https://registry.npmjs.org/@peculiar/utils/-/utils-2.0.3.tgz
		-> peculiar-utils-2.0.3.tgz
	https://registry.npmjs.org/@peculiar/webcrypto/-/webcrypto-1.7.1.tgz
		-> peculiar-webcrypto-1.7.1.tgz
	https://registry.npmjs.org/@pkgjs/parseargs/-/parseargs-0.11.0.tgz
		-> pkgjs-parseargs-0.11.0.tgz
	https://registry.npmjs.org/@preact/signals-core/-/signals-core-1.14.3.tgz
		-> preact-signals-core-1.14.3.tgz
	https://registry.npmjs.org/@rolldown/binding-linux-x64-gnu/-/binding-linux-x64-gnu-1.0.0-rc.10.tgz
		-> rolldown-binding-linux-x64-gnu-1.0.0-rc.10.tgz
	https://registry.npmjs.org/@rolldown/binding-linux-x64-musl/-/binding-linux-x64-musl-1.0.0-rc.10.tgz
		-> rolldown-binding-linux-x64-musl-1.0.0-rc.10.tgz
	https://registry.npmjs.org/@rolldown/pluginutils/-/pluginutils-1.0.0-rc.10.tgz
		-> rolldown-pluginutils-1.0.0-rc.10.tgz
	https://registry.npmjs.org/@rolldown/pluginutils/-/pluginutils-1.0.0-rc.7.tgz
		-> rolldown-pluginutils-1.0.0-rc.7.tgz
	https://registry.npmjs.org/@rollup/rollup-linux-x64-gnu/-/rollup-linux-x64-gnu-4.46.2.tgz
		-> rollup-rollup-linux-x64-gnu-4.46.2.tgz
	https://registry.npmjs.org/@rollup/rollup-linux-x64-musl/-/rollup-linux-x64-musl-4.46.2.tgz
		-> rollup-rollup-linux-x64-musl-4.46.2.tgz
	https://registry.npmjs.org/@sec-ant/readable-stream/-/readable-stream-0.4.1.tgz
		-> sec-ant-readable-stream-0.4.1.tgz
	https://registry.npmjs.org/@sindresorhus/is/-/is-4.6.0.tgz
		-> sindresorhus-is-4.6.0.tgz
	https://registry.npmjs.org/@sindresorhus/is/-/is-5.6.0.tgz
		-> sindresorhus-is-5.6.0.tgz
	https://registry.npmjs.org/@sindresorhus/merge-streams/-/merge-streams-4.0.0.tgz
		-> sindresorhus-merge-streams-4.0.0.tgz
	https://registry.npmjs.org/@standard-schema/spec/-/spec-1.1.0.tgz
		-> standard-schema-spec-1.1.0.tgz
	https://registry.npmjs.org/@szmarczak/http-timer/-/http-timer-4.0.6.tgz
		-> szmarczak-http-timer-4.0.6.tgz
	https://registry.npmjs.org/@szmarczak/http-timer/-/http-timer-5.0.1.tgz
		-> szmarczak-http-timer-5.0.1.tgz
	https://registry.npmjs.org/@tailwindcss/node/-/node-4.2.2.tgz
		-> tailwindcss-node-4.2.2.tgz
	https://registry.npmjs.org/@tailwindcss/oxide/-/oxide-4.2.2.tgz
		-> tailwindcss-oxide-4.2.2.tgz
	https://registry.npmjs.org/@tailwindcss/oxide-linux-x64-gnu/-/oxide-linux-x64-gnu-4.2.2.tgz
		-> tailwindcss-oxide-linux-x64-gnu-4.2.2.tgz
	https://registry.npmjs.org/@tailwindcss/oxide-linux-x64-musl/-/oxide-linux-x64-musl-4.2.2.tgz
		-> tailwindcss-oxide-linux-x64-musl-4.2.2.tgz
	https://registry.npmjs.org/@tailwindcss/postcss/-/postcss-4.2.2.tgz
		-> tailwindcss-postcss-4.2.2.tgz
	https://registry.npmjs.org/@tailwindcss/typography/-/typography-0.5.19.tgz
		-> tailwindcss-typography-0.5.19.tgz
	https://registry.npmjs.org/@tailwindcss/vite/-/vite-4.2.2.tgz
		-> tailwindcss-vite-4.2.2.tgz
	https://registry.npmjs.org/@tanstack/devtools-event-client/-/devtools-event-client-0.4.3.tgz
		-> tanstack-devtools-event-client-0.4.3.tgz
	https://registry.npmjs.org/@tanstack/form-core/-/form-core-1.28.5.tgz
		-> tanstack-form-core-1.28.5.tgz
	https://registry.npmjs.org/@tanstack/pacer-lite/-/pacer-lite-0.1.1.tgz
		-> tanstack-pacer-lite-0.1.1.tgz
	https://registry.npmjs.org/@tanstack/query-core/-/query-core-5.90.5.tgz
		-> tanstack-query-core-5.90.5.tgz
	https://registry.npmjs.org/@tanstack/react-form/-/react-form-1.28.5.tgz
		-> tanstack-react-form-1.28.5.tgz
	https://registry.npmjs.org/@tanstack/react-query/-/react-query-5.90.5.tgz
		-> tanstack-react-query-5.90.5.tgz
	https://registry.npmjs.org/@tanstack/react-store/-/react-store-0.9.2.tgz
		-> tanstack-react-store-0.9.2.tgz
	https://registry.npmjs.org/@tanstack/react-table/-/react-table-8.21.3.tgz
		-> tanstack-react-table-8.21.3.tgz
	https://registry.npmjs.org/@tanstack/store/-/store-0.9.2.tgz
		-> tanstack-store-0.9.2.tgz
	https://registry.npmjs.org/@tanstack/table-core/-/table-core-8.21.3.tgz
		-> tanstack-table-core-8.21.3.tgz
	https://registry.npmjs.org/@timche/oxc-configs/-/oxc-configs-1.0.6.tgz
		-> timche-oxc-configs-1.0.6.tgz
	https://registry.npmjs.org/@tootallnate/once/-/once-2.0.0.tgz
		-> tootallnate-once-2.0.0.tgz
	https://registry.npmjs.org/@total-typescript/tsconfig/-/tsconfig-1.0.4.tgz
		-> total-typescript-tsconfig-1.0.4.tgz
	https://registry.npmjs.org/@ts-morph/common/-/common-0.27.0.tgz
		-> ts-morph-common-0.27.0.tgz
	https://registry.npmjs.org/@tybys/wasm-util/-/wasm-util-0.10.1.tgz
		-> tybys-wasm-util-0.10.1.tgz
	https://registry.npmjs.org/@types/bun/-/bun-1.3.12.tgz
		-> types-bun-1.3.12.tgz
	https://registry.npmjs.org/@types/cacheable-request/-/cacheable-request-6.0.3.tgz
		-> types-cacheable-request-6.0.3.tgz
	https://registry.npmjs.org/@types/debug/-/debug-4.1.12.tgz
		-> types-debug-4.1.12.tgz
	https://registry.npmjs.org/@types/estree/-/estree-1.0.8.tgz
		-> types-estree-1.0.8.tgz
	https://registry.npmjs.org/@types/estree-jsx/-/estree-jsx-1.0.5.tgz
		-> types-estree-jsx-1.0.5.tgz
	https://registry.npmjs.org/@types/fs-extra/-/fs-extra-9.0.13.tgz
		-> types-fs-extra-9.0.13.tgz
	https://registry.npmjs.org/@types/hast/-/hast-3.0.4.tgz
		-> types-hast-3.0.4.tgz
	https://registry.npmjs.org/@types/http-cache-semantics/-/http-cache-semantics-4.0.4.tgz
		-> types-http-cache-semantics-4.0.4.tgz
	https://registry.npmjs.org/@types/keyv/-/keyv-3.1.4.tgz
		-> types-keyv-3.1.4.tgz
	https://registry.npmjs.org/@types/mdast/-/mdast-4.0.4.tgz
		-> types-mdast-4.0.4.tgz
	https://registry.npmjs.org/@types/ms/-/ms-2.1.0.tgz
		-> types-ms-2.1.0.tgz
	https://registry.npmjs.org/@types/node/-/node-22.17.0.tgz
		-> types-node-22.17.0.tgz
	https://registry.npmjs.org/@types/node/-/node-24.10.9.tgz
		-> types-node-24.10.9.tgz
	https://registry.npmjs.org/@types/plist/-/plist-3.0.5.tgz
		-> types-plist-3.0.5.tgz
	https://registry.npmjs.org/@types/react/-/react-19.1.16.tgz
		-> types-react-19.1.16.tgz
	https://registry.npmjs.org/@types/react-dom/-/react-dom-19.1.9.tgz
		-> types-react-dom-19.1.9.tgz
	https://registry.npmjs.org/@types/responselike/-/responselike-1.0.3.tgz
		-> types-responselike-1.0.3.tgz
	https://registry.npmjs.org/@types/statuses/-/statuses-2.0.6.tgz
		-> types-statuses-2.0.6.tgz
	https://registry.npmjs.org/@types/unist/-/unist-2.0.11.tgz
		-> types-unist-2.0.11.tgz
	https://registry.npmjs.org/@types/unist/-/unist-3.0.3.tgz
		-> types-unist-3.0.3.tgz
	https://registry.npmjs.org/@types/validate-npm-package-name/-/validate-npm-package-name-4.0.2.tgz
		-> types-validate-npm-package-name-4.0.2.tgz
	https://registry.npmjs.org/@types/verror/-/verror-1.10.11.tgz
		-> types-verror-1.10.11.tgz
	https://registry.npmjs.org/@typescript/typescript-linux-x64/-/typescript-linux-x64-7.0.2.tgz
		-> typescript-typescript-linux-x64-7.0.2.tgz
	https://registry.npmjs.org/@ungap/structured-clone/-/structured-clone-1.3.0.tgz
		-> ungap-structured-clone-1.3.0.tgz
	https://registry.npmjs.org/@vitejs/plugin-react/-/plugin-react-6.0.1.tgz
		-> vitejs-plugin-react-6.0.1.tgz
	https://registry.npmjs.org/@xmldom/xmldom/-/xmldom-0.8.10.tgz
		-> xmldom-xmldom-0.8.10.tgz
	https://registry.npmjs.org/abbrev/-/abbrev-1.1.1.tgz
	https://registry.npmjs.org/abbrev/-/abbrev-4.0.0.tgz
	https://registry.npmjs.org/accepts/-/accepts-2.0.0.tgz
	https://registry.npmjs.org/agent-base/-/agent-base-6.0.2.tgz
	https://registry.npmjs.org/agent-base/-/agent-base-7.1.4.tgz
	https://registry.npmjs.org/agentkeepalive/-/agentkeepalive-4.6.0.tgz
	https://registry.npmjs.org/aggregate-error/-/aggregate-error-3.1.0.tgz
	https://registry.npmjs.org/aggregate-error/-/aggregate-error-4.0.1.tgz
	https://registry.npmjs.org/ajv/-/ajv-6.12.6.tgz
	https://registry.npmjs.org/ajv/-/ajv-8.17.1.tgz
	https://registry.npmjs.org/ajv/-/ajv-8.20.0.tgz
	https://registry.npmjs.org/ajv-formats/-/ajv-formats-3.0.1.tgz
	https://registry.npmjs.org/ajv-keywords/-/ajv-keywords-3.5.2.tgz
	https://registry.npmjs.org/ansi-regex/-/ansi-regex-5.0.1.tgz
	https://registry.npmjs.org/ansi-regex/-/ansi-regex-6.1.0.tgz
	https://registry.npmjs.org/ansi-styles/-/ansi-styles-4.3.0.tgz
	https://registry.npmjs.org/ansi-styles/-/ansi-styles-6.2.1.tgz
	https://registry.npmjs.org/app-builder-bin/-/app-builder-bin-5.0.0-alpha.12.tgz
	https://registry.npmjs.org/app-builder-lib/-/app-builder-lib-26.0.12.tgz
	https://registry.npmjs.org/app-builder-lib/-/app-builder-lib-26.15.6.tgz
	https://registry.npmjs.org/argparse/-/argparse-2.0.1.tgz
	https://registry.npmjs.org/asn1js/-/asn1js-3.0.10.tgz
	https://registry.npmjs.org/assert-plus/-/assert-plus-1.0.0.tgz
	https://registry.npmjs.org/ast-types/-/ast-types-0.16.1.tgz
	https://registry.npmjs.org/astral-regex/-/astral-regex-2.0.0.tgz
	https://registry.npmjs.org/async/-/async-3.2.6.tgz
	https://registry.npmjs.org/async-exit-hook/-/async-exit-hook-2.0.1.tgz
	https://registry.npmjs.org/asynckit/-/asynckit-0.4.0.tgz
	https://registry.npmjs.org/at-least-node/-/at-least-node-1.0.0.tgz
	https://registry.npmjs.org/atomically/-/atomically-2.0.3.tgz
	https://registry.npmjs.org/aws4/-/aws4-1.13.2.tgz
	https://registry.npmjs.org/bail/-/bail-2.0.2.tgz
	https://registry.npmjs.org/balanced-match/-/balanced-match-1.0.2.tgz
	https://registry.npmjs.org/balanced-match/-/balanced-match-4.0.4.tgz
	https://registry.npmjs.org/base64-js/-/base64-js-1.5.1.tgz
	https://registry.npmjs.org/baseline-browser-mapping/-/baseline-browser-mapping-2.10.10.tgz
	https://registry.npmjs.org/bl/-/bl-4.1.0.tgz
	https://registry.npmjs.org/bluebird/-/bluebird-3.7.2.tgz
	https://registry.npmjs.org/body-parser/-/body-parser-2.2.2.tgz
	https://registry.npmjs.org/boolean/-/boolean-3.2.0.tgz
	https://registry.npmjs.org/brace-expansion/-/brace-expansion-1.1.12.tgz
	https://registry.npmjs.org/brace-expansion/-/brace-expansion-2.0.2.tgz
	https://registry.npmjs.org/brace-expansion/-/brace-expansion-5.0.6.tgz
	https://registry.npmjs.org/braces/-/braces-3.0.3.tgz
	https://registry.npmjs.org/browserslist/-/browserslist-4.28.1.tgz
	https://registry.npmjs.org/buffer/-/buffer-5.7.1.tgz
	https://registry.npmjs.org/buffer-from/-/buffer-from-1.1.2.tgz
	https://registry.npmjs.org/builder-util/-/builder-util-26.0.11.tgz
	https://registry.npmjs.org/builder-util/-/builder-util-26.15.3.tgz
	https://registry.npmjs.org/builder-util-runtime/-/builder-util-runtime-9.3.1.tgz
	https://registry.npmjs.org/builder-util-runtime/-/builder-util-runtime-9.7.0.tgz
	https://registry.npmjs.org/bun-types/-/bun-types-1.3.12.tgz
	https://registry.npmjs.org/bundle-name/-/bundle-name-4.1.0.tgz
	https://registry.npmjs.org/bytes/-/bytes-3.1.2.tgz
	https://registry.npmjs.org/bytestreamjs/-/bytestreamjs-2.0.1.tgz
	https://registry.npmjs.org/cacache/-/cacache-16.1.3.tgz
	https://registry.npmjs.org/cacheable-lookup/-/cacheable-lookup-5.0.4.tgz
	https://registry.npmjs.org/cacheable-lookup/-/cacheable-lookup-7.0.0.tgz
	https://registry.npmjs.org/cacheable-request/-/cacheable-request-10.2.14.tgz
	https://registry.npmjs.org/cacheable-request/-/cacheable-request-7.0.4.tgz
	https://registry.npmjs.org/call-bind-apply-helpers/-/call-bind-apply-helpers-1.0.2.tgz
	https://registry.npmjs.org/call-bound/-/call-bound-1.0.4.tgz
	https://registry.npmjs.org/callsites/-/callsites-3.1.0.tgz
	https://registry.npmjs.org/caniuse-lite/-/caniuse-lite-1.0.30001780.tgz
	https://registry.npmjs.org/ccount/-/ccount-2.0.1.tgz
	https://registry.npmjs.org/chalk/-/chalk-4.1.2.tgz
	https://registry.npmjs.org/chalk/-/chalk-5.6.2.tgz
	https://registry.npmjs.org/character-entities/-/character-entities-2.0.2.tgz
	https://registry.npmjs.org/character-entities-html4/-/character-entities-html4-2.1.0.tgz
	https://registry.npmjs.org/character-entities-legacy/-/character-entities-legacy-3.0.0.tgz
	https://registry.npmjs.org/character-reference-invalid/-/character-reference-invalid-2.0.1.tgz
	https://registry.npmjs.org/chownr/-/chownr-2.0.0.tgz
	https://registry.npmjs.org/chownr/-/chownr-3.0.0.tgz
	https://registry.npmjs.org/chromium-pickle-js/-/chromium-pickle-js-0.2.0.tgz
	https://registry.npmjs.org/ci-info/-/ci-info-3.9.0.tgz
	https://registry.npmjs.org/ci-info/-/ci-info-4.3.1.tgz
	https://registry.npmjs.org/ci-info/-/ci-info-4.4.0.tgz
	https://registry.npmjs.org/class-variance-authority/-/class-variance-authority-0.7.1.tgz
	https://registry.npmjs.org/clean-stack/-/clean-stack-2.2.0.tgz
	https://registry.npmjs.org/clean-stack/-/clean-stack-4.2.0.tgz
	https://registry.npmjs.org/cli-cursor/-/cli-cursor-3.1.0.tgz
	https://registry.npmjs.org/cli-cursor/-/cli-cursor-5.0.0.tgz
	https://registry.npmjs.org/cli-spinners/-/cli-spinners-2.9.2.tgz
	https://registry.npmjs.org/cli-truncate/-/cli-truncate-2.1.0.tgz
	https://registry.npmjs.org/cli-truncate/-/cli-truncate-4.0.0.tgz
	https://registry.npmjs.org/cli-width/-/cli-width-4.1.0.tgz
	https://registry.npmjs.org/cliui/-/cliui-8.0.1.tgz
	https://registry.npmjs.org/clone/-/clone-1.0.4.tgz
	https://registry.npmjs.org/clone-regexp/-/clone-regexp-3.0.0.tgz
	https://registry.npmjs.org/clone-response/-/clone-response-1.0.3.tgz
	https://registry.npmjs.org/clsx/-/clsx-2.1.1.tgz
	https://registry.npmjs.org/code-block-writer/-/code-block-writer-13.0.3.tgz
	https://registry.npmjs.org/color-convert/-/color-convert-2.0.1.tgz
	https://registry.npmjs.org/color-name/-/color-name-1.1.4.tgz
	https://registry.npmjs.org/combined-stream/-/combined-stream-1.0.8.tgz
	https://registry.npmjs.org/comma-separated-tokens/-/comma-separated-tokens-2.0.3.tgz
	https://registry.npmjs.org/commander/-/commander-11.1.0.tgz
	https://registry.npmjs.org/commander/-/commander-14.0.3.tgz
	https://registry.npmjs.org/commander/-/commander-5.1.0.tgz
	https://registry.npmjs.org/commander/-/commander-9.5.0.tgz
	https://registry.npmjs.org/compare-version/-/compare-version-0.1.2.tgz
	https://registry.npmjs.org/concat-map/-/concat-map-0.0.1.tgz
	https://registry.npmjs.org/conf/-/conf-14.0.0.tgz
	https://registry.npmjs.org/config-file-ts/-/config-file-ts-0.2.8-rc1.tgz
	https://registry.npmjs.org/content-disposition/-/content-disposition-1.0.1.tgz
	https://registry.npmjs.org/content-type/-/content-type-1.0.5.tgz
	https://registry.npmjs.org/convert-hrtime/-/convert-hrtime-5.0.0.tgz
	https://registry.npmjs.org/convert-source-map/-/convert-source-map-2.0.0.tgz
	https://registry.npmjs.org/cookie/-/cookie-0.7.2.tgz
	https://registry.npmjs.org/cookie/-/cookie-1.1.1.tgz
	https://registry.npmjs.org/cookie-signature/-/cookie-signature-1.2.2.tgz
	https://registry.npmjs.org/core-util-is/-/core-util-is-1.0.2.tgz
	https://registry.npmjs.org/cors/-/cors-2.8.6.tgz
	https://registry.npmjs.org/cosmiconfig/-/cosmiconfig-9.0.1.tgz
	https://registry.npmjs.org/crc/-/crc-3.8.0.tgz
	https://registry.npmjs.org/cross-dirname/-/cross-dirname-0.1.0.tgz
	https://registry.npmjs.org/cross-spawn/-/cross-spawn-7.0.6.tgz
	https://registry.npmjs.org/cssesc/-/cssesc-3.0.0.tgz
	https://registry.npmjs.org/csstype/-/csstype-3.1.3.tgz
	https://registry.npmjs.org/data-uri-to-buffer/-/data-uri-to-buffer-4.0.1.tgz
	https://registry.npmjs.org/date-fns/-/date-fns-4.1.0.tgz
	https://registry.npmjs.org/dayjs/-/dayjs-1.11.13.tgz
	https://registry.npmjs.org/debounce-fn/-/debounce-fn-6.0.0.tgz
	https://registry.npmjs.org/debug/-/debug-4.4.1.tgz
	https://registry.npmjs.org/debug/-/debug-4.4.3.tgz
	https://registry.npmjs.org/decode-named-character-reference/-/decode-named-character-reference-1.2.0.tgz
	https://registry.npmjs.org/decompress-response/-/decompress-response-6.0.0.tgz
	https://registry.npmjs.org/dedent/-/dedent-1.7.2.tgz
	https://registry.npmjs.org/deepmerge/-/deepmerge-4.3.1.tgz
	https://registry.npmjs.org/default-browser/-/default-browser-5.5.0.tgz
	https://registry.npmjs.org/default-browser-id/-/default-browser-id-5.0.1.tgz
	https://registry.npmjs.org/defaults/-/defaults-1.0.4.tgz
	https://registry.npmjs.org/defer-to-connect/-/defer-to-connect-2.0.1.tgz
	https://registry.npmjs.org/deferred-async-iterator/-/deferred-async-iterator-3.0.0.tgz
	https://registry.npmjs.org/define-data-property/-/define-data-property-1.1.4.tgz
	https://registry.npmjs.org/define-lazy-prop/-/define-lazy-prop-3.0.0.tgz
	https://registry.npmjs.org/define-properties/-/define-properties-1.2.1.tgz
	https://registry.npmjs.org/delayed-stream/-/delayed-stream-1.0.0.tgz
	https://registry.npmjs.org/depd/-/depd-2.0.0.tgz
	https://registry.npmjs.org/dequal/-/dequal-2.0.3.tgz
	https://registry.npmjs.org/detect-libc/-/detect-libc-2.0.4.tgz
	https://registry.npmjs.org/detect-node/-/detect-node-2.1.0.tgz
	https://registry.npmjs.org/devlop/-/devlop-1.1.0.tgz
	https://registry.npmjs.org/diff/-/diff-8.0.3.tgz
	https://registry.npmjs.org/dir-compare/-/dir-compare-4.2.0.tgz
	https://registry.npmjs.org/dmg-builder/-/dmg-builder-26.0.12.tgz
	https://registry.npmjs.org/dmg-builder/-/dmg-builder-26.15.6.tgz
	https://registry.npmjs.org/dns-packet/-/dns-packet-5.6.1.tgz
	https://registry.npmjs.org/dns-socket/-/dns-socket-4.2.2.tgz
	https://registry.npmjs.org/dot-prop/-/dot-prop-9.0.0.tgz
	https://registry.npmjs.org/dotenv/-/dotenv-16.6.1.tgz
	https://registry.npmjs.org/dotenv/-/dotenv-17.3.1.tgz
	https://registry.npmjs.org/dotenv-expand/-/dotenv-expand-11.0.7.tgz
	https://registry.npmjs.org/dunder-proto/-/dunder-proto-1.0.1.tgz
	https://registry.npmjs.org/duplexer2/-/duplexer2-0.1.4.tgz
	https://registry.npmjs.org/eastasianwidth/-/eastasianwidth-0.2.0.tgz
	https://registry.npmjs.org/eciesjs/-/eciesjs-0.4.18.tgz
	https://registry.npmjs.org/ee-first/-/ee-first-1.1.1.tgz
	https://registry.npmjs.org/ejs/-/ejs-3.1.10.tgz
	https://registry.npmjs.org/electron/-/electron-43.1.1.tgz
	https://registry.npmjs.org/electron-builder/-/electron-builder-26.15.6.tgz
	https://registry.npmjs.org/electron-builder-squirrel-windows/-/electron-builder-squirrel-windows-26.0.12.tgz
	https://registry.npmjs.org/electron-context-menu/-/electron-context-menu-4.1.0.tgz
	https://registry.npmjs.org/electron-dl/-/electron-dl-4.0.0.tgz
	https://registry.npmjs.org/electron-is-dev/-/electron-is-dev-3.0.1.tgz
	https://registry.npmjs.org/electron-log/-/electron-log-5.4.2.tgz
	https://registry.npmjs.org/electron-publish/-/electron-publish-26.0.11.tgz
	https://registry.npmjs.org/electron-publish/-/electron-publish-26.15.3.tgz
	https://registry.npmjs.org/electron-store/-/electron-store-10.1.0.tgz
	https://registry.npmjs.org/electron-to-chromium/-/electron-to-chromium-1.5.321.tgz
	https://registry.npmjs.org/electron-updater/-/electron-updater-6.6.2.tgz
	https://registry.npmjs.org/electron-winstaller/-/electron-winstaller-5.4.0.tgz
	https://registry.npmjs.org/element-ready/-/element-ready-7.0.0.tgz
	https://registry.npmjs.org/emoji-regex/-/emoji-regex-10.4.0.tgz
	https://registry.npmjs.org/emoji-regex/-/emoji-regex-8.0.0.tgz
	https://registry.npmjs.org/emoji-regex/-/emoji-regex-9.2.2.tgz
	https://registry.npmjs.org/encodeurl/-/encodeurl-2.0.0.tgz
	https://registry.npmjs.org/encoding/-/encoding-0.1.13.tgz
	https://registry.npmjs.org/end-of-stream/-/end-of-stream-1.4.5.tgz
	https://registry.npmjs.org/enhanced-resolve/-/enhanced-resolve-5.20.1.tgz
	https://registry.npmjs.org/entities/-/entities-6.0.1.tgz
	https://registry.npmjs.org/env-paths/-/env-paths-2.2.1.tgz
	https://registry.npmjs.org/env-paths/-/env-paths-3.0.0.tgz
	https://registry.npmjs.org/err-code/-/err-code-2.0.3.tgz
	https://registry.npmjs.org/error-ex/-/error-ex-1.3.4.tgz
	https://registry.npmjs.org/es-define-property/-/es-define-property-1.0.1.tgz
	https://registry.npmjs.org/es-errors/-/es-errors-1.3.0.tgz
	https://registry.npmjs.org/es-object-atoms/-/es-object-atoms-1.1.1.tgz
	https://registry.npmjs.org/es-set-tostringtag/-/es-set-tostringtag-2.1.0.tgz
	https://registry.npmjs.org/es6-error/-/es6-error-4.1.1.tgz
	https://registry.npmjs.org/esbuild/-/esbuild-0.27.4.tgz
	https://registry.npmjs.org/escalade/-/escalade-3.2.0.tgz
	https://registry.npmjs.org/escape-goat/-/escape-goat-4.0.0.tgz
	https://registry.npmjs.org/escape-html/-/escape-html-1.0.3.tgz
	https://registry.npmjs.org/escape-string-regexp/-/escape-string-regexp-4.0.0.tgz
	https://registry.npmjs.org/escape-string-regexp/-/escape-string-regexp-5.0.0.tgz
	https://registry.npmjs.org/esprima/-/esprima-4.0.1.tgz
	https://registry.npmjs.org/estree-util-is-identifier-name/-/estree-util-is-identifier-name-3.0.0.tgz
	https://registry.npmjs.org/etag/-/etag-1.8.1.tgz
	https://registry.npmjs.org/eventsource/-/eventsource-3.0.7.tgz
	https://registry.npmjs.org/eventsource-parser/-/eventsource-parser-3.0.6.tgz
	https://registry.npmjs.org/execa/-/execa-5.1.1.tgz
	https://registry.npmjs.org/execa/-/execa-9.6.1.tgz
	https://registry.npmjs.org/exponential-backoff/-/exponential-backoff-3.1.2.tgz
	https://registry.npmjs.org/express/-/express-5.2.1.tgz
	https://registry.npmjs.org/express-rate-limit/-/express-rate-limit-8.3.1.tgz
	https://registry.npmjs.org/ext-list/-/ext-list-2.2.2.tgz
	https://registry.npmjs.org/ext-name/-/ext-name-5.0.0.tgz
	https://registry.npmjs.org/extend/-/extend-3.0.2.tgz
	https://registry.npmjs.org/extsprintf/-/extsprintf-1.4.1.tgz
	https://registry.npmjs.org/fast-deep-equal/-/fast-deep-equal-3.1.3.tgz
	https://registry.npmjs.org/fast-glob/-/fast-glob-3.3.3.tgz
	https://registry.npmjs.org/fast-json-stable-stringify/-/fast-json-stable-stringify-2.1.0.tgz
	https://registry.npmjs.org/fast-uri/-/fast-uri-3.0.6.tgz
	https://registry.npmjs.org/fast-xml-builder/-/fast-xml-builder-1.1.4.tgz
	https://registry.npmjs.org/fast-xml-parser/-/fast-xml-parser-5.5.7.tgz
	https://registry.npmjs.org/fastq/-/fastq-1.20.1.tgz
	https://registry.npmjs.org/fdir/-/fdir-6.5.0.tgz
	https://registry.npmjs.org/fetch-blob/-/fetch-blob-3.2.0.tgz
	https://registry.npmjs.org/fetch-extras/-/fetch-extras-1.0.0.tgz
	https://registry.npmjs.org/figures/-/figures-6.1.0.tgz
	https://registry.npmjs.org/filelist/-/filelist-1.0.4.tgz
	https://registry.npmjs.org/fill-range/-/fill-range-7.1.1.tgz
	https://registry.npmjs.org/finalhandler/-/finalhandler-2.1.1.tgz
	https://registry.npmjs.org/foreground-child/-/foreground-child-3.3.1.tgz
	https://registry.npmjs.org/form-data/-/form-data-4.0.4.tgz
	https://registry.npmjs.org/form-data/-/form-data-4.0.5.tgz
	https://registry.npmjs.org/form-data-encoder/-/form-data-encoder-2.1.4.tgz
	https://registry.npmjs.org/formdata-polyfill/-/formdata-polyfill-4.0.10.tgz
	https://registry.npmjs.org/forwarded/-/forwarded-0.2.0.tgz
	https://registry.npmjs.org/fresh/-/fresh-2.0.0.tgz
	https://registry.npmjs.org/frimousse/-/frimousse-0.3.0.tgz
	https://registry.npmjs.org/fs-extra/-/fs-extra-10.1.0.tgz
	https://registry.npmjs.org/fs-extra/-/fs-extra-11.3.0.tgz
	https://registry.npmjs.org/fs-extra/-/fs-extra-11.3.4.tgz
	https://registry.npmjs.org/fs-extra/-/fs-extra-7.0.1.tgz
	https://registry.npmjs.org/fs-extra/-/fs-extra-8.1.0.tgz
	https://registry.npmjs.org/fs-extra/-/fs-extra-9.1.0.tgz
	https://registry.npmjs.org/fs-minipass/-/fs-minipass-2.1.0.tgz
	https://registry.npmjs.org/fs.realpath/-/fs.realpath-1.0.0.tgz
	https://registry.npmjs.org/function-bind/-/function-bind-1.1.2.tgz
	https://registry.npmjs.org/function-timeout/-/function-timeout-0.1.1.tgz
	https://registry.npmjs.org/fuzzysort/-/fuzzysort-3.1.0.tgz
	https://registry.npmjs.org/gensync/-/gensync-1.0.0-beta.2.tgz
	https://registry.npmjs.org/get-caller-file/-/get-caller-file-2.0.5.tgz
	https://registry.npmjs.org/get-east-asian-width/-/get-east-asian-width-1.3.0.tgz
	https://registry.npmjs.org/get-intrinsic/-/get-intrinsic-1.3.0.tgz
	https://registry.npmjs.org/get-own-enumerable-keys/-/get-own-enumerable-keys-1.0.0.tgz
	https://registry.npmjs.org/get-proto/-/get-proto-1.0.1.tgz
	https://registry.npmjs.org/get-stream/-/get-stream-5.2.0.tgz
	https://registry.npmjs.org/get-stream/-/get-stream-6.0.1.tgz
	https://registry.npmjs.org/get-stream/-/get-stream-9.0.1.tgz
	https://registry.npmjs.org/glob/-/glob-10.4.5.tgz
	https://registry.npmjs.org/glob/-/glob-7.2.3.tgz
	https://registry.npmjs.org/glob/-/glob-8.1.0.tgz
	https://registry.npmjs.org/glob-parent/-/glob-parent-5.1.2.tgz
	https://registry.npmjs.org/global-agent/-/global-agent-3.0.0.tgz
	https://registry.npmjs.org/globalthis/-/globalthis-1.0.4.tgz
	https://registry.npmjs.org/gopd/-/gopd-1.2.0.tgz
	https://registry.npmjs.org/got/-/got-11.8.6.tgz
	https://registry.npmjs.org/got/-/got-13.0.0.tgz
	https://registry.npmjs.org/graceful-fs/-/graceful-fs-4.2.11.tgz
	https://registry.npmjs.org/graphql/-/graphql-16.13.1.tgz
	https://registry.npmjs.org/has-flag/-/has-flag-4.0.0.tgz
	https://registry.npmjs.org/has-property-descriptors/-/has-property-descriptors-1.0.2.tgz
	https://registry.npmjs.org/has-symbols/-/has-symbols-1.1.0.tgz
	https://registry.npmjs.org/has-tostringtag/-/has-tostringtag-1.0.2.tgz
	https://registry.npmjs.org/hasown/-/hasown-2.0.2.tgz
	https://registry.npmjs.org/hast-util-from-parse5/-/hast-util-from-parse5-8.0.3.tgz
	https://registry.npmjs.org/hast-util-parse-selector/-/hast-util-parse-selector-4.0.0.tgz
	https://registry.npmjs.org/hast-util-raw/-/hast-util-raw-9.1.0.tgz
	https://registry.npmjs.org/hast-util-to-jsx-runtime/-/hast-util-to-jsx-runtime-2.3.6.tgz
	https://registry.npmjs.org/hast-util-to-parse5/-/hast-util-to-parse5-8.0.0.tgz
	https://registry.npmjs.org/hast-util-whitespace/-/hast-util-whitespace-3.0.0.tgz
	https://registry.npmjs.org/hastscript/-/hastscript-9.0.1.tgz
	https://registry.npmjs.org/headers-polyfill/-/headers-polyfill-4.0.3.tgz
	https://registry.npmjs.org/hono/-/hono-4.12.8.tgz
	https://registry.npmjs.org/hosted-git-info/-/hosted-git-info-4.1.0.tgz
	https://registry.npmjs.org/html-url-attributes/-/html-url-attributes-3.0.1.tgz
	https://registry.npmjs.org/html-void-elements/-/html-void-elements-3.0.0.tgz
	https://registry.npmjs.org/http-cache-semantics/-/http-cache-semantics-4.2.0.tgz
	https://registry.npmjs.org/http-errors/-/http-errors-2.0.1.tgz
	https://registry.npmjs.org/http-proxy-agent/-/http-proxy-agent-5.0.0.tgz
	https://registry.npmjs.org/http-proxy-agent/-/http-proxy-agent-7.0.2.tgz
	https://registry.npmjs.org/http2-wrapper/-/http2-wrapper-1.0.3.tgz
	https://registry.npmjs.org/http2-wrapper/-/http2-wrapper-2.2.1.tgz
	https://registry.npmjs.org/https-proxy-agent/-/https-proxy-agent-5.0.1.tgz
	https://registry.npmjs.org/https-proxy-agent/-/https-proxy-agent-7.0.6.tgz
	https://registry.npmjs.org/human-signals/-/human-signals-2.1.0.tgz
	https://registry.npmjs.org/human-signals/-/human-signals-8.0.1.tgz
	https://registry.npmjs.org/humanize-ms/-/humanize-ms-1.2.1.tgz
	https://registry.npmjs.org/iconv-lite/-/iconv-lite-0.6.3.tgz
	https://registry.npmjs.org/iconv-lite/-/iconv-lite-0.7.2.tgz
	https://registry.npmjs.org/ieee754/-/ieee754-1.2.1.tgz
	https://registry.npmjs.org/ignore/-/ignore-5.3.2.tgz
	https://registry.npmjs.org/import-fresh/-/import-fresh-3.3.1.tgz
	https://registry.npmjs.org/imurmurhash/-/imurmurhash-0.1.4.tgz
	https://registry.npmjs.org/indent-string/-/indent-string-4.0.0.tgz
	https://registry.npmjs.org/indent-string/-/indent-string-5.0.0.tgz
	https://registry.npmjs.org/infer-owner/-/infer-owner-1.0.4.tgz
	https://registry.npmjs.org/inflight/-/inflight-1.0.6.tgz
	https://registry.npmjs.org/inherits/-/inherits-2.0.4.tgz
	https://registry.npmjs.org/inline-style-parser/-/inline-style-parser-0.2.4.tgz
	https://registry.npmjs.org/ip-address/-/ip-address-10.1.0.tgz
	https://registry.npmjs.org/ip-address/-/ip-address-9.0.5.tgz
	https://registry.npmjs.org/ip-regex/-/ip-regex-5.0.0.tgz
	https://registry.npmjs.org/ipaddr.js/-/ipaddr.js-1.9.1.tgz
	https://registry.npmjs.org/is-alphabetical/-/is-alphabetical-2.0.1.tgz
	https://registry.npmjs.org/is-alphanumerical/-/is-alphanumerical-2.0.1.tgz
	https://registry.npmjs.org/is-arrayish/-/is-arrayish-0.2.1.tgz
	https://registry.npmjs.org/is-ci/-/is-ci-3.0.1.tgz
	https://registry.npmjs.org/is-decimal/-/is-decimal-2.0.1.tgz
	https://registry.npmjs.org/is-docker/-/is-docker-3.0.0.tgz
	https://registry.npmjs.org/is-extglob/-/is-extglob-2.1.1.tgz
	https://registry.npmjs.org/is-fullwidth-code-point/-/is-fullwidth-code-point-3.0.0.tgz
	https://registry.npmjs.org/is-fullwidth-code-point/-/is-fullwidth-code-point-4.0.0.tgz
	https://registry.npmjs.org/is-glob/-/is-glob-4.0.3.tgz
	https://registry.npmjs.org/is-hexadecimal/-/is-hexadecimal-2.0.1.tgz
	https://registry.npmjs.org/is-in-ssh/-/is-in-ssh-1.0.0.tgz
	https://registry.npmjs.org/is-inside-container/-/is-inside-container-1.0.0.tgz
	https://registry.npmjs.org/is-interactive/-/is-interactive-1.0.0.tgz
	https://registry.npmjs.org/is-interactive/-/is-interactive-2.0.0.tgz
	https://registry.npmjs.org/is-ip/-/is-ip-5.0.1.tgz
	https://registry.npmjs.org/is-lambda/-/is-lambda-1.0.1.tgz
	https://registry.npmjs.org/is-node-process/-/is-node-process-1.2.0.tgz
	https://registry.npmjs.org/is-number/-/is-number-7.0.0.tgz
	https://registry.npmjs.org/is-obj/-/is-obj-3.0.0.tgz
	https://registry.npmjs.org/is-online/-/is-online-12.0.2.tgz
	https://registry.npmjs.org/is-plain-obj/-/is-plain-obj-1.1.0.tgz
	https://registry.npmjs.org/is-plain-obj/-/is-plain-obj-4.1.0.tgz
	https://registry.npmjs.org/is-promise/-/is-promise-4.0.0.tgz
	https://registry.npmjs.org/is-regexp/-/is-regexp-3.1.0.tgz
	https://registry.npmjs.org/is-stream/-/is-stream-2.0.1.tgz
	https://registry.npmjs.org/is-stream/-/is-stream-4.0.1.tgz
	https://registry.npmjs.org/is-unicode-supported/-/is-unicode-supported-0.1.0.tgz
	https://registry.npmjs.org/is-unicode-supported/-/is-unicode-supported-1.3.0.tgz
	https://registry.npmjs.org/is-unicode-supported/-/is-unicode-supported-2.1.0.tgz
	https://registry.npmjs.org/is-wsl/-/is-wsl-3.1.1.tgz
	https://registry.npmjs.org/isarray/-/isarray-1.0.0.tgz
	https://registry.npmjs.org/isbinaryfile/-/isbinaryfile-4.0.10.tgz
	https://registry.npmjs.org/isbinaryfile/-/isbinaryfile-5.0.4.tgz
	https://registry.npmjs.org/isexe/-/isexe-2.0.0.tgz
	https://registry.npmjs.org/isexe/-/isexe-3.1.5.tgz
	https://registry.npmjs.org/isexe/-/isexe-4.0.0.tgz
	https://registry.npmjs.org/jackspeak/-/jackspeak-3.4.3.tgz
	https://registry.npmjs.org/jake/-/jake-10.9.2.tgz
	https://registry.npmjs.org/jiti/-/jiti-2.6.1.tgz
	https://registry.npmjs.org/jose/-/jose-6.2.2.tgz
	https://registry.npmjs.org/js-tokens/-/js-tokens-4.0.0.tgz
	https://registry.npmjs.org/js-yaml/-/js-yaml-4.1.0.tgz
	https://registry.npmjs.org/jsbn/-/jsbn-1.1.0.tgz
	https://registry.npmjs.org/jsesc/-/jsesc-3.1.0.tgz
	https://registry.npmjs.org/json-buffer/-/json-buffer-3.0.1.tgz
	https://registry.npmjs.org/json-parse-even-better-errors/-/json-parse-even-better-errors-2.3.1.tgz
	https://registry.npmjs.org/json-schema-traverse/-/json-schema-traverse-0.4.1.tgz
	https://registry.npmjs.org/json-schema-traverse/-/json-schema-traverse-1.0.0.tgz
	https://registry.npmjs.org/json-schema-typed/-/json-schema-typed-8.0.1.tgz
	https://registry.npmjs.org/json-schema-typed/-/json-schema-typed-8.0.2.tgz
	https://registry.npmjs.org/json-stringify-safe/-/json-stringify-safe-5.0.1.tgz
	https://registry.npmjs.org/json5/-/json5-2.2.3.tgz
	https://registry.npmjs.org/jsonfile/-/jsonfile-4.0.0.tgz
	https://registry.npmjs.org/jsonfile/-/jsonfile-6.1.0.tgz
	https://registry.npmjs.org/keyv/-/keyv-4.5.4.tgz
	https://registry.npmjs.org/kleur/-/kleur-3.0.3.tgz
	https://registry.npmjs.org/kleur/-/kleur-4.1.5.tgz
	https://registry.npmjs.org/lazy-val/-/lazy-val-1.0.5.tgz
	https://registry.npmjs.org/lefthook/-/lefthook-2.1.2.tgz
	https://registry.npmjs.org/lefthook-linux-x64/-/lefthook-linux-x64-2.1.2.tgz
	https://registry.npmjs.org/lightningcss/-/lightningcss-1.32.0.tgz
	https://registry.npmjs.org/lightningcss-linux-x64-gnu/-/lightningcss-linux-x64-gnu-1.32.0.tgz
	https://registry.npmjs.org/lightningcss-linux-x64-musl/-/lightningcss-linux-x64-musl-1.32.0.tgz
	https://registry.npmjs.org/lines-and-columns/-/lines-and-columns-1.2.4.tgz
	https://registry.npmjs.org/lodash/-/lodash-4.17.21.tgz
	https://registry.npmjs.org/lodash.escaperegexp/-/lodash.escaperegexp-4.1.2.tgz
	https://registry.npmjs.org/lodash.isequal/-/lodash.isequal-4.5.0.tgz
	https://registry.npmjs.org/log-symbols/-/log-symbols-4.1.0.tgz
	https://registry.npmjs.org/log-symbols/-/log-symbols-6.0.0.tgz
	https://registry.npmjs.org/longest-streak/-/longest-streak-3.1.0.tgz
	https://registry.npmjs.org/lowercase-keys/-/lowercase-keys-2.0.0.tgz
	https://registry.npmjs.org/lowercase-keys/-/lowercase-keys-3.0.0.tgz
	https://registry.npmjs.org/lru-cache/-/lru-cache-10.4.3.tgz
	https://registry.npmjs.org/lru-cache/-/lru-cache-5.1.1.tgz
	https://registry.npmjs.org/lru-cache/-/lru-cache-6.0.0.tgz
	https://registry.npmjs.org/lru-cache/-/lru-cache-7.18.3.tgz
	https://registry.npmjs.org/lucide-react/-/lucide-react-0.475.0.tgz
	https://registry.npmjs.org/magic-string/-/magic-string-0.30.21.tgz
	https://registry.npmjs.org/make-fetch-happen/-/make-fetch-happen-10.2.1.tgz
	https://registry.npmjs.org/many-keys-map/-/many-keys-map-2.0.1.tgz
	https://registry.npmjs.org/matcher/-/matcher-3.0.0.tgz
	https://registry.npmjs.org/math-intrinsics/-/math-intrinsics-1.1.0.tgz
	https://registry.npmjs.org/mdast-util-from-markdown/-/mdast-util-from-markdown-2.0.2.tgz
	https://registry.npmjs.org/mdast-util-mdx-expression/-/mdast-util-mdx-expression-2.0.1.tgz
	https://registry.npmjs.org/mdast-util-mdx-jsx/-/mdast-util-mdx-jsx-3.2.0.tgz
	https://registry.npmjs.org/mdast-util-mdxjs-esm/-/mdast-util-mdxjs-esm-2.0.1.tgz
	https://registry.npmjs.org/mdast-util-phrasing/-/mdast-util-phrasing-4.1.0.tgz
	https://registry.npmjs.org/mdast-util-to-hast/-/mdast-util-to-hast-13.2.0.tgz
	https://registry.npmjs.org/mdast-util-to-markdown/-/mdast-util-to-markdown-2.1.2.tgz
	https://registry.npmjs.org/mdast-util-to-string/-/mdast-util-to-string-4.0.0.tgz
	https://registry.npmjs.org/media-typer/-/media-typer-1.1.0.tgz
	https://registry.npmjs.org/merge-descriptors/-/merge-descriptors-2.0.0.tgz
	https://registry.npmjs.org/merge-stream/-/merge-stream-2.0.0.tgz
	https://registry.npmjs.org/merge2/-/merge2-1.4.1.tgz
	https://registry.npmjs.org/meru-api-client/-/meru-api-client-2.1.1.tgz
	https://registry.npmjs.org/micromark/-/micromark-4.0.2.tgz
	https://registry.npmjs.org/micromark-core-commonmark/-/micromark-core-commonmark-2.0.3.tgz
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
	https://registry.npmjs.org/mime-db/-/mime-db-1.54.0.tgz
	https://registry.npmjs.org/mime-types/-/mime-types-2.1.35.tgz
	https://registry.npmjs.org/mime-types/-/mime-types-3.0.2.tgz
	https://registry.npmjs.org/mimic-fn/-/mimic-fn-2.1.0.tgz
	https://registry.npmjs.org/mimic-function/-/mimic-function-5.0.1.tgz
	https://registry.npmjs.org/mimic-response/-/mimic-response-1.0.1.tgz
	https://registry.npmjs.org/mimic-response/-/mimic-response-3.1.0.tgz
	https://registry.npmjs.org/mimic-response/-/mimic-response-4.0.0.tgz
	https://registry.npmjs.org/minimatch/-/minimatch-10.0.3.tgz
	https://registry.npmjs.org/minimatch/-/minimatch-10.2.5.tgz
	https://registry.npmjs.org/minimatch/-/minimatch-3.1.2.tgz
	https://registry.npmjs.org/minimatch/-/minimatch-5.1.6.tgz
	https://registry.npmjs.org/minimatch/-/minimatch-9.0.5.tgz
	https://registry.npmjs.org/minimist/-/minimist-1.2.8.tgz
	https://registry.npmjs.org/minipass/-/minipass-3.3.6.tgz
	https://registry.npmjs.org/minipass/-/minipass-5.0.0.tgz
	https://registry.npmjs.org/minipass/-/minipass-7.1.2.tgz
	https://registry.npmjs.org/minipass-collect/-/minipass-collect-1.0.2.tgz
	https://registry.npmjs.org/minipass-fetch/-/minipass-fetch-2.1.2.tgz
	https://registry.npmjs.org/minipass-flush/-/minipass-flush-1.0.5.tgz
	https://registry.npmjs.org/minipass-pipeline/-/minipass-pipeline-1.2.4.tgz
	https://registry.npmjs.org/minipass-sized/-/minipass-sized-1.0.3.tgz
	https://registry.npmjs.org/minizlib/-/minizlib-2.1.2.tgz
	https://registry.npmjs.org/minizlib/-/minizlib-3.1.0.tgz
	https://registry.npmjs.org/mitt/-/mitt-3.0.1.tgz
	https://registry.npmjs.org/mkdirp/-/mkdirp-0.5.6.tgz
	https://registry.npmjs.org/mkdirp/-/mkdirp-1.0.4.tgz
	https://registry.npmjs.org/ms/-/ms-2.1.3.tgz
	https://registry.npmjs.org/msw/-/msw-2.12.14.tgz
	https://registry.npmjs.org/mute-stream/-/mute-stream-2.0.0.tgz
	https://registry.npmjs.org/nanoid/-/nanoid-3.3.11.tgz
	https://registry.npmjs.org/negotiator/-/negotiator-0.6.4.tgz
	https://registry.npmjs.org/negotiator/-/negotiator-1.0.0.tgz
	https://registry.npmjs.org/node-abi/-/node-abi-3.75.0.tgz
	https://registry.npmjs.org/node-abi/-/node-abi-4.31.0.tgz
	https://registry.npmjs.org/node-addon-api/-/node-addon-api-1.7.2.tgz
	https://registry.npmjs.org/node-api-version/-/node-api-version-0.2.1.tgz
	https://registry.npmjs.org/node-domexception/-/node-domexception-1.0.0.tgz
	https://registry.npmjs.org/node-fetch/-/node-fetch-3.3.2.tgz
	https://registry.npmjs.org/node-gyp/-/node-gyp-12.4.0.tgz
	https://registry.npmjs.org/node-int64/-/node-int64-0.4.0.tgz
	https://registry.npmjs.org/node-machine-id/-/node-machine-id-1.1.12.tgz
	https://registry.npmjs.org/node-releases/-/node-releases-2.0.36.tgz
	https://registry.npmjs.org/non-error/-/non-error-0.1.0.tgz
	https://registry.npmjs.org/nopt/-/nopt-6.0.0.tgz
	https://registry.npmjs.org/nopt/-/nopt-9.0.0.tgz
	https://registry.npmjs.org/normalize-url/-/normalize-url-6.1.0.tgz
	https://registry.npmjs.org/normalize-url/-/normalize-url-8.1.1.tgz
	https://registry.npmjs.org/npm-run-path/-/npm-run-path-4.0.1.tgz
	https://registry.npmjs.org/npm-run-path/-/npm-run-path-6.0.0.tgz
	https://registry.npmjs.org/object-assign/-/object-assign-4.1.1.tgz
	https://registry.npmjs.org/object-inspect/-/object-inspect-1.13.4.tgz
	https://registry.npmjs.org/object-keys/-/object-keys-1.1.1.tgz
	https://registry.npmjs.org/object-treeify/-/object-treeify-1.1.33.tgz
	https://registry.npmjs.org/on-finished/-/on-finished-2.4.1.tgz
	https://registry.npmjs.org/once/-/once-1.4.0.tgz
	https://registry.npmjs.org/onetime/-/onetime-5.1.2.tgz
	https://registry.npmjs.org/onetime/-/onetime-7.0.0.tgz
	https://registry.npmjs.org/open/-/open-11.0.0.tgz
	https://registry.npmjs.org/openapi-types/-/openapi-types-12.1.3.tgz
	https://registry.npmjs.org/ora/-/ora-5.4.1.tgz
	https://registry.npmjs.org/ora/-/ora-8.2.0.tgz
	https://registry.npmjs.org/outvariant/-/outvariant-1.4.3.tgz
	https://registry.npmjs.org/oxfmt/-/oxfmt-0.57.0.tgz
	https://registry.npmjs.org/oxlint/-/oxlint-1.72.0.tgz
	https://registry.npmjs.org/p-any/-/p-any-4.0.0.tgz
	https://registry.npmjs.org/p-cancelable/-/p-cancelable-2.1.1.tgz
	https://registry.npmjs.org/p-cancelable/-/p-cancelable-3.0.0.tgz
	https://registry.npmjs.org/p-defer/-/p-defer-4.0.1.tgz
	https://registry.npmjs.org/p-limit/-/p-limit-3.1.0.tgz
	https://registry.npmjs.org/p-map/-/p-map-4.0.0.tgz
	https://registry.npmjs.org/p-some/-/p-some-6.0.0.tgz
	https://registry.npmjs.org/p-timeout/-/p-timeout-6.1.4.tgz
	https://registry.npmjs.org/package-json-from-dist/-/package-json-from-dist-1.0.1.tgz
	https://registry.npmjs.org/parent-module/-/parent-module-1.0.1.tgz
	https://registry.npmjs.org/parse-entities/-/parse-entities-4.0.2.tgz
	https://registry.npmjs.org/parse-json/-/parse-json-5.2.0.tgz
	https://registry.npmjs.org/parse-ms/-/parse-ms-4.0.0.tgz
	https://registry.npmjs.org/parse5/-/parse5-7.3.0.tgz
	https://registry.npmjs.org/parseurl/-/parseurl-1.3.3.tgz
	https://registry.npmjs.org/path-browserify/-/path-browserify-1.0.1.tgz
	https://registry.npmjs.org/path-exists/-/path-exists-5.0.0.tgz
	https://registry.npmjs.org/path-expression-matcher/-/path-expression-matcher-1.1.3.tgz
	https://registry.npmjs.org/path-is-absolute/-/path-is-absolute-1.0.1.tgz
	https://registry.npmjs.org/path-key/-/path-key-3.1.1.tgz
	https://registry.npmjs.org/path-key/-/path-key-4.0.0.tgz
	https://registry.npmjs.org/path-scurry/-/path-scurry-1.11.1.tgz
	https://registry.npmjs.org/path-to-regexp/-/path-to-regexp-6.3.0.tgz
	https://registry.npmjs.org/path-to-regexp/-/path-to-regexp-8.3.0.tgz
	https://registry.npmjs.org/pe-library/-/pe-library-0.4.1.tgz
	https://registry.npmjs.org/picocolors/-/picocolors-1.1.1.tgz
	https://registry.npmjs.org/picomatch/-/picomatch-2.3.1.tgz
	https://registry.npmjs.org/picomatch/-/picomatch-4.0.3.tgz
	https://registry.npmjs.org/pkce-challenge/-/pkce-challenge-5.0.1.tgz
	https://registry.npmjs.org/pkijs/-/pkijs-3.4.0.tgz
	https://registry.npmjs.org/plist/-/plist-3.1.0.tgz
	https://registry.npmjs.org/postcss/-/postcss-8.5.8.tgz
	https://registry.npmjs.org/postcss-selector-parser/-/postcss-selector-parser-6.0.10.tgz
	https://registry.npmjs.org/postcss-selector-parser/-/postcss-selector-parser-7.1.1.tgz
	https://registry.npmjs.org/postject/-/postject-1.0.0-alpha.6.tgz
	https://registry.npmjs.org/powershell-utils/-/powershell-utils-0.1.0.tgz
	https://registry.npmjs.org/pretty-ms/-/pretty-ms-9.3.0.tgz
	https://registry.npmjs.org/proc-log/-/proc-log-2.0.1.tgz
	https://registry.npmjs.org/proc-log/-/proc-log-6.1.0.tgz
	https://registry.npmjs.org/process-nextick-args/-/process-nextick-args-2.0.1.tgz
	https://registry.npmjs.org/progress/-/progress-2.0.3.tgz
	https://registry.npmjs.org/promise-inflight/-/promise-inflight-1.0.1.tgz
	https://registry.npmjs.org/promise-retry/-/promise-retry-2.0.1.tgz
	https://registry.npmjs.org/prompts/-/prompts-2.4.2.tgz
	https://registry.npmjs.org/proper-lockfile/-/proper-lockfile-4.1.2.tgz
	https://registry.npmjs.org/property-information/-/property-information-6.5.0.tgz
	https://registry.npmjs.org/property-information/-/property-information-7.1.0.tgz
	https://registry.npmjs.org/proxy-addr/-/proxy-addr-2.0.7.tgz
	https://registry.npmjs.org/public-ip/-/public-ip-7.0.1.tgz
	https://registry.npmjs.org/pump/-/pump-3.0.3.tgz
	https://registry.npmjs.org/punycode/-/punycode-2.3.1.tgz
	https://registry.npmjs.org/pupa/-/pupa-3.1.0.tgz
	https://registry.npmjs.org/pvtsutils/-/pvtsutils-1.3.6.tgz
	https://registry.npmjs.org/pvutils/-/pvutils-1.1.5.tgz
	https://registry.npmjs.org/qs/-/qs-6.15.0.tgz
	https://registry.npmjs.org/queue-microtask/-/queue-microtask-1.2.3.tgz
	https://registry.npmjs.org/quick-lru/-/quick-lru-5.1.1.tgz
	https://registry.npmjs.org/radash/-/radash-12.1.1.tgz
	https://registry.npmjs.org/range-parser/-/range-parser-1.2.1.tgz
	https://registry.npmjs.org/raw-body/-/raw-body-3.0.2.tgz
	https://registry.npmjs.org/react/-/react-19.1.1.tgz
	https://registry.npmjs.org/react-dom/-/react-dom-19.1.1.tgz
	https://registry.npmjs.org/react-hotkeys-hook/-/react-hotkeys-hook-5.1.0.tgz
	https://registry.npmjs.org/react-markdown/-/react-markdown-10.1.0.tgz
	https://registry.npmjs.org/read-binary-file-arch/-/read-binary-file-arch-1.0.6.tgz
	https://registry.npmjs.org/readable-stream/-/readable-stream-2.3.8.tgz
	https://registry.npmjs.org/readable-stream/-/readable-stream-3.6.2.tgz
	https://registry.npmjs.org/recast/-/recast-0.23.11.tgz
	https://registry.npmjs.org/regexparam/-/regexparam-3.0.0.tgz
	https://registry.npmjs.org/rehype-raw/-/rehype-raw-7.0.0.tgz
	https://registry.npmjs.org/remark-parse/-/remark-parse-11.0.0.tgz
	https://registry.npmjs.org/remark-rehype/-/remark-rehype-11.1.2.tgz
	https://registry.npmjs.org/require-directory/-/require-directory-2.1.1.tgz
	https://registry.npmjs.org/require-from-string/-/require-from-string-2.0.2.tgz
	https://registry.npmjs.org/resedit/-/resedit-1.7.2.tgz
	https://registry.npmjs.org/reselect/-/reselect-5.1.1.tgz
	https://registry.npmjs.org/resolve-alpn/-/resolve-alpn-1.2.1.tgz
	https://registry.npmjs.org/resolve-from/-/resolve-from-4.0.0.tgz
	https://registry.npmjs.org/responselike/-/responselike-2.0.1.tgz
	https://registry.npmjs.org/responselike/-/responselike-3.0.0.tgz
	https://registry.npmjs.org/restore-cursor/-/restore-cursor-3.1.0.tgz
	https://registry.npmjs.org/restore-cursor/-/restore-cursor-5.1.0.tgz
	https://registry.npmjs.org/retry/-/retry-0.12.0.tgz
	https://registry.npmjs.org/rettime/-/rettime-0.10.1.tgz
	https://registry.npmjs.org/reusify/-/reusify-1.1.0.tgz
	https://registry.npmjs.org/rimraf/-/rimraf-2.6.3.tgz
	https://registry.npmjs.org/rimraf/-/rimraf-3.0.2.tgz
	https://registry.npmjs.org/roarr/-/roarr-2.15.4.tgz
	https://registry.npmjs.org/rolldown/-/rolldown-1.0.0-rc.10.tgz
	https://registry.npmjs.org/rollup/-/rollup-4.46.2.tgz
	https://registry.npmjs.org/router/-/router-2.2.0.tgz
	https://registry.npmjs.org/run-applescript/-/run-applescript-7.1.0.tgz
	https://registry.npmjs.org/run-parallel/-/run-parallel-1.2.0.tgz
	https://registry.npmjs.org/safe-buffer/-/safe-buffer-5.1.2.tgz
	https://registry.npmjs.org/safe-buffer/-/safe-buffer-5.2.1.tgz
	https://registry.npmjs.org/safer-buffer/-/safer-buffer-2.1.2.tgz
	https://registry.npmjs.org/sanitize-filename/-/sanitize-filename-1.6.3.tgz
	https://registry.npmjs.org/sax/-/sax-1.4.1.tgz
	https://registry.npmjs.org/scheduler/-/scheduler-0.26.0.tgz
	https://registry.npmjs.org/select-dom/-/select-dom-9.4.0.tgz
	https://registry.npmjs.org/semver/-/semver-5.7.2.tgz
	https://registry.npmjs.org/semver/-/semver-6.3.1.tgz
	https://registry.npmjs.org/semver/-/semver-7.7.2.tgz
	https://registry.npmjs.org/semver/-/semver-7.7.4.tgz
	https://registry.npmjs.org/semver-compare/-/semver-compare-1.0.0.tgz
	https://registry.npmjs.org/send/-/send-1.2.1.tgz
	https://registry.npmjs.org/serialize-error/-/serialize-error-13.0.1.tgz
	https://registry.npmjs.org/serialize-error/-/serialize-error-7.0.1.tgz
	https://registry.npmjs.org/serve-static/-/serve-static-2.2.1.tgz
	https://registry.npmjs.org/setprototypeof/-/setprototypeof-1.2.0.tgz
	https://registry.npmjs.org/shadcn/-/shadcn-4.1.0.tgz
	https://registry.npmjs.org/shebang-command/-/shebang-command-2.0.0.tgz
	https://registry.npmjs.org/shebang-regex/-/shebang-regex-3.0.0.tgz
	https://registry.npmjs.org/side-channel/-/side-channel-1.1.0.tgz
	https://registry.npmjs.org/side-channel-list/-/side-channel-list-1.0.0.tgz
	https://registry.npmjs.org/side-channel-map/-/side-channel-map-1.0.1.tgz
	https://registry.npmjs.org/side-channel-weakmap/-/side-channel-weakmap-1.0.2.tgz
	https://registry.npmjs.org/signal-exit/-/signal-exit-3.0.7.tgz
	https://registry.npmjs.org/signal-exit/-/signal-exit-4.1.0.tgz
	https://registry.npmjs.org/simple-update-notifier/-/simple-update-notifier-2.0.0.tgz
	https://registry.npmjs.org/sisteransi/-/sisteransi-1.0.5.tgz
	https://registry.npmjs.org/slice-ansi/-/slice-ansi-3.0.0.tgz
	https://registry.npmjs.org/slice-ansi/-/slice-ansi-5.0.0.tgz
	https://registry.npmjs.org/smart-buffer/-/smart-buffer-4.2.0.tgz
	https://registry.npmjs.org/socks/-/socks-2.8.6.tgz
	https://registry.npmjs.org/socks-proxy-agent/-/socks-proxy-agent-7.0.0.tgz
	https://registry.npmjs.org/sonner/-/sonner-2.0.7.tgz
	https://registry.npmjs.org/sort-keys/-/sort-keys-1.1.2.tgz
	https://registry.npmjs.org/sort-keys-length/-/sort-keys-length-1.0.1.tgz
	https://registry.npmjs.org/source-map/-/source-map-0.6.1.tgz
	https://registry.npmjs.org/source-map-js/-/source-map-js-1.2.1.tgz
	https://registry.npmjs.org/source-map-support/-/source-map-support-0.5.21.tgz
	https://registry.npmjs.org/space-separated-tokens/-/space-separated-tokens-2.0.2.tgz
	https://registry.npmjs.org/sprintf-js/-/sprintf-js-1.1.3.tgz
	https://registry.npmjs.org/ssri/-/ssri-9.0.1.tgz
	https://registry.npmjs.org/stat-mode/-/stat-mode-1.0.0.tgz
	https://registry.npmjs.org/statuses/-/statuses-2.0.2.tgz
	https://registry.npmjs.org/stdin-discarder/-/stdin-discarder-0.2.2.tgz
	https://registry.npmjs.org/strict-event-emitter/-/strict-event-emitter-0.5.1.tgz
	https://registry.npmjs.org/string-width/-/string-width-4.2.3.tgz
	https://registry.npmjs.org/string-width/-/string-width-5.1.2.tgz
	https://registry.npmjs.org/string-width/-/string-width-7.2.0.tgz
	https://registry.npmjs.org/string_decoder/-/string_decoder-1.1.1.tgz
	https://registry.npmjs.org/string_decoder/-/string_decoder-1.3.0.tgz
	https://registry.npmjs.org/stringify-entities/-/stringify-entities-4.0.4.tgz
	https://registry.npmjs.org/stringify-object/-/stringify-object-5.0.0.tgz
	https://registry.npmjs.org/strip-ansi/-/strip-ansi-6.0.1.tgz
	https://registry.npmjs.org/strip-ansi/-/strip-ansi-7.1.0.tgz
	https://registry.npmjs.org/strip-bom/-/strip-bom-3.0.0.tgz
	https://registry.npmjs.org/strip-final-newline/-/strip-final-newline-2.0.0.tgz
	https://registry.npmjs.org/strip-final-newline/-/strip-final-newline-4.0.0.tgz
	https://registry.npmjs.org/strnum/-/strnum-2.2.1.tgz
	https://registry.npmjs.org/stubborn-fs/-/stubborn-fs-1.2.5.tgz
	https://registry.npmjs.org/style-to-js/-/style-to-js-1.1.18.tgz
	https://registry.npmjs.org/style-to-object/-/style-to-object-1.0.11.tgz
	https://registry.npmjs.org/sumchecker/-/sumchecker-3.0.1.tgz
	https://registry.npmjs.org/super-regex/-/super-regex-0.2.0.tgz
	https://registry.npmjs.org/supports-color/-/supports-color-7.2.0.tgz
	https://registry.npmjs.org/tagged-tag/-/tagged-tag-1.0.0.tgz
	https://registry.npmjs.org/tailwind-merge/-/tailwind-merge-3.3.1.tgz
	https://registry.npmjs.org/tailwindcss/-/tailwindcss-4.2.2.tgz
	https://registry.npmjs.org/tapable/-/tapable-2.3.0.tgz
	https://registry.npmjs.org/tar/-/tar-6.2.1.tgz
	https://registry.npmjs.org/tar/-/tar-7.5.16.tgz
	https://registry.npmjs.org/temp/-/temp-0.9.4.tgz
	https://registry.npmjs.org/temp-file/-/temp-file-3.4.0.tgz
	https://registry.npmjs.org/time-span/-/time-span-5.1.0.tgz
	https://registry.npmjs.org/tiny-async-pool/-/tiny-async-pool-1.3.0.tgz
	https://registry.npmjs.org/tiny-invariant/-/tiny-invariant-1.3.3.tgz
	https://registry.npmjs.org/tiny-typed-emitter/-/tiny-typed-emitter-2.1.0.tgz
	https://registry.npmjs.org/tinyglobby/-/tinyglobby-0.2.15.tgz
	https://registry.npmjs.org/tinypool/-/tinypool-2.1.0.tgz
	https://registry.npmjs.org/tldts/-/tldts-7.0.27.tgz
	https://registry.npmjs.org/tldts-core/-/tldts-core-7.0.27.tgz
	https://registry.npmjs.org/tmp/-/tmp-0.2.3.tgz
	https://registry.npmjs.org/tmp-promise/-/tmp-promise-3.0.3.tgz
	https://registry.npmjs.org/to-regex-range/-/to-regex-range-5.0.1.tgz
	https://registry.npmjs.org/toidentifier/-/toidentifier-1.0.1.tgz
	https://registry.npmjs.org/tough-cookie/-/tough-cookie-6.0.1.tgz
	https://registry.npmjs.org/trim-lines/-/trim-lines-3.0.1.tgz
	https://registry.npmjs.org/trough/-/trough-2.2.0.tgz
	https://registry.npmjs.org/truncate-utf8-bytes/-/truncate-utf8-bytes-1.0.2.tgz
	https://registry.npmjs.org/ts-morph/-/ts-morph-26.0.0.tgz
	https://registry.npmjs.org/tsconfig-paths/-/tsconfig-paths-4.2.0.tgz
	https://registry.npmjs.org/tslib/-/tslib-2.8.1.tgz
	https://registry.npmjs.org/tw-animate-css/-/tw-animate-css-1.4.0.tgz
	https://registry.npmjs.org/type-fest/-/type-fest-0.13.1.tgz
	https://registry.npmjs.org/type-fest/-/type-fest-4.41.0.tgz
	https://registry.npmjs.org/type-fest/-/type-fest-5.2.0.tgz
	https://registry.npmjs.org/type-fest/-/type-fest-5.4.4.tgz
	https://registry.npmjs.org/type-is/-/type-is-2.0.1.tgz
	https://registry.npmjs.org/typed-query-selector/-/typed-query-selector-2.12.0.tgz
	https://registry.npmjs.org/typescript/-/typescript-5.8.3.tgz
	https://registry.npmjs.org/typescript/-/typescript-7.0.2.tgz
	https://registry.npmjs.org/uint8array-extras/-/uint8array-extras-1.4.0.tgz
	https://registry.npmjs.org/undici/-/undici-6.26.0.tgz
	https://registry.npmjs.org/undici/-/undici-7.25.0.tgz
	https://registry.npmjs.org/undici-types/-/undici-types-6.21.0.tgz
	https://registry.npmjs.org/undici-types/-/undici-types-7.16.0.tgz
	https://registry.npmjs.org/unicorn-magic/-/unicorn-magic-0.3.0.tgz
	https://registry.npmjs.org/unified/-/unified-11.0.5.tgz
	https://registry.npmjs.org/unique-filename/-/unique-filename-2.0.1.tgz
	https://registry.npmjs.org/unique-slug/-/unique-slug-3.0.0.tgz
	https://registry.npmjs.org/unist-util-is/-/unist-util-is-6.0.1.tgz
	https://registry.npmjs.org/unist-util-position/-/unist-util-position-5.0.0.tgz
	https://registry.npmjs.org/unist-util-stringify-position/-/unist-util-stringify-position-4.0.0.tgz
	https://registry.npmjs.org/unist-util-visit/-/unist-util-visit-5.0.0.tgz
	https://registry.npmjs.org/unist-util-visit-parents/-/unist-util-visit-parents-6.0.2.tgz
	https://registry.npmjs.org/universalify/-/universalify-0.1.2.tgz
	https://registry.npmjs.org/universalify/-/universalify-2.0.1.tgz
	https://registry.npmjs.org/unpipe/-/unpipe-1.0.0.tgz
	https://registry.npmjs.org/until-async/-/until-async-3.0.2.tgz
	https://registry.npmjs.org/unused-filename/-/unused-filename-4.0.1.tgz
	https://registry.npmjs.org/unzipper/-/unzipper-0.12.3.tgz
	https://registry.npmjs.org/update-browserslist-db/-/update-browserslist-db-1.2.3.tgz
	https://registry.npmjs.org/uri-js/-/uri-js-4.4.1.tgz
	https://registry.npmjs.org/use-debounce/-/use-debounce-10.0.6.tgz
	https://registry.npmjs.org/use-sync-external-store/-/use-sync-external-store-1.5.0.tgz
	https://registry.npmjs.org/use-sync-external-store/-/use-sync-external-store-1.6.0.tgz
	https://registry.npmjs.org/utf8-byte-length/-/utf8-byte-length-1.0.5.tgz
	https://registry.npmjs.org/util-deprecate/-/util-deprecate-1.0.2.tgz
	https://registry.npmjs.org/validate-npm-package-name/-/validate-npm-package-name-7.0.2.tgz
	https://registry.npmjs.org/vary/-/vary-1.1.2.tgz
	https://registry.npmjs.org/verror/-/verror-1.10.1.tgz
	https://registry.npmjs.org/vfile/-/vfile-6.0.3.tgz
	https://registry.npmjs.org/vfile-location/-/vfile-location-5.0.3.tgz
	https://registry.npmjs.org/vfile-message/-/vfile-message-4.0.3.tgz
	https://registry.npmjs.org/vite/-/vite-8.0.1.tgz
	https://registry.npmjs.org/vite-plugin-singlefile/-/vite-plugin-singlefile-2.3.2.tgz
	https://registry.npmjs.org/wcwidth/-/wcwidth-1.0.1.tgz
	https://registry.npmjs.org/web-namespaces/-/web-namespaces-2.0.1.tgz
	https://registry.npmjs.org/web-streams-polyfill/-/web-streams-polyfill-3.3.3.tgz
	https://registry.npmjs.org/webcrypto-core/-/webcrypto-core-1.9.2.tgz
	https://registry.npmjs.org/when-exit/-/when-exit-2.1.4.tgz
	https://registry.npmjs.org/which/-/which-2.0.2.tgz
	https://registry.npmjs.org/which/-/which-4.0.0.tgz
	https://registry.npmjs.org/which/-/which-5.0.0.tgz
	https://registry.npmjs.org/which/-/which-6.0.1.tgz
	https://registry.npmjs.org/wouter/-/wouter-3.7.1.tgz
	https://registry.npmjs.org/wrap-ansi/-/wrap-ansi-6.2.0.tgz
	https://registry.npmjs.org/wrap-ansi/-/wrap-ansi-7.0.0.tgz
	https://registry.npmjs.org/wrap-ansi/-/wrap-ansi-8.1.0.tgz
	https://registry.npmjs.org/wrappy/-/wrappy-1.0.2.tgz
	https://registry.npmjs.org/wsl-utils/-/wsl-utils-0.3.1.tgz
	https://registry.npmjs.org/xmlbuilder/-/xmlbuilder-15.1.1.tgz
	https://registry.npmjs.org/y18n/-/y18n-5.0.8.tgz
	https://registry.npmjs.org/yallist/-/yallist-3.1.1.tgz
	https://registry.npmjs.org/yallist/-/yallist-4.0.0.tgz
	https://registry.npmjs.org/yallist/-/yallist-5.0.0.tgz
	https://registry.npmjs.org/yargs/-/yargs-17.7.2.tgz
	https://registry.npmjs.org/yargs-parser/-/yargs-parser-21.1.1.tgz
	https://registry.npmjs.org/yocto-queue/-/yocto-queue-0.1.0.tgz
	https://registry.npmjs.org/yocto-queue/-/yocto-queue-1.2.1.tgz
	https://registry.npmjs.org/yoctocolors/-/yoctocolors-2.1.2.tgz
	https://registry.npmjs.org/yoctocolors-cjs/-/yoctocolors-cjs-2.1.3.tgz
	https://registry.npmjs.org/zod/-/zod-3.25.76.tgz
	https://registry.npmjs.org/zod-to-json-schema/-/zod-to-json-schema-3.25.1.tgz
	https://registry.npmjs.org/zustand/-/zustand-5.0.7.tgz
	https://registry.npmjs.org/zwitch/-/zwitch-2.0.4.tgz
"
SRC_URI="
	https://github.com/zoidsh/meru/archive/refs/tags/v${PV}.tar.gz
		-> ${P}.tar.gz
	${BUN_TARBALLS}
"

S="${WORKDIR}/${P}"

# Upstream Meru is AGPL-3.0-or-later. The bundled npm dependencies carry their
# own (compatible) licenses; we take the head project's and don't enumerate the
# vendored tree -- that's upstream's concern, not ours.
LICENSE="AGPL-3+"
SLOT="0"
KEYWORDS="~amd64"
# debug: the from-source app is unpacked, so @electron-toolkit's is.dev is always
# true. The no-dev-server patch reroutes that to the MERU_DEV env var, which the
# wrapper sets from this flag. Off (default) is a clean production run; on gives
# devtools and the hidden developer menu items back.
IUSE="debug"

# System Electron 43 supplies the runtime. Nothing else: rolldown externalizes
# only "electron", so build-js/ is self-contained and there is no runtime
# node_modules to install.
RDEPEND="dev-util/electron-bin:${ELECTRON_SLOT}"
# bun runs upstream's rolldown/vite bundler; python runs the vendoring helper
# (python-any-r1). Neither fetches anything: deps are pre-fetched distfiles and
# Electron is a system dep, so the build needs no network.
BDEPEND="
	dev-lang/bun-bin
	${PYTHON_DEPS}
"

# no-phone-home: strips the licensing/trial phone-home and the electron-updater
#   check (see the patch header for why the Pro gates go with it).
# no-dev-server: makes the unpacked build run as production instead of loading
#   the nonexistent vite dev server; dev mode moves to the MERU_DEV env var.
PATCHES=(
	"${FILESDIR}/${P}-no-phone-home.patch"
	"${FILESDIR}/${P}-no-dev-server.patch"
)

# Modules the phone-home removal deletes wholesale. They are rm'd here rather
# than in the patch: carrying ~700 lines of doomed source as removed lines made
# the patch twice the size for no information.
MERU_PHONE_HOME_MODULES=(
	packages/app/api-client.ts
	packages/app/license-key.ts
	packages/app/trial.ts
	packages/renderer-main/routes/settings/license.tsx
)

pkg_setup() {
	python-any-r1_pkg_setup
}

src_unpack() {
	# Only the upstream source is unpacked; the dependency tarballs stay in
	# DISTDIR and are consumed by bun-vendor-lock.py in src_prepare.
	unpack "${P}.tar.gz"
}

src_prepare() {
	# Before the patch, so it only has to fix up the referrers. rm errors out on
	# a missing path, which is the failure we want: if a bump renames one of
	# these, the build stops instead of silently keeping the licensing client.
	rm "${MERU_PHONE_HOME_MODULES[@]}" || die "phone-home module list is stale"

	default

	# Assemble node_modules offline from the per-dependency SRC_URI tarballs:
	# extract each to the node_modules path its lockfile key names, symlink the
	# packages/* workspaces, and apply bun's patchedDependencies. Every tarball
	# is checked against the lockfile's sha512 on the way in.
	"${PYTHON}" "${FILESDIR}"/bun-vendor-lock.py bun.lock "${DISTDIR}" || die
}

src_compile() {
	# Bundle main, the three preloads, and the three renderers into build-js/.
	# --no-install turns any gap in the materialized node_modules into a build
	# error rather than a fetch (bun's default is auto-install when node_modules
	# is absent). HOME and the cache dir are scoped to $T as belt-and-braces.
	local -x HOME="${T}"
	local -x BUN_INSTALL_CACHE_DIR="${T}/bun-cache"
	bun run --no-install scripts/build.ts || die "bun build failed"
}

src_install() {
	local dest="/usr/lib/${PN}"
	insinto "${dest}"
	# package.json's "main" points Electron at build-js/app.js.
	doins package.json
	doins -r build-js
	doins -r static

	# Launch under system Electron 43; electron reads package.json -> build-js.
	# MERU_DEV drives the patched dev-mode switch: 0 (default) runs as production,
	# 1 (USE=debug) restores devtools and the developer menu items.
	make_wrapper "${PN}" \
		"env MERU_DEV=$(usex debug 1 0) electron-${ELECTRON_SLOT} ${dest}"

	newicon -s 512 build/icons/512x512.png "${PN}.png"
	# StartupWMClass must equal the app_id the running window reports, or the
	# shell falls back to a generic icon. Read off the live window with
	# WAYLAND_DEBUG (see plans/2026-07-24-meru-bun-maintenance.md), not guessed
	# from build.appId.
	make_desktop_entry "${PN}" "Meru" "${PN}" "Network;Office;Email;" \
		"StartupWMClass=meru"
}
