# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

ELECTRON_SLOT=43
# pnpm CLI pin (upstream package.json "packageManager"), fetched as a distfile
# and run with the in-sandbox node so the offline build needs no corepack
# download. scripts/signal-desktop-pnpm.py keeps this, PNPM_TARBALLS, and the
# ringrtc line below in sync with the lockfile on each bump.
PNPM_PV=11.5.2
# ringrtc's prebuilt native lib is downloaded by its npm install script, not
# shipped in the tarball; we carry it as its own distfile and place it in
# src_prepare. (libsignal-client + sqlcipher prebuilds ride inside their npm
# distfiles and load via node-gyp-build.)
RINGRTC_PV=2.69.7
# @signalapp/sqlcipher's native .node ships prebuilt inside its npm distfile;
# with USE=sqlcipher-source we build it from the upstream source instead
# (github signalapp/node-sqlcipher v${SQLCIPHER_PV} -- whose npm package ships
# NO source, only prebuilds/). Its C++ N-API addon links a Rust crypto-provider
# staticlib (deps/extension); those crates are vendored via the cargo eclass
# below. Builds on stable Rust (the upstream nightly pin is CI habit).
SQLCIPHER_PV=3.3.9
# @signalapp/libsignal-client's native .node likewise ships prebuilt; with
# USE=libsignal-source we build it from source instead (github signalapp/libsignal
# v${LIBSIGNAL_PV} == the shipped npm version -- its npm package ships only dist/
# +prebuilds/, so we fetch the GH tag). The neon cdylib links a BoringSSL fork
# (signalapp/boring, whose google/boringssl pin is BSSL_COMMIT); those crates are
# vendored below alongside sqlcipher's (one combined CRATES set both flags share).
# Also stable Rust; keep LIBSIGNAL_PV and the boring/curve25519/spqr GIT_CRATES in
# sync on a bump via scripts/signal-desktop-pnpm.py --libsignal-src (see the
# plans/2026-07-17-signal-desktop-libsignal-source-recipe.md runbook).
LIBSIGNAL_PV=0.97.3
BSSL_COMMIT="91a66a59b6c1435120ff83e245d7719411294386"
# CRATES / GIT_CRATES: the union of sqlcipher's and libsignal's crate sets, as
# emitted by scripts/signal-desktop-pnpm.py (pycargoebuild on each upstream, deduped
# by name@version). ${CARGO_CRATE_URIS} is listed under both USE flags below; portage
# dedups the shared URIs, so enabling either pulls the union (cargo builds only what
# each Cargo.lock references). Regenerate on any sqlcipher/libsignal bump.
CRATES="
	addr2line@0.25.1
	adler2@2.0.1
	aead@0.5.2
	aes-gcm-siv@0.11.1
	aes-gcm@0.10.3
	aes@0.8.4
	aho-corasick@1.1.4
	android_system_properties@0.1.5
	anes@0.1.6
	anstream@0.6.15
	anstream@1.0.0
	anstyle-parse@0.2.5
	anstyle-parse@1.0.0
	anstyle-query@1.1.1
	anstyle-query@1.1.5
	anstyle-wincon@3.0.11
	anstyle-wincon@3.0.4
	anstyle@1.0.14
	anstyle@1.0.8
	anyhow@1.0.103
	arbitrary@1.4.2
	argon2@0.5.3
	arrayvec@0.7.8
	asn1-rs-derive@0.6.0
	asn1-rs-impl@0.2.0
	asn1-rs@0.7.2
	asn1@0.24.1
	asn1_derive@0.24.1
	assert_cmd@2.2.2
	assert_matches@1.5.0
	async-compression@0.4.42
	async-trait@0.1.89
	atomic-take@1.1.0
	atomic-waker@1.1.2
	auto_enums@0.8.9
	autocfg@1.5.1
	backtrace@0.3.76
	base64@0.22.1
	base64ct@1.8.3
	bincode@1.3.3
	bindgen@0.72.1
	bit-set@0.8.0
	bit-vec@0.8.0
	bit-vec@0.9.1
	bitflags@1.3.2
	bitflags@2.13.0
	bitflags@2.6.0
	bitstream-io@1.10.0
	blake2@0.10.6
	block-buffer@0.10.4
	block-padding@0.3.3
	breakpad-symbols@0.22.2
	bs58@0.5.1
	bstr@1.12.3
	bumpalo@3.20.3
	bytes@1.12.0
	cachemap2@0.3.0
	cast@0.3.0
	cbc@0.1.2
	cbindgen@0.27.0
	cc@1.1.24
	cc@1.2.66
	cesu8@1.1.0
	cexpr@0.6.0
	cfg-if@1.0.0
	cfg-if@1.0.4
	chacha20@0.10.1
	chacha20@0.9.1
	chacha20poly1305@0.10.1
	chrono@0.4.45
	ciborium-io@0.2.2
	ciborium-ll@0.2.2
	ciborium@0.2.2
	cipher@0.4.4
	circular@0.3.0
	clang-sys@1.8.1
	clap-stdin@0.8.1
	clap@4.5.20
	clap@4.6.1
	clap_builder@4.5.20
	clap_builder@4.6.0
	clap_derive@4.6.1
	clap_lex@0.7.2
	clap_lex@1.1.0
	cmake@0.1.58
	colorchoice@1.0.2
	colorchoice@1.0.5
	combine@4.6.7
	compression-codecs@0.4.38
	compression-core@0.4.32
	const-oid@0.9.6
	const-str@1.1.0
	convert_case@0.10.0
	convert_case@0.4.0
	core-foundation-sys@0.8.7
	core-foundation@0.10.1
	core-models@0.0.5
	cpufeatures@0.2.14
	cpufeatures@0.2.17
	cpufeatures@0.3.0
	crc32fast@1.5.0
	criterion-plot@0.5.0
	criterion@0.5.1
	critical-section@1.2.0
	crossbeam-deque@0.8.7
	crossbeam-epoch@0.9.20
	crossbeam-utils@0.8.22
	crunchy@0.2.4
	crypto-common@0.1.6
	crypto-common@0.1.7
	ctr@0.9.2
	darling@0.20.11
	darling@0.23.0
	darling_core@0.20.11
	darling_core@0.23.0
	darling_macro@0.20.11
	darling_macro@0.23.0
	data-encoding-macro-internal@0.1.18
	data-encoding-macro@0.1.20
	data-encoding@2.11.0
	debugid@0.8.0
	defmt-macros@1.1.1
	defmt-parser@1.0.0
	defmt@1.1.1
	der-parser@10.0.0
	der@0.7.10
	deranged@0.5.8
	derive-where@1.6.1
	derive_arbitrary@1.4.2
	derive_builder@0.20.2
	derive_builder_core@0.20.2
	derive_builder_macro@0.20.2
	derive_more-impl@2.1.1
	derive_more@0.99.20
	derive_more@2.1.1
	derive_utils@0.15.1
	diff@0.1.13
	difflib@0.4.0
	digest@0.10.7
	dir-test-macros@0.4.1
	dir-test@0.4.1
	displaydoc@0.2.6
	downcast-rs@1.2.1
	dyn-clonable-impl@0.9.2
	dyn-clonable@0.9.2
	dyn-clone@1.0.20
	ed25519-dalek@2.2.0
	ed25519@2.2.3
	either@1.16.0
	encoding_rs@0.8.35
	env_filter@2.0.0
	env_logger@0.11.11
	equivalent@1.0.1
	equivalent@1.0.2
	errno@0.3.14
	errno@0.3.9
	fastrand@2.1.1
	fastrand@2.4.1
	fiat-crypto@0.2.9
	find-msvc-tools@0.1.9
	fixedbitset@0.5.7
	flate2@1.1.9
	fnv@1.0.7
	foldhash@0.1.5
	foreign-types-macros@0.2.3
	foreign-types-shared@0.3.1
	foreign-types@0.5.0
	form_urlencoded@1.2.2
	fs_extra@1.3.0
	fslock@0.2.1
	futures-channel@0.3.32
	futures-core@0.3.32
	futures-executor@0.3.32
	futures-io@0.3.32
	futures-macro@0.3.32
	futures-sink@0.3.32
	futures-task@0.3.32
	futures-util@0.3.32
	futures@0.3.32
	generic-array@0.14.7
	getrandom@0.2.15
	getrandom@0.2.17
	getrandom@0.3.4
	getrandom@0.4.3
	ghash@0.5.1
	gimli@0.32.3
	glob@0.3.3
	h2@0.4.15
	half@2.7.1
	hashbrown@0.12.3
	hashbrown@0.15.0
	hashbrown@0.15.5
	hashbrown@0.17.1
	hax-lib-macros-types@0.3.6
	hax-lib-macros@0.3.6
	hax-lib@0.3.6
	headers-core@0.3.0
	headers@0.4.1
	heck@0.4.1
	heck@0.5.0
	hermit-abi@0.5.2
	hex@0.4.3
	hickory-proto@0.26.1
	hkdf@0.12.4
	hmac@0.12.1
	home@0.5.12
	hpke-rs-crypto@0.6.1
	hpke-rs@0.6.1
	http-body-util@0.1.3
	http-body@1.0.1
	http@1.4.2
	httparse@1.10.1
	httpdate@1.0.3
	hyper-util@0.1.20
	hyper@1.10.1
	iana-time-zone-haiku@0.1.2
	iana-time-zone@0.1.65
	icu_collections@2.2.0
	icu_locale_core@2.2.0
	icu_normalizer@2.2.0
	icu_normalizer_data@2.2.0
	icu_properties@2.2.0
	icu_properties_data@2.2.0
	icu_provider@2.2.0
	ident_case@1.0.1
	idna@1.1.0
	idna_adapter@1.2.2
	indexmap@1.9.3
	indexmap@2.14.0
	indexmap@2.6.0
	inout@0.1.3
	inout@0.1.4
	intmap@3.1.3
	ipnet@2.12.0
	is-terminal@0.4.17
	is_terminal_polyfill@1.70.1
	is_terminal_polyfill@1.70.2
	itertools@0.10.5
	itertools@0.13.0
	itertools@0.14.0
	itertools@0.15.0
	itoa@1.0.11
	itoa@1.0.18
	jiff-static@0.2.31
	jiff@0.2.31
	jni-macros@0.22.4
	jni-sys-macros@0.4.1
	jni-sys@0.3.1
	jni-sys@0.4.1
	jni@0.21.1
	jni@0.22.4
	js-sys@0.3.103
	lazy_static@1.5.0
	libc@0.2.161
	libc@0.2.186
	libcrux-hacl-rs@0.0.4
	libcrux-hmac@0.0.6
	libcrux-intrinsics@0.0.6
	libcrux-macros@0.0.3
	libcrux-ml-kem@0.0.8
	libcrux-platform@0.0.3
	libcrux-secrets@0.0.5
	libcrux-sha2@0.0.6
	libcrux-sha3@0.0.8
	libcrux-traits@0.0.6
	libloading@0.8.9
	libz-sys@1.1.29
	linkme-impl@0.3.36
	linkme@0.3.36
	linux-raw-sys@0.12.1
	linux-raw-sys@0.4.14
	linux-raw-sys@0.4.15
	litemap@0.8.2
	log-panics@2.1.0
	log@0.4.22
	log@0.4.33
	macro_rules_attribute-proc_macro@0.2.2
	macro_rules_attribute@0.2.2
	matchers@0.2.0
	mediasan-common@0.5.3
	memchr@2.7.4
	memchr@2.8.2
	memmap2@0.9.11
	memo-map@0.3.3
	mime@0.3.17
	mime_guess@2.0.5
	minidump-common@0.22.2
	minidump-processor@0.22.1
	minidump-unwind@0.22.2
	minidump@0.22.2
	minijinja@2.21.0
	minimal-lexical@0.2.1
	miniz_oxide@0.8.9
	mio@1.2.1
	mp4san-derive@0.5.3
	mp4san@0.5.3
	multimap@0.10.1
	neon-macros@1.1.1
	neon@1.1.1
	nom-derive-impl@0.10.1
	nom-derive@0.10.1
	nom@7.1.3
	nonzero_ext@0.3.0
	nu-ansi-term@0.50.3
	num-bigint@0.4.8
	num-conv@0.2.2
	num-derive@0.4.2
	num-integer@0.1.46
	num-traits@0.2.19
	num_enum@0.7.6
	num_enum_derive@0.7.6
	object@0.37.3
	oid-registry@0.8.1
	once_cell@1.20.2
	once_cell@1.21.4
	once_cell_polyfill@1.70.2
	oorandom@11.1.5
	opaque-debug@0.3.1
	openssl-macros@0.1.1
	openssl-probe@0.2.1
	partial-default-derive@0.1.0
	partial-default@0.1.0
	password-hash@0.5.0
	paste@1.0.15
	pastey@0.2.3
	pbjson-build@0.9.0
	pbjson-types@0.9.0
	pbjson@0.9.0
	pbkdf2@0.12.2
	pem@3.0.6
	percent-encoding@2.3.2
	pest@2.8.7
	pest_derive@2.8.7
	pest_generator@2.8.7
	pest_meta@2.8.7
	petgraph@0.8.3
	phf@0.11.3
	phf_codegen@0.11.3
	phf_generator@0.11.3
	phf_shared@0.11.3
	pin-project-internal@1.1.13
	pin-project-lite@0.2.17
	pin-project@1.1.13
	pkcs8@0.10.2
	pkg-config@0.3.33
	plotters-backend@0.3.7
	plotters-svg@0.3.7
	plotters@0.3.7
	poly1305@0.8.0
	polyval@0.6.2
	portable-atomic-util@0.2.7
	portable-atomic@1.13.1
	potential_utf@0.1.5
	powerfmt@0.2.0
	ppv-lite86@0.2.21
	predicates-core@1.0.10
	predicates-tree@1.0.13
	predicates@3.1.4
	pretty_assertions@1.4.1
	prettyplease@0.2.37
	proc-macro-crate@3.5.0
	proc-macro-error-attr2@2.0.0
	proc-macro-error2@2.0.1
	proc-macro2@1.0.106
	proc-macro2@1.0.88
	procfs-core@0.17.0
	proptest-arbitrary-interop@0.1.0
	proptest@1.11.0
	prost-build@0.14.4
	prost-derive@0.14.4
	prost-types@0.14.4
	prost@0.14.4
	protobuf-codegen@3.7.2
	protobuf-parse@3.7.2
	protobuf-support@3.7.2
	protobuf@3.7.2
	quick-error@1.2.3
	quote@1.0.37
	quote@1.0.46
	r-efi@5.3.0
	r-efi@6.0.0
	rand@0.10.2
	rand@0.8.6
	rand@0.9.4
	rand_chacha@0.9.0
	rand_core@0.10.1
	rand_core@0.6.4
	rand_core@0.9.5
	rand_xorshift@0.4.0
	range-map@0.2.0
	rangemap@1.7.1
	rayon-core@1.13.0
	rayon@1.12.0
	rcgen@0.14.8
	ref-cast-impl@1.0.25
	ref-cast@1.0.25
	regex-automata@0.4.14
	regex-syntax@0.8.11
	regex@1.12.4
	ring@0.17.14
	rustc-demangle@0.1.27
	rustc-hash@2.1.3
	rustc_version@0.4.1
	rusticata-macros@4.1.0
	rustix@0.38.37
	rustix@0.38.44
	rustix@1.1.4
	rustls-native-certs@0.8.4
	rustls-pki-types@1.15.0
	rustls-platform-verifier-android@0.1.1
	rustls-platform-verifier@0.5.3
	rustls-webpki@0.103.13
	rustls@0.23.41
	rustversion@1.0.23
	rusty-fork@0.3.1
	ryu@1.0.18
	ryu@1.0.23
	same-file@1.0.6
	schannel@0.1.29
	schemars@0.9.0
	schemars@1.2.1
	scoped-tls@1.0.1
	scopeguard@1.2.0
	scroll@0.12.0
	scroll_derive@0.12.1
	security-framework-sys@2.17.0
	security-framework@3.7.0
	semver@1.0.28
	send_wrapper@0.6.0
	serde@1.0.210
	serde@1.0.228
	serde_core@1.0.228
	serde_derive@1.0.210
	serde_derive@1.0.228
	serde_json5@0.2.1
	serde_json@1.0.129
	serde_json@1.0.150
	serde_spanned@0.6.8
	serde_urlencoded@0.7.1
	serde_with@3.21.0
	serde_with_macros@3.21.0
	sha1@0.10.6
	sha1_smol@1.0.1
	sha2-asm@0.6.4
	sha2@0.10.8
	sha2@0.10.9
	sharded-slab@0.1.7
	shlex@1.3.0
	shlex@2.0.1
	signature@2.2.0
	simd-adler32@0.3.9
	simd_cesu8@1.1.1
	simdutf8@0.1.5
	siphasher@1.0.3
	slab@0.4.12
	smallvec@1.15.2
	smart-default@0.7.1
	snow@0.10.0
	socket2@0.6.4
	socks5-proto@0.4.1
	socks5-server@0.10.1
	sorted-vec@0.8.10
	spki@0.7.3
	stable_deref_trait@1.2.1
	static_assertions@1.1.0
	strsim@0.11.1
	strum@0.28.0
	strum_macros@0.28.0
	subtle@2.6.1
	syn-mid@0.6.1
	syn@1.0.109
	syn@2.0.118
	syn@2.0.79
	sync_wrapper@1.0.2
	synstructure@0.13.2
	tempfile@3.13.0
	tempfile@3.27.0
	termtree@0.5.1
	test-case-core@3.3.1
	test-case-macros@3.3.1
	test-case@3.3.1
	test-log-core@0.2.21
	test-log-macros@0.2.21
	test-log@0.2.21
	testing_logger@0.1.1
	thiserror-impl@1.0.69
	thiserror-impl@2.0.18
	thiserror@1.0.69
	thiserror@2.0.18
	thread_local@1.1.9
	time-core@0.1.9
	time-macros@0.2.31
	time@0.3.53
	tinystr@0.8.3
	tinytemplate@1.2.1
	tinyvec@1.11.0
	tinyvec@1.8.0
	tinyvec_macros@0.1.1
	tls-parser@0.12.2
	tokio-macros@2.7.0
	tokio-socks@0.5.3
	tokio-stream@0.1.18
	tokio-tungstenite@0.29.0
	tokio-util@0.7.18
	tokio@1.52.3
	toml@0.8.19
	toml_datetime@0.6.8
	toml_datetime@1.1.1+spec-1.1.0
	toml_edit@0.22.22
	toml_edit@0.25.12+spec-1.1.0
	toml_parser@1.1.2+spec-1.1.0
	tonic-build@0.14.6
	tonic-prost-build@0.14.6
	tonic-prost@0.14.6
	tonic@0.14.6
	tower-layer@0.3.3
	tower-service@0.3.3
	tracing-attributes@0.1.31
	tracing-core@0.1.36
	tracing-log@0.2.0
	tracing-subscriber@0.3.23
	tracing@0.1.44
	try-lock@0.2.5
	tungstenite@0.29.0
	typenum@1.17.0
	typenum@1.20.1
	ucd-trie@0.1.7
	unarray@0.1.4
	unicase@2.9.0
	unicode-ident@1.0.13
	unicode-ident@1.0.24
	unicode-normalization@0.1.24
	unicode-segmentation@1.12.0
	unicode-segmentation@1.13.3
	unicode-xid@0.2.6
	universal-hash@0.5.1
	untrusted@0.9.0
	url@2.5.8
	utf8_iter@1.0.4
	utf8parse@0.2.2
	uuid@1.23.4
	valuable@0.1.1
	vcpkg@0.2.15
	version_check@0.9.5
	visibility@0.1.1
	wait-timeout@0.2.1
	walkdir@2.5.0
	want@0.3.1
	warp@0.4.3
	wasi@0.11.0+wasi-snapshot-preview1
	wasi@0.11.1+wasi-snapshot-preview1
	wasip2@1.0.4+wasi-0.2.12
	wasm-bindgen-macro-support@0.2.126
	wasm-bindgen-macro@0.2.126
	wasm-bindgen-shared@0.2.126
	wasm-bindgen@0.2.126
	web-sys@0.3.103
	webpki-root-certs@0.26.11
	webpki-root-certs@1.0.8
	webpsan@0.5.3
	which@4.4.2
	winapi-i686-pc-windows-gnu@0.4.0
	winapi-util@0.1.11
	winapi-x86_64-pc-windows-gnu@0.4.0
	winapi@0.3.9
	windows-core@0.62.2
	windows-implement@0.60.2
	windows-interface@0.59.3
	windows-link@0.2.1
	windows-result@0.4.1
	windows-strings@0.5.1
	windows-sys@0.45.0
	windows-sys@0.52.0
	windows-sys@0.59.0
	windows-sys@0.61.2
	windows-targets@0.42.2
	windows-targets@0.52.6
	windows_aarch64_gnullvm@0.42.2
	windows_aarch64_gnullvm@0.52.6
	windows_aarch64_msvc@0.42.2
	windows_aarch64_msvc@0.52.6
	windows_i686_gnu@0.42.2
	windows_i686_gnu@0.52.6
	windows_i686_gnullvm@0.52.6
	windows_i686_msvc@0.42.2
	windows_i686_msvc@0.52.6
	windows_x86_64_gnu@0.42.2
	windows_x86_64_gnu@0.52.6
	windows_x86_64_gnullvm@0.42.2
	windows_x86_64_gnullvm@0.52.6
	windows_x86_64_msvc@0.42.2
	windows_x86_64_msvc@0.52.6
	winnow@0.6.20
	winnow@1.0.3
	wit-bindgen@0.57.1
	writeable@0.6.3
	x25519-dalek@2.0.1
	x509-parser@0.18.1
	yansi@1.0.1
	yasna@0.6.0
	yoke-derive@0.8.2
	yoke@0.8.3
	zerocopy-derive@0.8.53
	zerocopy@0.8.53
	zerofrom-derive@0.1.7
	zerofrom@0.1.8
	zeroize@1.9.0
	zeroize_derive@1.5.0
	zerotrie@0.2.4
	zerovec-derive@0.11.3
	zerovec@0.11.6
	zmij@1.0.21
"
declare -A GIT_CRATES=(
	[boring]='https://github.com/signalapp/boring;2c157897feea0c54f5eca93407a157fa90703b5f;boring-%commit%/boring'
	[boring-sys]='https://github.com/signalapp/boring;2c157897feea0c54f5eca93407a157fa90703b5f;boring-%commit%/boring-sys'
	[curve25519-dalek]='https://github.com/signalapp/curve25519-dalek;7c6d34756355a3566a704da84dce7b1c039a6572;curve25519-dalek-%commit%/curve25519-dalek'
	[curve25519-dalek-derive]='https://github.com/signalapp/curve25519-dalek;7c6d34756355a3566a704da84dce7b1c039a6572;curve25519-dalek-%commit%/curve25519-dalek-derive'
	[signal-tokenizer]='https://github.com/signalapp/Signal-FTS5-Extension;a2a00359b1c0987e9b167855ebf0cd93342fd26e;Signal-FTS5-Extension-%commit%'
	[spqr]='https://github.com/signalapp/SparsePostQuantumRatchet;f2589fef855c10f39d72634dab3d14654dd410bf;SparsePostQuantumRatchet-%commit%'
	[tokio-boring]='https://github.com/signalapp/boring;2c157897feea0c54f5eca93407a157fa90703b5f;boring-%commit%/tokio-boring'
)
PYTHON_COMPAT=( python3_{11..15} )

# cargo is OPTIONAL here: only USE=sqlcipher-source / USE=libsignal-source pull
# Rust and vendor the crates above, and CARGO_OPTIONAL stops the eclass exporting
# its own phase functions (this ebuild drives the vendored builds by hand in
# src_compile).
CARGO_OPTIONAL=1
# Both native builds run on stable Rust despite upstream's nightly rust-toolchain
# pins (CI habit -- no #![feature] gates; libsignal's workspace rust-version=1.88,
# and GURU's dev-libs/libsignal-ffi ships RUST_MIN_VER=1.88.0). portage's
# /usr/bin/cargo ignores the in-tree rust-toolchain, so don't "fix" this to nightly.
RUST_MIN_VER="1.88.0"
inherit cargo desktop python-any-r1 wrapper xdg

DESCRIPTION="Private messenger by Signal (from source, system Electron)"
HOMEPAGE="https://signal.org/ https://github.com/signalapp/Signal-Desktop"
# Upstream TypeScript/JS source plus every pnpm dependency fetched individually
# from registry.npmjs.org (like Rust CRATES) -- no self-hosted node_modules blob.
# src_prepare rewrites pnpm-lock.yaml so each dep resolves to its local distfile,
# then runs the pinned pnpm `install --offline --ignore-scripts`. The @signalapp
# native modules are prebuilt (ringrtc via its own distfile below).
# (full write-up: plans/2026-07-16-signal-desktop-from-source-design.md)
PNPM_TARBALLS="
	https://registry.npmjs.org/7zip-bin/-/7zip-bin-5.2.0.tgz
	https://registry.npmjs.org/abbrev/-/abbrev-4.0.0.tgz
	https://registry.npmjs.org/abort-controller/-/abort-controller-3.0.0.tgz
	https://registry.npmjs.org/acorn/-/acorn-8.17.0.tgz
	https://registry.npmjs.org/acorn-jsx/-/acorn-jsx-5.3.2.tgz
	https://registry.npmjs.org/acorn-walk/-/acorn-walk-8.3.5.tgz
	https://registry.npmjs.org/@adobe/css-tools/-/css-tools-4.4.4.tgz -> adobe-css-tools-4.4.4.tgz
	https://registry.npmjs.org/agent-base/-/agent-base-6.0.2.tgz
	https://registry.npmjs.org/agent-base/-/agent-base-7.1.4.tgz
	https://registry.npmjs.org/aggregate-error/-/aggregate-error-3.1.0.tgz
	https://registry.npmjs.org/ajv/-/ajv-6.14.0.tgz
	https://registry.npmjs.org/ajv/-/ajv-8.18.0.tgz
	https://registry.npmjs.org/ajv-formats/-/ajv-formats-2.1.1.tgz
	https://registry.npmjs.org/ajv-keywords/-/ajv-keywords-3.5.2.tgz
	https://registry.npmjs.org/ajv-keywords/-/ajv-keywords-5.1.0.tgz
	https://registry.npmjs.org/@alloc/quick-lru/-/quick-lru-5.2.0.tgz -> alloc-quick-lru-5.2.0.tgz
	https://registry.npmjs.org/@andrewbranch/untar.js/-/untar.js-1.0.3.tgz -> andrewbranch-untar.js-1.0.3.tgz
	https://registry.npmjs.org/ansi-align/-/ansi-align-2.0.0.tgz
	https://registry.npmjs.org/ansi-colors/-/ansi-colors-4.1.3.tgz
	https://registry.npmjs.org/ansi-escapes/-/ansi-escapes-4.3.2.tgz
	https://registry.npmjs.org/ansi-escapes/-/ansi-escapes-6.2.1.tgz
	https://registry.npmjs.org/ansi-html-community/-/ansi-html-community-0.0.8.tgz
	https://registry.npmjs.org/ansi-regex/-/ansi-regex-3.0.1.tgz
	https://registry.npmjs.org/ansi-regex/-/ansi-regex-4.1.1.tgz
	https://registry.npmjs.org/ansi-regex/-/ansi-regex-5.0.1.tgz
	https://registry.npmjs.org/ansi-regex/-/ansi-regex-6.2.2.tgz
	https://registry.npmjs.org/ansi-styles/-/ansi-styles-3.2.1.tgz
	https://registry.npmjs.org/ansi-styles/-/ansi-styles-4.3.0.tgz
	https://registry.npmjs.org/ansi-styles/-/ansi-styles-5.2.0.tgz
	https://registry.npmjs.org/ansi-styles/-/ansi-styles-6.2.3.tgz
	https://registry.npmjs.org/ansis/-/ansis-4.3.1.tgz
	https://registry.npmjs.org/any-promise/-/any-promise-1.3.0.tgz
	https://registry.npmjs.org/anymatch/-/anymatch-3.1.3.tgz
	https://registry.npmjs.org/app-builder-bin/-/app-builder-bin-5.0.0-alpha.12.tgz
	https://registry.npmjs.org/app-builder-lib/-/app-builder-lib-26.11.1.tgz
	https://registry.npmjs.org/append-transform/-/append-transform-2.0.0.tgz
	https://registry.npmjs.org/archy/-/archy-1.0.0.tgz
	https://registry.npmjs.org/@arethetypeswrong/core/-/core-0.18.4.tgz -> arethetypeswrong-core-0.18.4.tgz
	https://registry.npmjs.org/arg/-/arg-4.1.0.tgz
	https://registry.npmjs.org/arg/-/arg-4.1.3.tgz
	https://registry.npmjs.org/argparse/-/argparse-1.0.10.tgz
	https://registry.npmjs.org/argparse/-/argparse-2.0.1.tgz
	https://registry.npmjs.org/aria-hidden/-/aria-hidden-1.2.6.tgz
	https://registry.npmjs.org/aria-query/-/aria-query-5.3.0.tgz
	https://registry.npmjs.org/aria-query/-/aria-query-5.3.2.tgz
	https://registry.npmjs.org/array-buffer-byte-length/-/array-buffer-byte-length-1.0.2.tgz
	https://registry.npmjs.org/array-includes/-/array-includes-3.1.9.tgz
	https://registry.npmjs.org/array-union/-/array-union-2.1.0.tgz
	https://registry.npmjs.org/array.prototype.findlastindex/-/array.prototype.findlastindex-1.2.6.tgz
	https://registry.npmjs.org/array.prototype.flat/-/array.prototype.flat-1.3.3.tgz
	https://registry.npmjs.org/array.prototype.flatmap/-/array.prototype.flatmap-1.3.3.tgz
	https://registry.npmjs.org/array.prototype.tosorted/-/array.prototype.tosorted-1.1.4.tgz
	https://registry.npmjs.org/arraybuffer.prototype.slice/-/arraybuffer.prototype.slice-1.0.4.tgz
	https://registry.npmjs.org/assert-plus/-/assert-plus-1.0.0.tgz
	https://registry.npmjs.org/assertion-error/-/assertion-error-2.0.1.tgz
	https://registry.npmjs.org/ast-kit/-/ast-kit-3.0.0.tgz
	https://registry.npmjs.org/ast-types/-/ast-types-0.16.1.tgz
	https://registry.npmjs.org/ast-types-flow/-/ast-types-flow-0.0.8.tgz
	https://registry.npmjs.org/astral-regex/-/astral-regex-2.0.0.tgz
	https://registry.npmjs.org/async/-/async-2.6.4.tgz
	https://registry.npmjs.org/async/-/async-3.2.6.tgz
	https://registry.npmjs.org/async-exit-hook/-/async-exit-hook-2.0.1.tgz
	https://registry.npmjs.org/async-function/-/async-function-1.0.0.tgz
	https://registry.npmjs.org/async-retry/-/async-retry-1.2.3.tgz
	https://registry.npmjs.org/asynckit/-/asynckit-0.4.0.tgz
	https://registry.npmjs.org/at-least-node/-/at-least-node-1.0.0.tgz
	https://registry.npmjs.org/atomic-sleep/-/atomic-sleep-1.0.0.tgz
	https://registry.npmjs.org/attr-accept/-/attr-accept-2.2.5.tgz
	https://registry.npmjs.org/available-typed-arrays/-/available-typed-arrays-1.0.7.tgz
	https://registry.npmjs.org/axe-core/-/axe-core-4.10.2.tgz
	https://registry.npmjs.org/axios/-/axios-1.16.1.tgz
	https://registry.npmjs.org/axobject-query/-/axobject-query-4.1.0.tgz
	https://registry.npmjs.org/@babel/code-frame/-/code-frame-7.29.0.tgz -> babel-code-frame-7.29.0.tgz
	https://registry.npmjs.org/@babel/compat-data/-/compat-data-7.29.0.tgz -> babel-compat-data-7.29.0.tgz
	https://registry.npmjs.org/@babel/core/-/core-7.29.0.tgz -> babel-core-7.29.0.tgz
	https://registry.npmjs.org/@babel/generator/-/generator-7.29.1.tgz -> babel-generator-7.29.1.tgz
	https://registry.npmjs.org/@babel/generator/-/generator-8.0.0.tgz -> babel-generator-8.0.0.tgz
	https://registry.npmjs.org/@babel/helper-annotate-as-pure/-/helper-annotate-as-pure-7.27.3.tgz -> babel-helper-annotate-as-pure-7.27.3.tgz
	https://registry.npmjs.org/@babel/helper-compilation-targets/-/helper-compilation-targets-7.28.6.tgz -> babel-helper-compilation-targets-7.28.6.tgz
	https://registry.npmjs.org/@babel/helper-create-class-features-plugin/-/helper-create-class-features-plugin-7.28.6.tgz -> babel-helper-create-class-features-plugin-7.28.6.tgz
	https://registry.npmjs.org/@babel/helper-define-polyfill-provider/-/helper-define-polyfill-provider-0.6.8.tgz -> babel-helper-define-polyfill-provider-0.6.8.tgz
	https://registry.npmjs.org/@babel/helper-globals/-/helper-globals-7.28.0.tgz -> babel-helper-globals-7.28.0.tgz
	https://registry.npmjs.org/@babel/helper-member-expression-to-functions/-/helper-member-expression-to-functions-7.28.5.tgz -> babel-helper-member-expression-to-functions-7.28.5.tgz
	https://registry.npmjs.org/@babel/helper-module-imports/-/helper-module-imports-7.28.6.tgz -> babel-helper-module-imports-7.28.6.tgz
	https://registry.npmjs.org/@babel/helper-module-transforms/-/helper-module-transforms-7.28.6.tgz -> babel-helper-module-transforms-7.28.6.tgz
	https://registry.npmjs.org/@babel/helper-optimise-call-expression/-/helper-optimise-call-expression-7.27.1.tgz -> babel-helper-optimise-call-expression-7.27.1.tgz
	https://registry.npmjs.org/@babel/helper-plugin-utils/-/helper-plugin-utils-7.28.6.tgz -> babel-helper-plugin-utils-7.28.6.tgz
	https://registry.npmjs.org/@babel/helper-replace-supers/-/helper-replace-supers-7.28.6.tgz -> babel-helper-replace-supers-7.28.6.tgz
	https://registry.npmjs.org/@babel/helper-skip-transparent-expression-wrappers/-/helper-skip-transparent-expression-wrappers-7.27.1.tgz -> babel-helper-skip-transparent-expression-wrappers-7.27.1.tgz
	https://registry.npmjs.org/@babel/helper-string-parser/-/helper-string-parser-7.27.1.tgz -> babel-helper-string-parser-7.27.1.tgz
	https://registry.npmjs.org/@babel/helper-string-parser/-/helper-string-parser-8.0.0.tgz -> babel-helper-string-parser-8.0.0.tgz
	https://registry.npmjs.org/@babel/helper-validator-identifier/-/helper-validator-identifier-7.28.5.tgz -> babel-helper-validator-identifier-7.28.5.tgz
	https://registry.npmjs.org/@babel/helper-validator-identifier/-/helper-validator-identifier-8.0.2.tgz -> babel-helper-validator-identifier-8.0.2.tgz
	https://registry.npmjs.org/@babel/helper-validator-option/-/helper-validator-option-7.27.1.tgz -> babel-helper-validator-option-7.27.1.tgz
	https://registry.npmjs.org/@babel/helpers/-/helpers-7.29.2.tgz -> babel-helpers-7.29.2.tgz
	https://registry.npmjs.org/babel-jest/-/babel-jest-29.7.0.tgz
	https://registry.npmjs.org/@babel/parser/-/parser-7.29.2.tgz -> babel-parser-7.29.2.tgz
	https://registry.npmjs.org/@babel/parser/-/parser-8.0.0.tgz -> babel-parser-8.0.0.tgz
	https://registry.npmjs.org/babel-plugin-istanbul/-/babel-plugin-istanbul-6.1.1.tgz
	https://registry.npmjs.org/babel-plugin-jest-hoist/-/babel-plugin-jest-hoist-29.6.3.tgz
	https://registry.npmjs.org/babel-plugin-lodash/-/babel-plugin-lodash-3.3.4.tgz
	https://registry.npmjs.org/babel-plugin-polyfill-corejs2/-/babel-plugin-polyfill-corejs2-0.4.17.tgz
	https://registry.npmjs.org/babel-plugin-polyfill-corejs3/-/babel-plugin-polyfill-corejs3-0.13.0.tgz
	https://registry.npmjs.org/babel-plugin-polyfill-regenerator/-/babel-plugin-polyfill-regenerator-0.6.8.tgz
	https://registry.npmjs.org/@babel/plugin-syntax-async-generators/-/plugin-syntax-async-generators-7.8.4.tgz -> babel-plugin-syntax-async-generators-7.8.4.tgz
	https://registry.npmjs.org/@babel/plugin-syntax-bigint/-/plugin-syntax-bigint-7.8.3.tgz -> babel-plugin-syntax-bigint-7.8.3.tgz
	https://registry.npmjs.org/@babel/plugin-syntax-class-properties/-/plugin-syntax-class-properties-7.12.13.tgz -> babel-plugin-syntax-class-properties-7.12.13.tgz
	https://registry.npmjs.org/@babel/plugin-syntax-class-static-block/-/plugin-syntax-class-static-block-7.14.5.tgz -> babel-plugin-syntax-class-static-block-7.14.5.tgz
	https://registry.npmjs.org/@babel/plugin-syntax-import-attributes/-/plugin-syntax-import-attributes-7.26.0.tgz -> babel-plugin-syntax-import-attributes-7.26.0.tgz
	https://registry.npmjs.org/@babel/plugin-syntax-import-meta/-/plugin-syntax-import-meta-7.10.4.tgz -> babel-plugin-syntax-import-meta-7.10.4.tgz
	https://registry.npmjs.org/@babel/plugin-syntax-json-strings/-/plugin-syntax-json-strings-7.8.3.tgz -> babel-plugin-syntax-json-strings-7.8.3.tgz
	https://registry.npmjs.org/@babel/plugin-syntax-jsx/-/plugin-syntax-jsx-7.28.6.tgz -> babel-plugin-syntax-jsx-7.28.6.tgz
	https://registry.npmjs.org/@babel/plugin-syntax-logical-assignment-operators/-/plugin-syntax-logical-assignment-operators-7.10.4.tgz -> babel-plugin-syntax-logical-assignment-operators-7.10.4.tgz
	https://registry.npmjs.org/@babel/plugin-syntax-nullish-coalescing-operator/-/plugin-syntax-nullish-coalescing-operator-7.8.3.tgz -> babel-plugin-syntax-nullish-coalescing-operator-7.8.3.tgz
	https://registry.npmjs.org/@babel/plugin-syntax-numeric-separator/-/plugin-syntax-numeric-separator-7.10.4.tgz -> babel-plugin-syntax-numeric-separator-7.10.4.tgz
	https://registry.npmjs.org/@babel/plugin-syntax-object-rest-spread/-/plugin-syntax-object-rest-spread-7.8.3.tgz -> babel-plugin-syntax-object-rest-spread-7.8.3.tgz
	https://registry.npmjs.org/@babel/plugin-syntax-optional-catch-binding/-/plugin-syntax-optional-catch-binding-7.8.3.tgz -> babel-plugin-syntax-optional-catch-binding-7.8.3.tgz
	https://registry.npmjs.org/@babel/plugin-syntax-optional-chaining/-/plugin-syntax-optional-chaining-7.8.3.tgz -> babel-plugin-syntax-optional-chaining-7.8.3.tgz
	https://registry.npmjs.org/@babel/plugin-syntax-private-property-in-object/-/plugin-syntax-private-property-in-object-7.14.5.tgz -> babel-plugin-syntax-private-property-in-object-7.14.5.tgz
	https://registry.npmjs.org/@babel/plugin-syntax-top-level-await/-/plugin-syntax-top-level-await-7.14.5.tgz -> babel-plugin-syntax-top-level-await-7.14.5.tgz
	https://registry.npmjs.org/@babel/plugin-syntax-typescript/-/plugin-syntax-typescript-7.28.6.tgz -> babel-plugin-syntax-typescript-7.28.6.tgz
	https://registry.npmjs.org/@babel/plugin-transform-modules-commonjs/-/plugin-transform-modules-commonjs-7.28.6.tgz -> babel-plugin-transform-modules-commonjs-7.28.6.tgz
	https://registry.npmjs.org/@babel/plugin-transform-react-display-name/-/plugin-transform-react-display-name-7.28.0.tgz -> babel-plugin-transform-react-display-name-7.28.0.tgz
	https://registry.npmjs.org/@babel/plugin-transform-react-jsx/-/plugin-transform-react-jsx-7.28.6.tgz -> babel-plugin-transform-react-jsx-7.28.6.tgz
	https://registry.npmjs.org/@babel/plugin-transform-react-jsx-development/-/plugin-transform-react-jsx-development-7.27.1.tgz -> babel-plugin-transform-react-jsx-development-7.27.1.tgz
	https://registry.npmjs.org/@babel/plugin-transform-react-pure-annotations/-/plugin-transform-react-pure-annotations-7.27.1.tgz -> babel-plugin-transform-react-pure-annotations-7.27.1.tgz
	https://registry.npmjs.org/@babel/plugin-transform-runtime/-/plugin-transform-runtime-7.29.0.tgz -> babel-plugin-transform-runtime-7.29.0.tgz
	https://registry.npmjs.org/@babel/plugin-transform-typescript/-/plugin-transform-typescript-7.28.6.tgz -> babel-plugin-transform-typescript-7.28.6.tgz
	https://registry.npmjs.org/babel-preset-current-node-syntax/-/babel-preset-current-node-syntax-1.1.0.tgz
	https://registry.npmjs.org/babel-preset-jest/-/babel-preset-jest-29.6.3.tgz
	https://registry.npmjs.org/@babel/preset-react/-/preset-react-7.28.5.tgz -> babel-preset-react-7.28.5.tgz
	https://registry.npmjs.org/@babel/preset-typescript/-/preset-typescript-7.28.5.tgz -> babel-preset-typescript-7.28.5.tgz
	https://registry.npmjs.org/@babel/runtime/-/runtime-7.29.2.tgz -> babel-runtime-7.29.2.tgz
	https://registry.npmjs.org/@babel/template/-/template-7.28.6.tgz -> babel-template-7.28.6.tgz
	https://registry.npmjs.org/@babel/traverse/-/traverse-7.29.0.tgz -> babel-traverse-7.29.0.tgz
	https://registry.npmjs.org/@babel/types/-/types-7.29.0.tgz -> babel-types-7.29.0.tgz
	https://registry.npmjs.org/@babel/types/-/types-8.0.0.tgz -> babel-types-8.0.0.tgz
	https://registry.npmjs.org/balanced-match/-/balanced-match-1.0.2.tgz
	https://registry.npmjs.org/balanced-match/-/balanced-match-4.0.4.tgz
	https://registry.npmjs.org/base64-js/-/base64-js-1.5.1.tgz
	https://registry.npmjs.org/baseline-browser-mapping/-/baseline-browser-mapping-2.10.10.tgz
	https://registry.npmjs.org/basic-auth/-/basic-auth-2.0.1.tgz
	https://registry.npmjs.org/@bcoe/v8-coverage/-/v8-coverage-0.2.3.tgz -> bcoe-v8-coverage-0.2.3.tgz
	https://registry.npmjs.org/before-after-hook/-/before-after-hook-2.2.3.tgz
	https://registry.npmjs.org/better-blockmap/-/better-blockmap-2.0.1.tgz
	https://registry.npmjs.org/better-opn/-/better-opn-3.0.2.tgz
	https://registry.npmjs.org/binary-extensions/-/binary-extensions-2.3.0.tgz
	https://registry.npmjs.org/bindings/-/bindings-1.5.0.tgz
	https://registry.npmjs.org/birpc/-/birpc-4.0.0.tgz
	https://registry.npmjs.org/bl/-/bl-4.1.0.tgz
	https://registry.npmjs.org/blob-util/-/blob-util-2.0.2.tgz
	https://registry.npmjs.org/bluebird/-/bluebird-3.7.2.tgz
	https://registry.npmjs.org/blueimp-load-image/-/blueimp-load-image-5.16.0.tgz
	https://registry.npmjs.org/blurhash/-/blurhash-2.0.5.tgz
	https://registry.npmjs.org/boolbase/-/boolbase-1.0.0.tgz
	https://registry.npmjs.org/boolean/-/boolean-3.2.0.tgz
	https://registry.npmjs.org/boxen/-/boxen-1.3.0.tgz
	https://registry.npmjs.org/brace-expansion/-/brace-expansion-1.1.12.tgz
	https://registry.npmjs.org/brace-expansion/-/brace-expansion-2.0.2.tgz
	https://registry.npmjs.org/brace-expansion/-/brace-expansion-5.0.4.tgz
	https://registry.npmjs.org/braces/-/braces-3.0.3.tgz
	https://registry.npmjs.org/@braidai/lang/-/lang-1.1.2.tgz -> braidai-lang-1.1.2.tgz
	https://registry.npmjs.org/browser-assert/-/browser-assert-1.2.1.tgz
	https://registry.npmjs.org/browser-stdout/-/browser-stdout-1.3.1.tgz
	https://registry.npmjs.org/browserslist/-/browserslist-4.28.1.tgz
	https://registry.npmjs.org/bser/-/bser-2.1.1.tgz
	https://registry.npmjs.org/buffer/-/buffer-5.7.1.tgz
	https://registry.npmjs.org/buffer/-/buffer-6.0.3.tgz
	https://registry.npmjs.org/buffer-crc32/-/buffer-crc32-0.2.13.tgz
	https://registry.npmjs.org/buffer-equal-constant-time/-/buffer-equal-constant-time-1.0.1.tgz
	https://registry.npmjs.org/buffer-from/-/buffer-from-1.1.2.tgz
	https://registry.npmjs.org/bufferutil/-/bufferutil-4.0.9.tgz
	https://registry.npmjs.org/builder-util/-/builder-util-26.11.1.tgz
	https://registry.npmjs.org/builder-util-runtime/-/builder-util-runtime-9.6.1.tgz
	https://registry.npmjs.org/byte-counter/-/byte-counter-0.1.0.tgz
	https://registry.npmjs.org/bytes/-/bytes-3.1.0.tgz
	https://registry.npmjs.org/cac/-/cac-7.0.0.tgz
	https://registry.npmjs.org/cacheable/-/cacheable-2.3.4.tgz
	https://registry.npmjs.org/cacheable-lookup/-/cacheable-lookup-5.0.4.tgz
	https://registry.npmjs.org/cacheable-lookup/-/cacheable-lookup-7.0.0.tgz
	https://registry.npmjs.org/@cacheable/memory/-/memory-2.0.8.tgz -> cacheable-memory-2.0.8.tgz
	https://registry.npmjs.org/cacheable-request/-/cacheable-request-13.0.18.tgz
	https://registry.npmjs.org/cacheable-request/-/cacheable-request-7.0.4.tgz
	https://registry.npmjs.org/@cacheable/utils/-/utils-2.4.0.tgz -> cacheable-utils-2.4.0.tgz
	https://registry.npmjs.org/caching-transform/-/caching-transform-4.0.0.tgz
	https://registry.npmjs.org/call-bind/-/call-bind-1.0.9.tgz
	https://registry.npmjs.org/call-bind-apply-helpers/-/call-bind-apply-helpers-1.0.2.tgz
	https://registry.npmjs.org/call-bound/-/call-bound-1.0.4.tgz
	https://registry.npmjs.org/callsites/-/callsites-3.1.0.tgz
	https://registry.npmjs.org/camel-case/-/camel-case-4.1.2.tgz
	https://registry.npmjs.org/camelcase/-/camelcase-4.1.0.tgz
	https://registry.npmjs.org/camelcase/-/camelcase-5.3.1.tgz
	https://registry.npmjs.org/camelcase/-/camelcase-6.3.0.tgz
	https://registry.npmjs.org/caniuse-lite/-/caniuse-lite-1.0.30001780.tgz
	https://registry.npmjs.org/capture-stack-trace/-/capture-stack-trace-1.0.2.tgz
	https://registry.npmjs.org/card-validator/-/card-validator-10.0.4.tgz
	https://registry.npmjs.org/case-sensitive-paths-webpack-plugin/-/case-sensitive-paths-webpack-plugin-2.4.0.tgz
	https://registry.npmjs.org/casual/-/casual-1.6.2.tgz
	https://registry.npmjs.org/chai/-/chai-5.3.3.tgz
	https://registry.npmjs.org/chai/-/chai-6.2.2.tgz
	https://registry.npmjs.org/chai-as-promised/-/chai-as-promised-8.0.2.tgz
	https://registry.npmjs.org/chalk/-/chalk-2.4.2.tgz
	https://registry.npmjs.org/chalk/-/chalk-3.0.0.tgz
	https://registry.npmjs.org/chalk/-/chalk-4.1.2.tgz
	https://registry.npmjs.org/chalk/-/chalk-5.6.2.tgz
	https://registry.npmjs.org/changedpi/-/changedpi-1.0.4.tgz
	https://registry.npmjs.org/char-regex/-/char-regex-1.0.2.tgz
	https://registry.npmjs.org/char-regex/-/char-regex-2.0.2.tgz
	https://registry.npmjs.org/check-error/-/check-error-2.1.3.tgz
	https://registry.npmjs.org/chokidar/-/chokidar-3.6.0.tgz
	https://registry.npmjs.org/chokidar/-/chokidar-4.0.3.tgz
	https://registry.npmjs.org/chokidar/-/chokidar-5.0.0.tgz
	https://registry.npmjs.org/chokidar-cli/-/chokidar-cli-3.0.0.tgz
	https://registry.npmjs.org/chownr/-/chownr-3.0.0.tgz
	https://registry.npmjs.org/chrome-trace-event/-/chrome-trace-event-1.0.4.tgz
	https://registry.npmjs.org/chromium-pickle-js/-/chromium-pickle-js-0.2.0.tgz
	https://registry.npmjs.org/ci-info/-/ci-info-1.6.0.tgz
	https://registry.npmjs.org/ci-info/-/ci-info-3.9.0.tgz
	https://registry.npmjs.org/ci-info/-/ci-info-4.3.1.tgz
	https://registry.npmjs.org/ci-info/-/ci-info-4.4.0.tgz
	https://registry.npmjs.org/cirbuf/-/cirbuf-1.0.2.tgz
	https://registry.npmjs.org/cjs-module-lexer/-/cjs-module-lexer-1.4.3.tgz
	https://registry.npmjs.org/classnames/-/classnames-2.3.1.tgz
	https://registry.npmjs.org/classnames/-/classnames-2.3.2.tgz
	https://registry.npmjs.org/classnames/-/classnames-2.5.1.tgz
	https://registry.npmjs.org/clean-css/-/clean-css-5.3.3.tgz
	https://registry.npmjs.org/clean-stack/-/clean-stack-2.2.0.tgz
	https://registry.npmjs.org/cli-boxes/-/cli-boxes-1.0.0.tgz
	https://registry.npmjs.org/cli-cursor/-/cli-cursor-3.1.0.tgz
	https://registry.npmjs.org/cli-spinners/-/cli-spinners-2.9.2.tgz
	https://registry.npmjs.org/cli-truncate/-/cli-truncate-2.1.0.tgz
	https://registry.npmjs.org/client-only/-/client-only-0.0.1.tgz
	https://registry.npmjs.org/cliui/-/cliui-5.0.0.tgz
	https://registry.npmjs.org/cliui/-/cliui-6.0.0.tgz
	https://registry.npmjs.org/cliui/-/cliui-8.0.1.tgz
	https://registry.npmjs.org/clone/-/clone-1.0.4.tgz
	https://registry.npmjs.org/clone-response/-/clone-response-1.0.3.tgz
	https://registry.npmjs.org/clsx/-/clsx-1.2.1.tgz
	https://registry.npmjs.org/clsx/-/clsx-2.1.1.tgz
	https://registry.npmjs.org/cluster-key-slot/-/cluster-key-slot-1.1.2.tgz
	https://registry.npmjs.org/co/-/co-4.6.0.tgz
	https://registry.npmjs.org/code-error-fragment/-/code-error-fragment-0.0.230.tgz
	https://registry.npmjs.org/collect-v8-coverage/-/collect-v8-coverage-1.0.2.tgz
	https://registry.npmjs.org/color-convert/-/color-convert-1.9.3.tgz
	https://registry.npmjs.org/color-convert/-/color-convert-2.0.1.tgz
	https://registry.npmjs.org/color-name/-/color-name-1.1.3.tgz
	https://registry.npmjs.org/color-name/-/color-name-1.1.4.tgz
	https://registry.npmjs.org/colord/-/colord-2.9.3.tgz
	https://registry.npmjs.org/colorette/-/colorette-2.0.20.tgz
	https://registry.npmjs.org/colors/-/colors-1.4.0.tgz
	https://registry.npmjs.org/combined-stream/-/combined-stream-1.0.8.tgz
	https://registry.npmjs.org/commander/-/commander-11.1.0.tgz
	https://registry.npmjs.org/commander/-/commander-12.1.0.tgz
	https://registry.npmjs.org/commander/-/commander-2.20.3.tgz
	https://registry.npmjs.org/commander/-/commander-3.0.2.tgz
	https://registry.npmjs.org/commander/-/commander-5.1.0.tgz
	https://registry.npmjs.org/commander/-/commander-7.2.0.tgz
	https://registry.npmjs.org/commander/-/commander-8.3.0.tgz
	https://registry.npmjs.org/commander/-/commander-9.5.0.tgz
	https://registry.npmjs.org/commondir/-/commondir-1.0.1.tgz
	https://registry.npmjs.org/compare-version/-/compare-version-0.1.2.tgz
	https://registry.npmjs.org/concat-map/-/concat-map-0.0.1.tgz
	https://registry.npmjs.org/config/-/config-4.4.1.tgz
	https://registry.npmjs.org/configstore/-/configstore-3.1.5.tgz
	https://registry.npmjs.org/confusing-browser-globals/-/confusing-browser-globals-1.0.11.tgz
	https://registry.npmjs.org/constants-browserify/-/constants-browserify-1.0.0.tgz
	https://registry.npmjs.org/content-type/-/content-type-1.0.4.tgz
	https://registry.npmjs.org/convert-source-map/-/convert-source-map-1.9.0.tgz
	https://registry.npmjs.org/convert-source-map/-/convert-source-map-2.0.0.tgz
	https://registry.npmjs.org/core-js/-/core-js-3.40.0.tgz
	https://registry.npmjs.org/core-js-compat/-/core-js-compat-3.49.0.tgz
	https://registry.npmjs.org/core-util-is/-/core-util-is-1.0.2.tgz
	https://registry.npmjs.org/core-util-is/-/core-util-is-1.0.3.tgz
	https://registry.npmjs.org/corser/-/corser-2.0.1.tgz
	https://registry.npmjs.org/cosmiconfig/-/cosmiconfig-7.1.0.tgz
	https://registry.npmjs.org/cosmiconfig/-/cosmiconfig-9.0.1.tgz
	https://registry.npmjs.org/country-codes-list/-/country-codes-list-2.0.0.tgz
	https://registry.npmjs.org/crc/-/crc-3.8.0.tgz
	https://registry.npmjs.org/create-error-class/-/create-error-class-3.0.2.tgz
	https://registry.npmjs.org/create-jest/-/create-jest-29.7.0.tgz
	https://registry.npmjs.org/create-require/-/create-require-1.1.1.tgz
	https://registry.npmjs.org/credit-card-type/-/credit-card-type-10.1.2.tgz
	https://registry.npmjs.org/cross-dirname/-/cross-dirname-0.1.0.tgz
	https://registry.npmjs.org/cross-env/-/cross-env-10.1.0.tgz
	https://registry.npmjs.org/cross-spawn/-/cross-spawn-5.1.0.tgz
	https://registry.npmjs.org/cross-spawn/-/cross-spawn-7.0.6.tgz
	https://registry.npmjs.org/crypto-random-string/-/crypto-random-string-1.0.0.tgz
	https://registry.npmjs.org/@cspotcode/source-map-support/-/source-map-support-0.8.1.tgz -> cspotcode-source-map-support-0.8.1.tgz
	https://registry.npmjs.org/css-functions-list/-/css-functions-list-3.3.3.tgz
	https://registry.npmjs.org/css-loader/-/css-loader-6.11.0.tgz
	https://registry.npmjs.org/css-loader/-/css-loader-7.1.4.tgz
	https://registry.npmjs.org/css-select/-/css-select-4.3.0.tgz
	https://registry.npmjs.org/css-select/-/css-select-5.2.2.tgz
	https://registry.npmjs.org/css-tree/-/css-tree-2.2.1.tgz
	https://registry.npmjs.org/css-tree/-/css-tree-3.2.1.tgz
	https://registry.npmjs.org/css-what/-/css-what-6.2.2.tgz
	https://registry.npmjs.org/css.escape/-/css.escape-1.5.1.tgz
	https://registry.npmjs.org/cssesc/-/cssesc-3.0.0.tgz
	https://registry.npmjs.org/csso/-/csso-5.0.5.tgz
	https://registry.npmjs.org/@csstools/css-calc/-/css-calc-3.2.1.tgz -> csstools-css-calc-3.2.1.tgz
	https://registry.npmjs.org/@csstools/css-parser-algorithms/-/css-parser-algorithms-4.0.0.tgz -> csstools-css-parser-algorithms-4.0.0.tgz
	https://registry.npmjs.org/@csstools/css-syntax-patches-for-csstree/-/css-syntax-patches-for-csstree-1.1.4.tgz -> csstools-css-syntax-patches-for-csstree-1.1.4.tgz
	https://registry.npmjs.org/@csstools/css-tokenizer/-/css-tokenizer-4.0.0.tgz -> csstools-css-tokenizer-4.0.0.tgz
	https://registry.npmjs.org/@csstools/media-query-list-parser/-/media-query-list-parser-5.0.0.tgz -> csstools-media-query-list-parser-5.0.0.tgz
	https://registry.npmjs.org/@csstools/selector-resolve-nested/-/selector-resolve-nested-4.0.0.tgz -> csstools-selector-resolve-nested-4.0.0.tgz
	https://registry.npmjs.org/@csstools/selector-specificity/-/selector-specificity-6.0.0.tgz -> csstools-selector-specificity-6.0.0.tgz
	https://registry.npmjs.org/@csstools/stylelint-formatter-github/-/stylelint-formatter-github-2.0.0.tgz -> csstools-stylelint-formatter-github-2.0.0.tgz
	https://registry.npmjs.org/csstype/-/csstype-3.2.3.tgz
	https://registry.npmjs.org/csv-parse/-/csv-parse-6.2.1.tgz
	https://registry.npmjs.org/cwd/-/cwd-0.10.0.tgz
	https://registry.npmjs.org/d/-/d-1.0.2.tgz
	https://registry.npmjs.org/damerau-levenshtein/-/damerau-levenshtein-1.0.8.tgz
	https://registry.npmjs.org/danger/-/danger-13.0.10.tgz
	https://registry.npmjs.org/dashdash/-/dashdash-2.0.0.tgz
	https://registry.npmjs.org/data-uri-to-buffer/-/data-uri-to-buffer-4.0.1.tgz
	https://registry.npmjs.org/data-view-buffer/-/data-view-buffer-1.0.2.tgz
	https://registry.npmjs.org/data-view-byte-length/-/data-view-byte-length-1.0.2.tgz
	https://registry.npmjs.org/data-view-byte-offset/-/data-view-byte-offset-1.0.1.tgz
	https://registry.npmjs.org/debug/-/debug-3.2.7.tgz
	https://registry.npmjs.org/debug/-/debug-4.3.4.tgz
	https://registry.npmjs.org/debug/-/debug-4.4.3.tgz
	https://registry.npmjs.org/decamelize/-/decamelize-1.2.0.tgz
	https://registry.npmjs.org/decamelize/-/decamelize-4.0.0.tgz
	https://registry.npmjs.org/decimal.js/-/decimal.js-10.6.0.tgz
	https://registry.npmjs.org/decompress-response/-/decompress-response-10.0.0.tgz
	https://registry.npmjs.org/decompress-response/-/decompress-response-6.0.0.tgz
	https://registry.npmjs.org/dedent/-/dedent-0.7.0.tgz
	https://registry.npmjs.org/dedent/-/dedent-1.5.3.tgz
	https://registry.npmjs.org/deep-diff/-/deep-diff-0.3.8.tgz
	https://registry.npmjs.org/deep-eql/-/deep-eql-5.0.2.tgz
	https://registry.npmjs.org/deep-extend/-/deep-extend-0.6.0.tgz
	https://registry.npmjs.org/deep-is/-/deep-is-0.1.4.tgz
	https://registry.npmjs.org/deepmerge/-/deepmerge-4.3.1.tgz
	https://registry.npmjs.org/default-gateway/-/default-gateway-6.0.3.tgz
	https://registry.npmjs.org/default-require-extensions/-/default-require-extensions-3.0.1.tgz
	https://registry.npmjs.org/defaults/-/defaults-1.0.4.tgz
	https://registry.npmjs.org/defer-to-connect/-/defer-to-connect-2.0.1.tgz
	https://registry.npmjs.org/define-data-property/-/define-data-property-1.1.4.tgz
	https://registry.npmjs.org/define-lazy-prop/-/define-lazy-prop-2.0.0.tgz
	https://registry.npmjs.org/define-properties/-/define-properties-1.2.1.tgz
	https://registry.npmjs.org/defu/-/defu-6.1.7.tgz
	https://registry.npmjs.org/delayed-stream/-/delayed-stream-1.0.0.tgz
	https://registry.npmjs.org/denque/-/denque-2.1.0.tgz
	https://registry.npmjs.org/depd/-/depd-1.1.2.tgz
	https://registry.npmjs.org/deprecation/-/deprecation-2.3.1.tgz
	https://registry.npmjs.org/dequal/-/dequal-2.0.3.tgz
	https://registry.npmjs.org/detect-libc/-/detect-libc-2.1.2.tgz
	https://registry.npmjs.org/detect-newline/-/detect-newline-3.1.0.tgz
	https://registry.npmjs.org/detect-node/-/detect-node-2.1.0.tgz
	https://registry.npmjs.org/detect-node-es/-/detect-node-es-1.1.0.tgz
	https://registry.npmjs.org/@develar/schema-utils/-/schema-utils-2.6.5.tgz -> develar-schema-utils-2.6.5.tgz
	https://registry.npmjs.org/diff/-/diff-4.0.4.tgz
	https://registry.npmjs.org/diff/-/diff-7.0.0.tgz
	https://registry.npmjs.org/diff/-/diff-9.0.0.tgz
	https://registry.npmjs.org/diff-sequences/-/diff-sequences-29.6.3.tgz
	https://registry.npmjs.org/diffable-html/-/diffable-html-4.1.0.tgz
	https://registry.npmjs.org/dir-compare/-/dir-compare-4.2.0.tgz
	https://registry.npmjs.org/dir-glob/-/dir-glob-3.0.1.tgz
	https://registry.npmjs.org/direction/-/direction-2.0.1.tgz
	https://registry.npmjs.org/discontinuous-range/-/discontinuous-range-1.0.0.tgz
	https://registry.npmjs.org/dmg-builder/-/dmg-builder-26.11.1.tgz
	https://registry.npmjs.org/dmg-license/-/dmg-license-1.0.11.tgz
	https://registry.npmjs.org/doctrine/-/doctrine-2.1.0.tgz
	https://registry.npmjs.org/doctrine/-/doctrine-3.0.0.tgz
	https://registry.npmjs.org/dom-accessibility-api/-/dom-accessibility-api-0.5.16.tgz
	https://registry.npmjs.org/dom-accessibility-api/-/dom-accessibility-api-0.6.3.tgz
	https://registry.npmjs.org/dom-accessibility-api/-/dom-accessibility-api-0.7.1.tgz
	https://registry.npmjs.org/dom-converter/-/dom-converter-0.2.0.tgz
	https://registry.npmjs.org/dom-helpers/-/dom-helpers-5.2.1.tgz
	https://registry.npmjs.org/dom-serializer/-/dom-serializer-0.2.2.tgz
	https://registry.npmjs.org/dom-serializer/-/dom-serializer-1.4.1.tgz
	https://registry.npmjs.org/dom-serializer/-/dom-serializer-2.0.0.tgz
	https://registry.npmjs.org/domelementtype/-/domelementtype-1.3.1.tgz
	https://registry.npmjs.org/domelementtype/-/domelementtype-2.3.0.tgz
	https://registry.npmjs.org/domhandler/-/domhandler-2.4.2.tgz
	https://registry.npmjs.org/domhandler/-/domhandler-4.3.1.tgz
	https://registry.npmjs.org/domhandler/-/domhandler-5.0.3.tgz
	https://registry.npmjs.org/domutils/-/domutils-1.7.0.tgz
	https://registry.npmjs.org/domutils/-/domutils-2.8.0.tgz
	https://registry.npmjs.org/domutils/-/domutils-3.2.2.tgz
	https://registry.npmjs.org/dot-case/-/dot-case-3.0.4.tgz
	https://registry.npmjs.org/dot-prop/-/dot-prop-4.2.1.tgz
	https://registry.npmjs.org/dotenv/-/dotenv-16.4.7.tgz
	https://registry.npmjs.org/dotenv-expand/-/dotenv-expand-11.0.7.tgz
	https://registry.npmjs.org/dts-resolver/-/dts-resolver-3.0.0.tgz
	https://registry.npmjs.org/dunder-proto/-/dunder-proto-1.0.1.tgz
	https://registry.npmjs.org/duplexer2/-/duplexer2-0.1.4.tgz
	https://registry.npmjs.org/duplexer3/-/duplexer3-0.1.5.tgz
	https://registry.npmjs.org/duplexify/-/duplexify-4.1.3.tgz
	https://registry.npmjs.org/eastasianwidth/-/eastasianwidth-0.2.0.tgz
	https://registry.npmjs.org/ecdsa-sig-formatter/-/ecdsa-sig-formatter-1.0.11.tgz
	https://registry.npmjs.org/ejs/-/ejs-3.1.10.tgz
	https://registry.npmjs.org/electron/-/electron-23.3.13.tgz
	https://registry.npmjs.org/electron/-/electron-43.0.0.tgz
	https://registry.npmjs.org/@electron/asar/-/asar-3.4.1.tgz -> electron-asar-3.4.1.tgz
	https://registry.npmjs.org/electron-builder/-/electron-builder-26.11.1.tgz
	https://registry.npmjs.org/electron-builder-squirrel-windows/-/electron-builder-squirrel-windows-26.11.1.tgz
	https://registry.npmjs.org/@electron/fuses/-/fuses-1.5.0.tgz -> electron-fuses-1.5.0.tgz
	https://registry.npmjs.org/@electron/fuses/-/fuses-1.8.0.tgz -> electron-fuses-1.8.0.tgz
	https://registry.npmjs.org/@electron/get/-/get-2.0.3.tgz -> electron-get-2.0.3.tgz
	https://registry.npmjs.org/@electron/get/-/get-3.1.0.tgz -> electron-get-3.1.0.tgz
	https://registry.npmjs.org/@electron/get/-/get-5.0.0.tgz -> electron-get-5.0.0.tgz
	https://registry.npmjs.org/@electron-internal/extract-zip/-/extract-zip-1.0.4.tgz -> electron-internal-extract-zip-1.0.4.tgz
	https://registry.npmjs.org/electron-mocha/-/electron-mocha-13.1.0.tgz
	https://registry.npmjs.org/@electron/notarize/-/notarize-2.1.0.tgz -> electron-notarize-2.1.0.tgz
	https://registry.npmjs.org/@electron/notarize/-/notarize-2.5.0.tgz -> electron-notarize-2.5.0.tgz
	https://registry.npmjs.org/@electron/osx-sign/-/osx-sign-1.3.3.tgz -> electron-osx-sign-1.3.3.tgz
	https://registry.npmjs.org/electron-publish/-/electron-publish-26.11.1.tgz
	https://registry.npmjs.org/@electron/rebuild/-/rebuild-4.0.3.tgz -> electron-rebuild-4.0.3.tgz
	https://registry.npmjs.org/@electron/symbolicate-mac/-/symbolicate-mac-2.3.1.tgz -> electron-symbolicate-mac-2.3.1.tgz
	https://registry.npmjs.org/electron-to-chromium/-/electron-to-chromium-1.5.321.tgz
	https://registry.npmjs.org/@electron/universal/-/universal-2.0.3.tgz -> electron-universal-2.0.3.tgz
	https://registry.npmjs.org/electron-window/-/electron-window-0.8.1.tgz
	https://registry.npmjs.org/@electron/windows-sign/-/windows-sign-1.2.2.tgz -> electron-windows-sign-1.2.2.tgz
	https://registry.npmjs.org/electron-winstaller/-/electron-winstaller-5.4.0.tgz
	https://registry.npmjs.org/emittery/-/emittery-0.13.1.tgz
	https://registry.npmjs.org/@emnapi/core/-/core-1.10.0.tgz -> emnapi-core-1.10.0.tgz
	https://registry.npmjs.org/@emnapi/core/-/core-1.11.1.tgz -> emnapi-core-1.11.1.tgz
	https://registry.npmjs.org/@emnapi/runtime/-/runtime-1.10.0.tgz -> emnapi-runtime-1.10.0.tgz
	https://registry.npmjs.org/@emnapi/runtime/-/runtime-1.11.1.tgz -> emnapi-runtime-1.11.1.tgz
	https://registry.npmjs.org/@emnapi/wasi-threads/-/wasi-threads-1.2.1.tgz -> emnapi-wasi-threads-1.2.1.tgz
	https://registry.npmjs.org/@emnapi/wasi-threads/-/wasi-threads-1.2.2.tgz -> emnapi-wasi-threads-1.2.2.tgz
	https://registry.npmjs.org/emoji-regex/-/emoji-regex-7.0.3.tgz
	https://registry.npmjs.org/emoji-regex/-/emoji-regex-8.0.0.tgz
	https://registry.npmjs.org/emoji-regex/-/emoji-regex-9.2.2.tgz
	https://registry.npmjs.org/emoji-regex-xs/-/emoji-regex-xs-2.0.1.tgz
	https://registry.npmjs.org/empathic/-/empathic-2.0.1.tgz
	https://registry.npmjs.org/end-of-stream/-/end-of-stream-1.4.5.tgz
	https://registry.npmjs.org/endent/-/endent-2.1.0.tgz
	https://registry.npmjs.org/enhanced-resolve/-/enhanced-resolve-5.21.3.tgz
	https://registry.npmjs.org/enquirer/-/enquirer-2.4.1.tgz
	https://registry.npmjs.org/entities/-/entities-1.1.2.tgz
	https://registry.npmjs.org/entities/-/entities-2.2.0.tgz
	https://registry.npmjs.org/entities/-/entities-4.5.0.tgz
	https://registry.npmjs.org/env-paths/-/env-paths-2.2.1.tgz
	https://registry.npmjs.org/env-paths/-/env-paths-3.0.0.tgz
	https://registry.npmjs.org/@epic-web/invariant/-/invariant-1.0.0.tgz -> epic-web-invariant-1.0.0.tgz
	https://registry.npmjs.org/err-code/-/err-code-2.0.3.tgz
	https://registry.npmjs.org/error-ex/-/error-ex-1.3.4.tgz
	https://registry.npmjs.org/es-abstract/-/es-abstract-1.24.2.tgz
	https://registry.npmjs.org/es-define-property/-/es-define-property-1.0.1.tgz
	https://registry.npmjs.org/es-errors/-/es-errors-1.3.0.tgz
	https://registry.npmjs.org/es-module-lexer/-/es-module-lexer-1.6.0.tgz
	https://registry.npmjs.org/es-object-atoms/-/es-object-atoms-1.1.2.tgz
	https://registry.npmjs.org/es-set-tostringtag/-/es-set-tostringtag-2.1.0.tgz
	https://registry.npmjs.org/es-shim-unscopables/-/es-shim-unscopables-1.1.0.tgz
	https://registry.npmjs.org/es-to-primitive/-/es-to-primitive-1.3.0.tgz
	https://registry.npmjs.org/es5-ext/-/es5-ext-0.10.64.tgz
	https://registry.npmjs.org/es6-error/-/es6-error-4.1.1.tgz
	https://registry.npmjs.org/es6-iterator/-/es6-iterator-2.0.3.tgz
	https://registry.npmjs.org/es6-symbol/-/es6-symbol-3.1.4.tgz
	https://registry.npmjs.org/es6-weak-map/-/es6-weak-map-2.0.3.tgz
	https://registry.npmjs.org/esbuild/-/esbuild-0.25.12.tgz
	https://registry.npmjs.org/esbuild/-/esbuild-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/aix-ppc64/-/aix-ppc64-0.25.12.tgz -> esbuild-aix-ppc64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/aix-ppc64/-/aix-ppc64-0.28.1.tgz -> esbuild-aix-ppc64-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/android-arm/-/android-arm-0.25.12.tgz -> esbuild-android-arm-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/android-arm/-/android-arm-0.28.1.tgz -> esbuild-android-arm-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/android-arm64/-/android-arm64-0.25.12.tgz -> esbuild-android-arm64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/android-arm64/-/android-arm64-0.28.1.tgz -> esbuild-android-arm64-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/android-x64/-/android-x64-0.25.12.tgz -> esbuild-android-x64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/android-x64/-/android-x64-0.28.1.tgz -> esbuild-android-x64-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/darwin-arm64/-/darwin-arm64-0.25.12.tgz -> esbuild-darwin-arm64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/darwin-arm64/-/darwin-arm64-0.28.1.tgz -> esbuild-darwin-arm64-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/darwin-x64/-/darwin-x64-0.25.12.tgz -> esbuild-darwin-x64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/darwin-x64/-/darwin-x64-0.28.1.tgz -> esbuild-darwin-x64-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/freebsd-arm64/-/freebsd-arm64-0.25.12.tgz -> esbuild-freebsd-arm64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/freebsd-arm64/-/freebsd-arm64-0.28.1.tgz -> esbuild-freebsd-arm64-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/freebsd-x64/-/freebsd-x64-0.25.12.tgz -> esbuild-freebsd-x64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/freebsd-x64/-/freebsd-x64-0.28.1.tgz -> esbuild-freebsd-x64-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/linux-arm/-/linux-arm-0.25.12.tgz -> esbuild-linux-arm-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/linux-arm/-/linux-arm-0.28.1.tgz -> esbuild-linux-arm-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/linux-arm64/-/linux-arm64-0.25.12.tgz -> esbuild-linux-arm64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/linux-arm64/-/linux-arm64-0.28.1.tgz -> esbuild-linux-arm64-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/linux-ia32/-/linux-ia32-0.25.12.tgz -> esbuild-linux-ia32-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/linux-ia32/-/linux-ia32-0.28.1.tgz -> esbuild-linux-ia32-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/linux-loong64/-/linux-loong64-0.25.12.tgz -> esbuild-linux-loong64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/linux-loong64/-/linux-loong64-0.28.1.tgz -> esbuild-linux-loong64-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/linux-mips64el/-/linux-mips64el-0.25.12.tgz -> esbuild-linux-mips64el-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/linux-mips64el/-/linux-mips64el-0.28.1.tgz -> esbuild-linux-mips64el-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/linux-ppc64/-/linux-ppc64-0.25.12.tgz -> esbuild-linux-ppc64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/linux-ppc64/-/linux-ppc64-0.28.1.tgz -> esbuild-linux-ppc64-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/linux-riscv64/-/linux-riscv64-0.25.12.tgz -> esbuild-linux-riscv64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/linux-riscv64/-/linux-riscv64-0.28.1.tgz -> esbuild-linux-riscv64-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/linux-s390x/-/linux-s390x-0.25.12.tgz -> esbuild-linux-s390x-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/linux-s390x/-/linux-s390x-0.28.1.tgz -> esbuild-linux-s390x-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/linux-x64/-/linux-x64-0.25.12.tgz -> esbuild-linux-x64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/linux-x64/-/linux-x64-0.28.1.tgz -> esbuild-linux-x64-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/netbsd-arm64/-/netbsd-arm64-0.25.12.tgz -> esbuild-netbsd-arm64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/netbsd-arm64/-/netbsd-arm64-0.28.1.tgz -> esbuild-netbsd-arm64-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/netbsd-x64/-/netbsd-x64-0.25.12.tgz -> esbuild-netbsd-x64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/netbsd-x64/-/netbsd-x64-0.28.1.tgz -> esbuild-netbsd-x64-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/openbsd-arm64/-/openbsd-arm64-0.25.12.tgz -> esbuild-openbsd-arm64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/openbsd-arm64/-/openbsd-arm64-0.28.1.tgz -> esbuild-openbsd-arm64-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/openbsd-x64/-/openbsd-x64-0.25.12.tgz -> esbuild-openbsd-x64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/openbsd-x64/-/openbsd-x64-0.28.1.tgz -> esbuild-openbsd-x64-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/openharmony-arm64/-/openharmony-arm64-0.25.12.tgz -> esbuild-openharmony-arm64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/openharmony-arm64/-/openharmony-arm64-0.28.1.tgz -> esbuild-openharmony-arm64-0.28.1.tgz
	https://registry.npmjs.org/esbuild-register/-/esbuild-register-3.6.0.tgz
	https://registry.npmjs.org/@esbuild/sunos-x64/-/sunos-x64-0.25.12.tgz -> esbuild-sunos-x64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/sunos-x64/-/sunos-x64-0.28.1.tgz -> esbuild-sunos-x64-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/win32-arm64/-/win32-arm64-0.25.12.tgz -> esbuild-win32-arm64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/win32-arm64/-/win32-arm64-0.28.1.tgz -> esbuild-win32-arm64-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/win32-ia32/-/win32-ia32-0.25.12.tgz -> esbuild-win32-ia32-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/win32-ia32/-/win32-ia32-0.28.1.tgz -> esbuild-win32-ia32-0.28.1.tgz
	https://registry.npmjs.org/@esbuild/win32-x64/-/win32-x64-0.25.12.tgz -> esbuild-win32-x64-0.25.12.tgz
	https://registry.npmjs.org/@esbuild/win32-x64/-/win32-x64-0.28.1.tgz -> esbuild-win32-x64-0.28.1.tgz
	https://registry.npmjs.org/escalade/-/escalade-3.2.0.tgz
	https://registry.npmjs.org/escape-string-regexp/-/escape-string-regexp-1.0.5.tgz
	https://registry.npmjs.org/escape-string-regexp/-/escape-string-regexp-2.0.0.tgz
	https://registry.npmjs.org/escape-string-regexp/-/escape-string-regexp-4.0.0.tgz
	https://registry.npmjs.org/eslint/-/eslint-10.4.0.tgz
	https://registry.npmjs.org/eslint/-/eslint-8.38.0.tgz
	https://registry.npmjs.org/@eslint-community/eslint-utils/-/eslint-utils-4.9.1.tgz -> eslint-community-eslint-utils-4.9.1.tgz
	https://registry.npmjs.org/@eslint-community/regexpp/-/regexpp-4.12.2.tgz -> eslint-community-regexpp-4.12.2.tgz
	https://registry.npmjs.org/eslint-config-airbnb/-/eslint-config-airbnb-19.0.4.tgz
	https://registry.npmjs.org/eslint-config-airbnb-base/-/eslint-config-airbnb-base-15.0.0.tgz
	https://registry.npmjs.org/eslint-config-airbnb-typescript-prettier/-/eslint-config-airbnb-typescript-prettier-5.0.0.tgz
	https://registry.npmjs.org/@eslint/config-array/-/config-array-0.23.5.tgz -> eslint-config-array-0.23.5.tgz
	https://registry.npmjs.org/@eslint/config-helpers/-/config-helpers-0.6.0.tgz -> eslint-config-helpers-0.6.0.tgz
	https://registry.npmjs.org/eslint-config-prettier/-/eslint-config-prettier-6.15.0.tgz
	https://registry.npmjs.org/@eslint/core/-/core-1.2.1.tgz -> eslint-core-1.2.1.tgz
	https://registry.npmjs.org/@eslint/css-tree/-/css-tree-4.0.3.tgz -> eslint-css-tree-4.0.3.tgz
	https://registry.npmjs.org/@eslint/eslintrc/-/eslintrc-2.1.4.tgz -> eslint-eslintrc-2.1.4.tgz
	https://registry.npmjs.org/eslint-import-resolver-node/-/eslint-import-resolver-node-0.3.10.tgz
	https://registry.npmjs.org/@eslint/js/-/js-8.38.0.tgz -> eslint-js-8.38.0.tgz
	https://registry.npmjs.org/eslint-module-utils/-/eslint-module-utils-2.13.0.tgz
	https://registry.npmjs.org/@eslint/object-schema/-/object-schema-3.0.5.tgz -> eslint-object-schema-3.0.5.tgz
	https://registry.npmjs.org/eslint-plugin-better-tailwindcss/-/eslint-plugin-better-tailwindcss-4.5.0.tgz
	https://registry.npmjs.org/eslint-plugin-import/-/eslint-plugin-import-2.32.0.tgz
	https://registry.npmjs.org/eslint-plugin-jsx-a11y/-/eslint-plugin-jsx-a11y-6.10.2.tgz
	https://registry.npmjs.org/@eslint/plugin-kit/-/plugin-kit-0.7.1.tgz -> eslint-plugin-kit-0.7.1.tgz
	https://registry.npmjs.org/eslint-plugin-prettier/-/eslint-plugin-prettier-3.4.1.tgz
	https://registry.npmjs.org/eslint-plugin-react/-/eslint-plugin-react-7.32.2.tgz
	https://registry.npmjs.org/eslint-plugin-react-hooks/-/eslint-plugin-react-hooks-4.6.2.tgz
	https://registry.npmjs.org/eslint-scope/-/eslint-scope-5.1.1.tgz
	https://registry.npmjs.org/eslint-scope/-/eslint-scope-7.2.2.tgz
	https://registry.npmjs.org/eslint-scope/-/eslint-scope-9.1.2.tgz
	https://registry.npmjs.org/eslint-visitor-keys/-/eslint-visitor-keys-3.4.3.tgz
	https://registry.npmjs.org/eslint-visitor-keys/-/eslint-visitor-keys-5.0.1.tgz
	https://registry.npmjs.org/esniff/-/esniff-2.0.1.tgz
	https://registry.npmjs.org/espree/-/espree-11.2.0.tgz
	https://registry.npmjs.org/espree/-/espree-9.6.1.tgz
	https://registry.npmjs.org/esprima/-/esprima-4.0.1.tgz
	https://registry.npmjs.org/esquery/-/esquery-1.7.0.tgz
	https://registry.npmjs.org/esrecurse/-/esrecurse-4.3.0.tgz
	https://registry.npmjs.org/estraverse/-/estraverse-4.3.0.tgz
	https://registry.npmjs.org/estraverse/-/estraverse-5.3.0.tgz
	https://registry.npmjs.org/estree-walker/-/estree-walker-3.0.3.tgz
	https://registry.npmjs.org/esutils/-/esutils-2.0.3.tgz
	https://registry.npmjs.org/event-emitter/-/event-emitter-0.3.5.tgz
	https://registry.npmjs.org/event-target-shim/-/event-target-shim-5.0.1.tgz
	https://registry.npmjs.org/eventemitter3/-/eventemitter3-4.0.7.tgz
	https://registry.npmjs.org/eventemitter3/-/eventemitter3-5.0.4.tgz
	https://registry.npmjs.org/events/-/events-3.3.0.tgz
	https://registry.npmjs.org/execa/-/execa-0.7.0.tgz
	https://registry.npmjs.org/execa/-/execa-5.1.1.tgz
	https://registry.npmjs.org/execa/-/execa-9.6.1.tgz
	https://registry.npmjs.org/exit/-/exit-0.1.2.tgz
	https://registry.npmjs.org/expand-tilde/-/expand-tilde-1.2.2.tgz
	https://registry.npmjs.org/expect/-/expect-29.7.0.tgz
	https://registry.npmjs.org/expect-playwright/-/expect-playwright-0.8.0.tgz
	https://registry.npmjs.org/exponential-backoff/-/exponential-backoff-3.1.2.tgz
	https://registry.npmjs.org/ext/-/ext-1.7.0.tgz
	https://registry.npmjs.org/extend/-/extend-3.0.2.tgz
	https://registry.npmjs.org/extract-zip/-/extract-zip-2.0.1.tgz
	https://registry.npmjs.org/extsprintf/-/extsprintf-1.4.1.tgz
	https://registry.npmjs.org/fabric/-/fabric-4.6.0.tgz
	https://registry.npmjs.org/fast-deep-equal/-/fast-deep-equal-3.1.3.tgz
	https://registry.npmjs.org/fast-diff/-/fast-diff-1.3.0.tgz
	https://registry.npmjs.org/fast-glob/-/fast-glob-3.3.3.tgz
	https://registry.npmjs.org/fast-json-parse/-/fast-json-parse-1.0.3.tgz
	https://registry.npmjs.org/fast-json-patch/-/fast-json-patch-3.1.1.tgz
	https://registry.npmjs.org/fast-json-stable-stringify/-/fast-json-stable-stringify-2.1.0.tgz
	https://registry.npmjs.org/fast-levenshtein/-/fast-levenshtein-2.0.6.tgz
	https://registry.npmjs.org/fast-uri/-/fast-uri-3.1.2.tgz
	https://registry.npmjs.org/fastest-levenshtein/-/fastest-levenshtein-1.0.16.tgz
	https://registry.npmjs.org/fastq/-/fastq-1.20.1.tgz
	https://registry.npmjs.org/fb-watchman/-/fb-watchman-2.0.2.tgz
	https://registry.npmjs.org/fd-package-json/-/fd-package-json-2.0.0.tgz
	https://registry.npmjs.org/fd-slicer/-/fd-slicer-1.1.0.tgz
	https://registry.npmjs.org/fdir/-/fdir-6.5.0.tgz
	https://registry.npmjs.org/fetch-blob/-/fetch-blob-3.2.0.tgz
	https://registry.npmjs.org/fflate/-/fflate-0.8.3.tgz
	https://registry.npmjs.org/figures/-/figures-6.1.0.tgz
	https://registry.npmjs.org/file-entry-cache/-/file-entry-cache-11.1.2.tgz
	https://registry.npmjs.org/file-entry-cache/-/file-entry-cache-6.0.1.tgz
	https://registry.npmjs.org/file-entry-cache/-/file-entry-cache-8.0.0.tgz
	https://registry.npmjs.org/file-selector/-/file-selector-0.6.0.tgz
	https://registry.npmjs.org/file-uri-to-path/-/file-uri-to-path-1.0.0.tgz
	https://registry.npmjs.org/filelist/-/filelist-1.0.4.tgz
	https://registry.npmjs.org/filesize/-/filesize-11.0.13.tgz
	https://registry.npmjs.org/fill-range/-/fill-range-7.1.1.tgz
	https://registry.npmjs.org/find-cache-dir/-/find-cache-dir-3.3.2.tgz
	https://registry.npmjs.org/find-file-up/-/find-file-up-0.1.3.tgz
	https://registry.npmjs.org/find-pkg/-/find-pkg-0.1.2.tgz
	https://registry.npmjs.org/find-process/-/find-process-1.4.10.tgz
	https://registry.npmjs.org/find-up/-/find-up-3.0.0.tgz
	https://registry.npmjs.org/find-up/-/find-up-4.1.0.tgz
	https://registry.npmjs.org/find-up/-/find-up-5.0.0.tgz
	https://registry.npmjs.org/firstline/-/firstline-2.0.2.tgz
	https://registry.npmjs.org/flairup/-/flairup-0.0.39.tgz
	https://registry.npmjs.org/flat/-/flat-5.0.2.tgz
	https://registry.npmjs.org/flat-cache/-/flat-cache-3.2.0.tgz
	https://registry.npmjs.org/flat-cache/-/flat-cache-4.0.1.tgz
	https://registry.npmjs.org/flat-cache/-/flat-cache-6.1.21.tgz
	https://registry.npmjs.org/flatted/-/flatted-3.4.2.tgz
	https://registry.npmjs.org/@floating-ui/core/-/core-1.7.0.tgz -> floating-ui-core-1.7.0.tgz
	https://registry.npmjs.org/@floating-ui/dom/-/dom-1.7.0.tgz -> floating-ui-dom-1.7.0.tgz
	https://registry.npmjs.org/@floating-ui/react-dom/-/react-dom-2.1.2.tgz -> floating-ui-react-dom-2.1.2.tgz
	https://registry.npmjs.org/@floating-ui/utils/-/utils-0.2.9.tgz -> floating-ui-utils-0.2.9.tgz
	https://registry.npmjs.org/follow-redirects/-/follow-redirects-1.16.0.tgz
	https://registry.npmjs.org/for-each/-/for-each-0.3.5.tgz
	https://registry.npmjs.org/foreground-child/-/foreground-child-2.0.0.tgz
	https://registry.npmjs.org/foreground-child/-/foreground-child-3.3.1.tgz
	https://registry.npmjs.org/fork-ts-checker-webpack-plugin/-/fork-ts-checker-webpack-plugin-8.0.0.tgz
	https://registry.npmjs.org/form-data/-/form-data-4.0.6.tgz
	https://registry.npmjs.org/form-data-encoder/-/form-data-encoder-4.1.0.tgz
	https://registry.npmjs.org/@formatjs/bigdecimal/-/bigdecimal-0.2.0.tgz -> formatjs-bigdecimal-0.2.0.tgz
	https://registry.npmjs.org/@formatjs/ecma402-abstract/-/ecma402-abstract-2.3.6.tgz -> formatjs-ecma402-abstract-2.3.6.tgz
	https://registry.npmjs.org/@formatjs/ecma402-abstract/-/ecma402-abstract-3.2.0.tgz -> formatjs-ecma402-abstract-3.2.0.tgz
	https://registry.npmjs.org/@formatjs/fast-memoize/-/fast-memoize-2.2.7.tgz -> formatjs-fast-memoize-2.2.7.tgz
	https://registry.npmjs.org/@formatjs/fast-memoize/-/fast-memoize-3.1.1.tgz -> formatjs-fast-memoize-3.1.1.tgz
	https://registry.npmjs.org/@formatjs/icu-messageformat-parser/-/icu-messageformat-parser-2.11.4.tgz -> formatjs-icu-messageformat-parser-2.11.4.tgz
	https://registry.npmjs.org/@formatjs/icu-messageformat-parser/-/icu-messageformat-parser-3.5.3.tgz -> formatjs-icu-messageformat-parser-3.5.3.tgz
	https://registry.npmjs.org/@formatjs/icu-skeleton-parser/-/icu-skeleton-parser-1.8.16.tgz -> formatjs-icu-skeleton-parser-1.8.16.tgz
	https://registry.npmjs.org/@formatjs/icu-skeleton-parser/-/icu-skeleton-parser-2.1.3.tgz -> formatjs-icu-skeleton-parser-2.1.3.tgz
	https://registry.npmjs.org/@formatjs/intl/-/intl-4.1.4.tgz -> formatjs-intl-4.1.4.tgz
	https://registry.npmjs.org/@formatjs/intl-localematcher/-/intl-localematcher-0.2.32.tgz -> formatjs-intl-localematcher-0.2.32.tgz
	https://registry.npmjs.org/@formatjs/intl-localematcher/-/intl-localematcher-0.6.2.tgz -> formatjs-intl-localematcher-0.6.2.tgz
	https://registry.npmjs.org/@formatjs/intl-localematcher/-/intl-localematcher-0.8.2.tgz -> formatjs-intl-localematcher-0.8.2.tgz
	https://registry.npmjs.org/formatly/-/formatly-0.3.0.tgz
	https://registry.npmjs.org/formdata-polyfill/-/formdata-polyfill-4.0.10.tgz
	https://registry.npmjs.org/framer-motion/-/framer-motion-12.38.0.tgz
	https://registry.npmjs.org/fromentries/-/fromentries-1.3.2.tgz
	https://registry.npmjs.org/fs-exists-sync/-/fs-exists-sync-0.1.0.tgz
	https://registry.npmjs.org/fs-extra/-/fs-extra-10.1.0.tgz
	https://registry.npmjs.org/fs-extra/-/fs-extra-11.3.4.tgz
	https://registry.npmjs.org/fs-extra/-/fs-extra-7.0.1.tgz
	https://registry.npmjs.org/fs-extra/-/fs-extra-8.1.0.tgz
	https://registry.npmjs.org/fs-extra/-/fs-extra-9.1.0.tgz
	https://registry.npmjs.org/fs-monkey/-/fs-monkey-1.0.6.tgz
	https://registry.npmjs.org/fs-xattr/-/fs-xattr-0.4.0.tgz
	https://registry.npmjs.org/fs.realpath/-/fs.realpath-1.0.0.tgz
	https://registry.npmjs.org/fsevents/-/fsevents-2.3.2.tgz
	https://registry.npmjs.org/fsevents/-/fsevents-2.3.3.tgz
	https://registry.npmjs.org/function-bind/-/function-bind-1.1.2.tgz
	https://registry.npmjs.org/function.prototype.name/-/function.prototype.name-1.1.8.tgz
	https://registry.npmjs.org/functional-red-black-tree/-/functional-red-black-tree-1.0.1.tgz
	https://registry.npmjs.org/functions-have-names/-/functions-have-names-1.2.3.tgz
	https://registry.npmjs.org/fuse.js/-/fuse.js-7.1.0.tgz
	https://registry.npmjs.org/generic-pool/-/generic-pool-3.9.0.tgz
	https://registry.npmjs.org/gensync/-/gensync-1.0.0-beta.2.tgz
	https://registry.npmjs.org/get-caller-file/-/get-caller-file-2.0.5.tgz
	https://registry.npmjs.org/get-east-asian-width/-/get-east-asian-width-1.5.0.tgz
	https://registry.npmjs.org/get-intrinsic/-/get-intrinsic-1.3.0.tgz
	https://registry.npmjs.org/get-nonce/-/get-nonce-1.0.1.tgz
	https://registry.npmjs.org/get-package-type/-/get-package-type-0.1.0.tgz
	https://registry.npmjs.org/get-proto/-/get-proto-1.0.1.tgz
	https://registry.npmjs.org/get-stdin/-/get-stdin-6.0.0.tgz
	https://registry.npmjs.org/get-stream/-/get-stream-3.0.0.tgz
	https://registry.npmjs.org/get-stream/-/get-stream-5.2.0.tgz
	https://registry.npmjs.org/get-stream/-/get-stream-6.0.1.tgz
	https://registry.npmjs.org/get-stream/-/get-stream-9.0.1.tgz
	https://registry.npmjs.org/get-symbol-description/-/get-symbol-description-1.1.0.tgz
	https://registry.npmjs.org/get-tsconfig/-/get-tsconfig-4.14.0.tgz
	https://registry.npmjs.org/get-tsconfig/-/get-tsconfig-5.0.0-beta.5.tgz
	https://registry.npmjs.org/@gitbeaker/core/-/core-38.12.1.tgz -> gitbeaker-core-38.12.1.tgz
	https://registry.npmjs.org/@gitbeaker/requester-utils/-/requester-utils-38.12.1.tgz -> gitbeaker-requester-utils-38.12.1.tgz
	https://registry.npmjs.org/@gitbeaker/rest/-/rest-38.12.1.tgz -> gitbeaker-rest-38.12.1.tgz
	https://registry.npmjs.org/glob/-/glob-10.5.0.tgz
	https://registry.npmjs.org/glob/-/glob-7.2.3.tgz
	https://registry.npmjs.org/glob-parent/-/glob-parent-5.1.2.tgz
	https://registry.npmjs.org/glob-parent/-/glob-parent-6.0.2.tgz
	https://registry.npmjs.org/glob-stream/-/glob-stream-7.0.0.tgz
	https://registry.npmjs.org/glob-to-regexp/-/glob-to-regexp-0.4.1.tgz
	https://registry.npmjs.org/global-agent/-/global-agent-3.0.0.tgz
	https://registry.npmjs.org/global-dirs/-/global-dirs-0.1.1.tgz
	https://registry.npmjs.org/global-modules/-/global-modules-0.2.3.tgz
	https://registry.npmjs.org/global-modules/-/global-modules-2.0.0.tgz
	https://registry.npmjs.org/global-prefix/-/global-prefix-0.1.5.tgz
	https://registry.npmjs.org/global-prefix/-/global-prefix-3.0.0.tgz
	https://registry.npmjs.org/globals/-/globals-13.24.0.tgz
	https://registry.npmjs.org/globalthis/-/globalthis-1.0.4.tgz
	https://registry.npmjs.org/globby/-/globby-11.1.0.tgz
	https://registry.npmjs.org/globby/-/globby-16.2.0.tgz
	https://registry.npmjs.org/globjoin/-/globjoin-0.1.4.tgz
	https://registry.npmjs.org/google-libphonenumber/-/google-libphonenumber-3.2.44.tgz
	https://registry.npmjs.org/gopd/-/gopd-1.2.0.tgz
	https://registry.npmjs.org/got/-/got-11.8.6.tgz
	https://registry.npmjs.org/got/-/got-14.6.6.tgz
	https://registry.npmjs.org/got/-/got-6.7.1.tgz
	https://registry.npmjs.org/graceful-fs/-/graceful-fs-4.2.11.tgz
	https://registry.npmjs.org/grapheme-splitter/-/grapheme-splitter-1.0.4.tgz
	https://registry.npmjs.org/growing-file/-/growing-file-0.1.3.tgz
	https://registry.npmjs.org/@hapi/address/-/address-5.1.1.tgz -> hapi-address-5.1.1.tgz
	https://registry.npmjs.org/@hapi/formula/-/formula-3.0.2.tgz -> hapi-formula-3.0.2.tgz
	https://registry.npmjs.org/@hapi/hoek/-/hoek-11.0.7.tgz -> hapi-hoek-11.0.7.tgz
	https://registry.npmjs.org/@hapi/hoek/-/hoek-9.3.0.tgz -> hapi-hoek-9.3.0.tgz
	https://registry.npmjs.org/@hapi/pinpoint/-/pinpoint-2.0.1.tgz -> hapi-pinpoint-2.0.1.tgz
	https://registry.npmjs.org/@hapi/tlds/-/tlds-1.1.6.tgz -> hapi-tlds-1.1.6.tgz
	https://registry.npmjs.org/@hapi/topo/-/topo-5.1.0.tgz -> hapi-topo-5.1.0.tgz
	https://registry.npmjs.org/@hapi/topo/-/topo-6.0.2.tgz -> hapi-topo-6.0.2.tgz
	https://registry.npmjs.org/has-bigints/-/has-bigints-1.1.0.tgz
	https://registry.npmjs.org/has-flag/-/has-flag-3.0.0.tgz
	https://registry.npmjs.org/has-flag/-/has-flag-4.0.0.tgz
	https://registry.npmjs.org/has-flag/-/has-flag-5.0.1.tgz
	https://registry.npmjs.org/has-property-descriptors/-/has-property-descriptors-1.0.2.tgz
	https://registry.npmjs.org/has-proto/-/has-proto-1.2.0.tgz
	https://registry.npmjs.org/has-symbols/-/has-symbols-1.1.0.tgz
	https://registry.npmjs.org/has-tostringtag/-/has-tostringtag-1.0.2.tgz
	https://registry.npmjs.org/hasha/-/hasha-5.2.2.tgz
	https://registry.npmjs.org/hashery/-/hashery-1.5.1.tgz
	https://registry.npmjs.org/hasown/-/hasown-2.0.4.tgz
	https://registry.npmjs.org/he/-/he-1.2.0.tgz
	https://registry.npmjs.org/heic-convert/-/heic-convert-2.1.0.tgz
	https://registry.npmjs.org/heic-decode/-/heic-decode-2.0.0.tgz
	https://registry.npmjs.org/homedir-polyfill/-/homedir-polyfill-1.0.3.tgz
	https://registry.npmjs.org/hookable/-/hookable-6.1.1.tgz
	https://registry.npmjs.org/hookified/-/hookified-1.15.1.tgz
	https://registry.npmjs.org/hookified/-/hookified-2.1.0.tgz
	https://registry.npmjs.org/hosted-git-info/-/hosted-git-info-4.1.0.tgz
	https://registry.npmjs.org/html-encoding-sniffer/-/html-encoding-sniffer-3.0.0.tgz
	https://registry.npmjs.org/html-entities/-/html-entities-2.5.2.tgz
	https://registry.npmjs.org/html-escaper/-/html-escaper-2.0.2.tgz
	https://registry.npmjs.org/html-minifier-terser/-/html-minifier-terser-6.1.0.tgz
	https://registry.npmjs.org/html-tags/-/html-tags-5.1.0.tgz
	https://registry.npmjs.org/html-webpack-plugin/-/html-webpack-plugin-5.6.3.tgz
	https://registry.npmjs.org/htmlparser2/-/htmlparser2-3.10.1.tgz
	https://registry.npmjs.org/htmlparser2/-/htmlparser2-6.1.0.tgz
	https://registry.npmjs.org/http-cache-semantics/-/http-cache-semantics-4.2.0.tgz
	https://registry.npmjs.org/http-errors/-/http-errors-1.7.3.tgz
	https://registry.npmjs.org/http-proxy/-/http-proxy-1.18.1.tgz
	https://registry.npmjs.org/http-proxy-agent/-/http-proxy-agent-7.0.2.tgz
	https://registry.npmjs.org/http-server/-/http-server-14.1.1.tgz
	https://registry.npmjs.org/http2-wrapper/-/http2-wrapper-1.0.3.tgz
	https://registry.npmjs.org/http2-wrapper/-/http2-wrapper-2.2.1.tgz
	https://registry.npmjs.org/https-proxy-agent/-/https-proxy-agent-5.0.1.tgz
	https://registry.npmjs.org/https-proxy-agent/-/https-proxy-agent-7.0.6.tgz
	https://registry.npmjs.org/human-signals/-/human-signals-2.1.0.tgz
	https://registry.npmjs.org/human-signals/-/human-signals-8.0.1.tgz
	https://registry.npmjs.org/@humanfs/core/-/core-0.19.1.tgz -> humanfs-core-0.19.1.tgz
	https://registry.npmjs.org/@humanfs/node/-/node-0.16.7.tgz -> humanfs-node-0.16.7.tgz
	https://registry.npmjs.org/humanize-duration/-/humanize-duration-3.33.2.tgz
	https://registry.npmjs.org/@humanwhocodes/config-array/-/config-array-0.11.14.tgz -> humanwhocodes-config-array-0.11.14.tgz
	https://registry.npmjs.org/@humanwhocodes/module-importer/-/module-importer-1.0.1.tgz -> humanwhocodes-module-importer-1.0.1.tgz
	https://registry.npmjs.org/@humanwhocodes/object-schema/-/object-schema-2.0.3.tgz -> humanwhocodes-object-schema-2.0.3.tgz
	https://registry.npmjs.org/@humanwhocodes/retry/-/retry-0.4.3.tgz -> humanwhocodes-retry-0.4.3.tgz
	https://registry.npmjs.org/hyperlinker/-/hyperlinker-1.0.0.tgz
	https://registry.npmjs.org/iconv-corefoundation/-/iconv-corefoundation-1.1.7.tgz
	https://registry.npmjs.org/iconv-lite/-/iconv-lite-0.4.24.tgz
	https://registry.npmjs.org/iconv-lite/-/iconv-lite-0.6.3.tgz
	https://registry.npmjs.org/icss-utils/-/icss-utils-5.1.0.tgz
	https://registry.npmjs.org/ieee754/-/ieee754-1.2.1.tgz
	https://registry.npmjs.org/ignore/-/ignore-5.3.2.tgz
	https://registry.npmjs.org/ignore/-/ignore-7.0.5.tgz
	https://registry.npmjs.org/immer/-/immer-11.1.8.tgz
	https://registry.npmjs.org/immutable/-/immutable-5.1.5.tgz
	https://registry.npmjs.org/import-fresh/-/import-fresh-3.3.1.tgz
	https://registry.npmjs.org/import-lazy/-/import-lazy-2.1.0.tgz
	https://registry.npmjs.org/import-local/-/import-local-3.2.0.tgz
	https://registry.npmjs.org/import-meta-resolve/-/import-meta-resolve-4.2.0.tgz
	https://registry.npmjs.org/import-without-cache/-/import-without-cache-0.4.0.tgz
	https://registry.npmjs.org/imurmurhash/-/imurmurhash-0.1.4.tgz
	https://registry.npmjs.org/indent-string/-/indent-string-4.0.0.tgz
	https://registry.npmjs.org/@indutny/breakpad/-/breakpad-1.2.3.tgz -> indutny-breakpad-1.2.3.tgz
	https://registry.npmjs.org/@indutny/breakpad-parser-wasm/-/breakpad-parser-wasm-1.0.4.tgz -> indutny-breakpad-parser-wasm-1.0.4.tgz
	https://registry.npmjs.org/@indutny/dicer/-/dicer-0.3.2.tgz -> indutny-dicer-0.3.2.tgz
	https://registry.npmjs.org/@indutny/emoji-picker-react/-/emoji-picker-react-4.10.1.tgz -> indutny-emoji-picker-react-4.10.1.tgz
	https://registry.npmjs.org/@indutny/inflate/-/inflate-1.0.5.tgz -> indutny-inflate-1.0.5.tgz
	https://registry.npmjs.org/@indutny/mac-screen-share/-/mac-screen-share-1.2.5.tgz -> indutny-mac-screen-share-1.2.5.tgz
	https://registry.npmjs.org/@indutny/parallel-prettier/-/parallel-prettier-3.0.0.tgz -> indutny-parallel-prettier-3.0.0.tgz
	https://registry.npmjs.org/@indutny/protopiler/-/protopiler-4.0.0.tgz -> indutny-protopiler-4.0.0.tgz
	https://registry.npmjs.org/@indutny/protopiler/-/protopiler-4.0.2.tgz -> indutny-protopiler-4.0.2.tgz
	https://registry.npmjs.org/@indutny/range-finder/-/range-finder-1.3.4.tgz -> indutny-range-finder-1.3.4.tgz
	https://registry.npmjs.org/@indutny/rezip-electron/-/rezip-electron-3.0.2.tgz -> indutny-rezip-electron-3.0.2.tgz
	https://registry.npmjs.org/@indutny/simple-windows-notifications/-/simple-windows-notifications-2.0.21.tgz -> indutny-simple-windows-notifications-2.0.21.tgz
	https://registry.npmjs.org/@indutny/sneequals/-/sneequals-4.0.0.tgz -> indutny-sneequals-4.0.0.tgz
	https://registry.npmjs.org/@indutny/yazl/-/yazl-2.7.0.tgz -> indutny-yazl-2.7.0.tgz
	https://registry.npmjs.org/inflight/-/inflight-1.0.6.tgz
	https://registry.npmjs.org/inherits/-/inherits-2.0.4.tgz
	https://registry.npmjs.org/ini/-/ini-1.3.8.tgz
	https://registry.npmjs.org/ini/-/ini-5.0.0.tgz
	https://registry.npmjs.org/internal-ip/-/internal-ip-6.2.0.tgz
	https://registry.npmjs.org/internal-slot/-/internal-slot-1.1.0.tgz
	https://registry.npmjs.org/@internationalized/date/-/date-3.12.0.tgz -> internationalized-date-3.12.0.tgz
	https://registry.npmjs.org/@internationalized/message/-/message-3.1.8.tgz -> internationalized-message-3.1.8.tgz
	https://registry.npmjs.org/@internationalized/number/-/number-3.6.5.tgz -> internationalized-number-3.6.5.tgz
	https://registry.npmjs.org/@internationalized/string/-/string-3.2.7.tgz -> internationalized-string-3.2.7.tgz
	https://registry.npmjs.org/intl-messageformat/-/intl-messageformat-10.7.18.tgz
	https://registry.npmjs.org/intl-messageformat/-/intl-messageformat-11.2.0.tgz
	https://registry.npmjs.org/ioredis/-/ioredis-5.10.1.tgz
	https://registry.npmjs.org/@ioredis/commands/-/commands-1.5.1.tgz -> ioredis-commands-1.5.1.tgz
	https://registry.npmjs.org/ip-address/-/ip-address-9.0.5.tgz
	https://registry.npmjs.org/ip-regex/-/ip-regex-4.3.0.tgz
	https://registry.npmjs.org/ipaddr.js/-/ipaddr.js-1.9.1.tgz
	https://registry.npmjs.org/is-absolute/-/is-absolute-1.0.0.tgz
	https://registry.npmjs.org/is-arguments/-/is-arguments-1.2.0.tgz
	https://registry.npmjs.org/is-array-buffer/-/is-array-buffer-3.0.5.tgz
	https://registry.npmjs.org/is-arrayish/-/is-arrayish-0.2.1.tgz
	https://registry.npmjs.org/is-async-function/-/is-async-function-2.1.1.tgz
	https://registry.npmjs.org/is-bigint/-/is-bigint-1.1.0.tgz
	https://registry.npmjs.org/is-binary-path/-/is-binary-path-2.1.0.tgz
	https://registry.npmjs.org/is-boolean-object/-/is-boolean-object-1.2.2.tgz
	https://registry.npmjs.org/is-callable/-/is-callable-1.2.7.tgz
	https://registry.npmjs.org/is-ci/-/is-ci-1.2.1.tgz
	https://registry.npmjs.org/is-core-module/-/is-core-module-2.16.2.tgz
	https://registry.npmjs.org/is-data-view/-/is-data-view-1.0.2.tgz
	https://registry.npmjs.org/is-date-object/-/is-date-object-1.1.0.tgz
	https://registry.npmjs.org/is-docker/-/is-docker-2.2.1.tgz
	https://registry.npmjs.org/is-electron-renderer/-/is-electron-renderer-2.0.1.tgz
	https://registry.npmjs.org/is-extglob/-/is-extglob-2.1.1.tgz
	https://registry.npmjs.org/is-finalizationregistry/-/is-finalizationregistry-1.1.1.tgz
	https://registry.npmjs.org/is-fullwidth-code-point/-/is-fullwidth-code-point-2.0.0.tgz
	https://registry.npmjs.org/is-fullwidth-code-point/-/is-fullwidth-code-point-3.0.0.tgz
	https://registry.npmjs.org/is-generator-fn/-/is-generator-fn-2.1.0.tgz
	https://registry.npmjs.org/is-generator-function/-/is-generator-function-1.1.0.tgz
	https://registry.npmjs.org/is-glob/-/is-glob-4.0.3.tgz
	https://registry.npmjs.org/is-installed-globally/-/is-installed-globally-0.1.0.tgz
	https://registry.npmjs.org/is-interactive/-/is-interactive-1.0.0.tgz
	https://registry.npmjs.org/is-ip/-/is-ip-3.1.0.tgz
	https://registry.npmjs.org/is-map/-/is-map-2.0.3.tgz
	https://registry.npmjs.org/is-negated-glob/-/is-negated-glob-1.0.0.tgz
	https://registry.npmjs.org/is-negative-zero/-/is-negative-zero-2.0.3.tgz
	https://registry.npmjs.org/is-npm/-/is-npm-1.0.0.tgz
	https://registry.npmjs.org/is-number/-/is-number-7.0.0.tgz
	https://registry.npmjs.org/is-number-object/-/is-number-object-1.1.1.tgz
	https://registry.npmjs.org/is-obj/-/is-obj-1.0.1.tgz
	https://registry.npmjs.org/is-path-inside/-/is-path-inside-1.0.1.tgz
	https://registry.npmjs.org/is-path-inside/-/is-path-inside-3.0.3.tgz
	https://registry.npmjs.org/is-path-inside/-/is-path-inside-4.0.0.tgz
	https://registry.npmjs.org/is-plain-obj/-/is-plain-obj-2.1.0.tgz
	https://registry.npmjs.org/is-plain-obj/-/is-plain-obj-3.0.0.tgz
	https://registry.npmjs.org/is-plain-obj/-/is-plain-obj-4.1.0.tgz
	https://registry.npmjs.org/is-plain-object/-/is-plain-object-5.0.0.tgz
	https://registry.npmjs.org/is-promise/-/is-promise-2.2.2.tgz
	https://registry.npmjs.org/is-redirect/-/is-redirect-1.0.0.tgz
	https://registry.npmjs.org/is-regex/-/is-regex-1.2.1.tgz
	https://registry.npmjs.org/is-relative/-/is-relative-1.0.0.tgz
	https://registry.npmjs.org/is-retry-allowed/-/is-retry-allowed-1.2.0.tgz
	https://registry.npmjs.org/is-set/-/is-set-2.0.3.tgz
	https://registry.npmjs.org/is-shared-array-buffer/-/is-shared-array-buffer-1.0.4.tgz
	https://registry.npmjs.org/is-stream/-/is-stream-1.1.0.tgz
	https://registry.npmjs.org/is-stream/-/is-stream-2.0.1.tgz
	https://registry.npmjs.org/is-stream/-/is-stream-4.0.1.tgz
	https://registry.npmjs.org/is-string/-/is-string-1.1.1.tgz
	https://registry.npmjs.org/is-symbol/-/is-symbol-1.1.1.tgz
	https://registry.npmjs.org/is-typed-array/-/is-typed-array-1.1.15.tgz
	https://registry.npmjs.org/is-typedarray/-/is-typedarray-1.0.0.tgz
	https://registry.npmjs.org/is-unc-path/-/is-unc-path-1.0.0.tgz
	https://registry.npmjs.org/is-unicode-supported/-/is-unicode-supported-0.1.0.tgz
	https://registry.npmjs.org/is-unicode-supported/-/is-unicode-supported-2.1.0.tgz
	https://registry.npmjs.org/is-weakmap/-/is-weakmap-2.0.2.tgz
	https://registry.npmjs.org/is-weakref/-/is-weakref-1.1.1.tgz
	https://registry.npmjs.org/is-weakset/-/is-weakset-2.0.4.tgz
	https://registry.npmjs.org/is-windows/-/is-windows-0.2.0.tgz
	https://registry.npmjs.org/is-windows/-/is-windows-1.0.2.tgz
	https://registry.npmjs.org/is-wsl/-/is-wsl-2.2.0.tgz
	https://registry.npmjs.org/@isaacs/cliui/-/cliui-8.0.2.tgz -> isaacs-cliui-8.0.2.tgz
	https://registry.npmjs.org/@isaacs/fs-minipass/-/fs-minipass-4.0.1.tgz -> isaacs-fs-minipass-4.0.1.tgz
	https://registry.npmjs.org/isarray/-/isarray-1.0.0.tgz
	https://registry.npmjs.org/isarray/-/isarray-2.0.5.tgz
	https://registry.npmjs.org/isbinaryfile/-/isbinaryfile-4.0.10.tgz
	https://registry.npmjs.org/isbinaryfile/-/isbinaryfile-5.0.4.tgz
	https://registry.npmjs.org/isexe/-/isexe-2.0.0.tgz
	https://registry.npmjs.org/isexe/-/isexe-3.1.5.tgz
	https://registry.npmjs.org/isexe/-/isexe-4.0.0.tgz
	https://registry.npmjs.org/istanbul-lib-coverage/-/istanbul-lib-coverage-3.2.2.tgz
	https://registry.npmjs.org/istanbul-lib-hook/-/istanbul-lib-hook-3.0.0.tgz
	https://registry.npmjs.org/istanbul-lib-instrument/-/istanbul-lib-instrument-4.0.3.tgz
	https://registry.npmjs.org/istanbul-lib-instrument/-/istanbul-lib-instrument-5.2.1.tgz
	https://registry.npmjs.org/istanbul-lib-instrument/-/istanbul-lib-instrument-6.0.3.tgz
	https://registry.npmjs.org/istanbul-lib-processinfo/-/istanbul-lib-processinfo-2.0.3.tgz
	https://registry.npmjs.org/istanbul-lib-report/-/istanbul-lib-report-3.0.1.tgz
	https://registry.npmjs.org/istanbul-lib-source-maps/-/istanbul-lib-source-maps-4.0.1.tgz
	https://registry.npmjs.org/istanbul-reports/-/istanbul-reports-3.1.7.tgz
	https://registry.npmjs.org/@istanbuljs/load-nyc-config/-/load-nyc-config-1.1.0.tgz -> istanbuljs-load-nyc-config-1.1.0.tgz
	https://registry.npmjs.org/@istanbuljs/schema/-/schema-0.1.3.tgz -> istanbuljs-schema-0.1.3.tgz
	https://registry.npmjs.org/jackspeak/-/jackspeak-3.4.3.tgz
	https://registry.npmjs.org/jake/-/jake-10.9.2.tgz
	https://registry.npmjs.org/jest/-/jest-29.7.0.tgz
	https://registry.npmjs.org/jest-changed-files/-/jest-changed-files-29.7.0.tgz
	https://registry.npmjs.org/jest-circus/-/jest-circus-29.7.0.tgz
	https://registry.npmjs.org/jest-cli/-/jest-cli-29.7.0.tgz
	https://registry.npmjs.org/jest-config/-/jest-config-29.7.0.tgz
	https://registry.npmjs.org/@jest/console/-/console-29.7.0.tgz -> jest-console-29.7.0.tgz
	https://registry.npmjs.org/@jest/core/-/core-29.7.0.tgz -> jest-core-29.7.0.tgz
	https://registry.npmjs.org/@jest/create-cache-key-function/-/create-cache-key-function-29.7.0.tgz -> jest-create-cache-key-function-29.7.0.tgz
	https://registry.npmjs.org/jest-diff/-/jest-diff-29.7.0.tgz
	https://registry.npmjs.org/jest-docblock/-/jest-docblock-29.7.0.tgz
	https://registry.npmjs.org/jest-each/-/jest-each-29.7.0.tgz
	https://registry.npmjs.org/@jest/environment/-/environment-29.7.0.tgz -> jest-environment-29.7.0.tgz
	https://registry.npmjs.org/jest-environment-node/-/jest-environment-node-29.7.0.tgz
	https://registry.npmjs.org/@jest/expect/-/expect-29.7.0.tgz -> jest-expect-29.7.0.tgz
	https://registry.npmjs.org/@jest/expect-utils/-/expect-utils-29.7.0.tgz -> jest-expect-utils-29.7.0.tgz
	https://registry.npmjs.org/@jest/fake-timers/-/fake-timers-29.7.0.tgz -> jest-fake-timers-29.7.0.tgz
	https://registry.npmjs.org/jest-get-type/-/jest-get-type-29.6.3.tgz
	https://registry.npmjs.org/@jest/globals/-/globals-29.7.0.tgz -> jest-globals-29.7.0.tgz
	https://registry.npmjs.org/jest-haste-map/-/jest-haste-map-29.7.0.tgz
	https://registry.npmjs.org/jest-junit/-/jest-junit-16.0.0.tgz
	https://registry.npmjs.org/jest-leak-detector/-/jest-leak-detector-29.7.0.tgz
	https://registry.npmjs.org/jest-matcher-utils/-/jest-matcher-utils-29.7.0.tgz
	https://registry.npmjs.org/jest-message-util/-/jest-message-util-29.7.0.tgz
	https://registry.npmjs.org/jest-mock/-/jest-mock-29.7.0.tgz
	https://registry.npmjs.org/jest-playwright-preset/-/jest-playwright-preset-4.0.0.tgz
	https://registry.npmjs.org/jest-pnp-resolver/-/jest-pnp-resolver-1.2.3.tgz
	https://registry.npmjs.org/jest-process-manager/-/jest-process-manager-0.4.0.tgz
	https://registry.npmjs.org/jest-regex-util/-/jest-regex-util-29.6.3.tgz
	https://registry.npmjs.org/@jest/reporters/-/reporters-29.7.0.tgz -> jest-reporters-29.7.0.tgz
	https://registry.npmjs.org/jest-resolve/-/jest-resolve-29.7.0.tgz
	https://registry.npmjs.org/jest-resolve-dependencies/-/jest-resolve-dependencies-29.7.0.tgz
	https://registry.npmjs.org/jest-runner/-/jest-runner-29.7.0.tgz
	https://registry.npmjs.org/jest-runtime/-/jest-runtime-29.7.0.tgz
	https://registry.npmjs.org/@jest/schemas/-/schemas-29.6.3.tgz -> jest-schemas-29.6.3.tgz
	https://registry.npmjs.org/jest-serializer-html/-/jest-serializer-html-7.1.0.tgz
	https://registry.npmjs.org/jest-snapshot/-/jest-snapshot-29.7.0.tgz
	https://registry.npmjs.org/@jest/source-map/-/source-map-29.6.3.tgz -> jest-source-map-29.6.3.tgz
	https://registry.npmjs.org/@jest/test-result/-/test-result-29.7.0.tgz -> jest-test-result-29.7.0.tgz
	https://registry.npmjs.org/@jest/test-sequencer/-/test-sequencer-29.7.0.tgz -> jest-test-sequencer-29.7.0.tgz
	https://registry.npmjs.org/@jest/transform/-/transform-29.7.0.tgz -> jest-transform-29.7.0.tgz
	https://registry.npmjs.org/@jest/types/-/types-29.6.3.tgz -> jest-types-29.6.3.tgz
	https://registry.npmjs.org/jest-util/-/jest-util-29.7.0.tgz
	https://registry.npmjs.org/jest-validate/-/jest-validate-29.7.0.tgz
	https://registry.npmjs.org/jest-watch-typeahead/-/jest-watch-typeahead-2.2.2.tgz
	https://registry.npmjs.org/jest-watcher/-/jest-watcher-29.7.0.tgz
	https://registry.npmjs.org/jest-worker/-/jest-worker-27.5.1.tgz
	https://registry.npmjs.org/jest-worker/-/jest-worker-29.7.0.tgz
	https://registry.npmjs.org/jiti/-/jiti-2.7.0.tgz
	https://registry.npmjs.org/joi/-/joi-17.13.3.tgz
	https://registry.npmjs.org/joi/-/joi-18.1.2.tgz
	https://registry.npmjs.org/jpeg-js/-/jpeg-js-0.4.4.tgz
	https://registry.npmjs.org/@jridgewell/gen-mapping/-/gen-mapping-0.3.13.tgz -> jridgewell-gen-mapping-0.3.13.tgz
	https://registry.npmjs.org/@jridgewell/remapping/-/remapping-2.3.5.tgz -> jridgewell-remapping-2.3.5.tgz
	https://registry.npmjs.org/@jridgewell/resolve-uri/-/resolve-uri-3.1.2.tgz -> jridgewell-resolve-uri-3.1.2.tgz
	https://registry.npmjs.org/@jridgewell/source-map/-/source-map-0.3.6.tgz -> jridgewell-source-map-0.3.6.tgz
	https://registry.npmjs.org/@jridgewell/sourcemap-codec/-/sourcemap-codec-1.5.5.tgz -> jridgewell-sourcemap-codec-1.5.5.tgz
	https://registry.npmjs.org/@jridgewell/trace-mapping/-/trace-mapping-0.3.31.tgz -> jridgewell-trace-mapping-0.3.31.tgz
	https://registry.npmjs.org/@jridgewell/trace-mapping/-/trace-mapping-0.3.9.tgz -> jridgewell-trace-mapping-0.3.9.tgz
	https://registry.npmjs.org/js-sdsl/-/js-sdsl-4.4.2.tgz
	https://registry.npmjs.org/js-tokens/-/js-tokens-4.0.0.tgz
	https://registry.npmjs.org/js-yaml/-/js-yaml-3.14.2.tgz
	https://registry.npmjs.org/js-yaml/-/js-yaml-4.1.1.tgz
	https://registry.npmjs.org/jsbn/-/jsbn-1.1.0.tgz
	https://registry.npmjs.org/jsdoc-type-pratt-parser/-/jsdoc-type-pratt-parser-4.8.0.tgz
	https://registry.npmjs.org/jsesc/-/jsesc-3.1.0.tgz
	https://registry.npmjs.org/json-buffer/-/json-buffer-3.0.1.tgz
	https://registry.npmjs.org/json-parse-even-better-errors/-/json-parse-even-better-errors-2.3.1.tgz
	https://registry.npmjs.org/json-parse-even-better-errors/-/json-parse-even-better-errors-4.0.0.tgz
	https://registry.npmjs.org/json-schema-traverse/-/json-schema-traverse-0.4.1.tgz
	https://registry.npmjs.org/json-schema-traverse/-/json-schema-traverse-1.0.0.tgz
	https://registry.npmjs.org/json-stable-stringify-without-jsonify/-/json-stable-stringify-without-jsonify-1.0.1.tgz
	https://registry.npmjs.org/json-stringify-safe/-/json-stringify-safe-5.0.1.tgz
	https://registry.npmjs.org/json-to-ast/-/json-to-ast-2.1.0.tgz
	https://registry.npmjs.org/json5/-/json5-1.0.2.tgz
	https://registry.npmjs.org/json5/-/json5-2.2.3.tgz
	https://registry.npmjs.org/jsonc-parser/-/jsonc-parser-3.3.1.tgz
	https://registry.npmjs.org/jsonfile/-/jsonfile-4.0.0.tgz
	https://registry.npmjs.org/jsonfile/-/jsonfile-6.2.1.tgz
	https://registry.npmjs.org/jsonpointer/-/jsonpointer-5.0.1.tgz
	https://registry.npmjs.org/jsonwebtoken/-/jsonwebtoken-9.0.2.tgz
	https://registry.npmjs.org/jsx-ast-utils/-/jsx-ast-utils-3.3.5.tgz
	https://registry.npmjs.org/jwa/-/jwa-1.4.2.tgz
	https://registry.npmjs.org/jws/-/jws-3.2.3.tgz
	https://registry.npmjs.org/keyv/-/keyv-4.5.4.tgz
	https://registry.npmjs.org/keyv/-/keyv-5.6.0.tgz
	https://registry.npmjs.org/@keyv/bigmap/-/bigmap-1.3.1.tgz -> keyv-bigmap-1.3.1.tgz
	https://registry.npmjs.org/@keyv/serialize/-/serialize-1.1.1.tgz -> keyv-serialize-1.1.1.tgz
	https://registry.npmjs.org/kind-of/-/kind-of-6.0.3.tgz
	https://registry.npmjs.org/kleur/-/kleur-3.0.3.tgz
	https://registry.npmjs.org/knip/-/knip-6.14.0.tgz
	https://registry.npmjs.org/known-css-properties/-/known-css-properties-0.37.0.tgz
	https://registry.npmjs.org/language-subtag-registry/-/language-subtag-registry-0.3.23.tgz
	https://registry.npmjs.org/language-tags/-/language-tags-1.0.9.tgz
	https://registry.npmjs.org/latest-version/-/latest-version-3.1.0.tgz
	https://registry.npmjs.org/lazy-val/-/lazy-val-1.0.5.tgz
	https://registry.npmjs.org/leven/-/leven-3.1.0.tgz
	https://registry.npmjs.org/levn/-/levn-0.4.1.tgz
	https://registry.npmjs.org/libheif-js/-/libheif-js-1.18.2.tgz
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
	https://registry.npmjs.org/lines-and-columns/-/lines-and-columns-1.2.4.tgz
	https://registry.npmjs.org/linkify-it/-/linkify-it-5.0.1.tgz
	https://registry.npmjs.org/loader-runner/-/loader-runner-4.3.0.tgz
	https://registry.npmjs.org/@loaderkit/resolve/-/resolve-1.0.6.tgz -> loaderkit-resolve-1.0.6.tgz
	https://registry.npmjs.org/locate-path/-/locate-path-3.0.0.tgz
	https://registry.npmjs.org/locate-path/-/locate-path-5.0.0.tgz
	https://registry.npmjs.org/locate-path/-/locate-path-6.0.0.tgz
	https://registry.npmjs.org/lodash/-/lodash-4.18.1.tgz
	https://registry.npmjs.org/lodash.clonedeep/-/lodash.clonedeep-4.5.0.tgz
	https://registry.npmjs.org/lodash.debounce/-/lodash.debounce-4.0.8.tgz
	https://registry.npmjs.org/lodash.defaults/-/lodash.defaults-4.2.0.tgz
	https://registry.npmjs.org/lodash.flattendeep/-/lodash.flattendeep-4.4.0.tgz
	https://registry.npmjs.org/lodash.includes/-/lodash.includes-4.3.0.tgz
	https://registry.npmjs.org/lodash.isarguments/-/lodash.isarguments-3.1.0.tgz
	https://registry.npmjs.org/lodash.isboolean/-/lodash.isboolean-3.0.3.tgz
	https://registry.npmjs.org/lodash.isequal/-/lodash.isequal-4.5.0.tgz
	https://registry.npmjs.org/lodash.isinteger/-/lodash.isinteger-4.0.4.tgz
	https://registry.npmjs.org/lodash.isnumber/-/lodash.isnumber-3.0.3.tgz
	https://registry.npmjs.org/lodash.isobject/-/lodash.isobject-3.0.2.tgz
	https://registry.npmjs.org/lodash.isplainobject/-/lodash.isplainobject-4.0.6.tgz
	https://registry.npmjs.org/lodash.isstring/-/lodash.isstring-4.0.1.tgz
	https://registry.npmjs.org/lodash.mapvalues/-/lodash.mapvalues-4.6.0.tgz
	https://registry.npmjs.org/lodash.memoize/-/lodash.memoize-4.1.2.tgz
	https://registry.npmjs.org/lodash.merge/-/lodash.merge-4.6.2.tgz
	https://registry.npmjs.org/lodash.once/-/lodash.once-4.1.1.tgz
	https://registry.npmjs.org/lodash.throttle/-/lodash.throttle-4.1.1.tgz
	https://registry.npmjs.org/lodash.truncate/-/lodash.truncate-4.4.2.tgz
	https://registry.npmjs.org/log-symbols/-/log-symbols-4.1.0.tgz
	https://registry.npmjs.org/log-symbols/-/log-symbols-7.0.1.tgz
	https://registry.npmjs.org/loglevel/-/loglevel-1.9.2.tgz
	https://registry.npmjs.org/loose-envify/-/loose-envify-1.4.0.tgz
	https://registry.npmjs.org/loupe/-/loupe-3.2.1.tgz
	https://registry.npmjs.org/lower-case/-/lower-case-2.0.2.tgz
	https://registry.npmjs.org/lowercase-keys/-/lowercase-keys-1.0.1.tgz
	https://registry.npmjs.org/lowercase-keys/-/lowercase-keys-2.0.0.tgz
	https://registry.npmjs.org/lowercase-keys/-/lowercase-keys-3.0.0.tgz
	https://registry.npmjs.org/lru-cache/-/lru-cache-10.4.3.tgz
	https://registry.npmjs.org/lru-cache/-/lru-cache-11.2.7.tgz
	https://registry.npmjs.org/lru-cache/-/lru-cache-4.1.5.tgz
	https://registry.npmjs.org/lru-cache/-/lru-cache-5.1.1.tgz
	https://registry.npmjs.org/lru-cache/-/lru-cache-6.0.0.tgz
	https://registry.npmjs.org/lru-queue/-/lru-queue-0.1.0.tgz
	https://registry.npmjs.org/lz-string/-/lz-string-1.5.0.tgz
	https://registry.npmjs.org/magic-string/-/magic-string-0.30.21.tgz
	https://registry.npmjs.org/make-dir/-/make-dir-1.3.0.tgz
	https://registry.npmjs.org/make-dir/-/make-dir-3.1.0.tgz
	https://registry.npmjs.org/make-dir/-/make-dir-4.0.0.tgz
	https://registry.npmjs.org/make-error/-/make-error-1.3.6.tgz
	https://registry.npmjs.org/makeerror/-/makeerror-1.0.12.tgz
	https://registry.npmjs.org/@malept/cross-spawn-promise/-/cross-spawn-promise-2.0.0.tgz -> malept-cross-spawn-promise-2.0.0.tgz
	https://registry.npmjs.org/@malept/flatpak-bundler/-/flatpak-bundler-0.4.0.tgz -> malept-flatpak-bundler-0.4.0.tgz
	https://registry.npmjs.org/map-or-similar/-/map-or-similar-1.5.0.tgz
	https://registry.npmjs.org/matcher/-/matcher-3.0.0.tgz
	https://registry.npmjs.org/math-intrinsics/-/math-intrinsics-1.1.0.tgz
	https://registry.npmjs.org/mathml-tag-names/-/mathml-tag-names-4.0.0.tgz
	https://registry.npmjs.org/mdn-data/-/mdn-data-2.0.28.tgz
	https://registry.npmjs.org/mdn-data/-/mdn-data-2.27.1.tgz
	https://registry.npmjs.org/mdn-data/-/mdn-data-2.28.0.tgz
	https://registry.npmjs.org/memfs/-/memfs-3.5.3.tgz
	https://registry.npmjs.org/memfs-or-file-map-to-github-branch/-/memfs-or-file-map-to-github-branch-1.3.0.tgz
	https://registry.npmjs.org/memoizee/-/memoizee-0.4.17.tgz
	https://registry.npmjs.org/memoizerific/-/memoizerific-1.11.3.tgz
	https://registry.npmjs.org/memorystream/-/memorystream-0.3.1.tgz
	https://registry.npmjs.org/meow/-/meow-14.1.0.tgz
	https://registry.npmjs.org/merge-stream/-/merge-stream-2.0.0.tgz
	https://registry.npmjs.org/merge2/-/merge2-1.4.1.tgz
	https://registry.npmjs.org/mersenne-twister/-/mersenne-twister-1.1.0.tgz
	https://registry.npmjs.org/micro/-/micro-9.4.1.tgz
	https://registry.npmjs.org/micromatch/-/micromatch-4.0.8.tgz
	https://registry.npmjs.org/microrouter/-/microrouter-3.1.3.tgz
	https://registry.npmjs.org/mime/-/mime-1.6.0.tgz
	https://registry.npmjs.org/mime/-/mime-2.6.0.tgz
	https://registry.npmjs.org/mime-db/-/mime-db-1.52.0.tgz
	https://registry.npmjs.org/mime-types/-/mime-types-2.1.35.tgz
	https://registry.npmjs.org/mimic-fn/-/mimic-fn-2.1.0.tgz
	https://registry.npmjs.org/mimic-response/-/mimic-response-1.0.1.tgz
	https://registry.npmjs.org/mimic-response/-/mimic-response-3.1.0.tgz
	https://registry.npmjs.org/mimic-response/-/mimic-response-4.0.0.tgz
	https://registry.npmjs.org/min-indent/-/min-indent-1.0.1.tgz
	https://registry.npmjs.org/minimatch/-/minimatch-10.2.4.tgz
	https://registry.npmjs.org/minimatch/-/minimatch-3.1.5.tgz
	https://registry.npmjs.org/minimatch/-/minimatch-5.1.9.tgz
	https://registry.npmjs.org/minimatch/-/minimatch-9.0.9.tgz
	https://registry.npmjs.org/minimist/-/minimist-1.2.8.tgz
	https://registry.npmjs.org/minipass/-/minipass-7.1.3.tgz
	https://registry.npmjs.org/minizlib/-/minizlib-3.1.0.tgz
	https://registry.npmjs.org/mkdirp/-/mkdirp-0.5.6.tgz
	https://registry.npmjs.org/mkdirp/-/mkdirp-1.0.4.tgz
	https://registry.npmjs.org/mocha/-/mocha-11.7.5.tgz
	https://registry.npmjs.org/moment/-/moment-2.30.1.tgz
	https://registry.npmjs.org/moo/-/moo-0.5.3.tgz
	https://registry.npmjs.org/motion/-/motion-12.38.0.tgz
	https://registry.npmjs.org/motion-dom/-/motion-dom-12.38.0.tgz
	https://registry.npmjs.org/motion-utils/-/motion-utils-12.36.0.tgz
	https://registry.npmjs.org/mp4box/-/mp4box-0.5.3.tgz
	https://registry.npmjs.org/mri/-/mri-1.2.0.tgz
	https://registry.npmjs.org/ms/-/ms-2.1.2.tgz
	https://registry.npmjs.org/ms/-/ms-2.1.3.tgz
	https://registry.npmjs.org/mz/-/mz-2.7.0.tgz
	https://registry.npmjs.org/nanoid/-/nanoid-3.3.12.tgz
	https://registry.npmjs.org/@napi-rs/canvas/-/canvas-0.1.61.tgz -> napi-rs-canvas-0.1.61.tgz
	https://registry.npmjs.org/@napi-rs/canvas-android-arm64/-/canvas-android-arm64-0.1.61.tgz -> napi-rs-canvas-android-arm64-0.1.61.tgz
	https://registry.npmjs.org/@napi-rs/canvas-darwin-arm64/-/canvas-darwin-arm64-0.1.61.tgz -> napi-rs-canvas-darwin-arm64-0.1.61.tgz
	https://registry.npmjs.org/@napi-rs/canvas-darwin-x64/-/canvas-darwin-x64-0.1.61.tgz -> napi-rs-canvas-darwin-x64-0.1.61.tgz
	https://registry.npmjs.org/@napi-rs/canvas-linux-arm-gnueabihf/-/canvas-linux-arm-gnueabihf-0.1.61.tgz -> napi-rs-canvas-linux-arm-gnueabihf-0.1.61.tgz
	https://registry.npmjs.org/@napi-rs/canvas-linux-arm64-gnu/-/canvas-linux-arm64-gnu-0.1.61.tgz -> napi-rs-canvas-linux-arm64-gnu-0.1.61.tgz
	https://registry.npmjs.org/@napi-rs/canvas-linux-arm64-musl/-/canvas-linux-arm64-musl-0.1.61.tgz -> napi-rs-canvas-linux-arm64-musl-0.1.61.tgz
	https://registry.npmjs.org/@napi-rs/canvas-linux-x64-gnu/-/canvas-linux-x64-gnu-0.1.61.tgz -> napi-rs-canvas-linux-x64-gnu-0.1.61.tgz
	https://registry.npmjs.org/@napi-rs/canvas-linux-x64-musl/-/canvas-linux-x64-musl-0.1.61.tgz -> napi-rs-canvas-linux-x64-musl-0.1.61.tgz
	https://registry.npmjs.org/@napi-rs/canvas-win32-x64-msvc/-/canvas-win32-x64-msvc-0.1.61.tgz -> napi-rs-canvas-win32-x64-msvc-0.1.61.tgz
	https://registry.npmjs.org/@napi-rs/wasm-runtime/-/wasm-runtime-1.1.6.tgz -> napi-rs-wasm-runtime-1.1.6.tgz
	https://registry.npmjs.org/natural-compare/-/natural-compare-1.4.0.tgz
	https://registry.npmjs.org/natural-compare-lite/-/natural-compare-lite-1.4.0.tgz
	https://registry.npmjs.org/nearley/-/nearley-2.20.1.tgz
	https://registry.npmjs.org/neo-async/-/neo-async-2.6.2.tgz
	https://registry.npmjs.org/next-tick/-/next-tick-1.1.0.tgz
	https://registry.npmjs.org/no-case/-/no-case-3.0.4.tgz
	https://registry.npmjs.org/node-abi/-/node-abi-4.31.0.tgz
	https://registry.npmjs.org/node-abort-controller/-/node-abort-controller-3.1.1.tgz
	https://registry.npmjs.org/node-addon-api/-/node-addon-api-1.7.2.tgz
	https://registry.npmjs.org/node-addon-api/-/node-addon-api-7.1.1.tgz
	https://registry.npmjs.org/node-addon-api/-/node-addon-api-8.5.0.tgz
	https://registry.npmjs.org/node-addon-api/-/node-addon-api-8.8.0.tgz
	https://registry.npmjs.org/node-api-version/-/node-api-version-0.2.1.tgz
	https://registry.npmjs.org/node-cleanup/-/node-cleanup-2.1.2.tgz
	https://registry.npmjs.org/node-domexception/-/node-domexception-1.0.0.tgz
	https://registry.npmjs.org/node-exports-info/-/node-exports-info-1.6.0.tgz
	https://registry.npmjs.org/node-fetch/-/node-fetch-3.3.2.tgz
	https://registry.npmjs.org/node-gyp/-/node-gyp-12.4.0.tgz
	https://registry.npmjs.org/node-gyp-build/-/node-gyp-build-4.8.4.tgz
	https://registry.npmjs.org/node-int64/-/node-int64-0.4.0.tgz
	https://registry.npmjs.org/node-preload/-/node-preload-0.2.1.tgz
	https://registry.npmjs.org/node-releases/-/node-releases-2.0.36.tgz
	https://registry.npmjs.org/@nodelib/fs.scandir/-/fs.scandir-2.1.5.tgz -> nodelib-fs.scandir-2.1.5.tgz
	https://registry.npmjs.org/@nodelib/fs.stat/-/fs.stat-2.0.5.tgz -> nodelib-fs.stat-2.0.5.tgz
	https://registry.npmjs.org/@nodelib/fs.walk/-/fs.walk-1.2.8.tgz -> nodelib-fs.walk-1.2.8.tgz
	https://registry.npmjs.org/nopt/-/nopt-9.0.0.tgz
	https://registry.npmjs.org/normalize-path/-/normalize-path-3.0.0.tgz
	https://registry.npmjs.org/normalize-url/-/normalize-url-6.1.0.tgz
	https://registry.npmjs.org/normalize-url/-/normalize-url-8.1.1.tgz
	https://registry.npmjs.org/npm-normalize-package-bin/-/npm-normalize-package-bin-4.0.0.tgz
	https://registry.npmjs.org/npm-run-all2/-/npm-run-all2-8.0.4.tgz
	https://registry.npmjs.org/npm-run-path/-/npm-run-path-2.0.2.tgz
	https://registry.npmjs.org/npm-run-path/-/npm-run-path-4.0.1.tgz
	https://registry.npmjs.org/npm-run-path/-/npm-run-path-6.0.0.tgz
	https://registry.npmjs.org/nth-check/-/nth-check-2.1.1.tgz
	https://registry.npmjs.org/nyc/-/nyc-15.1.0.tgz
	https://registry.npmjs.org/object-assign/-/object-assign-4.1.1.tgz
	https://registry.npmjs.org/object-inspect/-/object-inspect-1.13.4.tgz
	https://registry.npmjs.org/object-keys/-/object-keys-1.1.1.tgz
	https://registry.npmjs.org/object.assign/-/object.assign-4.1.7.tgz
	https://registry.npmjs.org/object.entries/-/object.entries-1.1.9.tgz
	https://registry.npmjs.org/object.fromentries/-/object.fromentries-2.0.8.tgz
	https://registry.npmjs.org/object.groupby/-/object.groupby-1.0.3.tgz
	https://registry.npmjs.org/object.hasown/-/object.hasown-1.1.4.tgz
	https://registry.npmjs.org/object.values/-/object.values-1.2.1.tgz
	https://registry.npmjs.org/objectorarray/-/objectorarray-1.0.5.tgz
	https://registry.npmjs.org/obug/-/obug-2.1.3.tgz
	https://registry.npmjs.org/@octokit/auth-token/-/auth-token-4.0.0.tgz -> octokit-auth-token-4.0.0.tgz
	https://registry.npmjs.org/@octokit/core/-/core-5.2.2.tgz -> octokit-core-5.2.2.tgz
	https://registry.npmjs.org/@octokit/endpoint/-/endpoint-9.0.6.tgz -> octokit-endpoint-9.0.6.tgz
	https://registry.npmjs.org/@octokit/graphql/-/graphql-7.1.1.tgz -> octokit-graphql-7.1.1.tgz
	https://registry.npmjs.org/@octokit/openapi-types/-/openapi-types-24.2.0.tgz -> octokit-openapi-types-24.2.0.tgz
	https://registry.npmjs.org/@octokit/plugin-paginate-rest/-/plugin-paginate-rest-11.4.4-cjs.2.tgz -> octokit-plugin-paginate-rest-11.4.4-cjs.2.tgz
	https://registry.npmjs.org/@octokit/plugin-request-log/-/plugin-request-log-4.0.1.tgz -> octokit-plugin-request-log-4.0.1.tgz
	https://registry.npmjs.org/@octokit/plugin-rest-endpoint-methods/-/plugin-rest-endpoint-methods-13.3.2-cjs.1.tgz -> octokit-plugin-rest-endpoint-methods-13.3.2-cjs.1.tgz
	https://registry.npmjs.org/@octokit/request/-/request-8.4.1.tgz -> octokit-request-8.4.1.tgz
	https://registry.npmjs.org/@octokit/request-error/-/request-error-5.1.1.tgz -> octokit-request-error-5.1.1.tgz
	https://registry.npmjs.org/@octokit/rest/-/rest-20.1.2.tgz -> octokit-rest-20.1.2.tgz
	https://registry.npmjs.org/@octokit/types/-/types-13.10.0.tgz -> octokit-types-13.10.0.tgz
	https://registry.npmjs.org/on-exit-leak-free/-/on-exit-leak-free-2.1.2.tgz
	https://registry.npmjs.org/once/-/once-1.4.0.tgz
	https://registry.npmjs.org/onetime/-/onetime-5.1.2.tgz
	https://registry.npmjs.org/oop/-/oop-0.0.3.tgz
	https://registry.npmjs.org/open/-/open-8.4.2.tgz
	https://registry.npmjs.org/opener/-/opener-1.5.2.tgz
	https://registry.npmjs.org/optionator/-/optionator-0.9.4.tgz
	https://registry.npmjs.org/ora/-/ora-5.4.1.tgz
	https://registry.npmjs.org/ordered-read-streams/-/ordered-read-streams-1.0.1.tgz
	https://registry.npmjs.org/os-homedir/-/os-homedir-1.0.2.tgz
	https://registry.npmjs.org/override-require/-/override-require-1.1.1.tgz
	https://registry.npmjs.org/own-keys/-/own-keys-1.0.1.tgz
	https://registry.npmjs.org/oxc-parser/-/oxc-parser-0.130.0.tgz
	https://registry.npmjs.org/@oxc-parser/binding-android-arm-eabi/-/binding-android-arm-eabi-0.130.0.tgz -> oxc-parser-binding-android-arm-eabi-0.130.0.tgz
	https://registry.npmjs.org/@oxc-parser/binding-android-arm64/-/binding-android-arm64-0.130.0.tgz -> oxc-parser-binding-android-arm64-0.130.0.tgz
	https://registry.npmjs.org/@oxc-parser/binding-darwin-arm64/-/binding-darwin-arm64-0.130.0.tgz -> oxc-parser-binding-darwin-arm64-0.130.0.tgz
	https://registry.npmjs.org/@oxc-parser/binding-darwin-x64/-/binding-darwin-x64-0.130.0.tgz -> oxc-parser-binding-darwin-x64-0.130.0.tgz
	https://registry.npmjs.org/@oxc-parser/binding-freebsd-x64/-/binding-freebsd-x64-0.130.0.tgz -> oxc-parser-binding-freebsd-x64-0.130.0.tgz
	https://registry.npmjs.org/@oxc-parser/binding-linux-arm-gnueabihf/-/binding-linux-arm-gnueabihf-0.130.0.tgz -> oxc-parser-binding-linux-arm-gnueabihf-0.130.0.tgz
	https://registry.npmjs.org/@oxc-parser/binding-linux-arm-musleabihf/-/binding-linux-arm-musleabihf-0.130.0.tgz -> oxc-parser-binding-linux-arm-musleabihf-0.130.0.tgz
	https://registry.npmjs.org/@oxc-parser/binding-linux-arm64-gnu/-/binding-linux-arm64-gnu-0.130.0.tgz -> oxc-parser-binding-linux-arm64-gnu-0.130.0.tgz
	https://registry.npmjs.org/@oxc-parser/binding-linux-arm64-musl/-/binding-linux-arm64-musl-0.130.0.tgz -> oxc-parser-binding-linux-arm64-musl-0.130.0.tgz
	https://registry.npmjs.org/@oxc-parser/binding-linux-ppc64-gnu/-/binding-linux-ppc64-gnu-0.130.0.tgz -> oxc-parser-binding-linux-ppc64-gnu-0.130.0.tgz
	https://registry.npmjs.org/@oxc-parser/binding-linux-riscv64-gnu/-/binding-linux-riscv64-gnu-0.130.0.tgz -> oxc-parser-binding-linux-riscv64-gnu-0.130.0.tgz
	https://registry.npmjs.org/@oxc-parser/binding-linux-riscv64-musl/-/binding-linux-riscv64-musl-0.130.0.tgz -> oxc-parser-binding-linux-riscv64-musl-0.130.0.tgz
	https://registry.npmjs.org/@oxc-parser/binding-linux-s390x-gnu/-/binding-linux-s390x-gnu-0.130.0.tgz -> oxc-parser-binding-linux-s390x-gnu-0.130.0.tgz
	https://registry.npmjs.org/@oxc-parser/binding-linux-x64-gnu/-/binding-linux-x64-gnu-0.130.0.tgz -> oxc-parser-binding-linux-x64-gnu-0.130.0.tgz
	https://registry.npmjs.org/@oxc-parser/binding-linux-x64-musl/-/binding-linux-x64-musl-0.130.0.tgz -> oxc-parser-binding-linux-x64-musl-0.130.0.tgz
	https://registry.npmjs.org/@oxc-parser/binding-openharmony-arm64/-/binding-openharmony-arm64-0.130.0.tgz -> oxc-parser-binding-openharmony-arm64-0.130.0.tgz
	https://registry.npmjs.org/@oxc-parser/binding-wasm32-wasi/-/binding-wasm32-wasi-0.130.0.tgz -> oxc-parser-binding-wasm32-wasi-0.130.0.tgz
	https://registry.npmjs.org/@oxc-parser/binding-win32-arm64-msvc/-/binding-win32-arm64-msvc-0.130.0.tgz -> oxc-parser-binding-win32-arm64-msvc-0.130.0.tgz
	https://registry.npmjs.org/@oxc-parser/binding-win32-ia32-msvc/-/binding-win32-ia32-msvc-0.130.0.tgz -> oxc-parser-binding-win32-ia32-msvc-0.130.0.tgz
	https://registry.npmjs.org/@oxc-parser/binding-win32-x64-msvc/-/binding-win32-x64-msvc-0.130.0.tgz -> oxc-parser-binding-win32-x64-msvc-0.130.0.tgz
	https://registry.npmjs.org/@oxc-project/types/-/types-0.130.0.tgz -> oxc-project-types-0.130.0.tgz
	https://registry.npmjs.org/@oxc-project/types/-/types-0.133.0.tgz -> oxc-project-types-0.133.0.tgz
	https://registry.npmjs.org/@oxc-project/types/-/types-0.138.0.tgz -> oxc-project-types-0.138.0.tgz
	https://registry.npmjs.org/oxc-resolver/-/oxc-resolver-11.19.1.tgz
	https://registry.npmjs.org/@oxc-resolver/binding-android-arm-eabi/-/binding-android-arm-eabi-11.19.1.tgz -> oxc-resolver-binding-android-arm-eabi-11.19.1.tgz
	https://registry.npmjs.org/@oxc-resolver/binding-android-arm64/-/binding-android-arm64-11.19.1.tgz -> oxc-resolver-binding-android-arm64-11.19.1.tgz
	https://registry.npmjs.org/@oxc-resolver/binding-darwin-arm64/-/binding-darwin-arm64-11.19.1.tgz -> oxc-resolver-binding-darwin-arm64-11.19.1.tgz
	https://registry.npmjs.org/@oxc-resolver/binding-darwin-x64/-/binding-darwin-x64-11.19.1.tgz -> oxc-resolver-binding-darwin-x64-11.19.1.tgz
	https://registry.npmjs.org/@oxc-resolver/binding-freebsd-x64/-/binding-freebsd-x64-11.19.1.tgz -> oxc-resolver-binding-freebsd-x64-11.19.1.tgz
	https://registry.npmjs.org/@oxc-resolver/binding-linux-arm-gnueabihf/-/binding-linux-arm-gnueabihf-11.19.1.tgz -> oxc-resolver-binding-linux-arm-gnueabihf-11.19.1.tgz
	https://registry.npmjs.org/@oxc-resolver/binding-linux-arm-musleabihf/-/binding-linux-arm-musleabihf-11.19.1.tgz -> oxc-resolver-binding-linux-arm-musleabihf-11.19.1.tgz
	https://registry.npmjs.org/@oxc-resolver/binding-linux-arm64-gnu/-/binding-linux-arm64-gnu-11.19.1.tgz -> oxc-resolver-binding-linux-arm64-gnu-11.19.1.tgz
	https://registry.npmjs.org/@oxc-resolver/binding-linux-arm64-musl/-/binding-linux-arm64-musl-11.19.1.tgz -> oxc-resolver-binding-linux-arm64-musl-11.19.1.tgz
	https://registry.npmjs.org/@oxc-resolver/binding-linux-ppc64-gnu/-/binding-linux-ppc64-gnu-11.19.1.tgz -> oxc-resolver-binding-linux-ppc64-gnu-11.19.1.tgz
	https://registry.npmjs.org/@oxc-resolver/binding-linux-riscv64-gnu/-/binding-linux-riscv64-gnu-11.19.1.tgz -> oxc-resolver-binding-linux-riscv64-gnu-11.19.1.tgz
	https://registry.npmjs.org/@oxc-resolver/binding-linux-riscv64-musl/-/binding-linux-riscv64-musl-11.19.1.tgz -> oxc-resolver-binding-linux-riscv64-musl-11.19.1.tgz
	https://registry.npmjs.org/@oxc-resolver/binding-linux-s390x-gnu/-/binding-linux-s390x-gnu-11.19.1.tgz -> oxc-resolver-binding-linux-s390x-gnu-11.19.1.tgz
	https://registry.npmjs.org/@oxc-resolver/binding-linux-x64-gnu/-/binding-linux-x64-gnu-11.19.1.tgz -> oxc-resolver-binding-linux-x64-gnu-11.19.1.tgz
	https://registry.npmjs.org/@oxc-resolver/binding-linux-x64-musl/-/binding-linux-x64-musl-11.19.1.tgz -> oxc-resolver-binding-linux-x64-musl-11.19.1.tgz
	https://registry.npmjs.org/@oxc-resolver/binding-openharmony-arm64/-/binding-openharmony-arm64-11.19.1.tgz -> oxc-resolver-binding-openharmony-arm64-11.19.1.tgz
	https://registry.npmjs.org/@oxc-resolver/binding-wasm32-wasi/-/binding-wasm32-wasi-11.19.1.tgz -> oxc-resolver-binding-wasm32-wasi-11.19.1.tgz
	https://registry.npmjs.org/@oxc-resolver/binding-win32-arm64-msvc/-/binding-win32-arm64-msvc-11.19.1.tgz -> oxc-resolver-binding-win32-arm64-msvc-11.19.1.tgz
	https://registry.npmjs.org/@oxc-resolver/binding-win32-ia32-msvc/-/binding-win32-ia32-msvc-11.19.1.tgz -> oxc-resolver-binding-win32-ia32-msvc-11.19.1.tgz
	https://registry.npmjs.org/@oxc-resolver/binding-win32-x64-msvc/-/binding-win32-x64-msvc-11.19.1.tgz -> oxc-resolver-binding-win32-x64-msvc-11.19.1.tgz
	https://registry.npmjs.org/oxc-transform/-/oxc-transform-0.131.0.tgz
	https://registry.npmjs.org/@oxc-transform/binding-android-arm-eabi/-/binding-android-arm-eabi-0.131.0.tgz -> oxc-transform-binding-android-arm-eabi-0.131.0.tgz
	https://registry.npmjs.org/@oxc-transform/binding-android-arm64/-/binding-android-arm64-0.131.0.tgz -> oxc-transform-binding-android-arm64-0.131.0.tgz
	https://registry.npmjs.org/@oxc-transform/binding-darwin-arm64/-/binding-darwin-arm64-0.131.0.tgz -> oxc-transform-binding-darwin-arm64-0.131.0.tgz
	https://registry.npmjs.org/@oxc-transform/binding-darwin-x64/-/binding-darwin-x64-0.131.0.tgz -> oxc-transform-binding-darwin-x64-0.131.0.tgz
	https://registry.npmjs.org/@oxc-transform/binding-freebsd-x64/-/binding-freebsd-x64-0.131.0.tgz -> oxc-transform-binding-freebsd-x64-0.131.0.tgz
	https://registry.npmjs.org/@oxc-transform/binding-linux-arm-gnueabihf/-/binding-linux-arm-gnueabihf-0.131.0.tgz -> oxc-transform-binding-linux-arm-gnueabihf-0.131.0.tgz
	https://registry.npmjs.org/@oxc-transform/binding-linux-arm-musleabihf/-/binding-linux-arm-musleabihf-0.131.0.tgz -> oxc-transform-binding-linux-arm-musleabihf-0.131.0.tgz
	https://registry.npmjs.org/@oxc-transform/binding-linux-arm64-gnu/-/binding-linux-arm64-gnu-0.131.0.tgz -> oxc-transform-binding-linux-arm64-gnu-0.131.0.tgz
	https://registry.npmjs.org/@oxc-transform/binding-linux-arm64-musl/-/binding-linux-arm64-musl-0.131.0.tgz -> oxc-transform-binding-linux-arm64-musl-0.131.0.tgz
	https://registry.npmjs.org/@oxc-transform/binding-linux-ppc64-gnu/-/binding-linux-ppc64-gnu-0.131.0.tgz -> oxc-transform-binding-linux-ppc64-gnu-0.131.0.tgz
	https://registry.npmjs.org/@oxc-transform/binding-linux-riscv64-gnu/-/binding-linux-riscv64-gnu-0.131.0.tgz -> oxc-transform-binding-linux-riscv64-gnu-0.131.0.tgz
	https://registry.npmjs.org/@oxc-transform/binding-linux-riscv64-musl/-/binding-linux-riscv64-musl-0.131.0.tgz -> oxc-transform-binding-linux-riscv64-musl-0.131.0.tgz
	https://registry.npmjs.org/@oxc-transform/binding-linux-s390x-gnu/-/binding-linux-s390x-gnu-0.131.0.tgz -> oxc-transform-binding-linux-s390x-gnu-0.131.0.tgz
	https://registry.npmjs.org/@oxc-transform/binding-linux-x64-gnu/-/binding-linux-x64-gnu-0.131.0.tgz -> oxc-transform-binding-linux-x64-gnu-0.131.0.tgz
	https://registry.npmjs.org/@oxc-transform/binding-linux-x64-musl/-/binding-linux-x64-musl-0.131.0.tgz -> oxc-transform-binding-linux-x64-musl-0.131.0.tgz
	https://registry.npmjs.org/@oxc-transform/binding-openharmony-arm64/-/binding-openharmony-arm64-0.131.0.tgz -> oxc-transform-binding-openharmony-arm64-0.131.0.tgz
	https://registry.npmjs.org/@oxc-transform/binding-wasm32-wasi/-/binding-wasm32-wasi-0.131.0.tgz -> oxc-transform-binding-wasm32-wasi-0.131.0.tgz
	https://registry.npmjs.org/@oxc-transform/binding-win32-arm64-msvc/-/binding-win32-arm64-msvc-0.131.0.tgz -> oxc-transform-binding-win32-arm64-msvc-0.131.0.tgz
	https://registry.npmjs.org/@oxc-transform/binding-win32-ia32-msvc/-/binding-win32-ia32-msvc-0.131.0.tgz -> oxc-transform-binding-win32-ia32-msvc-0.131.0.tgz
	https://registry.npmjs.org/@oxc-transform/binding-win32-x64-msvc/-/binding-win32-x64-msvc-0.131.0.tgz -> oxc-transform-binding-win32-x64-msvc-0.131.0.tgz
	https://registry.npmjs.org/oxlint/-/oxlint-1.65.0.tgz
	https://registry.npmjs.org/@oxlint/binding-android-arm-eabi/-/binding-android-arm-eabi-1.65.0.tgz -> oxlint-binding-android-arm-eabi-1.65.0.tgz
	https://registry.npmjs.org/@oxlint/binding-android-arm64/-/binding-android-arm64-1.65.0.tgz -> oxlint-binding-android-arm64-1.65.0.tgz
	https://registry.npmjs.org/@oxlint/binding-darwin-arm64/-/binding-darwin-arm64-1.65.0.tgz -> oxlint-binding-darwin-arm64-1.65.0.tgz
	https://registry.npmjs.org/@oxlint/binding-darwin-x64/-/binding-darwin-x64-1.65.0.tgz -> oxlint-binding-darwin-x64-1.65.0.tgz
	https://registry.npmjs.org/@oxlint/binding-freebsd-x64/-/binding-freebsd-x64-1.65.0.tgz -> oxlint-binding-freebsd-x64-1.65.0.tgz
	https://registry.npmjs.org/@oxlint/binding-linux-arm-gnueabihf/-/binding-linux-arm-gnueabihf-1.65.0.tgz -> oxlint-binding-linux-arm-gnueabihf-1.65.0.tgz
	https://registry.npmjs.org/@oxlint/binding-linux-arm-musleabihf/-/binding-linux-arm-musleabihf-1.65.0.tgz -> oxlint-binding-linux-arm-musleabihf-1.65.0.tgz
	https://registry.npmjs.org/@oxlint/binding-linux-arm64-gnu/-/binding-linux-arm64-gnu-1.65.0.tgz -> oxlint-binding-linux-arm64-gnu-1.65.0.tgz
	https://registry.npmjs.org/@oxlint/binding-linux-arm64-musl/-/binding-linux-arm64-musl-1.65.0.tgz -> oxlint-binding-linux-arm64-musl-1.65.0.tgz
	https://registry.npmjs.org/@oxlint/binding-linux-ppc64-gnu/-/binding-linux-ppc64-gnu-1.65.0.tgz -> oxlint-binding-linux-ppc64-gnu-1.65.0.tgz
	https://registry.npmjs.org/@oxlint/binding-linux-riscv64-gnu/-/binding-linux-riscv64-gnu-1.65.0.tgz -> oxlint-binding-linux-riscv64-gnu-1.65.0.tgz
	https://registry.npmjs.org/@oxlint/binding-linux-riscv64-musl/-/binding-linux-riscv64-musl-1.65.0.tgz -> oxlint-binding-linux-riscv64-musl-1.65.0.tgz
	https://registry.npmjs.org/@oxlint/binding-linux-s390x-gnu/-/binding-linux-s390x-gnu-1.65.0.tgz -> oxlint-binding-linux-s390x-gnu-1.65.0.tgz
	https://registry.npmjs.org/@oxlint/binding-linux-x64-gnu/-/binding-linux-x64-gnu-1.65.0.tgz -> oxlint-binding-linux-x64-gnu-1.65.0.tgz
	https://registry.npmjs.org/@oxlint/binding-linux-x64-musl/-/binding-linux-x64-musl-1.65.0.tgz -> oxlint-binding-linux-x64-musl-1.65.0.tgz
	https://registry.npmjs.org/@oxlint/binding-openharmony-arm64/-/binding-openharmony-arm64-1.65.0.tgz -> oxlint-binding-openharmony-arm64-1.65.0.tgz
	https://registry.npmjs.org/@oxlint/binding-win32-arm64-msvc/-/binding-win32-arm64-msvc-1.65.0.tgz -> oxlint-binding-win32-arm64-msvc-1.65.0.tgz
	https://registry.npmjs.org/@oxlint/binding-win32-ia32-msvc/-/binding-win32-ia32-msvc-1.65.0.tgz -> oxlint-binding-win32-ia32-msvc-1.65.0.tgz
	https://registry.npmjs.org/@oxlint/binding-win32-x64-msvc/-/binding-win32-x64-msvc-1.65.0.tgz -> oxlint-binding-win32-x64-msvc-1.65.0.tgz
	https://registry.npmjs.org/oxlint-tsgolint/-/oxlint-tsgolint-0.22.1.tgz
	https://registry.npmjs.org/@oxlint-tsgolint/darwin-arm64/-/darwin-arm64-0.22.1.tgz -> oxlint-tsgolint-darwin-arm64-0.22.1.tgz
	https://registry.npmjs.org/@oxlint-tsgolint/darwin-x64/-/darwin-x64-0.22.1.tgz -> oxlint-tsgolint-darwin-x64-0.22.1.tgz
	https://registry.npmjs.org/@oxlint-tsgolint/linux-arm64/-/linux-arm64-0.22.1.tgz -> oxlint-tsgolint-linux-arm64-0.22.1.tgz
	https://registry.npmjs.org/@oxlint-tsgolint/linux-x64/-/linux-x64-0.22.1.tgz -> oxlint-tsgolint-linux-x64-0.22.1.tgz
	https://registry.npmjs.org/@oxlint-tsgolint/win32-arm64/-/win32-arm64-0.22.1.tgz -> oxlint-tsgolint-win32-arm64-0.22.1.tgz
	https://registry.npmjs.org/@oxlint-tsgolint/win32-x64/-/win32-x64-0.22.1.tgz -> oxlint-tsgolint-win32-x64-0.22.1.tgz
	https://registry.npmjs.org/p-cancelable/-/p-cancelable-2.1.1.tgz
	https://registry.npmjs.org/p-cancelable/-/p-cancelable-4.0.1.tgz
	https://registry.npmjs.org/p-event/-/p-event-4.2.0.tgz
	https://registry.npmjs.org/p-finally/-/p-finally-1.0.0.tgz
	https://registry.npmjs.org/p-limit/-/p-limit-2.3.0.tgz
	https://registry.npmjs.org/p-limit/-/p-limit-3.1.0.tgz
	https://registry.npmjs.org/p-limit/-/p-limit-7.3.0.tgz
	https://registry.npmjs.org/p-locate/-/p-locate-3.0.0.tgz
	https://registry.npmjs.org/p-locate/-/p-locate-4.1.0.tgz
	https://registry.npmjs.org/p-locate/-/p-locate-5.0.0.tgz
	https://registry.npmjs.org/p-map/-/p-map-3.0.0.tgz
	https://registry.npmjs.org/p-map/-/p-map-7.0.4.tgz
	https://registry.npmjs.org/p-queue/-/p-queue-9.1.0.tgz
	https://registry.npmjs.org/p-timeout/-/p-timeout-3.2.0.tgz
	https://registry.npmjs.org/p-timeout/-/p-timeout-7.0.1.tgz
	https://registry.npmjs.org/p-try/-/p-try-2.2.0.tgz
	https://registry.npmjs.org/package-hash/-/package-hash-4.0.0.tgz
	https://registry.npmjs.org/package-json/-/package-json-4.0.1.tgz
	https://registry.npmjs.org/package-json-from-dist/-/package-json-from-dist-1.0.1.tgz
	https://registry.npmjs.org/package-manager-detector/-/package-manager-detector-1.7.0.tgz
	https://registry.npmjs.org/param-case/-/param-case-3.0.4.tgz
	https://registry.npmjs.org/@parcel/watcher/-/watcher-2.5.6.tgz -> parcel-watcher-2.5.6.tgz
	https://registry.npmjs.org/@parcel/watcher-android-arm64/-/watcher-android-arm64-2.5.6.tgz -> parcel-watcher-android-arm64-2.5.6.tgz
	https://registry.npmjs.org/@parcel/watcher-darwin-arm64/-/watcher-darwin-arm64-2.5.6.tgz -> parcel-watcher-darwin-arm64-2.5.6.tgz
	https://registry.npmjs.org/@parcel/watcher-darwin-x64/-/watcher-darwin-x64-2.5.6.tgz -> parcel-watcher-darwin-x64-2.5.6.tgz
	https://registry.npmjs.org/@parcel/watcher-freebsd-x64/-/watcher-freebsd-x64-2.5.6.tgz -> parcel-watcher-freebsd-x64-2.5.6.tgz
	https://registry.npmjs.org/@parcel/watcher-linux-arm-glibc/-/watcher-linux-arm-glibc-2.5.6.tgz -> parcel-watcher-linux-arm-glibc-2.5.6.tgz
	https://registry.npmjs.org/@parcel/watcher-linux-arm-musl/-/watcher-linux-arm-musl-2.5.6.tgz -> parcel-watcher-linux-arm-musl-2.5.6.tgz
	https://registry.npmjs.org/@parcel/watcher-linux-arm64-glibc/-/watcher-linux-arm64-glibc-2.5.6.tgz -> parcel-watcher-linux-arm64-glibc-2.5.6.tgz
	https://registry.npmjs.org/@parcel/watcher-linux-arm64-musl/-/watcher-linux-arm64-musl-2.5.6.tgz -> parcel-watcher-linux-arm64-musl-2.5.6.tgz
	https://registry.npmjs.org/@parcel/watcher-linux-x64-glibc/-/watcher-linux-x64-glibc-2.5.6.tgz -> parcel-watcher-linux-x64-glibc-2.5.6.tgz
	https://registry.npmjs.org/@parcel/watcher-linux-x64-musl/-/watcher-linux-x64-musl-2.5.6.tgz -> parcel-watcher-linux-x64-musl-2.5.6.tgz
	https://registry.npmjs.org/@parcel/watcher-win32-arm64/-/watcher-win32-arm64-2.5.6.tgz -> parcel-watcher-win32-arm64-2.5.6.tgz
	https://registry.npmjs.org/@parcel/watcher-win32-ia32/-/watcher-win32-ia32-2.5.6.tgz -> parcel-watcher-win32-ia32-2.5.6.tgz
	https://registry.npmjs.org/@parcel/watcher-win32-x64/-/watcher-win32-x64-2.5.6.tgz -> parcel-watcher-win32-x64-2.5.6.tgz
	https://registry.npmjs.org/parent-module/-/parent-module-1.0.1.tgz
	https://registry.npmjs.org/parse-diff/-/parse-diff-0.7.1.tgz
	https://registry.npmjs.org/parse-github-url/-/parse-github-url-1.0.3.tgz
	https://registry.npmjs.org/parse-json/-/parse-json-5.2.0.tgz
	https://registry.npmjs.org/parse-link-header/-/parse-link-header-2.0.0.tgz
	https://registry.npmjs.org/parse-ms/-/parse-ms-4.0.0.tgz
	https://registry.npmjs.org/parse-passwd/-/parse-passwd-1.0.0.tgz
	https://registry.npmjs.org/parsecurrency/-/parsecurrency-1.1.1.tgz
	https://registry.npmjs.org/pascal-case/-/pascal-case-3.1.2.tgz
	https://registry.npmjs.org/path-browserify/-/path-browserify-1.0.1.tgz
	https://registry.npmjs.org/path-exists/-/path-exists-3.0.0.tgz
	https://registry.npmjs.org/path-exists/-/path-exists-4.0.0.tgz
	https://registry.npmjs.org/path-is-absolute/-/path-is-absolute-1.0.1.tgz
	https://registry.npmjs.org/path-is-inside/-/path-is-inside-1.0.2.tgz
	https://registry.npmjs.org/path-key/-/path-key-2.0.1.tgz
	https://registry.npmjs.org/path-key/-/path-key-3.1.1.tgz
	https://registry.npmjs.org/path-key/-/path-key-4.0.0.tgz
	https://registry.npmjs.org/path-parse/-/path-parse-1.0.7.tgz
	https://registry.npmjs.org/path-scurry/-/path-scurry-1.11.1.tgz
	https://registry.npmjs.org/path-type/-/path-type-4.0.0.tgz
	https://registry.npmjs.org/pathe/-/pathe-2.0.3.tgz
	https://registry.npmjs.org/pathval/-/pathval-2.0.1.tgz
	https://registry.npmjs.org/pe-library/-/pe-library-0.4.1.tgz
	https://registry.npmjs.org/pe-library/-/pe-library-2.0.1.tgz
	https://registry.npmjs.org/pend/-/pend-1.2.0.tgz
	https://registry.npmjs.org/picocolors/-/picocolors-1.1.1.tgz
	https://registry.npmjs.org/picomatch/-/picomatch-2.3.2.tgz
	https://registry.npmjs.org/picomatch/-/picomatch-4.0.4.tgz
	https://registry.npmjs.org/pidtree/-/pidtree-0.6.0.tgz
	https://registry.npmjs.org/pify/-/pify-3.0.0.tgz
	https://registry.npmjs.org/pino/-/pino-10.3.1.tgz
	https://registry.npmjs.org/pino-abstract-transport/-/pino-abstract-transport-3.0.0.tgz
	https://registry.npmjs.org/pino-std-serializers/-/pino-std-serializers-7.1.0.tgz
	https://registry.npmjs.org/@pinojs/redact/-/redact-0.4.0.tgz -> pinojs-redact-0.4.0.tgz
	https://registry.npmjs.org/pinpoint/-/pinpoint-1.1.0.tgz
	https://registry.npmjs.org/pirates/-/pirates-4.0.6.tgz
	https://registry.npmjs.org/pixelmatch/-/pixelmatch-7.1.0.tgz
	https://registry.npmjs.org/pkg-dir/-/pkg-dir-4.2.0.tgz
	https://registry.npmjs.org/@pkgjs/parseargs/-/parseargs-0.11.0.tgz -> pkgjs-parseargs-0.11.0.tgz
	https://registry.npmjs.org/@pkgr/core/-/core-0.2.9.tgz -> pkgr-core-0.2.9.tgz
	https://registry.npmjs.org/playwright/-/playwright-1.60.0.tgz
	https://registry.npmjs.org/playwright-core/-/playwright-core-1.60.0.tgz
	https://registry.npmjs.org/plist/-/plist-3.1.0.tgz
	https://registry.npmjs.org/plist/-/plist-5.0.0.tgz
	https://registry.npmjs.org/pngjs/-/pngjs-6.0.0.tgz
	https://registry.npmjs.org/pngjs/-/pngjs-7.0.0.tgz
	https://registry.npmjs.org/polished/-/polished-4.3.1.tgz
	https://registry.npmjs.org/@popperjs/core/-/core-2.11.8.tgz -> popperjs-core-2.11.8.tgz
	https://registry.npmjs.org/portfinder/-/portfinder-1.0.32.tgz
	https://registry.npmjs.org/possible-typed-array-names/-/possible-typed-array-names-1.1.0.tgz
	https://registry.npmjs.org/postcss/-/postcss-8.5.15.tgz
	https://registry.npmjs.org/postcss-loader/-/postcss-loader-8.2.1.tgz
	https://registry.npmjs.org/postcss-media-query-parser/-/postcss-media-query-parser-0.2.3.tgz
	https://registry.npmjs.org/postcss-modules-extract-imports/-/postcss-modules-extract-imports-3.1.0.tgz
	https://registry.npmjs.org/postcss-modules-local-by-default/-/postcss-modules-local-by-default-4.2.0.tgz
	https://registry.npmjs.org/postcss-modules-scope/-/postcss-modules-scope-3.2.1.tgz
	https://registry.npmjs.org/postcss-modules-values/-/postcss-modules-values-4.0.0.tgz
	https://registry.npmjs.org/postcss-resolve-nested-selector/-/postcss-resolve-nested-selector-0.1.6.tgz
	https://registry.npmjs.org/postcss-safe-parser/-/postcss-safe-parser-7.0.1.tgz
	https://registry.npmjs.org/postcss-scss/-/postcss-scss-4.0.9.tgz
	https://registry.npmjs.org/postcss-selector-parser/-/postcss-selector-parser-7.1.1.tgz
	https://registry.npmjs.org/postcss-value-parser/-/postcss-value-parser-4.2.0.tgz
	https://registry.npmjs.org/postject/-/postject-1.0.0-alpha.6.tgz
	https://registry.npmjs.org/prelude-ls/-/prelude-ls-1.2.1.tgz
	https://registry.npmjs.org/prepend-http/-/prepend-http-1.0.4.tgz
	https://registry.npmjs.org/prettier/-/prettier-2.8.7.tgz
	https://registry.npmjs.org/prettier/-/prettier-3.6.2.tgz
	https://registry.npmjs.org/prettier/-/prettier-3.8.3.tgz
	https://registry.npmjs.org/prettier-linter-helpers/-/prettier-linter-helpers-1.0.1.tgz
	https://registry.npmjs.org/prettier-plugin-tailwindcss/-/prettier-plugin-tailwindcss-0.8.0.tgz
	https://registry.npmjs.org/pretty-error/-/pretty-error-4.0.0.tgz
	https://registry.npmjs.org/pretty-format/-/pretty-format-27.5.1.tgz
	https://registry.npmjs.org/pretty-format/-/pretty-format-29.7.0.tgz
	https://registry.npmjs.org/pretty-ms/-/pretty-ms-9.3.0.tgz
	https://registry.npmjs.org/prettyjson/-/prettyjson-1.2.5.tgz
	https://registry.npmjs.org/proc-log/-/proc-log-6.1.0.tgz
	https://registry.npmjs.org/process/-/process-0.11.10.tgz
	https://registry.npmjs.org/process-nextick-args/-/process-nextick-args-2.0.1.tgz
	https://registry.npmjs.org/process-on-spawn/-/process-on-spawn-1.1.0.tgz
	https://registry.npmjs.org/process-warning/-/process-warning-5.0.0.tgz
	https://registry.npmjs.org/progress/-/progress-2.0.3.tgz
	https://registry.npmjs.org/promise-retry/-/promise-retry-2.0.1.tgz
	https://registry.npmjs.org/prompts/-/prompts-2.4.2.tgz
	https://registry.npmjs.org/prop-types/-/prop-types-15.8.1.tgz
	https://registry.npmjs.org/proper-lockfile/-/proper-lockfile-4.1.2.tgz
	https://registry.npmjs.org/proxy-from-env/-/proxy-from-env-2.1.0.tgz
	https://registry.npmjs.org/pseudomap/-/pseudomap-1.0.2.tgz
	https://registry.npmjs.org/publint/-/publint-0.3.21.tgz
	https://registry.npmjs.org/@publint/pack/-/pack-0.1.5.tgz -> publint-pack-0.1.5.tgz
	https://registry.npmjs.org/pump/-/pump-3.0.4.tgz
	https://registry.npmjs.org/pumpify/-/pumpify-2.0.1.tgz
	https://registry.npmjs.org/punycode/-/punycode-1.4.1.tgz
	https://registry.npmjs.org/punycode/-/punycode-2.3.1.tgz
	https://registry.npmjs.org/pure-rand/-/pure-rand-6.1.0.tgz
	https://registry.npmjs.org/qified/-/qified-0.9.0.tgz
	https://registry.npmjs.org/qrcode-generator/-/qrcode-generator-2.0.4.tgz
	https://registry.npmjs.org/qs/-/qs-6.14.0.tgz
	https://registry.npmjs.org/quansync/-/quansync-1.0.0.tgz
	https://registry.npmjs.org/@quansync/fs/-/fs-1.0.0.tgz -> quansync-fs-1.0.0.tgz
	https://registry.npmjs.org/queue-microtask/-/queue-microtask-1.2.3.tgz
	https://registry.npmjs.org/quick-format-unescaped/-/quick-format-unescaped-4.0.4.tgz
	https://registry.npmjs.org/quick-lru/-/quick-lru-5.1.1.tgz
	https://registry.npmjs.org/quill-delta/-/quill-delta-5.1.0.tgz
	https://registry.npmjs.org/radix-ui/-/radix-ui-1.5.0.tgz
	https://registry.npmjs.org/@radix-ui/number/-/number-1.1.2.tgz -> radix-ui-number-1.1.2.tgz
	https://registry.npmjs.org/@radix-ui/primitive/-/primitive-1.1.4.tgz -> radix-ui-primitive-1.1.4.tgz
	https://registry.npmjs.org/@radix-ui/react-accessible-icon/-/react-accessible-icon-1.1.9.tgz -> radix-ui-react-accessible-icon-1.1.9.tgz
	https://registry.npmjs.org/@radix-ui/react-accordion/-/react-accordion-1.2.13.tgz -> radix-ui-react-accordion-1.2.13.tgz
	https://registry.npmjs.org/@radix-ui/react-alert-dialog/-/react-alert-dialog-1.1.16.tgz -> radix-ui-react-alert-dialog-1.1.16.tgz
	https://registry.npmjs.org/@radix-ui/react-arrow/-/react-arrow-1.1.9.tgz -> radix-ui-react-arrow-1.1.9.tgz
	https://registry.npmjs.org/@radix-ui/react-aspect-ratio/-/react-aspect-ratio-1.1.9.tgz -> radix-ui-react-aspect-ratio-1.1.9.tgz
	https://registry.npmjs.org/@radix-ui/react-avatar/-/react-avatar-1.1.12.tgz -> radix-ui-react-avatar-1.1.12.tgz
	https://registry.npmjs.org/@radix-ui/react-checkbox/-/react-checkbox-1.3.4.tgz -> radix-ui-react-checkbox-1.3.4.tgz
	https://registry.npmjs.org/@radix-ui/react-collapsible/-/react-collapsible-1.1.13.tgz -> radix-ui-react-collapsible-1.1.13.tgz
	https://registry.npmjs.org/@radix-ui/react-collection/-/react-collection-1.1.9.tgz -> radix-ui-react-collection-1.1.9.tgz
	https://registry.npmjs.org/@radix-ui/react-compose-refs/-/react-compose-refs-1.1.3.tgz -> radix-ui-react-compose-refs-1.1.3.tgz
	https://registry.npmjs.org/@radix-ui/react-context/-/react-context-1.1.4.tgz -> radix-ui-react-context-1.1.4.tgz
	https://registry.npmjs.org/@radix-ui/react-context-menu/-/react-context-menu-2.3.0.tgz -> radix-ui-react-context-menu-2.3.0.tgz
	https://registry.npmjs.org/@radix-ui/react-dialog/-/react-dialog-1.1.16.tgz -> radix-ui-react-dialog-1.1.16.tgz
	https://registry.npmjs.org/@radix-ui/react-direction/-/react-direction-1.1.2.tgz -> radix-ui-react-direction-1.1.2.tgz
	https://registry.npmjs.org/@radix-ui/react-dismissable-layer/-/react-dismissable-layer-1.1.12.tgz -> radix-ui-react-dismissable-layer-1.1.12.tgz
	https://registry.npmjs.org/@radix-ui/react-dropdown-menu/-/react-dropdown-menu-2.1.17.tgz -> radix-ui-react-dropdown-menu-2.1.17.tgz
	https://registry.npmjs.org/@radix-ui/react-focus-guards/-/react-focus-guards-1.1.4.tgz -> radix-ui-react-focus-guards-1.1.4.tgz
	https://registry.npmjs.org/@radix-ui/react-focus-scope/-/react-focus-scope-1.1.9.tgz -> radix-ui-react-focus-scope-1.1.9.tgz
	https://registry.npmjs.org/@radix-ui/react-form/-/react-form-0.1.9.tgz -> radix-ui-react-form-0.1.9.tgz
	https://registry.npmjs.org/@radix-ui/react-hover-card/-/react-hover-card-1.1.16.tgz -> radix-ui-react-hover-card-1.1.16.tgz
	https://registry.npmjs.org/@radix-ui/react-id/-/react-id-1.1.2.tgz -> radix-ui-react-id-1.1.2.tgz
	https://registry.npmjs.org/@radix-ui/react-label/-/react-label-2.1.9.tgz -> radix-ui-react-label-2.1.9.tgz
	https://registry.npmjs.org/@radix-ui/react-menu/-/react-menu-2.1.17.tgz -> radix-ui-react-menu-2.1.17.tgz
	https://registry.npmjs.org/@radix-ui/react-menubar/-/react-menubar-1.1.17.tgz -> radix-ui-react-menubar-1.1.17.tgz
	https://registry.npmjs.org/@radix-ui/react-navigation-menu/-/react-navigation-menu-1.2.15.tgz -> radix-ui-react-navigation-menu-1.2.15.tgz
	https://registry.npmjs.org/@radix-ui/react-one-time-password-field/-/react-one-time-password-field-0.1.9.tgz -> radix-ui-react-one-time-password-field-0.1.9.tgz
	https://registry.npmjs.org/@radix-ui/react-password-toggle-field/-/react-password-toggle-field-0.1.4.tgz -> radix-ui-react-password-toggle-field-0.1.4.tgz
	https://registry.npmjs.org/@radix-ui/react-popover/-/react-popover-1.1.16.tgz -> radix-ui-react-popover-1.1.16.tgz
	https://registry.npmjs.org/@radix-ui/react-popper/-/react-popper-1.3.0.tgz -> radix-ui-react-popper-1.3.0.tgz
	https://registry.npmjs.org/@radix-ui/react-portal/-/react-portal-1.1.11.tgz -> radix-ui-react-portal-1.1.11.tgz
	https://registry.npmjs.org/@radix-ui/react-presence/-/react-presence-1.1.6.tgz -> radix-ui-react-presence-1.1.6.tgz
	https://registry.npmjs.org/@radix-ui/react-primitive/-/react-primitive-2.1.5.tgz -> radix-ui-react-primitive-2.1.5.tgz
	https://registry.npmjs.org/@radix-ui/react-progress/-/react-progress-1.1.9.tgz -> radix-ui-react-progress-1.1.9.tgz
	https://registry.npmjs.org/@radix-ui/react-radio-group/-/react-radio-group-1.4.0.tgz -> radix-ui-react-radio-group-1.4.0.tgz
	https://registry.npmjs.org/@radix-ui/react-roving-focus/-/react-roving-focus-1.1.12.tgz -> radix-ui-react-roving-focus-1.1.12.tgz
	https://registry.npmjs.org/@radix-ui/react-scroll-area/-/react-scroll-area-1.2.11.tgz -> radix-ui-react-scroll-area-1.2.11.tgz
	https://registry.npmjs.org/@radix-ui/react-select/-/react-select-2.3.0.tgz -> radix-ui-react-select-2.3.0.tgz
	https://registry.npmjs.org/@radix-ui/react-separator/-/react-separator-1.1.9.tgz -> radix-ui-react-separator-1.1.9.tgz
	https://registry.npmjs.org/@radix-ui/react-slider/-/react-slider-1.4.0.tgz -> radix-ui-react-slider-1.4.0.tgz
	https://registry.npmjs.org/@radix-ui/react-slot/-/react-slot-1.2.5.tgz -> radix-ui-react-slot-1.2.5.tgz
	https://registry.npmjs.org/@radix-ui/react-switch/-/react-switch-1.3.0.tgz -> radix-ui-react-switch-1.3.0.tgz
	https://registry.npmjs.org/@radix-ui/react-tabs/-/react-tabs-1.1.14.tgz -> radix-ui-react-tabs-1.1.14.tgz
	https://registry.npmjs.org/@radix-ui/react-toast/-/react-toast-1.2.16.tgz -> radix-ui-react-toast-1.2.16.tgz
	https://registry.npmjs.org/@radix-ui/react-toggle/-/react-toggle-1.1.11.tgz -> radix-ui-react-toggle-1.1.11.tgz
	https://registry.npmjs.org/@radix-ui/react-toggle-group/-/react-toggle-group-1.1.12.tgz -> radix-ui-react-toggle-group-1.1.12.tgz
	https://registry.npmjs.org/@radix-ui/react-toolbar/-/react-toolbar-1.1.12.tgz -> radix-ui-react-toolbar-1.1.12.tgz
	https://registry.npmjs.org/@radix-ui/react-tooltip/-/react-tooltip-1.2.9.tgz -> radix-ui-react-tooltip-1.2.9.tgz
	https://registry.npmjs.org/@radix-ui/react-use-callback-ref/-/react-use-callback-ref-1.1.2.tgz -> radix-ui-react-use-callback-ref-1.1.2.tgz
	https://registry.npmjs.org/@radix-ui/react-use-controllable-state/-/react-use-controllable-state-1.2.3.tgz -> radix-ui-react-use-controllable-state-1.2.3.tgz
	https://registry.npmjs.org/@radix-ui/react-use-effect-event/-/react-use-effect-event-0.0.3.tgz -> radix-ui-react-use-effect-event-0.0.3.tgz
	https://registry.npmjs.org/@radix-ui/react-use-escape-keydown/-/react-use-escape-keydown-1.1.2.tgz -> radix-ui-react-use-escape-keydown-1.1.2.tgz
	https://registry.npmjs.org/@radix-ui/react-use-is-hydrated/-/react-use-is-hydrated-0.1.1.tgz -> radix-ui-react-use-is-hydrated-0.1.1.tgz
	https://registry.npmjs.org/@radix-ui/react-use-layout-effect/-/react-use-layout-effect-1.1.2.tgz -> radix-ui-react-use-layout-effect-1.1.2.tgz
	https://registry.npmjs.org/@radix-ui/react-use-previous/-/react-use-previous-1.1.2.tgz -> radix-ui-react-use-previous-1.1.2.tgz
	https://registry.npmjs.org/@radix-ui/react-use-rect/-/react-use-rect-1.1.2.tgz -> radix-ui-react-use-rect-1.1.2.tgz
	https://registry.npmjs.org/@radix-ui/react-use-size/-/react-use-size-1.1.2.tgz -> radix-ui-react-use-size-1.1.2.tgz
	https://registry.npmjs.org/@radix-ui/react-visually-hidden/-/react-visually-hidden-1.2.5.tgz -> radix-ui-react-visually-hidden-1.2.5.tgz
	https://registry.npmjs.org/@radix-ui/rect/-/rect-1.1.2.tgz -> radix-ui-rect-1.1.2.tgz
	https://registry.npmjs.org/railroad-diagrams/-/railroad-diagrams-1.0.0.tgz
	https://registry.npmjs.org/randexp/-/randexp-0.4.6.tgz
	https://registry.npmjs.org/randombytes/-/randombytes-2.1.0.tgz
	https://registry.npmjs.org/range-parser/-/range-parser-1.2.1.tgz
	https://registry.npmjs.org/raw-body/-/raw-body-2.4.1.tgz
	https://registry.npmjs.org/rc/-/rc-1.2.8.tgz
	https://registry.npmjs.org/react/-/react-19.2.4.tgz
	https://registry.npmjs.org/react-aria/-/react-aria-3.47.0.tgz
	https://registry.npmjs.org/@react-aria/autocomplete/-/autocomplete-3.0.0-rc.6.tgz -> react-aria-autocomplete-3.0.0-rc.6.tgz
	https://registry.npmjs.org/@react-aria/breadcrumbs/-/breadcrumbs-3.5.32.tgz -> react-aria-breadcrumbs-3.5.32.tgz
	https://registry.npmjs.org/@react-aria/button/-/button-3.14.5.tgz -> react-aria-button-3.14.5.tgz
	https://registry.npmjs.org/@react-aria/calendar/-/calendar-3.9.5.tgz -> react-aria-calendar-3.9.5.tgz
	https://registry.npmjs.org/@react-aria/checkbox/-/checkbox-3.16.5.tgz -> react-aria-checkbox-3.16.5.tgz
	https://registry.npmjs.org/@react-aria/collections/-/collections-3.0.3.tgz -> react-aria-collections-3.0.3.tgz
	https://registry.npmjs.org/@react-aria/color/-/color-3.1.5.tgz -> react-aria-color-3.1.5.tgz
	https://registry.npmjs.org/@react-aria/combobox/-/combobox-3.15.0.tgz -> react-aria-combobox-3.15.0.tgz
	https://registry.npmjs.org/react-aria-components/-/react-aria-components-1.16.0.tgz
	https://registry.npmjs.org/@react-aria/datepicker/-/datepicker-3.16.1.tgz -> react-aria-datepicker-3.16.1.tgz
	https://registry.npmjs.org/@react-aria/dialog/-/dialog-3.5.34.tgz -> react-aria-dialog-3.5.34.tgz
	https://registry.npmjs.org/@react-aria/disclosure/-/disclosure-3.1.3.tgz -> react-aria-disclosure-3.1.3.tgz
	https://registry.npmjs.org/@react-aria/dnd/-/dnd-3.11.6.tgz -> react-aria-dnd-3.11.6.tgz
	https://registry.npmjs.org/@react-aria/focus/-/focus-3.21.5.tgz -> react-aria-focus-3.21.5.tgz
	https://registry.npmjs.org/@react-aria/form/-/form-3.1.5.tgz -> react-aria-form-3.1.5.tgz
	https://registry.npmjs.org/@react-aria/grid/-/grid-3.14.8.tgz -> react-aria-grid-3.14.8.tgz
	https://registry.npmjs.org/@react-aria/gridlist/-/gridlist-3.14.4.tgz -> react-aria-gridlist-3.14.4.tgz
	https://registry.npmjs.org/@react-aria/i18n/-/i18n-3.12.16.tgz -> react-aria-i18n-3.12.16.tgz
	https://registry.npmjs.org/@react-aria/interactions/-/interactions-3.27.1.tgz -> react-aria-interactions-3.27.1.tgz
	https://registry.npmjs.org/@react-aria/label/-/label-3.7.25.tgz -> react-aria-label-3.7.25.tgz
	https://registry.npmjs.org/@react-aria/landmark/-/landmark-3.0.10.tgz -> react-aria-landmark-3.0.10.tgz
	https://registry.npmjs.org/@react-aria/link/-/link-3.8.9.tgz -> react-aria-link-3.8.9.tgz
	https://registry.npmjs.org/@react-aria/listbox/-/listbox-3.15.3.tgz -> react-aria-listbox-3.15.3.tgz
	https://registry.npmjs.org/@react-aria/live-announcer/-/live-announcer-3.4.4.tgz -> react-aria-live-announcer-3.4.4.tgz
	https://registry.npmjs.org/@react-aria/menu/-/menu-3.21.0.tgz -> react-aria-menu-3.21.0.tgz
	https://registry.npmjs.org/@react-aria/meter/-/meter-3.4.30.tgz -> react-aria-meter-3.4.30.tgz
	https://registry.npmjs.org/@react-aria/numberfield/-/numberfield-3.12.5.tgz -> react-aria-numberfield-3.12.5.tgz
	https://registry.npmjs.org/@react-aria/overlays/-/overlays-3.31.2.tgz -> react-aria-overlays-3.31.2.tgz
	https://registry.npmjs.org/@react-aria/progress/-/progress-3.4.30.tgz -> react-aria-progress-3.4.30.tgz
	https://registry.npmjs.org/@react-aria/radio/-/radio-3.12.5.tgz -> react-aria-radio-3.12.5.tgz
	https://registry.npmjs.org/@react-aria/searchfield/-/searchfield-3.8.12.tgz -> react-aria-searchfield-3.8.12.tgz
	https://registry.npmjs.org/@react-aria/select/-/select-3.17.3.tgz -> react-aria-select-3.17.3.tgz
	https://registry.npmjs.org/@react-aria/selection/-/selection-3.27.2.tgz -> react-aria-selection-3.27.2.tgz
	https://registry.npmjs.org/@react-aria/separator/-/separator-3.4.16.tgz -> react-aria-separator-3.4.16.tgz
	https://registry.npmjs.org/@react-aria/slider/-/slider-3.8.5.tgz -> react-aria-slider-3.8.5.tgz
	https://registry.npmjs.org/@react-aria/spinbutton/-/spinbutton-3.7.2.tgz -> react-aria-spinbutton-3.7.2.tgz
	https://registry.npmjs.org/@react-aria/ssr/-/ssr-3.9.10.tgz -> react-aria-ssr-3.9.10.tgz
	https://registry.npmjs.org/@react-aria/switch/-/switch-3.7.11.tgz -> react-aria-switch-3.7.11.tgz
	https://registry.npmjs.org/@react-aria/table/-/table-3.17.11.tgz -> react-aria-table-3.17.11.tgz
	https://registry.npmjs.org/@react-aria/tabs/-/tabs-3.11.1.tgz -> react-aria-tabs-3.11.1.tgz
	https://registry.npmjs.org/@react-aria/tag/-/tag-3.8.1.tgz -> react-aria-tag-3.8.1.tgz
	https://registry.npmjs.org/@react-aria/textfield/-/textfield-3.18.5.tgz -> react-aria-textfield-3.18.5.tgz
	https://registry.npmjs.org/@react-aria/toast/-/toast-3.0.11.tgz -> react-aria-toast-3.0.11.tgz
	https://registry.npmjs.org/@react-aria/toggle/-/toggle-3.12.5.tgz -> react-aria-toggle-3.12.5.tgz
	https://registry.npmjs.org/@react-aria/toolbar/-/toolbar-3.0.0-beta.24.tgz -> react-aria-toolbar-3.0.0-beta.24.tgz
	https://registry.npmjs.org/@react-aria/tooltip/-/tooltip-3.9.2.tgz -> react-aria-tooltip-3.9.2.tgz
	https://registry.npmjs.org/@react-aria/tree/-/tree-3.1.7.tgz -> react-aria-tree-3.1.7.tgz
	https://registry.npmjs.org/@react-aria/utils/-/utils-3.33.1.tgz -> react-aria-utils-3.33.1.tgz
	https://registry.npmjs.org/@react-aria/virtualizer/-/virtualizer-4.1.13.tgz -> react-aria-virtualizer-4.1.13.tgz
	https://registry.npmjs.org/@react-aria/visually-hidden/-/visually-hidden-3.8.31.tgz -> react-aria-visually-hidden-3.8.31.tgz
	https://registry.npmjs.org/react-blurhash/-/react-blurhash-0.3.0.tgz
	https://registry.npmjs.org/react-devtools/-/react-devtools-7.0.1.tgz
	https://registry.npmjs.org/react-devtools-core/-/react-devtools-core-7.0.1.tgz
	https://registry.npmjs.org/react-docgen/-/react-docgen-7.1.1.tgz
	https://registry.npmjs.org/react-docgen-typescript/-/react-docgen-typescript-2.2.2.tgz
	https://registry.npmjs.org/react-dom/-/react-dom-19.2.4.tgz
	https://registry.npmjs.org/react-dropzone/-/react-dropzone-14.2.3.tgz
	https://registry.npmjs.org/react-fast-compare/-/react-fast-compare-3.2.2.tgz
	https://registry.npmjs.org/react-intl/-/react-intl-10.1.0.tgz
	https://registry.npmjs.org/react-is/-/react-is-16.13.1.tgz
	https://registry.npmjs.org/react-is/-/react-is-17.0.2.tgz
	https://registry.npmjs.org/react-is/-/react-is-18.3.1.tgz
	https://registry.npmjs.org/react-lifecycles-compat/-/react-lifecycles-compat-3.0.4.tgz
	https://registry.npmjs.org/react-popper/-/react-popper-2.3.0.tgz
	https://registry.npmjs.org/react-redux/-/react-redux-9.2.0.tgz
	https://registry.npmjs.org/react-remove-scroll/-/react-remove-scroll-2.7.2.tgz
	https://registry.npmjs.org/react-remove-scroll-bar/-/react-remove-scroll-bar-2.3.8.tgz
	https://registry.npmjs.org/react-router/-/react-router-6.10.0.tgz
	https://registry.npmjs.org/react-router-dom/-/react-router-dom-6.10.0.tgz
	https://registry.npmjs.org/react-sortablejs/-/react-sortablejs-6.1.4.tgz
	https://registry.npmjs.org/@react-spring/animated/-/animated-10.0.3.tgz -> react-spring-animated-10.0.3.tgz
	https://registry.npmjs.org/@react-spring/core/-/core-10.0.3.tgz -> react-spring-core-10.0.3.tgz
	https://registry.npmjs.org/@react-spring/rafz/-/rafz-10.0.3.tgz -> react-spring-rafz-10.0.3.tgz
	https://registry.npmjs.org/@react-spring/shared/-/shared-10.0.3.tgz -> react-spring-shared-10.0.3.tgz
	https://registry.npmjs.org/@react-spring/types/-/types-10.0.3.tgz -> react-spring-types-10.0.3.tgz
	https://registry.npmjs.org/@react-spring/web/-/web-10.0.3.tgz -> react-spring-web-10.0.3.tgz
	https://registry.npmjs.org/react-stately/-/react-stately-3.45.0.tgz
	https://registry.npmjs.org/@react-stately/autocomplete/-/autocomplete-3.0.0-beta.4.tgz -> react-stately-autocomplete-3.0.0-beta.4.tgz
	https://registry.npmjs.org/@react-stately/calendar/-/calendar-3.9.3.tgz -> react-stately-calendar-3.9.3.tgz
	https://registry.npmjs.org/@react-stately/checkbox/-/checkbox-3.7.5.tgz -> react-stately-checkbox-3.7.5.tgz
	https://registry.npmjs.org/@react-stately/collections/-/collections-3.12.10.tgz -> react-stately-collections-3.12.10.tgz
	https://registry.npmjs.org/@react-stately/color/-/color-3.9.5.tgz -> react-stately-color-3.9.5.tgz
	https://registry.npmjs.org/@react-stately/combobox/-/combobox-3.13.0.tgz -> react-stately-combobox-3.13.0.tgz
	https://registry.npmjs.org/@react-stately/data/-/data-3.15.2.tgz -> react-stately-data-3.15.2.tgz
	https://registry.npmjs.org/@react-stately/datepicker/-/datepicker-3.16.1.tgz -> react-stately-datepicker-3.16.1.tgz
	https://registry.npmjs.org/@react-stately/disclosure/-/disclosure-3.0.11.tgz -> react-stately-disclosure-3.0.11.tgz
	https://registry.npmjs.org/@react-stately/dnd/-/dnd-3.7.4.tgz -> react-stately-dnd-3.7.4.tgz
	https://registry.npmjs.org/@react-stately/flags/-/flags-3.1.2.tgz -> react-stately-flags-3.1.2.tgz
	https://registry.npmjs.org/@react-stately/form/-/form-3.2.4.tgz -> react-stately-form-3.2.4.tgz
	https://registry.npmjs.org/@react-stately/grid/-/grid-3.11.9.tgz -> react-stately-grid-3.11.9.tgz
	https://registry.npmjs.org/@react-stately/layout/-/layout-4.6.0.tgz -> react-stately-layout-4.6.0.tgz
	https://registry.npmjs.org/@react-stately/list/-/list-3.13.4.tgz -> react-stately-list-3.13.4.tgz
	https://registry.npmjs.org/@react-stately/menu/-/menu-3.9.11.tgz -> react-stately-menu-3.9.11.tgz
	https://registry.npmjs.org/@react-stately/numberfield/-/numberfield-3.11.0.tgz -> react-stately-numberfield-3.11.0.tgz
	https://registry.npmjs.org/@react-stately/overlays/-/overlays-3.6.23.tgz -> react-stately-overlays-3.6.23.tgz
	https://registry.npmjs.org/@react-stately/radio/-/radio-3.11.5.tgz -> react-stately-radio-3.11.5.tgz
	https://registry.npmjs.org/@react-stately/searchfield/-/searchfield-3.5.19.tgz -> react-stately-searchfield-3.5.19.tgz
	https://registry.npmjs.org/@react-stately/select/-/select-3.9.2.tgz -> react-stately-select-3.9.2.tgz
	https://registry.npmjs.org/@react-stately/selection/-/selection-3.20.9.tgz -> react-stately-selection-3.20.9.tgz
	https://registry.npmjs.org/@react-stately/slider/-/slider-3.7.5.tgz -> react-stately-slider-3.7.5.tgz
	https://registry.npmjs.org/@react-stately/table/-/table-3.15.4.tgz -> react-stately-table-3.15.4.tgz
	https://registry.npmjs.org/@react-stately/tabs/-/tabs-3.8.9.tgz -> react-stately-tabs-3.8.9.tgz
	https://registry.npmjs.org/@react-stately/toast/-/toast-3.1.3.tgz -> react-stately-toast-3.1.3.tgz
	https://registry.npmjs.org/@react-stately/toggle/-/toggle-3.9.5.tgz -> react-stately-toggle-3.9.5.tgz
	https://registry.npmjs.org/@react-stately/tooltip/-/tooltip-3.5.11.tgz -> react-stately-tooltip-3.5.11.tgz
	https://registry.npmjs.org/@react-stately/tree/-/tree-3.9.6.tgz -> react-stately-tree-3.9.6.tgz
	https://registry.npmjs.org/@react-stately/utils/-/utils-3.11.0.tgz -> react-stately-utils-3.11.0.tgz
	https://registry.npmjs.org/@react-stately/virtualizer/-/virtualizer-4.4.6.tgz -> react-stately-virtualizer-4.4.6.tgz
	https://registry.npmjs.org/react-style-singleton/-/react-style-singleton-2.2.3.tgz
	https://registry.npmjs.org/@react-types/autocomplete/-/autocomplete-3.0.0-alpha.38.tgz -> react-types-autocomplete-3.0.0-alpha.38.tgz
	https://registry.npmjs.org/@react-types/breadcrumbs/-/breadcrumbs-3.7.19.tgz -> react-types-breadcrumbs-3.7.19.tgz
	https://registry.npmjs.org/@react-types/button/-/button-3.15.1.tgz -> react-types-button-3.15.1.tgz
	https://registry.npmjs.org/@react-types/calendar/-/calendar-3.8.3.tgz -> react-types-calendar-3.8.3.tgz
	https://registry.npmjs.org/@react-types/checkbox/-/checkbox-3.10.4.tgz -> react-types-checkbox-3.10.4.tgz
	https://registry.npmjs.org/@react-types/color/-/color-3.1.4.tgz -> react-types-color-3.1.4.tgz
	https://registry.npmjs.org/@react-types/combobox/-/combobox-3.14.0.tgz -> react-types-combobox-3.14.0.tgz
	https://registry.npmjs.org/@react-types/datepicker/-/datepicker-3.13.5.tgz -> react-types-datepicker-3.13.5.tgz
	https://registry.npmjs.org/@react-types/dialog/-/dialog-3.5.24.tgz -> react-types-dialog-3.5.24.tgz
	https://registry.npmjs.org/@react-types/form/-/form-3.7.18.tgz -> react-types-form-3.7.18.tgz
	https://registry.npmjs.org/@react-types/grid/-/grid-3.3.8.tgz -> react-types-grid-3.3.8.tgz
	https://registry.npmjs.org/@react-types/link/-/link-3.6.7.tgz -> react-types-link-3.6.7.tgz
	https://registry.npmjs.org/@react-types/listbox/-/listbox-3.7.6.tgz -> react-types-listbox-3.7.6.tgz
	https://registry.npmjs.org/@react-types/menu/-/menu-3.10.7.tgz -> react-types-menu-3.10.7.tgz
	https://registry.npmjs.org/@react-types/meter/-/meter-3.4.15.tgz -> react-types-meter-3.4.15.tgz
	https://registry.npmjs.org/@react-types/numberfield/-/numberfield-3.8.18.tgz -> react-types-numberfield-3.8.18.tgz
	https://registry.npmjs.org/@react-types/overlays/-/overlays-3.9.4.tgz -> react-types-overlays-3.9.4.tgz
	https://registry.npmjs.org/@react-types/progress/-/progress-3.5.18.tgz -> react-types-progress-3.5.18.tgz
	https://registry.npmjs.org/@react-types/radio/-/radio-3.9.4.tgz -> react-types-radio-3.9.4.tgz
	https://registry.npmjs.org/@react-types/searchfield/-/searchfield-3.6.8.tgz -> react-types-searchfield-3.6.8.tgz
	https://registry.npmjs.org/@react-types/select/-/select-3.12.2.tgz -> react-types-select-3.12.2.tgz
	https://registry.npmjs.org/@react-types/shared/-/shared-3.33.1.tgz -> react-types-shared-3.33.1.tgz
	https://registry.npmjs.org/@react-types/slider/-/slider-3.8.4.tgz -> react-types-slider-3.8.4.tgz
	https://registry.npmjs.org/@react-types/switch/-/switch-3.5.17.tgz -> react-types-switch-3.5.17.tgz
	https://registry.npmjs.org/@react-types/table/-/table-3.13.6.tgz -> react-types-table-3.13.6.tgz
	https://registry.npmjs.org/@react-types/tabs/-/tabs-3.3.22.tgz -> react-types-tabs-3.3.22.tgz
	https://registry.npmjs.org/@react-types/textfield/-/textfield-3.12.8.tgz -> react-types-textfield-3.12.8.tgz
	https://registry.npmjs.org/@react-types/tooltip/-/tooltip-3.5.2.tgz -> react-types-tooltip-3.5.2.tgz
	https://registry.npmjs.org/react-virtualized/-/react-virtualized-9.22.6.tgz
	https://registry.npmjs.org/read-binary-file-arch/-/read-binary-file-arch-1.0.6.tgz
	https://registry.npmjs.org/read-last-lines/-/read-last-lines-1.8.0.tgz
	https://registry.npmjs.org/read-package-json-fast/-/read-package-json-fast-4.0.0.tgz
	https://registry.npmjs.org/readable-stream/-/readable-stream-2.3.8.tgz
	https://registry.npmjs.org/readable-stream/-/readable-stream-3.6.2.tgz
	https://registry.npmjs.org/readable-stream/-/readable-stream-4.7.0.tgz
	https://registry.npmjs.org/readdirp/-/readdirp-3.6.0.tgz
	https://registry.npmjs.org/readdirp/-/readdirp-4.1.2.tgz
	https://registry.npmjs.org/readdirp/-/readdirp-5.0.0.tgz
	https://registry.npmjs.org/readline-sync/-/readline-sync-1.4.10.tgz
	https://registry.npmjs.org/real-require/-/real-require-0.2.0.tgz
	https://registry.npmjs.org/recast/-/recast-0.23.11.tgz
	https://registry.npmjs.org/redent/-/redent-3.0.0.tgz
	https://registry.npmjs.org/@redis/client/-/client-1.6.1.tgz -> redis-client-1.6.1.tgz
	https://registry.npmjs.org/redis-errors/-/redis-errors-1.2.0.tgz
	https://registry.npmjs.org/redis-parser/-/redis-parser-3.0.0.tgz
	https://registry.npmjs.org/redux/-/redux-5.0.1.tgz
	https://registry.npmjs.org/redux-logger/-/redux-logger-3.0.6.tgz
	https://registry.npmjs.org/redux-promise-middleware/-/redux-promise-middleware-6.2.0.tgz
	https://registry.npmjs.org/redux-thunk/-/redux-thunk-3.1.0.tgz
	https://registry.npmjs.org/@reduxjs/toolkit/-/toolkit-2.12.0.tgz -> reduxjs-toolkit-2.12.0.tgz
	https://registry.npmjs.org/reflect.getprototypeof/-/reflect.getprototypeof-1.0.10.tgz
	https://registry.npmjs.org/regenerator-runtime/-/regenerator-runtime-0.13.11.tgz
	https://registry.npmjs.org/regexp.prototype.flags/-/regexp.prototype.flags-1.5.4.tgz
	https://registry.npmjs.org/registry-auth-token/-/registry-auth-token-3.4.0.tgz
	https://registry.npmjs.org/registry-url/-/registry-url-3.1.0.tgz
	https://registry.npmjs.org/relateurl/-/relateurl-0.2.7.tgz
	https://registry.npmjs.org/release-zalgo/-/release-zalgo-1.0.0.tgz
	https://registry.npmjs.org/@remix-run/router/-/router-1.5.0.tgz -> remix-run-router-1.5.0.tgz
	https://registry.npmjs.org/remove-trailing-separator/-/remove-trailing-separator-1.1.0.tgz
	https://registry.npmjs.org/renderkid/-/renderkid-3.0.0.tgz
	https://registry.npmjs.org/require-directory/-/require-directory-2.1.1.tgz
	https://registry.npmjs.org/require-from-string/-/require-from-string-2.0.2.tgz
	https://registry.npmjs.org/require-main-filename/-/require-main-filename-2.0.0.tgz
	https://registry.npmjs.org/require-package-name/-/require-package-name-2.0.1.tgz
	https://registry.npmjs.org/requires-port/-/requires-port-1.0.0.tgz
	https://registry.npmjs.org/resedit/-/resedit-1.7.2.tgz
	https://registry.npmjs.org/reselect/-/reselect-4.1.8.tgz
	https://registry.npmjs.org/reselect/-/reselect-5.1.1.tgz
	https://registry.npmjs.org/resolve/-/resolve-1.22.11.tgz
	https://registry.npmjs.org/resolve/-/resolve-2.0.0-next.7.tgz
	https://registry.npmjs.org/resolve-alpn/-/resolve-alpn-1.2.1.tgz
	https://registry.npmjs.org/resolve-cwd/-/resolve-cwd-3.0.0.tgz
	https://registry.npmjs.org/resolve-dir/-/resolve-dir-0.1.1.tgz
	https://registry.npmjs.org/resolve-from/-/resolve-from-4.0.0.tgz
	https://registry.npmjs.org/resolve-from/-/resolve-from-5.0.0.tgz
	https://registry.npmjs.org/resolve-pkg-maps/-/resolve-pkg-maps-1.0.0.tgz
	https://registry.npmjs.org/resolve.exports/-/resolve.exports-2.0.3.tgz
	https://registry.npmjs.org/responselike/-/responselike-2.0.1.tgz
	https://registry.npmjs.org/responselike/-/responselike-4.0.2.tgz
	https://registry.npmjs.org/restore-cursor/-/restore-cursor-3.1.0.tgz
	https://registry.npmjs.org/ret/-/ret-0.1.15.tgz
	https://registry.npmjs.org/retry/-/retry-0.12.0.tgz
	https://registry.npmjs.org/reusify/-/reusify-1.1.0.tgz
	https://registry.npmjs.org/rimraf/-/rimraf-2.6.3.tgz
	https://registry.npmjs.org/rimraf/-/rimraf-3.0.2.tgz
	https://registry.npmjs.org/roarr/-/roarr-2.15.4.tgz
	https://registry.npmjs.org/rolldown/-/rolldown-1.0.1.tgz
	https://registry.npmjs.org/rolldown/-/rolldown-1.0.3.tgz
	https://registry.npmjs.org/rolldown/-/rolldown-1.1.4.tgz
	https://registry.npmjs.org/@rolldown/binding-android-arm64/-/binding-android-arm64-1.0.1.tgz -> rolldown-binding-android-arm64-1.0.1.tgz
	https://registry.npmjs.org/@rolldown/binding-android-arm64/-/binding-android-arm64-1.0.3.tgz -> rolldown-binding-android-arm64-1.0.3.tgz
	https://registry.npmjs.org/@rolldown/binding-android-arm64/-/binding-android-arm64-1.1.4.tgz -> rolldown-binding-android-arm64-1.1.4.tgz
	https://registry.npmjs.org/@rolldown/binding-darwin-arm64/-/binding-darwin-arm64-1.0.1.tgz -> rolldown-binding-darwin-arm64-1.0.1.tgz
	https://registry.npmjs.org/@rolldown/binding-darwin-arm64/-/binding-darwin-arm64-1.0.3.tgz -> rolldown-binding-darwin-arm64-1.0.3.tgz
	https://registry.npmjs.org/@rolldown/binding-darwin-arm64/-/binding-darwin-arm64-1.1.4.tgz -> rolldown-binding-darwin-arm64-1.1.4.tgz
	https://registry.npmjs.org/@rolldown/binding-darwin-x64/-/binding-darwin-x64-1.0.1.tgz -> rolldown-binding-darwin-x64-1.0.1.tgz
	https://registry.npmjs.org/@rolldown/binding-darwin-x64/-/binding-darwin-x64-1.0.3.tgz -> rolldown-binding-darwin-x64-1.0.3.tgz
	https://registry.npmjs.org/@rolldown/binding-darwin-x64/-/binding-darwin-x64-1.1.4.tgz -> rolldown-binding-darwin-x64-1.1.4.tgz
	https://registry.npmjs.org/@rolldown/binding-freebsd-x64/-/binding-freebsd-x64-1.0.1.tgz -> rolldown-binding-freebsd-x64-1.0.1.tgz
	https://registry.npmjs.org/@rolldown/binding-freebsd-x64/-/binding-freebsd-x64-1.0.3.tgz -> rolldown-binding-freebsd-x64-1.0.3.tgz
	https://registry.npmjs.org/@rolldown/binding-freebsd-x64/-/binding-freebsd-x64-1.1.4.tgz -> rolldown-binding-freebsd-x64-1.1.4.tgz
	https://registry.npmjs.org/@rolldown/binding-linux-arm-gnueabihf/-/binding-linux-arm-gnueabihf-1.0.1.tgz -> rolldown-binding-linux-arm-gnueabihf-1.0.1.tgz
	https://registry.npmjs.org/@rolldown/binding-linux-arm-gnueabihf/-/binding-linux-arm-gnueabihf-1.0.3.tgz -> rolldown-binding-linux-arm-gnueabihf-1.0.3.tgz
	https://registry.npmjs.org/@rolldown/binding-linux-arm-gnueabihf/-/binding-linux-arm-gnueabihf-1.1.4.tgz -> rolldown-binding-linux-arm-gnueabihf-1.1.4.tgz
	https://registry.npmjs.org/@rolldown/binding-linux-arm64-gnu/-/binding-linux-arm64-gnu-1.0.1.tgz -> rolldown-binding-linux-arm64-gnu-1.0.1.tgz
	https://registry.npmjs.org/@rolldown/binding-linux-arm64-gnu/-/binding-linux-arm64-gnu-1.0.3.tgz -> rolldown-binding-linux-arm64-gnu-1.0.3.tgz
	https://registry.npmjs.org/@rolldown/binding-linux-arm64-gnu/-/binding-linux-arm64-gnu-1.1.4.tgz -> rolldown-binding-linux-arm64-gnu-1.1.4.tgz
	https://registry.npmjs.org/@rolldown/binding-linux-arm64-musl/-/binding-linux-arm64-musl-1.0.1.tgz -> rolldown-binding-linux-arm64-musl-1.0.1.tgz
	https://registry.npmjs.org/@rolldown/binding-linux-arm64-musl/-/binding-linux-arm64-musl-1.0.3.tgz -> rolldown-binding-linux-arm64-musl-1.0.3.tgz
	https://registry.npmjs.org/@rolldown/binding-linux-arm64-musl/-/binding-linux-arm64-musl-1.1.4.tgz -> rolldown-binding-linux-arm64-musl-1.1.4.tgz
	https://registry.npmjs.org/@rolldown/binding-linux-ppc64-gnu/-/binding-linux-ppc64-gnu-1.0.1.tgz -> rolldown-binding-linux-ppc64-gnu-1.0.1.tgz
	https://registry.npmjs.org/@rolldown/binding-linux-ppc64-gnu/-/binding-linux-ppc64-gnu-1.0.3.tgz -> rolldown-binding-linux-ppc64-gnu-1.0.3.tgz
	https://registry.npmjs.org/@rolldown/binding-linux-ppc64-gnu/-/binding-linux-ppc64-gnu-1.1.4.tgz -> rolldown-binding-linux-ppc64-gnu-1.1.4.tgz
	https://registry.npmjs.org/@rolldown/binding-linux-s390x-gnu/-/binding-linux-s390x-gnu-1.0.1.tgz -> rolldown-binding-linux-s390x-gnu-1.0.1.tgz
	https://registry.npmjs.org/@rolldown/binding-linux-s390x-gnu/-/binding-linux-s390x-gnu-1.0.3.tgz -> rolldown-binding-linux-s390x-gnu-1.0.3.tgz
	https://registry.npmjs.org/@rolldown/binding-linux-s390x-gnu/-/binding-linux-s390x-gnu-1.1.4.tgz -> rolldown-binding-linux-s390x-gnu-1.1.4.tgz
	https://registry.npmjs.org/@rolldown/binding-linux-x64-gnu/-/binding-linux-x64-gnu-1.0.1.tgz -> rolldown-binding-linux-x64-gnu-1.0.1.tgz
	https://registry.npmjs.org/@rolldown/binding-linux-x64-gnu/-/binding-linux-x64-gnu-1.0.3.tgz -> rolldown-binding-linux-x64-gnu-1.0.3.tgz
	https://registry.npmjs.org/@rolldown/binding-linux-x64-gnu/-/binding-linux-x64-gnu-1.1.4.tgz -> rolldown-binding-linux-x64-gnu-1.1.4.tgz
	https://registry.npmjs.org/@rolldown/binding-linux-x64-musl/-/binding-linux-x64-musl-1.0.1.tgz -> rolldown-binding-linux-x64-musl-1.0.1.tgz
	https://registry.npmjs.org/@rolldown/binding-linux-x64-musl/-/binding-linux-x64-musl-1.0.3.tgz -> rolldown-binding-linux-x64-musl-1.0.3.tgz
	https://registry.npmjs.org/@rolldown/binding-linux-x64-musl/-/binding-linux-x64-musl-1.1.4.tgz -> rolldown-binding-linux-x64-musl-1.1.4.tgz
	https://registry.npmjs.org/@rolldown/binding-openharmony-arm64/-/binding-openharmony-arm64-1.0.1.tgz -> rolldown-binding-openharmony-arm64-1.0.1.tgz
	https://registry.npmjs.org/@rolldown/binding-openharmony-arm64/-/binding-openharmony-arm64-1.0.3.tgz -> rolldown-binding-openharmony-arm64-1.0.3.tgz
	https://registry.npmjs.org/@rolldown/binding-openharmony-arm64/-/binding-openharmony-arm64-1.1.4.tgz -> rolldown-binding-openharmony-arm64-1.1.4.tgz
	https://registry.npmjs.org/@rolldown/binding-wasm32-wasi/-/binding-wasm32-wasi-1.0.1.tgz -> rolldown-binding-wasm32-wasi-1.0.1.tgz
	https://registry.npmjs.org/@rolldown/binding-wasm32-wasi/-/binding-wasm32-wasi-1.0.3.tgz -> rolldown-binding-wasm32-wasi-1.0.3.tgz
	https://registry.npmjs.org/@rolldown/binding-wasm32-wasi/-/binding-wasm32-wasi-1.1.4.tgz -> rolldown-binding-wasm32-wasi-1.1.4.tgz
	https://registry.npmjs.org/@rolldown/binding-win32-arm64-msvc/-/binding-win32-arm64-msvc-1.0.1.tgz -> rolldown-binding-win32-arm64-msvc-1.0.1.tgz
	https://registry.npmjs.org/@rolldown/binding-win32-arm64-msvc/-/binding-win32-arm64-msvc-1.0.3.tgz -> rolldown-binding-win32-arm64-msvc-1.0.3.tgz
	https://registry.npmjs.org/@rolldown/binding-win32-arm64-msvc/-/binding-win32-arm64-msvc-1.1.4.tgz -> rolldown-binding-win32-arm64-msvc-1.1.4.tgz
	https://registry.npmjs.org/@rolldown/binding-win32-x64-msvc/-/binding-win32-x64-msvc-1.0.1.tgz -> rolldown-binding-win32-x64-msvc-1.0.1.tgz
	https://registry.npmjs.org/@rolldown/binding-win32-x64-msvc/-/binding-win32-x64-msvc-1.0.3.tgz -> rolldown-binding-win32-x64-msvc-1.0.3.tgz
	https://registry.npmjs.org/@rolldown/binding-win32-x64-msvc/-/binding-win32-x64-msvc-1.1.4.tgz -> rolldown-binding-win32-x64-msvc-1.1.4.tgz
	https://registry.npmjs.org/rolldown-plugin-dts/-/rolldown-plugin-dts-0.26.0.tgz
	https://registry.npmjs.org/@rolldown/pluginutils/-/pluginutils-1.0.1.tgz -> rolldown-pluginutils-1.0.1.tgz
	https://registry.npmjs.org/@rtsao/scc/-/scc-1.1.0.tgz -> rtsao-scc-1.1.0.tgz
	https://registry.npmjs.org/run-parallel/-/run-parallel-1.2.0.tgz
	https://registry.npmjs.org/rxjs/-/rxjs-6.6.7.tgz
	https://registry.npmjs.org/rxjs/-/rxjs-7.8.2.tgz
	https://registry.npmjs.org/sade/-/sade-1.8.1.tgz
	https://registry.npmjs.org/safe-array-concat/-/safe-array-concat-1.1.4.tgz
	https://registry.npmjs.org/safe-buffer/-/safe-buffer-5.1.2.tgz
	https://registry.npmjs.org/safe-buffer/-/safe-buffer-5.2.1.tgz
	https://registry.npmjs.org/safe-push-apply/-/safe-push-apply-1.0.0.tgz
	https://registry.npmjs.org/safe-regex-test/-/safe-regex-test-1.1.0.tgz
	https://registry.npmjs.org/safe-stable-stringify/-/safe-stable-stringify-2.5.0.tgz
	https://registry.npmjs.org/safer-buffer/-/safer-buffer-2.1.2.tgz
	https://registry.npmjs.org/sanitize-filename/-/sanitize-filename-1.6.3.tgz
	https://registry.npmjs.org/sass/-/sass-1.101.0.tgz
	https://registry.npmjs.org/sass/-/sass-1.99.0.tgz
	https://registry.npmjs.org/sass-loader/-/sass-loader-16.0.8.tgz
	https://registry.npmjs.org/sax/-/sax-1.6.0.tgz
	https://registry.npmjs.org/scheduler/-/scheduler-0.27.0.tgz
	https://registry.npmjs.org/schema-utils/-/schema-utils-3.3.0.tgz
	https://registry.npmjs.org/schema-utils/-/schema-utils-4.3.0.tgz
	https://registry.npmjs.org/@sec-ant/readable-stream/-/readable-stream-0.4.1.tgz -> sec-ant-readable-stream-0.4.1.tgz
	https://registry.npmjs.org/secure-compare/-/secure-compare-3.0.1.tgz
	https://registry.npmjs.org/semver/-/semver-5.7.2.tgz
	https://registry.npmjs.org/semver/-/semver-6.3.1.tgz
	https://registry.npmjs.org/semver/-/semver-7.7.4.tgz
	https://registry.npmjs.org/semver/-/semver-7.8.5.tgz
	https://registry.npmjs.org/semver-compare/-/semver-compare-1.0.0.tgz
	https://registry.npmjs.org/semver-diff/-/semver-diff-2.1.0.tgz
	https://registry.npmjs.org/serialize-error/-/serialize-error-7.0.1.tgz
	https://registry.npmjs.org/serialize-javascript/-/serialize-javascript-6.0.2.tgz
	https://registry.npmjs.org/set-blocking/-/set-blocking-2.0.0.tgz
	https://registry.npmjs.org/set-function-length/-/set-function-length-1.2.2.tgz
	https://registry.npmjs.org/set-function-name/-/set-function-name-2.0.2.tgz
	https://registry.npmjs.org/set-proto/-/set-proto-1.0.0.tgz
	https://registry.npmjs.org/setprototypeof/-/setprototypeof-1.1.1.tgz
	https://registry.npmjs.org/shebang-command/-/shebang-command-1.2.0.tgz
	https://registry.npmjs.org/shebang-command/-/shebang-command-2.0.0.tgz
	https://registry.npmjs.org/shebang-regex/-/shebang-regex-1.0.0.tgz
	https://registry.npmjs.org/shebang-regex/-/shebang-regex-3.0.0.tgz
	https://registry.npmjs.org/shell-quote/-/shell-quote-1.8.4.tgz
	https://registry.npmjs.org/side-channel/-/side-channel-1.1.0.tgz
	https://registry.npmjs.org/side-channel-list/-/side-channel-list-1.0.0.tgz
	https://registry.npmjs.org/side-channel-map/-/side-channel-map-1.0.1.tgz
	https://registry.npmjs.org/side-channel-weakmap/-/side-channel-weakmap-1.0.2.tgz
	https://registry.npmjs.org/@sideway/address/-/address-4.1.5.tgz -> sideway-address-4.1.5.tgz
	https://registry.npmjs.org/@sideway/formula/-/formula-3.0.1.tgz -> sideway-formula-3.0.1.tgz
	https://registry.npmjs.org/@sideway/pinpoint/-/pinpoint-2.0.0.tgz -> sideway-pinpoint-2.0.0.tgz
	https://registry.npmjs.org/signal-exit/-/signal-exit-3.0.7.tgz
	https://registry.npmjs.org/signal-exit/-/signal-exit-4.1.0.tgz
	https://registry.npmjs.org/@signalapp/libsignal-client/-/libsignal-client-0.92.2.tgz -> signalapp-libsignal-client-0.92.2.tgz
	https://registry.npmjs.org/@signalapp/libsignal-client/-/libsignal-client-0.97.3.tgz -> signalapp-libsignal-client-0.97.3.tgz
	https://registry.npmjs.org/@signalapp/minimask/-/minimask-1.0.1.tgz -> signalapp-minimask-1.0.1.tgz
	https://registry.npmjs.org/@signalapp/mock-server/-/mock-server-24.0.3.tgz -> signalapp-mock-server-24.0.3.tgz
	https://registry.npmjs.org/@signalapp/parchment-cjs/-/parchment-cjs-3.0.1.tgz -> signalapp-parchment-cjs-3.0.1.tgz
	https://registry.npmjs.org/@signalapp/quill-cjs/-/quill-cjs-2.1.2.tgz -> signalapp-quill-cjs-2.1.2.tgz
	https://registry.npmjs.org/@signalapp/ringrtc/-/ringrtc-2.69.7.tgz -> signalapp-ringrtc-2.69.7.tgz
	https://registry.npmjs.org/@signalapp/sqlcipher/-/sqlcipher-3.3.9.tgz -> signalapp-sqlcipher-3.3.9.tgz
	https://registry.npmjs.org/simple-update-notifier/-/simple-update-notifier-2.0.0.tgz
	https://registry.npmjs.org/@sinclair/typebox/-/typebox-0.27.8.tgz -> sinclair-typebox-0.27.8.tgz
	https://registry.npmjs.org/@sindresorhus/is/-/is-4.6.0.tgz -> sindresorhus-is-4.6.0.tgz
	https://registry.npmjs.org/@sindresorhus/is/-/is-7.2.0.tgz -> sindresorhus-is-7.2.0.tgz
	https://registry.npmjs.org/@sindresorhus/merge-streams/-/merge-streams-4.0.0.tgz -> sindresorhus-merge-streams-4.0.0.tgz
	https://registry.npmjs.org/sinon/-/sinon-22.0.0.tgz
	https://registry.npmjs.org/@sinonjs/commons/-/commons-3.0.1.tgz -> sinonjs-commons-3.0.1.tgz
	https://registry.npmjs.org/@sinonjs/fake-timers/-/fake-timers-10.3.0.tgz -> sinonjs-fake-timers-10.3.0.tgz
	https://registry.npmjs.org/@sinonjs/fake-timers/-/fake-timers-15.4.0.tgz -> sinonjs-fake-timers-15.4.0.tgz
	https://registry.npmjs.org/@sinonjs/samsam/-/samsam-10.0.2.tgz -> sinonjs-samsam-10.0.2.tgz
	https://registry.npmjs.org/sisteransi/-/sisteransi-1.0.5.tgz
	https://registry.npmjs.org/slash/-/slash-3.0.0.tgz
	https://registry.npmjs.org/slash/-/slash-5.1.0.tgz
	https://registry.npmjs.org/slice-ansi/-/slice-ansi-3.0.0.tgz
	https://registry.npmjs.org/slice-ansi/-/slice-ansi-4.0.0.tgz
	https://registry.npmjs.org/smart-buffer/-/smart-buffer-4.2.0.tgz
	https://registry.npmjs.org/smol-toml/-/smol-toml-1.6.1.tgz
	https://registry.npmjs.org/socks/-/socks-2.8.4.tgz
	https://registry.npmjs.org/socks-proxy-agent/-/socks-proxy-agent-8.0.5.tgz
	https://registry.npmjs.org/sonic-boom/-/sonic-boom-4.2.1.tgz
	https://registry.npmjs.org/sortablejs/-/sortablejs-1.15.0.tgz
	https://registry.npmjs.org/source-map/-/source-map-0.6.1.tgz
	https://registry.npmjs.org/source-map-js/-/source-map-js-1.2.1.tgz
	https://registry.npmjs.org/source-map-support/-/source-map-support-0.5.13.tgz
	https://registry.npmjs.org/source-map-support/-/source-map-support-0.5.21.tgz
	https://registry.npmjs.org/spawn-wrap/-/spawn-wrap-2.0.0.tgz
	https://registry.npmjs.org/spawnd/-/spawnd-5.0.0.tgz
	https://registry.npmjs.org/split2/-/split2-4.2.0.tgz
	https://registry.npmjs.org/sprintf-js/-/sprintf-js-1.0.3.tgz
	https://registry.npmjs.org/sprintf-js/-/sprintf-js-1.1.3.tgz
	https://registry.npmjs.org/sql-formatter/-/sql-formatter-15.7.4.tgz
	https://registry.npmjs.org/stack-utils/-/stack-utils-2.0.6.tgz
	https://registry.npmjs.org/standard-as-callback/-/standard-as-callback-2.1.0.tgz
	https://registry.npmjs.org/@standard-schema/spec/-/spec-1.1.0.tgz -> standard-schema-spec-1.1.0.tgz
	https://registry.npmjs.org/@standard-schema/utils/-/utils-0.3.0.tgz -> standard-schema-utils-0.3.0.tgz
	https://registry.npmjs.org/stat-mode/-/stat-mode-1.0.0.tgz
	https://registry.npmjs.org/statuses/-/statuses-1.5.0.tgz
	https://registry.npmjs.org/stop-iteration-iterator/-/stop-iteration-iterator-1.1.0.tgz
	https://registry.npmjs.org/storybook/-/storybook-8.6.18.tgz
	https://registry.npmjs.org/@storybook/addon-a11y/-/addon-a11y-8.4.4.tgz -> storybook-addon-a11y-8.4.4.tgz
	https://registry.npmjs.org/@storybook/addon-actions/-/addon-actions-8.4.4.tgz -> storybook-addon-actions-8.4.4.tgz
	https://registry.npmjs.org/@storybook/addon-controls/-/addon-controls-8.4.4.tgz -> storybook-addon-controls-8.4.4.tgz
	https://registry.npmjs.org/@storybook/addon-highlight/-/addon-highlight-8.4.4.tgz -> storybook-addon-highlight-8.4.4.tgz
	https://registry.npmjs.org/@storybook/addon-interactions/-/addon-interactions-8.6.14.tgz -> storybook-addon-interactions-8.6.14.tgz
	https://registry.npmjs.org/@storybook/addon-jest/-/addon-jest-8.4.4.tgz -> storybook-addon-jest-8.4.4.tgz
	https://registry.npmjs.org/@storybook/addon-measure/-/addon-measure-8.4.4.tgz -> storybook-addon-measure-8.4.4.tgz
	https://registry.npmjs.org/@storybook/addon-toolbars/-/addon-toolbars-8.4.4.tgz -> storybook-addon-toolbars-8.4.4.tgz
	https://registry.npmjs.org/@storybook/addon-viewport/-/addon-viewport-8.4.4.tgz -> storybook-addon-viewport-8.4.4.tgz
	https://registry.npmjs.org/@storybook/addon-webpack5-compiler-swc/-/addon-webpack5-compiler-swc-1.0.5.tgz -> storybook-addon-webpack5-compiler-swc-1.0.5.tgz
	https://registry.npmjs.org/@storybook/builder-webpack5/-/builder-webpack5-8.4.4.tgz -> storybook-builder-webpack5-8.4.4.tgz
	https://registry.npmjs.org/@storybook/components/-/components-8.4.4.tgz -> storybook-components-8.4.4.tgz
	https://registry.npmjs.org/@storybook/core/-/core-8.6.18.tgz -> storybook-core-8.6.18.tgz
	https://registry.npmjs.org/@storybook/core-webpack/-/core-webpack-8.4.4.tgz -> storybook-core-webpack-8.4.4.tgz
	https://registry.npmjs.org/@storybook/csf/-/csf-0.1.11.tgz -> storybook-csf-0.1.11.tgz
	https://registry.npmjs.org/@storybook/global/-/global-5.0.0.tgz -> storybook-global-5.0.0.tgz
	https://registry.npmjs.org/@storybook/instrumenter/-/instrumenter-8.6.14.tgz -> storybook-instrumenter-8.6.14.tgz
	https://registry.npmjs.org/@storybook/instrumenter/-/instrumenter-8.6.15.tgz -> storybook-instrumenter-8.6.15.tgz
	https://registry.npmjs.org/@storybook/manager-api/-/manager-api-8.4.4.tgz -> storybook-manager-api-8.4.4.tgz
	https://registry.npmjs.org/@storybook/preset-react-webpack/-/preset-react-webpack-8.4.4.tgz -> storybook-preset-react-webpack-8.4.4.tgz
	https://registry.npmjs.org/@storybook/preview-api/-/preview-api-8.4.4.tgz -> storybook-preview-api-8.4.4.tgz
	https://registry.npmjs.org/@storybook/react/-/react-8.4.4.tgz -> storybook-react-8.4.4.tgz
	https://registry.npmjs.org/@storybook/react-docgen-typescript-plugin/-/react-docgen-typescript-plugin-1.0.6--canary.9.0c3f3b7.0.tgz -> storybook-react-docgen-typescript-plugin-1.0.6--canary.9.0c3f3b7.0.tgz
	https://registry.npmjs.org/@storybook/react-dom-shim/-/react-dom-shim-8.4.4.tgz -> storybook-react-dom-shim-8.4.4.tgz
	https://registry.npmjs.org/@storybook/react-webpack5/-/react-webpack5-8.4.4.tgz -> storybook-react-webpack5-8.4.4.tgz
	https://registry.npmjs.org/@storybook/test/-/test-8.6.14.tgz -> storybook-test-8.6.14.tgz
	https://registry.npmjs.org/@storybook/test/-/test-8.6.15.tgz -> storybook-test-8.6.15.tgz
	https://registry.npmjs.org/@storybook/test-runner/-/test-runner-0.22.0.tgz -> storybook-test-runner-0.22.0.tgz
	https://registry.npmjs.org/@storybook/theming/-/theming-8.4.4.tgz -> storybook-theming-8.4.4.tgz
	https://registry.npmjs.org/@storybook/theming/-/theming-8.6.18.tgz -> storybook-theming-8.6.18.tgz
	https://registry.npmjs.org/@storybook/types/-/types-8.6.14.tgz -> storybook-types-8.6.14.tgz
	https://registry.npmjs.org/stream-shift/-/stream-shift-1.0.3.tgz
	https://registry.npmjs.org/streamsearch/-/streamsearch-1.1.0.tgz
	https://registry.npmjs.org/string-length/-/string-length-4.0.2.tgz
	https://registry.npmjs.org/string-length/-/string-length-5.0.1.tgz
	https://registry.npmjs.org/string-width/-/string-width-2.1.1.tgz
	https://registry.npmjs.org/string-width/-/string-width-3.1.0.tgz
	https://registry.npmjs.org/string-width/-/string-width-4.2.3.tgz
	https://registry.npmjs.org/string-width/-/string-width-5.1.2.tgz
	https://registry.npmjs.org/string-width/-/string-width-8.2.1.tgz
	https://registry.npmjs.org/string.prototype.includes/-/string.prototype.includes-2.0.1.tgz
	https://registry.npmjs.org/string.prototype.matchall/-/string.prototype.matchall-4.0.12.tgz
	https://registry.npmjs.org/string.prototype.trim/-/string.prototype.trim-1.2.10.tgz
	https://registry.npmjs.org/string.prototype.trimend/-/string.prototype.trimend-1.0.9.tgz
	https://registry.npmjs.org/string.prototype.trimstart/-/string.prototype.trimstart-1.0.8.tgz
	https://registry.npmjs.org/string_decoder/-/string_decoder-1.1.1.tgz
	https://registry.npmjs.org/string_decoder/-/string_decoder-1.3.0.tgz
	https://registry.npmjs.org/strip-ansi/-/strip-ansi-4.0.0.tgz
	https://registry.npmjs.org/strip-ansi/-/strip-ansi-5.2.0.tgz
	https://registry.npmjs.org/strip-ansi/-/strip-ansi-6.0.1.tgz
	https://registry.npmjs.org/strip-ansi/-/strip-ansi-7.2.0.tgz
	https://registry.npmjs.org/strip-bom/-/strip-bom-3.0.0.tgz
	https://registry.npmjs.org/strip-bom/-/strip-bom-4.0.0.tgz
	https://registry.npmjs.org/strip-eof/-/strip-eof-1.0.0.tgz
	https://registry.npmjs.org/strip-final-newline/-/strip-final-newline-2.0.0.tgz
	https://registry.npmjs.org/strip-final-newline/-/strip-final-newline-4.0.0.tgz
	https://registry.npmjs.org/strip-indent/-/strip-indent-3.0.0.tgz
	https://registry.npmjs.org/strip-indent/-/strip-indent-4.0.0.tgz
	https://registry.npmjs.org/strip-json-comments/-/strip-json-comments-2.0.1.tgz
	https://registry.npmjs.org/strip-json-comments/-/strip-json-comments-3.1.1.tgz
	https://registry.npmjs.org/strip-json-comments/-/strip-json-comments-5.0.3.tgz
	https://registry.npmjs.org/style-loader/-/style-loader-3.3.4.tgz
	https://registry.npmjs.org/style-loader/-/style-loader-4.0.0.tgz
	https://registry.npmjs.org/stylelint/-/stylelint-17.11.1.tgz
	https://registry.npmjs.org/stylelint-config-css-modules/-/stylelint-config-css-modules-4.6.0.tgz
	https://registry.npmjs.org/stylelint-config-recommended/-/stylelint-config-recommended-18.0.0.tgz
	https://registry.npmjs.org/stylelint-config-recommended-scss/-/stylelint-config-recommended-scss-17.0.1.tgz
	https://registry.npmjs.org/stylelint-scss/-/stylelint-scss-7.0.0.tgz
	https://registry.npmjs.org/stylelint-use-logical-spec/-/stylelint-use-logical-spec-5.0.1.tgz
	https://registry.npmjs.org/sumchecker/-/sumchecker-3.0.1.tgz
	https://registry.npmjs.org/supports-color/-/supports-color-10.2.2.tgz
	https://registry.npmjs.org/supports-color/-/supports-color-5.5.0.tgz
	https://registry.npmjs.org/supports-color/-/supports-color-7.2.0.tgz
	https://registry.npmjs.org/supports-color/-/supports-color-8.1.1.tgz
	https://registry.npmjs.org/supports-hyperlinks/-/supports-hyperlinks-4.4.0.tgz
	https://registry.npmjs.org/supports-preserve-symlinks-flag/-/supports-preserve-symlinks-flag-1.0.0.tgz
	https://registry.npmjs.org/svg-tags/-/svg-tags-1.0.0.tgz
	https://registry.npmjs.org/svgo/-/svgo-4.0.1.tgz
	https://registry.npmjs.org/@swc/core/-/core-1.10.16.tgz -> swc-core-1.10.16.tgz
	https://registry.npmjs.org/@swc/core-darwin-arm64/-/core-darwin-arm64-1.10.16.tgz -> swc-core-darwin-arm64-1.10.16.tgz
	https://registry.npmjs.org/@swc/core-darwin-x64/-/core-darwin-x64-1.10.16.tgz -> swc-core-darwin-x64-1.10.16.tgz
	https://registry.npmjs.org/@swc/core-linux-arm-gnueabihf/-/core-linux-arm-gnueabihf-1.10.16.tgz -> swc-core-linux-arm-gnueabihf-1.10.16.tgz
	https://registry.npmjs.org/@swc/core-linux-arm64-gnu/-/core-linux-arm64-gnu-1.10.16.tgz -> swc-core-linux-arm64-gnu-1.10.16.tgz
	https://registry.npmjs.org/@swc/core-linux-arm64-musl/-/core-linux-arm64-musl-1.10.16.tgz -> swc-core-linux-arm64-musl-1.10.16.tgz
	https://registry.npmjs.org/@swc/core-linux-x64-gnu/-/core-linux-x64-gnu-1.10.16.tgz -> swc-core-linux-x64-gnu-1.10.16.tgz
	https://registry.npmjs.org/@swc/core-linux-x64-musl/-/core-linux-x64-musl-1.10.16.tgz -> swc-core-linux-x64-musl-1.10.16.tgz
	https://registry.npmjs.org/@swc/core-win32-arm64-msvc/-/core-win32-arm64-msvc-1.10.16.tgz -> swc-core-win32-arm64-msvc-1.10.16.tgz
	https://registry.npmjs.org/@swc/core-win32-ia32-msvc/-/core-win32-ia32-msvc-1.10.16.tgz -> swc-core-win32-ia32-msvc-1.10.16.tgz
	https://registry.npmjs.org/@swc/core-win32-x64-msvc/-/core-win32-x64-msvc-1.10.16.tgz -> swc-core-win32-x64-msvc-1.10.16.tgz
	https://registry.npmjs.org/@swc/counter/-/counter-0.1.3.tgz -> swc-counter-0.1.3.tgz
	https://registry.npmjs.org/@swc/helpers/-/helpers-0.5.15.tgz -> swc-helpers-0.5.15.tgz
	https://registry.npmjs.org/@swc/jest/-/jest-0.2.37.tgz -> swc-jest-0.2.37.tgz
	https://registry.npmjs.org/swc-loader/-/swc-loader-0.2.6.tgz
	https://registry.npmjs.org/@swc/types/-/types-0.1.17.tgz -> swc-types-0.1.17.tgz
	https://registry.npmjs.org/synckit/-/synckit-0.11.12.tgz
	https://registry.npmjs.org/@szmarczak/http-timer/-/http-timer-4.0.6.tgz -> szmarczak-http-timer-4.0.6.tgz
	https://registry.npmjs.org/table/-/table-6.9.0.tgz
	https://registry.npmjs.org/tagged-tag/-/tagged-tag-1.0.0.tgz
	https://registry.npmjs.org/tailwind-csstree/-/tailwind-csstree-0.3.1.tgz
	https://registry.npmjs.org/tailwindcss/-/tailwindcss-4.3.0.tgz
	https://registry.npmjs.org/@tailwindcss/cli/-/cli-4.3.0.tgz -> tailwindcss-cli-4.3.0.tgz
	https://registry.npmjs.org/@tailwindcss/node/-/node-4.3.0.tgz -> tailwindcss-node-4.3.0.tgz
	https://registry.npmjs.org/@tailwindcss/oxide/-/oxide-4.3.0.tgz -> tailwindcss-oxide-4.3.0.tgz
	https://registry.npmjs.org/@tailwindcss/oxide-android-arm64/-/oxide-android-arm64-4.3.0.tgz -> tailwindcss-oxide-android-arm64-4.3.0.tgz
	https://registry.npmjs.org/@tailwindcss/oxide-darwin-arm64/-/oxide-darwin-arm64-4.3.0.tgz -> tailwindcss-oxide-darwin-arm64-4.3.0.tgz
	https://registry.npmjs.org/@tailwindcss/oxide-darwin-x64/-/oxide-darwin-x64-4.3.0.tgz -> tailwindcss-oxide-darwin-x64-4.3.0.tgz
	https://registry.npmjs.org/@tailwindcss/oxide-freebsd-x64/-/oxide-freebsd-x64-4.3.0.tgz -> tailwindcss-oxide-freebsd-x64-4.3.0.tgz
	https://registry.npmjs.org/@tailwindcss/oxide-linux-arm-gnueabihf/-/oxide-linux-arm-gnueabihf-4.3.0.tgz -> tailwindcss-oxide-linux-arm-gnueabihf-4.3.0.tgz
	https://registry.npmjs.org/@tailwindcss/oxide-linux-arm64-gnu/-/oxide-linux-arm64-gnu-4.3.0.tgz -> tailwindcss-oxide-linux-arm64-gnu-4.3.0.tgz
	https://registry.npmjs.org/@tailwindcss/oxide-linux-arm64-musl/-/oxide-linux-arm64-musl-4.3.0.tgz -> tailwindcss-oxide-linux-arm64-musl-4.3.0.tgz
	https://registry.npmjs.org/@tailwindcss/oxide-linux-x64-gnu/-/oxide-linux-x64-gnu-4.3.0.tgz -> tailwindcss-oxide-linux-x64-gnu-4.3.0.tgz
	https://registry.npmjs.org/@tailwindcss/oxide-linux-x64-musl/-/oxide-linux-x64-musl-4.3.0.tgz -> tailwindcss-oxide-linux-x64-musl-4.3.0.tgz
	https://registry.npmjs.org/@tailwindcss/oxide-wasm32-wasi/-/oxide-wasm32-wasi-4.3.0.tgz -> tailwindcss-oxide-wasm32-wasi-4.3.0.tgz
	https://registry.npmjs.org/@tailwindcss/oxide-win32-arm64-msvc/-/oxide-win32-arm64-msvc-4.3.0.tgz -> tailwindcss-oxide-win32-arm64-msvc-4.3.0.tgz
	https://registry.npmjs.org/@tailwindcss/oxide-win32-x64-msvc/-/oxide-win32-x64-msvc-4.3.0.tgz -> tailwindcss-oxide-win32-x64-msvc-4.3.0.tgz
	https://registry.npmjs.org/@tailwindcss/postcss/-/postcss-4.3.0.tgz -> tailwindcss-postcss-4.3.0.tgz
	https://registry.npmjs.org/@tanstack/react-virtual/-/react-virtual-3.13.23.tgz -> tanstack-react-virtual-3.13.23.tgz
	https://registry.npmjs.org/@tanstack/virtual-core/-/virtual-core-3.13.23.tgz -> tanstack-virtual-core-3.13.23.tgz
	https://registry.npmjs.org/tapable/-/tapable-2.3.3.tgz
	https://registry.npmjs.org/tar/-/tar-7.5.15.tgz
	https://registry.npmjs.org/temp/-/temp-0.9.4.tgz
	https://registry.npmjs.org/temp-file/-/temp-file-3.4.0.tgz
	https://registry.npmjs.org/term-size/-/term-size-1.2.0.tgz
	https://registry.npmjs.org/terser/-/terser-5.46.1.tgz
	https://registry.npmjs.org/terser-webpack-plugin/-/terser-webpack-plugin-5.3.10.tgz
	https://registry.npmjs.org/test-exclude/-/test-exclude-6.0.0.tgz
	https://registry.npmjs.org/@testing-library/dom/-/dom-10.4.0.tgz -> testing-library-dom-10.4.0.tgz
	https://registry.npmjs.org/@testing-library/jest-dom/-/jest-dom-6.5.0.tgz -> testing-library-jest-dom-6.5.0.tgz
	https://registry.npmjs.org/@testing-library/user-event/-/user-event-14.5.2.tgz -> testing-library-user-event-14.5.2.tgz
	https://registry.npmjs.org/text-table/-/text-table-0.2.0.tgz
	https://registry.npmjs.org/thenify/-/thenify-3.3.1.tgz
	https://registry.npmjs.org/thenify-all/-/thenify-all-1.6.0.tgz
	https://registry.npmjs.org/thread-stream/-/thread-stream-4.0.0.tgz
	https://registry.npmjs.org/through2/-/through2-2.0.5.tgz
	https://registry.npmjs.org/through2-filter/-/through2-filter-3.0.0.tgz
	https://registry.npmjs.org/timed-out/-/timed-out-4.0.1.tgz
	https://registry.npmjs.org/timers-ext/-/timers-ext-0.1.8.tgz
	https://registry.npmjs.org/tiny-async-pool/-/tiny-async-pool-1.3.0.tgz
	https://registry.npmjs.org/tiny-invariant/-/tiny-invariant-1.2.0.tgz
	https://registry.npmjs.org/tiny-invariant/-/tiny-invariant-1.3.3.tgz
	https://registry.npmjs.org/tinyexec/-/tinyexec-1.2.4.tgz
	https://registry.npmjs.org/tinyglobby/-/tinyglobby-0.2.17.tgz
	https://registry.npmjs.org/tinykeys/-/tinykeys-3.1.0.tgz
	https://registry.npmjs.org/tinyrainbow/-/tinyrainbow-1.2.0.tgz
	https://registry.npmjs.org/tinyspy/-/tinyspy-3.0.2.tgz
	https://registry.npmjs.org/tmp/-/tmp-0.2.7.tgz
	https://registry.npmjs.org/tmp-promise/-/tmp-promise-3.0.3.tgz
	https://registry.npmjs.org/tmpl/-/tmpl-1.0.5.tgz
	https://registry.npmjs.org/to-absolute-glob/-/to-absolute-glob-2.0.2.tgz
	https://registry.npmjs.org/to-regex-range/-/to-regex-range-5.0.1.tgz
	https://registry.npmjs.org/toidentifier/-/toidentifier-1.0.0.tgz
	https://registry.npmjs.org/tree-kill/-/tree-kill-1.2.2.tgz
	https://registry.npmjs.org/truncate-utf8-bytes/-/truncate-utf8-bytes-1.0.2.tgz
	https://registry.npmjs.org/ts-api-utils/-/ts-api-utils-2.5.0.tgz
	https://registry.npmjs.org/ts-dedent/-/ts-dedent-2.2.0.tgz
	https://registry.npmjs.org/ts-node/-/ts-node-10.9.2.tgz
	https://registry.npmjs.org/@tsconfig/node10/-/node10-1.0.12.tgz -> tsconfig-node10-1.0.12.tgz
	https://registry.npmjs.org/@tsconfig/node12/-/node12-1.0.11.tgz -> tsconfig-node12-1.0.11.tgz
	https://registry.npmjs.org/@tsconfig/node14/-/node14-1.0.3.tgz -> tsconfig-node14-1.0.3.tgz
	https://registry.npmjs.org/@tsconfig/node16/-/node16-1.0.4.tgz -> tsconfig-node16-1.0.4.tgz
	https://registry.npmjs.org/tsconfig-paths/-/tsconfig-paths-3.15.0.tgz
	https://registry.npmjs.org/tsconfig-paths/-/tsconfig-paths-4.2.0.tgz
	https://registry.npmjs.org/tsconfig-paths-webpack-plugin/-/tsconfig-paths-webpack-plugin-4.2.0.tgz
	https://registry.npmjs.org/tsdown/-/tsdown-0.22.3.tgz
	https://registry.npmjs.org/tslib/-/tslib-1.14.1.tgz
	https://registry.npmjs.org/tslib/-/tslib-2.8.1.tgz
	https://registry.npmjs.org/tsutils/-/tsutils-3.21.0.tgz
	https://registry.npmjs.org/tsx/-/tsx-4.23.0.tgz
	https://registry.npmjs.org/@tus/file-store/-/file-store-1.5.1.tgz -> tus-file-store-1.5.1.tgz
	https://registry.npmjs.org/@tus/server/-/server-1.10.2.tgz -> tus-server-1.10.2.tgz
	https://registry.npmjs.org/@tus/utils/-/utils-0.5.1.tgz -> tus-utils-0.5.1.tgz
	https://registry.npmjs.org/@tybys/wasm-util/-/wasm-util-0.10.3.tgz -> tybys-wasm-util-0.10.3.tgz
	https://registry.npmjs.org/type/-/type-2.7.3.tgz
	https://registry.npmjs.org/type-check/-/type-check-0.4.0.tgz
	https://registry.npmjs.org/type-detect/-/type-detect-4.0.8.tgz
	https://registry.npmjs.org/type-detect/-/type-detect-4.1.0.tgz
	https://registry.npmjs.org/type-fest/-/type-fest-0.13.1.tgz
	https://registry.npmjs.org/type-fest/-/type-fest-0.20.2.tgz
	https://registry.npmjs.org/type-fest/-/type-fest-0.21.3.tgz
	https://registry.npmjs.org/type-fest/-/type-fest-0.8.1.tgz
	https://registry.npmjs.org/type-fest/-/type-fest-2.19.0.tgz
	https://registry.npmjs.org/type-fest/-/type-fest-4.26.1.tgz
	https://registry.npmjs.org/type-fest/-/type-fest-5.5.0.tgz
	https://registry.npmjs.org/typed-array-buffer/-/typed-array-buffer-1.0.3.tgz
	https://registry.npmjs.org/typed-array-byte-length/-/typed-array-byte-length-1.0.3.tgz
	https://registry.npmjs.org/typed-array-byte-offset/-/typed-array-byte-offset-1.0.4.tgz
	https://registry.npmjs.org/typed-array-length/-/typed-array-length-1.0.8.tgz
	https://registry.npmjs.org/typedarray-to-buffer/-/typedarray-to-buffer-3.1.5.tgz
	https://registry.npmjs.org/@types/aria-query/-/aria-query-5.0.4.tgz -> types-aria-query-5.0.4.tgz
	https://registry.npmjs.org/@types/babel__core/-/babel__core-7.20.5.tgz -> types-babel__core-7.20.5.tgz
	https://registry.npmjs.org/@types/babel__generator/-/babel__generator-7.6.8.tgz -> types-babel__generator-7.6.8.tgz
	https://registry.npmjs.org/@types/babel__helper-plugin-utils/-/babel__helper-plugin-utils-7.10.3.tgz -> types-babel__helper-plugin-utils-7.10.3.tgz
	https://registry.npmjs.org/@types/babel__template/-/babel__template-7.4.4.tgz -> types-babel__template-7.4.4.tgz
	https://registry.npmjs.org/@types/babel__traverse/-/babel__traverse-7.20.6.tgz -> types-babel__traverse-7.20.6.tgz
	https://registry.npmjs.org/@types/bindings/-/bindings-1.5.5.tgz -> types-bindings-1.5.5.tgz
	https://registry.npmjs.org/@types/blueimp-load-image/-/blueimp-load-image-5.16.6.tgz -> types-blueimp-load-image-5.16.6.tgz
	https://registry.npmjs.org/@types/braces/-/braces-3.0.5.tgz -> types-braces-3.0.5.tgz
	https://registry.npmjs.org/@types/cacheable-request/-/cacheable-request-6.0.3.tgz -> types-cacheable-request-6.0.3.tgz
	https://registry.npmjs.org/@types/chai/-/chai-5.2.3.tgz -> types-chai-5.2.3.tgz
	https://registry.npmjs.org/@types/chai-as-promised/-/chai-as-promised-8.0.2.tgz -> types-chai-as-promised-8.0.2.tgz
	https://registry.npmjs.org/@types/dashdash/-/dashdash-1.14.3.tgz -> types-dashdash-1.14.3.tgz
	https://registry.npmjs.org/@types/debug/-/debug-4.1.13.tgz -> types-debug-4.1.13.tgz
	https://registry.npmjs.org/@types/debug/-/debug-4.1.7.tgz -> types-debug-4.1.7.tgz
	https://registry.npmjs.org/@types/deep-eql/-/deep-eql-4.0.2.tgz -> types-deep-eql-4.0.2.tgz
	https://registry.npmjs.org/@types/doctrine/-/doctrine-0.0.9.tgz -> types-doctrine-0.0.9.tgz
	https://registry.npmjs.org/@types/dom-mediacapture-transform/-/dom-mediacapture-transform-0.1.11.tgz -> types-dom-mediacapture-transform-0.1.11.tgz
	https://registry.npmjs.org/@types/dom-webcodecs/-/dom-webcodecs-0.1.14.tgz -> types-dom-webcodecs-0.1.14.tgz
	https://registry.npmjs.org/@types/eslint/-/eslint-9.6.1.tgz -> types-eslint-9.6.1.tgz
	https://registry.npmjs.org/@types/eslint-scope/-/eslint-scope-3.7.7.tgz -> types-eslint-scope-3.7.7.tgz
	https://registry.npmjs.org/@types/esrecurse/-/esrecurse-4.3.1.tgz -> types-esrecurse-4.3.1.tgz
	https://registry.npmjs.org/@types/estree/-/estree-1.0.8.tgz -> types-estree-1.0.8.tgz
	https://registry.npmjs.org/@types/fabric/-/fabric-4.5.3.tgz -> types-fabric-4.5.3.tgz
	https://registry.npmjs.org/@types/fs-extra/-/fs-extra-11.0.4.tgz -> types-fs-extra-11.0.4.tgz
	https://registry.npmjs.org/@types/fs-extra/-/fs-extra-9.0.13.tgz -> types-fs-extra-9.0.13.tgz
	https://registry.npmjs.org/@types/google-libphonenumber/-/google-libphonenumber-7.4.30.tgz -> types-google-libphonenumber-7.4.30.tgz
	https://registry.npmjs.org/@types/graceful-fs/-/graceful-fs-4.1.9.tgz -> types-graceful-fs-4.1.9.tgz
	https://registry.npmjs.org/@types/html-minifier-terser/-/html-minifier-terser-6.1.0.tgz -> types-html-minifier-terser-6.1.0.tgz
	https://registry.npmjs.org/@types/http-cache-semantics/-/http-cache-semantics-4.0.4.tgz -> types-http-cache-semantics-4.0.4.tgz
	https://registry.npmjs.org/@types/humanize-duration/-/humanize-duration-3.27.4.tgz -> types-humanize-duration-3.27.4.tgz
	https://registry.npmjs.org/@types/is-glob/-/is-glob-4.0.4.tgz -> types-is-glob-4.0.4.tgz
	https://registry.npmjs.org/@types/istanbul-lib-coverage/-/istanbul-lib-coverage-2.0.6.tgz -> types-istanbul-lib-coverage-2.0.6.tgz
	https://registry.npmjs.org/@types/istanbul-lib-report/-/istanbul-lib-report-3.0.3.tgz -> types-istanbul-lib-report-3.0.3.tgz
	https://registry.npmjs.org/@types/istanbul-reports/-/istanbul-reports-3.0.4.tgz -> types-istanbul-reports-3.0.4.tgz
	https://registry.npmjs.org/@types/js-yaml/-/js-yaml-4.0.9.tgz -> types-js-yaml-4.0.9.tgz
	https://registry.npmjs.org/@types/jsesc/-/jsesc-2.5.1.tgz -> types-jsesc-2.5.1.tgz
	https://registry.npmjs.org/@types/json-schema/-/json-schema-7.0.15.tgz -> types-json-schema-7.0.15.tgz
	https://registry.npmjs.org/@types/json-to-ast/-/json-to-ast-2.1.4.tgz -> types-json-to-ast-2.1.4.tgz
	https://registry.npmjs.org/@types/json5/-/json5-0.0.29.tgz -> types-json5-0.0.29.tgz
	https://registry.npmjs.org/@types/jsonfile/-/jsonfile-6.1.4.tgz -> types-jsonfile-6.1.4.tgz
	https://registry.npmjs.org/@types/keyv/-/keyv-3.1.4.tgz -> types-keyv-3.1.4.tgz
	https://registry.npmjs.org/@types/linkify-it/-/linkify-it-5.0.0.tgz -> types-linkify-it-5.0.0.tgz
	https://registry.npmjs.org/@types/lodash/-/lodash-4.14.106.tgz -> types-lodash-4.14.106.tgz
	https://registry.npmjs.org/@types/memoizee/-/memoizee-0.4.12.tgz -> types-memoizee-0.4.12.tgz
	https://registry.npmjs.org/@types/micromatch/-/micromatch-4.0.10.tgz -> types-micromatch-4.0.10.tgz
	https://registry.npmjs.org/@types/mocha/-/mocha-10.0.10.tgz -> types-mocha-10.0.10.tgz
	https://registry.npmjs.org/@types/ms/-/ms-2.1.0.tgz -> types-ms-2.1.0.tgz
	https://registry.npmjs.org/@types/node/-/node-16.18.126.tgz -> types-node-16.18.126.tgz
	https://registry.npmjs.org/@types/node/-/node-22.19.1.tgz -> types-node-22.19.1.tgz
	https://registry.npmjs.org/@types/node/-/node-24.12.0.tgz -> types-node-24.12.0.tgz
	https://registry.npmjs.org/@types/normalize-path/-/normalize-path-3.0.2.tgz -> types-normalize-path-3.0.2.tgz
	https://registry.npmjs.org/@types/parse-json/-/parse-json-4.0.2.tgz -> types-parse-json-4.0.2.tgz
	https://registry.npmjs.org/@types/parsecurrency/-/parsecurrency-1.0.2.tgz -> types-parsecurrency-1.0.2.tgz
	https://registry.npmjs.org/@types/plist/-/plist-3.0.5.tgz -> types-plist-3.0.5.tgz
	https://registry.npmjs.org/@types/pngjs/-/pngjs-6.0.5.tgz -> types-pngjs-6.0.5.tgz
	https://registry.npmjs.org/@types/prop-types/-/prop-types-15.7.14.tgz -> types-prop-types-15.7.14.tgz
	https://registry.npmjs.org/@types/react/-/react-19.2.14.tgz -> types-react-19.2.14.tgz
	https://registry.npmjs.org/@types/react-dom/-/react-dom-19.2.3.tgz -> types-react-dom-19.2.3.tgz
	https://registry.npmjs.org/@types/react-virtualized/-/react-virtualized-9.22.3.tgz -> types-react-virtualized-9.22.3.tgz
	https://registry.npmjs.org/@types/redux-logger/-/redux-logger-3.0.13.tgz -> types-redux-logger-3.0.13.tgz
	https://registry.npmjs.org/@types/resolve/-/resolve-1.20.6.tgz -> types-resolve-1.20.6.tgz
	https://registry.npmjs.org/@types/responselike/-/responselike-1.0.3.tgz -> types-responselike-1.0.3.tgz
	https://registry.npmjs.org/@types/semver/-/semver-7.7.1.tgz -> types-semver-7.7.1.tgz
	https://registry.npmjs.org/@types/sinon/-/sinon-21.0.1.tgz -> types-sinon-21.0.1.tgz
	https://registry.npmjs.org/@types/sinonjs__fake-timers/-/sinonjs__fake-timers-15.0.1.tgz -> types-sinonjs__fake-timers-15.0.1.tgz
	https://registry.npmjs.org/@types/sortablejs/-/sortablejs-1.15.1.tgz -> types-sortablejs-1.15.1.tgz
	https://registry.npmjs.org/@types/split2/-/split2-4.2.3.tgz -> types-split2-4.2.3.tgz
	https://registry.npmjs.org/@types/stack-utils/-/stack-utils-2.0.3.tgz -> types-stack-utils-2.0.3.tgz
	https://registry.npmjs.org/@types/use-sync-external-store/-/use-sync-external-store-0.0.6.tgz -> types-use-sync-external-store-0.0.6.tgz
	https://registry.npmjs.org/@types/uuid/-/uuid-9.0.8.tgz -> types-uuid-9.0.8.tgz
	https://registry.npmjs.org/@types/verror/-/verror-1.10.10.tgz -> types-verror-1.10.10.tgz
	https://registry.npmjs.org/@types/wait-on/-/wait-on-5.3.4.tgz -> types-wait-on-5.3.4.tgz
	https://registry.npmjs.org/@types/write-file-atomic/-/write-file-atomic-4.0.3.tgz -> types-write-file-atomic-4.0.3.tgz
	https://registry.npmjs.org/@types/yargs/-/yargs-17.0.33.tgz -> types-yargs-17.0.33.tgz
	https://registry.npmjs.org/@types/yargs-parser/-/yargs-parser-21.0.3.tgz -> types-yargs-parser-21.0.3.tgz
	https://registry.npmjs.org/@types/yauzl/-/yauzl-2.10.3.tgz -> types-yauzl-2.10.3.tgz
	https://registry.npmjs.org/typescript/-/typescript-5.6.1-rc.tgz
	https://registry.npmjs.org/typescript/-/typescript-6.0.3.tgz
	https://registry.npmjs.org/@typescript-eslint/eslint-plugin/-/eslint-plugin-5.59.0.tgz -> typescript-eslint-eslint-plugin-5.59.0.tgz
	https://registry.npmjs.org/@typescript-eslint/parser/-/parser-5.59.0.tgz -> typescript-eslint-parser-5.59.0.tgz
	https://registry.npmjs.org/@typescript-eslint/parser/-/parser-8.59.3.tgz -> typescript-eslint-parser-8.59.3.tgz
	https://registry.npmjs.org/@typescript-eslint/project-service/-/project-service-8.59.3.tgz -> typescript-eslint-project-service-8.59.3.tgz
	https://registry.npmjs.org/@typescript-eslint/rule-tester/-/rule-tester-8.59.3.tgz -> typescript-eslint-rule-tester-8.59.3.tgz
	https://registry.npmjs.org/@typescript-eslint/scope-manager/-/scope-manager-5.59.0.tgz -> typescript-eslint-scope-manager-5.59.0.tgz
	https://registry.npmjs.org/@typescript-eslint/scope-manager/-/scope-manager-8.59.3.tgz -> typescript-eslint-scope-manager-8.59.3.tgz
	https://registry.npmjs.org/@typescript-eslint/tsconfig-utils/-/tsconfig-utils-8.59.3.tgz -> typescript-eslint-tsconfig-utils-8.59.3.tgz
	https://registry.npmjs.org/@typescript-eslint/type-utils/-/type-utils-5.59.0.tgz -> typescript-eslint-type-utils-5.59.0.tgz
	https://registry.npmjs.org/@typescript-eslint/types/-/types-5.59.0.tgz -> typescript-eslint-types-5.59.0.tgz
	https://registry.npmjs.org/@typescript-eslint/types/-/types-8.59.3.tgz -> typescript-eslint-types-8.59.3.tgz
	https://registry.npmjs.org/@typescript-eslint/typescript-estree/-/typescript-estree-5.59.0.tgz -> typescript-eslint-typescript-estree-5.59.0.tgz
	https://registry.npmjs.org/@typescript-eslint/typescript-estree/-/typescript-estree-8.59.3.tgz -> typescript-eslint-typescript-estree-8.59.3.tgz
	https://registry.npmjs.org/@typescript-eslint/utils/-/utils-5.59.0.tgz -> typescript-eslint-utils-5.59.0.tgz
	https://registry.npmjs.org/@typescript-eslint/utils/-/utils-8.59.3.tgz -> typescript-eslint-utils-8.59.3.tgz
	https://registry.npmjs.org/@typescript-eslint/visitor-keys/-/visitor-keys-5.59.0.tgz -> typescript-eslint-visitor-keys-5.59.0.tgz
	https://registry.npmjs.org/@typescript-eslint/visitor-keys/-/visitor-keys-8.59.3.tgz -> typescript-eslint-visitor-keys-8.59.3.tgz
	https://registry.npmjs.org/@typescript/native-preview/-/native-preview-7.0.0-dev.20260515.1.tgz -> typescript-native-preview-7.0.0-dev.20260515.1.tgz
	https://registry.npmjs.org/@typescript/native-preview-darwin-arm64/-/native-preview-darwin-arm64-7.0.0-dev.20260515.1.tgz -> typescript-native-preview-darwin-arm64-7.0.0-dev.20260515.1.tgz
	https://registry.npmjs.org/@typescript/native-preview-darwin-x64/-/native-preview-darwin-x64-7.0.0-dev.20260515.1.tgz -> typescript-native-preview-darwin-x64-7.0.0-dev.20260515.1.tgz
	https://registry.npmjs.org/@typescript/native-preview-linux-arm/-/native-preview-linux-arm-7.0.0-dev.20260515.1.tgz -> typescript-native-preview-linux-arm-7.0.0-dev.20260515.1.tgz
	https://registry.npmjs.org/@typescript/native-preview-linux-arm64/-/native-preview-linux-arm64-7.0.0-dev.20260515.1.tgz -> typescript-native-preview-linux-arm64-7.0.0-dev.20260515.1.tgz
	https://registry.npmjs.org/@typescript/native-preview-linux-x64/-/native-preview-linux-x64-7.0.0-dev.20260515.1.tgz -> typescript-native-preview-linux-x64-7.0.0-dev.20260515.1.tgz
	https://registry.npmjs.org/@typescript/native-preview-win32-arm64/-/native-preview-win32-arm64-7.0.0-dev.20260515.1.tgz -> typescript-native-preview-win32-arm64-7.0.0-dev.20260515.1.tgz
	https://registry.npmjs.org/@typescript/native-preview-win32-x64/-/native-preview-win32-x64-7.0.0-dev.20260515.1.tgz -> typescript-native-preview-win32-x64-7.0.0-dev.20260515.1.tgz
	https://registry.npmjs.org/uc.micro/-/uc.micro-2.1.0.tgz
	https://registry.npmjs.org/unbash/-/unbash-3.0.0.tgz
	https://registry.npmjs.org/unbox-primitive/-/unbox-primitive-1.1.0.tgz
	https://registry.npmjs.org/unc-path-regex/-/unc-path-regex-0.1.2.tgz
	https://registry.npmjs.org/unconfig-core/-/unconfig-core-7.5.0.tgz
	https://registry.npmjs.org/undici/-/undici-6.27.0.tgz
	https://registry.npmjs.org/undici/-/undici-7.28.0.tgz
	https://registry.npmjs.org/undici-types/-/undici-types-6.21.0.tgz
	https://registry.npmjs.org/undici-types/-/undici-types-7.16.0.tgz
	https://registry.npmjs.org/unicorn-magic/-/unicorn-magic-0.3.0.tgz
	https://registry.npmjs.org/unicorn-magic/-/unicorn-magic-0.4.0.tgz
	https://registry.npmjs.org/union/-/union-0.5.0.tgz
	https://registry.npmjs.org/unique-stream/-/unique-stream-2.3.1.tgz
	https://registry.npmjs.org/unique-string/-/unique-string-1.0.0.tgz
	https://registry.npmjs.org/universal-user-agent/-/universal-user-agent-6.0.1.tgz
	https://registry.npmjs.org/universalify/-/universalify-0.1.2.tgz
	https://registry.npmjs.org/universalify/-/universalify-2.0.1.tgz
	https://registry.npmjs.org/unpipe/-/unpipe-1.0.0.tgz
	https://registry.npmjs.org/unzip-response/-/unzip-response-2.0.1.tgz
	https://registry.npmjs.org/unzipper/-/unzipper-0.12.3.tgz
	https://registry.npmjs.org/upath/-/upath-2.0.1.tgz
	https://registry.npmjs.org/update-browserslist-db/-/update-browserslist-db-1.2.3.tgz
	https://registry.npmjs.org/update-notifier/-/update-notifier-2.5.0.tgz
	https://registry.npmjs.org/uri-js/-/uri-js-4.4.1.tgz
	https://registry.npmjs.org/url/-/url-0.11.4.tgz
	https://registry.npmjs.org/url-join/-/url-join-4.0.1.tgz
	https://registry.npmjs.org/url-parse-lax/-/url-parse-lax-1.0.0.tgz
	https://registry.npmjs.org/url-pattern/-/url-pattern-1.0.3.tgz
	https://registry.npmjs.org/use-callback-ref/-/use-callback-ref-1.3.3.tgz
	https://registry.npmjs.org/use-sidecar/-/use-sidecar-1.1.3.tgz
	https://registry.npmjs.org/use-sync-external-store/-/use-sync-external-store-1.6.0.tgz
	https://registry.npmjs.org/utf-8-validate/-/utf-8-validate-5.0.10.tgz
	https://registry.npmjs.org/utf8-byte-length/-/utf8-byte-length-1.0.5.tgz
	https://registry.npmjs.org/util/-/util-0.12.5.tgz
	https://registry.npmjs.org/util-deprecate/-/util-deprecate-1.0.2.tgz
	https://registry.npmjs.org/utila/-/utila-0.4.0.tgz
	https://registry.npmjs.org/uuid/-/uuid-13.0.0.tgz
	https://registry.npmjs.org/uuid/-/uuid-8.3.2.tgz
	https://registry.npmjs.org/uuid/-/uuid-9.0.1.tgz
	https://registry.npmjs.org/v8-compile-cache-lib/-/v8-compile-cache-lib-3.0.1.tgz
	https://registry.npmjs.org/v8-to-istanbul/-/v8-to-istanbul-9.3.0.tgz
	https://registry.npmjs.org/valibot/-/valibot-1.4.0.tgz
	https://registry.npmjs.org/@valibot/to-json-schema/-/to-json-schema-1.7.0.tgz -> valibot-to-json-schema-1.7.0.tgz
	https://registry.npmjs.org/validate-npm-package-name/-/validate-npm-package-name-5.0.1.tgz
	https://registry.npmjs.org/verror/-/verror-1.10.1.tgz
	https://registry.npmjs.org/vite/-/vite-8.0.16.tgz
	https://registry.npmjs.org/@vitejs/plugin-react/-/plugin-react-6.0.2.tgz -> vitejs-plugin-react-6.0.2.tgz
	https://registry.npmjs.org/@vitest/expect/-/expect-2.0.5.tgz -> vitest-expect-2.0.5.tgz
	https://registry.npmjs.org/@vitest/pretty-format/-/pretty-format-2.0.5.tgz -> vitest-pretty-format-2.0.5.tgz
	https://registry.npmjs.org/@vitest/pretty-format/-/pretty-format-2.1.9.tgz -> vitest-pretty-format-2.1.9.tgz
	https://registry.npmjs.org/@vitest/spy/-/spy-2.0.5.tgz -> vitest-spy-2.0.5.tgz
	https://registry.npmjs.org/@vitest/utils/-/utils-2.0.5.tgz -> vitest-utils-2.0.5.tgz
	https://registry.npmjs.org/@vitest/utils/-/utils-2.1.9.tgz -> vitest-utils-2.1.9.tgz
	https://registry.npmjs.org/wait-on/-/wait-on-7.2.0.tgz
	https://registry.npmjs.org/wait-on/-/wait-on-9.0.5.tgz
	https://registry.npmjs.org/wait-port/-/wait-port-0.2.14.tgz
	https://registry.npmjs.org/walk-up-path/-/walk-up-path-4.0.0.tgz
	https://registry.npmjs.org/walker/-/walker-1.0.8.tgz
	https://registry.npmjs.org/warning/-/warning-4.0.3.tgz
	https://registry.npmjs.org/watchpack/-/watchpack-2.4.2.tgz
	https://registry.npmjs.org/wcwidth/-/wcwidth-1.0.1.tgz
	https://registry.npmjs.org/web-streams-polyfill/-/web-streams-polyfill-3.3.3.tgz
	https://registry.npmjs.org/@webassemblyjs/ast/-/ast-1.14.1.tgz -> webassemblyjs-ast-1.14.1.tgz
	https://registry.npmjs.org/@webassemblyjs/floating-point-hex-parser/-/floating-point-hex-parser-1.13.2.tgz -> webassemblyjs-floating-point-hex-parser-1.13.2.tgz
	https://registry.npmjs.org/@webassemblyjs/helper-api-error/-/helper-api-error-1.13.2.tgz -> webassemblyjs-helper-api-error-1.13.2.tgz
	https://registry.npmjs.org/@webassemblyjs/helper-buffer/-/helper-buffer-1.14.1.tgz -> webassemblyjs-helper-buffer-1.14.1.tgz
	https://registry.npmjs.org/@webassemblyjs/helper-numbers/-/helper-numbers-1.13.2.tgz -> webassemblyjs-helper-numbers-1.13.2.tgz
	https://registry.npmjs.org/@webassemblyjs/helper-wasm-bytecode/-/helper-wasm-bytecode-1.13.2.tgz -> webassemblyjs-helper-wasm-bytecode-1.13.2.tgz
	https://registry.npmjs.org/@webassemblyjs/helper-wasm-section/-/helper-wasm-section-1.14.1.tgz -> webassemblyjs-helper-wasm-section-1.14.1.tgz
	https://registry.npmjs.org/@webassemblyjs/ieee754/-/ieee754-1.13.2.tgz -> webassemblyjs-ieee754-1.13.2.tgz
	https://registry.npmjs.org/@webassemblyjs/leb128/-/leb128-1.13.2.tgz -> webassemblyjs-leb128-1.13.2.tgz
	https://registry.npmjs.org/@webassemblyjs/utf8/-/utf8-1.13.2.tgz -> webassemblyjs-utf8-1.13.2.tgz
	https://registry.npmjs.org/@webassemblyjs/wasm-edit/-/wasm-edit-1.14.1.tgz -> webassemblyjs-wasm-edit-1.14.1.tgz
	https://registry.npmjs.org/@webassemblyjs/wasm-gen/-/wasm-gen-1.14.1.tgz -> webassemblyjs-wasm-gen-1.14.1.tgz
	https://registry.npmjs.org/@webassemblyjs/wasm-opt/-/wasm-opt-1.14.1.tgz -> webassemblyjs-wasm-opt-1.14.1.tgz
	https://registry.npmjs.org/@webassemblyjs/wasm-parser/-/wasm-parser-1.14.1.tgz -> webassemblyjs-wasm-parser-1.14.1.tgz
	https://registry.npmjs.org/@webassemblyjs/wast-printer/-/wast-printer-1.14.1.tgz -> webassemblyjs-wast-printer-1.14.1.tgz
	https://registry.npmjs.org/webpack/-/webpack-5.96.1.tgz
	https://registry.npmjs.org/webpack-dev-middleware/-/webpack-dev-middleware-6.1.3.tgz
	https://registry.npmjs.org/webpack-hot-middleware/-/webpack-hot-middleware-2.26.1.tgz
	https://registry.npmjs.org/webpack-sources/-/webpack-sources-3.2.3.tgz
	https://registry.npmjs.org/webpack-virtual-modules/-/webpack-virtual-modules-0.6.2.tgz
	https://registry.npmjs.org/whatwg-encoding/-/whatwg-encoding-2.0.0.tgz
	https://registry.npmjs.org/which/-/which-1.3.1.tgz
	https://registry.npmjs.org/which/-/which-2.0.2.tgz
	https://registry.npmjs.org/which/-/which-5.0.0.tgz
	https://registry.npmjs.org/which/-/which-6.0.1.tgz
	https://registry.npmjs.org/which-boxed-primitive/-/which-boxed-primitive-1.1.1.tgz
	https://registry.npmjs.org/which-builtin-type/-/which-builtin-type-1.2.1.tgz
	https://registry.npmjs.org/which-collection/-/which-collection-1.0.2.tgz
	https://registry.npmjs.org/which-module/-/which-module-2.0.1.tgz
	https://registry.npmjs.org/which-typed-array/-/which-typed-array-1.1.21.tgz
	https://registry.npmjs.org/widest-line/-/widest-line-2.0.1.tgz
	https://registry.npmjs.org/word-wrap/-/word-wrap-1.2.5.tgz
	https://registry.npmjs.org/workerpool/-/workerpool-9.3.4.tgz
	https://registry.npmjs.org/wrap-ansi/-/wrap-ansi-5.1.0.tgz
	https://registry.npmjs.org/wrap-ansi/-/wrap-ansi-6.2.0.tgz
	https://registry.npmjs.org/wrap-ansi/-/wrap-ansi-7.0.0.tgz
	https://registry.npmjs.org/wrap-ansi/-/wrap-ansi-8.1.0.tgz
	https://registry.npmjs.org/wrappy/-/wrappy-1.0.2.tgz
	https://registry.npmjs.org/write-file-atomic/-/write-file-atomic-2.4.3.tgz
	https://registry.npmjs.org/write-file-atomic/-/write-file-atomic-3.0.3.tgz
	https://registry.npmjs.org/write-file-atomic/-/write-file-atomic-4.0.2.tgz
	https://registry.npmjs.org/write-file-atomic/-/write-file-atomic-7.0.1.tgz
	https://registry.npmjs.org/ws/-/ws-7.5.11.tgz
	https://registry.npmjs.org/ws/-/ws-8.21.0.tgz
	https://registry.npmjs.org/xcase/-/xcase-2.0.1.tgz
	https://registry.npmjs.org/xdg-basedir/-/xdg-basedir-3.0.0.tgz
	https://registry.npmjs.org/xml/-/xml-1.0.1.tgz
	https://registry.npmjs.org/xmlbuilder/-/xmlbuilder-15.1.1.tgz
	https://registry.npmjs.org/@xmldom/xmldom/-/xmldom-0.8.13.tgz -> xmldom-xmldom-0.8.13.tgz
	https://registry.npmjs.org/@xmldom/xmldom/-/xmldom-0.9.10.tgz -> xmldom-xmldom-0.9.10.tgz
	https://registry.npmjs.org/xtend/-/xtend-4.0.2.tgz
	https://registry.npmjs.org/@xtuc/ieee754/-/ieee754-1.2.0.tgz -> xtuc-ieee754-1.2.0.tgz
	https://registry.npmjs.org/@xtuc/long/-/long-4.2.2.tgz -> xtuc-long-4.2.2.tgz
	https://registry.npmjs.org/y18n/-/y18n-4.0.3.tgz
	https://registry.npmjs.org/y18n/-/y18n-5.0.8.tgz
	https://registry.npmjs.org/yallist/-/yallist-2.1.2.tgz
	https://registry.npmjs.org/yallist/-/yallist-3.1.1.tgz
	https://registry.npmjs.org/yallist/-/yallist-4.0.0.tgz
	https://registry.npmjs.org/yallist/-/yallist-5.0.0.tgz
	https://registry.npmjs.org/yaml/-/yaml-1.10.2.tgz
	https://registry.npmjs.org/yaml/-/yaml-2.9.0.tgz
	https://registry.npmjs.org/yargs/-/yargs-13.3.2.tgz
	https://registry.npmjs.org/yargs/-/yargs-15.4.1.tgz
	https://registry.npmjs.org/yargs/-/yargs-17.7.2.tgz
	https://registry.npmjs.org/yargs-parser/-/yargs-parser-13.1.2.tgz
	https://registry.npmjs.org/yargs-parser/-/yargs-parser-18.1.3.tgz
	https://registry.npmjs.org/yargs-parser/-/yargs-parser-21.1.1.tgz
	https://registry.npmjs.org/yargs-unparser/-/yargs-unparser-2.0.0.tgz
	https://registry.npmjs.org/yauzl/-/yauzl-2.10.0.tgz
	https://registry.npmjs.org/yauzl/-/yauzl-3.4.0.tgz
	https://registry.npmjs.org/yn/-/yn-3.1.1.tgz
	https://registry.npmjs.org/yocto-queue/-/yocto-queue-0.1.0.tgz
	https://registry.npmjs.org/yocto-queue/-/yocto-queue-1.2.2.tgz
	https://registry.npmjs.org/yoctocolors/-/yoctocolors-2.1.2.tgz
	https://registry.npmjs.org/zod/-/zod-3.23.8.tgz
	https://registry.npmjs.org/zod/-/zod-4.3.6.tgz
"
SRC_URI="
	https://github.com/signalapp/Signal-Desktop/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz
	${PNPM_TARBALLS}
	https://registry.npmjs.org/pnpm/-/pnpm-${PNPM_PV}.tgz
	https://build-artifacts.signal.org/libraries/ringrtc-desktop-build-v${RINGRTC_PV}.tar.gz -> signal-ringrtc-desktop-${RINGRTC_PV}.tar.gz
	sqlcipher-source? (
		https://github.com/signalapp/node-sqlcipher/archive/refs/tags/v${SQLCIPHER_PV}.tar.gz -> node-sqlcipher-${SQLCIPHER_PV}.tar.gz
		${CARGO_CRATE_URIS}
	)
	libsignal-source? (
		https://github.com/signalapp/libsignal/archive/refs/tags/v${LIBSIGNAL_PV}.tar.gz -> libsignal-${LIBSIGNAL_PV}.tar.gz
		https://github.com/google/boringssl/archive/${BSSL_COMMIT}.tar.gz -> boringssl-${BSSL_COMMIT:0:7}.tar.gz
		${CARGO_CRATE_URIS}
	)
"
S="${WORKDIR}/Signal-Desktop-${PV}"

# Signal Desktop itself is AGPL-3.0-only; the bundled npm dependency tree and the
# from-source native modules' vendored crates all carry permissive licenses
# compatible with (and subsumed by) AGPL-3, so the app's own license is declared
# here rather than the full union (as with net-im/zulip-desktop).
LICENSE="AGPL-3"
SLOT="0"
# Prebuilt native modules (libsignal-client, ringrtc, sqlcipher) are amd64-only,
# same as net-im/signal-desktop-bin.
KEYWORDS="-* amd64"

# Build @signalapp/{sqlcipher,libsignal-client}'s native modules from source
# instead of shipping their prebuilt .node. Both off by default: the prebuilts
# (SLSA-provenance-backed on npm) keep the build lean. libsignal-source roughly
# doubles the build (a full BoringSSL-fork compile + ~25min cargo on top).
IUSE="sqlcipher-source libsignal-source"

# System Electron 43 supplies the chromium/GUI runtime (it pulls the X11/GTK/nss
# stack). The @signalapp native .node modules ship prebuilt; the ringrtc prebuilt
# additionally links pulseaudio + the audio codec libraries below (unlike the
# -bin package, which bundles those under /opt/Signal).
RDEPEND="
	dev-util/electron-bin:${ELECTRON_SLOT}
	>=app-accessibility/at-spi2-core-2.46.0:2
	dev-libs/expat
	dev-libs/glib:2
	dev-libs/nspr
	dev-libs/nss
	>=media-fonts/noto-emoji-20231130
	media-libs/alsa-lib
	media-libs/flac
	media-libs/libogg
	media-libs/libpulse
	media-libs/libsndfile
	media-libs/libvorbis
	media-libs/mesa[opengl]
	media-libs/opus
	media-sound/lame
	media-sound/mpg123-base
	net-print/cups
	sys-apps/dbus
	virtual/udev
	x11-libs/cairo
	x11-libs/gtk+:3
	x11-libs/libX11
	x11-libs/libxcb
	x11-libs/libxkbcommon
	x11-libs/libXcomposite
	x11-libs/libXdamage
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libXrandr
	x11-libs/pango
"
# node runs the pinned pnpm + the build; python runs the lock-rewrite helper.
# Nothing is fetched in-sandbox -- deps are pre-fetched distfiles and Electron is
# a system dep, so the build is fully offline.
BDEPEND="
	net-libs/nodejs
	${PYTHON_DEPS}
	sqlcipher-source? ( ${RUST_DEPEND} )
	libsignal-source? (
		${RUST_DEPEND}
		dev-build/cmake
		dev-libs/protobuf
		llvm-core/clang
	)
"

# Prebuilt native .node modules -- suppress the "not a Gentoo-built binary" QA
# notices for the shipped prebuilds (libsignal-client, sqlcipher, ringrtc).
QA_PREBUILT="
	usr/lib/${PN}/node_modules/@signalapp/*/build/*/*.node
	usr/lib/${PN}/node_modules/@signalapp/*/prebuilds/*/*.node
"

# Referenced by literal name, not ${P}: both patches applied to 8.20.0 with zero
# fuzz, so they are shared with 8.19.0 rather than copied per version. The version
# in the filename marks the release they were last rebased against -- add a newly
# stamped file only when a patch actually drifts.
PATCHES=(
	# Pin the auto-updater off: Signal is updated via emerge, never in-place.
	"${FILESDIR}"/signal-desktop-8.19.0-disable-updater.patch
	# Drop @signalapp/types' publint/attw checks -- they pack via corepack, which
	# would fetch pnpm over the network (impossible in the sandbox).
	"${FILESDIR}"/signal-desktop-8.19.0-types-offline-build.patch
)

pkg_setup() {
	python-any-r1_pkg_setup
}

# Vendor the union of the sqlcipher + libsignal crate sets for the from-source
# USE flags. This is cargo_src_unpack's crate path scoped to the .crate files --
# calling the eclass function directly would also `unpack` every one of the
# ~2000 pnpm .tgz distfiles that must stay in DISTDIR for the offline install.
# Both flags share one CRATES/GIT_CRATES set, so ${A} carries the whole union
# under either; cargo then builds only what each Cargo.lock references.
signal_cargo_vendor() {
	mkdir -p "${ECARGO_VENDOR}" || die
	local archive shasum pkg crates=()
	for archive in ${A}; do
		[[ ${archive} == *.crate ]] && crates+=( "${archive}" )
		# git-crate archives -> ${WORKDIR}/<dir>, where cargo_gen_config's
		# [patch] points them (signal-tokenizer; plus boring/curve25519-dalek/
		# spqr under libsignal-source).
		[[ ${archive} == *.gh.tar.gz ]] && unpack "${archive}"
	done
	pushd "${DISTDIR}" >/dev/null || die
	printf '%s\0' "${crates[@]}" | xargs -0 -n1 tar -x -C "${ECARGO_VENDOR}" -f || die
	while read -rd '' shasum archive; do
		pkg=${archive%.crate}
		printf '{\n\t"package": "%s",\n\t"files": {}\n}\n' "${shasum}" \
			> "${ECARGO_VENDOR}/${pkg}/.cargo-checksum.json" || die
	done < <(sha256sum -z "${crates[@]}" || die)
	popd >/dev/null || die
	cargo_gen_config
}

# libsignal-source only: stage the google/boringssl checkout into the signalapp
# boring fork's vendored submodule slot, then redirect libsignal's crates-io git
# patches (boring, boring-sys, curve25519-dalek) to the local vendored dirs.
# Lifted from GURU dev-libs/libsignal-ffi (same boring commit). cargo_gen_config
# already emitted the per-git-URL [patch.'<url>'] tables; this appends the
# distinct [patch.crates-io] table libsignal's own Cargo.toml patches through.
# The boring-*/boring-sys/deps path disambiguates the boring fork dir from the
# sibling boringssl-* archive that boring-* alone would also match.
libsignal_stage_boringssl() {
	pushd "${WORKDIR}"/boring-*/boring-sys/deps >/dev/null || die
	rmdir boringssl || die
	mv "${WORKDIR}/boringssl-${BSSL_COMMIT}" boringssl || die
	popd >/dev/null || die
	local crate crate_uri commit crate_dir host patches=""
	for crate in curve25519-dalek boring{,-sys}; do
		IFS=';' read -r crate_uri commit crate_dir host <<< "${GIT_CRATES[${crate}]}"
		: "${crate_dir:=${crate}-%commit%}"
		patches+="${crate} = { path = \"${WORKDIR}/${crate_dir//%commit%/${commit}}\" };;"
	done
	printf -- '[patch.crates-io]\n%s\n' "${patches//;;/$'\n'}" \
		>> "${CARGO_HOME}/config.toml" || die
}

src_unpack() {
	# Only the upstream source and the pnpm CLI are unpacked; the per-dependency
	# pnpm tarballs and the ringrtc prebuilt stay in DISTDIR, consumed below.
	unpack "${P}.tar.gz"
	unpack "pnpm-${PNPM_PV}.tgz"
	use sqlcipher-source && unpack "node-sqlcipher-${SQLCIPHER_PV}.tar.gz"
	if use libsignal-source; then
		unpack "libsignal-${LIBSIGNAL_PV}.tar.gz"
		unpack "boringssl-${BSSL_COMMIT:0:7}.tar.gz"
	fi
	# One vendor pass covers both flags (shared crate union). The boringssl
	# staging needs the boring git-crate unpacked first, so it runs after.
	if use sqlcipher-source || use libsignal-source; then
		signal_cargo_vendor
	fi
	use libsignal-source && libsignal_stage_boringssl
}

src_prepare() {
	default

	# libsignal-source: boring-sys builds the staged BoringSSL with its
	# post-quantum patch. We pre-apply it and set BORING_BSSL_ASSUME_PATCHED=1 in
	# src_compile so boring-sys does not try to patch (and re-fetch) it itself.
	# git init: boring-sys's build applies the patch via git and reads the tree.
	if use libsignal-source; then
		cd "${WORKDIR}"/boring-*/boring-sys/deps/boringssl || die
		git init -q . || die
		eapply "${WORKDIR}"/boring-*/boring-sys/patches/boring-pq.patch
		cd "${S}" || die
	fi

	# Assemble node_modules offline from the per-dependency SRC_URI tarballs:
	# rewrite every pnpm-lock resolution to its local distfile, then let the
	# pinned pnpm install from those with no network.
	#   --config.node-linker=hoisted         flat node_modules (workspace deps
	#                                         become relative symlinks into
	#                                         packages/, shipped in src_install).
	#                                         MUST stay hoisted: the isolated (pnpm
	#                                         default) layout is a .pnpm symlink
	#                                         farm that portage cannot merge --
	#                                         its image->live merge can't replace a
	#                                         directory with a symlink, so every
	#                                         node_modules/<pkg> symlink lands as
	#                                         <pkg>.backup.0000 and the app dies at
	#                                         runtime with "Cannot find module
	#                                         @signalapp/libsignal-client". hoisted
	#                                         ships mostly real dirs, which merges.
	#   --config.verify-deps-before-run=false pnpm 11's verifyDepsBeforeRun is
	#                                         `prompt` here and would abort a
	#                                         non-interactive run; these two
	#                                         --config flags are also required on
	#                                         every `pnpm run` below (env/.npmrc
	#                                         are ignored by pnpm 11)
	#   --frozen-lockfile  install exactly the committed lockfile (no re-resolve)
	#   --offline          turn any un-rewritten dep into an error, not a fetch
	#   --ignore-scripts   skip the postinstall (electron-builder install-app-deps
	#                      + the electron binary download) and ringrtc's
	#                      fetch-prebuild download; patches still apply
	# The source ships pnpm's patchedDependencies under patches/, applied here.
	#
	# The hoisted linker occasionally loses a temp->final rename when it nests a
	# second esbuild under node_modules/vite/node_modules/ (Signal ships esbuild
	# 0.25.12 AND 0.27.4): `ERR_PNPM_ENOENT ... rename '.../_tmp_NNN' -> '.../esbuild'`,
	# ~1 install in 6 (pnpm #10179, unfixed through v11 -- we're on the pinned
	# 11.5.2). It's transient: a clean node_modules + retry succeeds. Isolated
	# would dodge it but doesn't survive the portage merge (above), so we keep
	# hoisted and retry the race instead. 5 attempts drives ~1/6 to ~1/7776.
	"${PYTHON}" "${FILESDIR}"/pnpm-vendor-lock.py pnpm-lock.yaml "${DISTDIR}" || die
	local -x HOME="${T}"
	local -x npm_config_update_notifier="false"
	local -x CI="true"
	local attempt
	for attempt in 1 2 3 4 5; do
		rm -rf node_modules packages/*/node_modules sticker-creator/node_modules || die
		node "${WORKDIR}/package/bin/pnpm.cjs" \
			--config.node-linker=hoisted --config.verify-deps-before-run=false \
			install --frozen-lockfile --offline --ignore-scripts \
			--store-dir "${T}/pnpm-store" 2>&1 | tee "${T}/pnpm-install.log"
		[[ ${PIPESTATUS[0]} -eq 0 ]] && break
		grep -q ERR_PNPM_ENOENT "${T}/pnpm-install.log" \
			|| die "pnpm install failed (not the known hoisted rename race)"
		[[ ${attempt} -eq 5 ]] \
			&& die "pnpm install kept losing the esbuild-rename race (5 attempts)"
		ewarn "pnpm install lost the hoisted esbuild-rename race; retrying (${attempt}/5)"
	done
	# (ringrtc's prebuilt is placed in src_compile, after prune -- see there.)
}

src_compile() {
	local -x HOME="${T}"
	local -x npm_config_update_notifier="false"
	local -x CI="true"
	local -x SIGNAL_ENV="production"
	# get-expire-time bakes a build date from `git show`; the source tarball has
	# no .git, so give it SOURCE_DATE_EPOCH (the GitHub archive preserves the tag
	# commit date as the file mtime). Determines the build's 90-day expiration.
	local -x SOURCE_DATE_EPOCH
	SOURCE_DATE_EPOCH="$(stat -c %Y package.json)" || die
	local pnpm=(
		node "${WORKDIR}/package/bin/pnpm.cjs"
		--config.node-linker=hoisted --config.verify-deps-before-run=false
	)

	# Signal's package.json scripts call `pnpm ...` internally (e.g.
	# build:rolldown:prod = `pnpm build:rolldown --minify`). Those resolve `pnpm`
	# from PATH -- the system corepack shim, which tries to DOWNLOAD pnpm 11.5.2
	# over the network. Shim `pnpm` to the vendored one (config flags baked in),
	# first on PATH, so every nested call stays offline.
	mkdir -p "${T}/pnpm-bin"
	printf '#!/bin/sh\nexec node "%s" --config.node-linker=hoisted --config.verify-deps-before-run=false "$@"\n' \
		"${WORKDIR}/package/bin/pnpm.cjs" > "${T}/pnpm-bin/pnpm" || die
	chmod +x "${T}/pnpm-bin/pnpm" || die
	local -x PATH="${T}/pnpm-bin:${PATH}"

	# Workspace TS packages ship no dist/ (their prepare/preinstall build was
	# skipped by --ignore-scripts). @signalapp/windows-ucv is require()d
	# unconditionally by the main process on Linux, so build both dists.
	"${pnpm[@]}" --filter @signalapp/types --filter @signalapp/windows-ucv \
		run build || die "workspace package build failed"

	# Minimal app-producing subset: `generate` (build:protobuf, build:emoji-data,
	# build:rolldown:prod, then icu-types/compact-locales/styles/get-expire-time/
	# policy-files/db-schema). Skips electron-builder's build:release (AppImage).
	"${pnpm[@]}" run generate || die "signal build (generate) failed"

	# In-app sticker-pack creator (its dist/ is shipped by build.files).
	"${pnpm[@]}" --filter signal-art-creator run build \
		|| die "sticker-creator build failed"

	# USE=sqlcipher-source: build @signalapp/sqlcipher's native N-API addon from
	# the upstream source (Rust crypto staticlib via cargo + C++ addon + bundled
	# SQLCipher amalgamation via node-gyp), offline against the vendored crates and
	# system node headers. Built BEFORE prune (node-gyp + node-addon-api are still
	# in node_modules) and stashed in ${T}; the actual placement into node_modules
	# happens after prune (below), like ringrtc, since prune restores the prebuilt.
	use sqlcipher-source && sqlcipher_build_native

	# USE=libsignal-source: build @signalapp/libsignal-client's native cdylib from
	# the upstream libsignal checkout (neon bridge + the BoringSSL fork), a
	# standalone cargo build in ${WORKDIR} that does not touch node_modules -- so
	# order vs prune is irrelevant for the build; only the slot-in below must be
	# post-prune. Stashes nothing: it writes straight to target/, slotted after.
	use libsignal-source && libsignal_build_native

	# Drop devDependencies so src_install ships a lean runtime node_modules
	# (~220M vs ~1.5G). Keeps the prebuilt .node modules and the runtime
	# workspace deps; --ignore-scripts avoids re-running the postinstall.
	"${pnpm[@]}" --config.confirm-modules-purge=false \
		prune --prod --ignore-scripts || die "prune --prod failed"

	# Place the ringrtc prebuilt native lib AFTER prune: prune re-links
	# @signalapp/ringrtc from the store (no build/*.node in it) and would wipe an
	# earlier placement. Its loader is dist/ringrtc/Native.js ->
	# require('../../build/<platform>/libringrtc-<arch>.node'); runtime-only, so
	# it isn't needed earlier. --no-same-owner: the tarball records a uid/gid a
	# root build (CI) can't restore -- harmless for the portage user, safe always.
	tar --no-same-owner -xf "${DISTDIR}/signal-ringrtc-desktop-${RINGRTC_PV}.tar.gz" \
		-C node_modules/@signalapp/ringrtc/ || die "ringrtc prebuilt placement failed"

	# Slot the from-source sqlcipher .node over the prune-restored prebuilt.
	# node-gyp-build resolves prebuilds/<platform>-<arch>/*.node at runtime.
	if use sqlcipher-source; then
		cp "${T}"/sqlcipher.node \
			node_modules/@signalapp/sqlcipher/prebuilds/linux-x64/@signalapp+sqlcipher.node \
			|| die "sqlcipher native placement failed"
	fi

	# Same for libsignal-client: node-gyp-build loads its prebuilds/linux-x64
	# .node at runtime; overwrite the prune-restored prebuilt with our cdylib.
	# Strip it (CARGO_PROFILE_RELEASE_DEBUG=1 leaves a ~253M binary; upstream
	# ships it stripped, and portage won't strip a QA_PREBUILT path) -> ~24M.
	if use libsignal-source; then
		local libsignal_node=node_modules/@signalapp/libsignal-client/prebuilds/linux-x64/@signalapp+libsignal-client.node
		cp "${WORKDIR}/libsignal-${LIBSIGNAL_PV}/target/$(rust_abi)/release/libsignal_node.so" \
			"${libsignal_node}" || die "libsignal native placement failed"
		${STRIP:-strip} "${libsignal_node}" || die
	fi
}

# Build the sqlcipher N-API addon from source, fully offline, and stash the
# stripped .node in ${T}. node-gyp, its deps, and node-addon-api resolve from
# Signal's flat (hoisted) node_modules; cargo builds deps/extension from the
# vendored crates (CARGO_HOME set by cargo_gen_config in src_unpack).
sqlcipher_build_native() {
	local src="${WORKDIR}/node-sqlcipher-${SQLCIPHER_PV}"
	# binding.gyp does require('node-addon-api'); make it resolvable from the
	# node-sqlcipher source tree (which has no node_modules of its own).
	mkdir -p "${src}/node_modules" || die
	ln -snf "${S}/node_modules/node-addon-api" "${src}/node_modules/node-addon-api" || die
	local -x NODE_PATH="${S}/node_modules"
	local -x npm_config_nodedir="${EPREFIX}/usr"
	einfo "Building @signalapp/sqlcipher native addon from source"
	( cd "${src}" && node "${S}/node_modules/node-gyp/bin/node-gyp.js" rebuild \
		--nodedir="${EPREFIX}/usr" --offline ) || die "sqlcipher node-gyp build failed"
	cp "${src}/build/Release/node_sqlcipher.node" "${T}/sqlcipher.node" || die
	# Match upstream's `prebuildify --strip`; portage won't strip a QA_PREBUILT path.
	${STRIP:-strip} "${T}/sqlcipher.node" || die
}

# Build @signalapp/libsignal-client's native cdylib (libsignal_node.so) from the
# upstream libsignal checkout, fully offline against the vendored crates + staged
# BoringSSL. A plain cargo cdylib via neon -- no node-gyp/--nodedir (the .node is
# N-API, ABI-stable across node/electron). The slot-in in src_compile strips it.
libsignal_build_native() {
	local s_ls="${WORKDIR}/libsignal-${LIBSIGNAL_PV}"
	# boring-sys: use the staged BoringSSL as-is (patched in src_prepare), don't
	# let it fetch/patch its own copy. Glob to an array first -- a plain
	# assignment does NOT expand the boring-*/ wildcard (it would leave a literal
	# '*' in the path); array assignment does.
	local bssl_src
	bssl_src=( "${WORKDIR}"/boring-*/boring-sys/deps/boringssl )
	local -x BORING_BSSL_SOURCE_PATH="${bssl_src[0]}"
	local -x BORING_BSSL_ASSUME_PATCHED=1
	# cmake-rs v1.49 workaround (upstream): empty CMAKE_SYSTEM_NAME keeps it from
	# forcing a cross-compile toolchain for the native build.
	local -x CMAKE_ARGS='-DCMAKE_SYSTEM_NAME='
	einfo "Building @signalapp/libsignal-client native cdylib from source"
	# --cfg tokio_unstable is REQUIRED (libsignal uses tokio unstable metrics; the
	# build fails without it). --target $(rust_abi) is the RUST target triple
	# (x86_64-unknown-linux-gnu) -- NOT ${CHOST} (x86_64-pc-linux-gnu, the GCC
	# triple, which rustc rejects); output lands under target/$(rust_abi)/release/.
	cd "${s_ls}" || die
	CARGO_PROFILE_RELEASE_DEBUG=1 CARGO_PROFILE_RELEASE_LTO=thin \
		RUSTFLAGS="--cfg tokio_unstable" \
		cargo build --offline --release --target "$(rust_abi)" -p libsignal-node \
			--features log/release_max_level_info || die "libsignal build failed"
	cd "${S}" || die
}

src_install() {
	local dest="/usr/lib/${PN}"
	dodir "${dest}"

	# Install the built, pruned app tree (mirrors electron-builder build.files,
	# linux-relevant subset). cp -a preserves the relative workspace symlinks
	# node_modules/@signalapp/{types,windows-ucv,mute-state-change} ->
	# ../../packages/*, which resolve once packages/ is shipped alongside.
	local item
	for item in \
		package.json bundles config _locales stylesheets images fonts sounds \
		build node_modules packages
	do
		cp -a "${item}" "${ED}${dest}/" || die "installing ${item} failed"
	done
	# Top-level HTML entrypoints. The exact set drifts between versions (8.19.0
	# dropped settings.html), so ship whatever is present rather than enumerate.
	cp -a ./*.html "${ED}${dest}/" || die "installing html entrypoints failed"
	dodir "${dest}/sticker-creator"
	cp -a sticker-creator/dist "${ED}${dest}/sticker-creator/" || die

	# Launch under system Electron 43; electron reads package.json -> bundles/main.js.
	# NODE_ENV=production selects config/production.json + the generated
	# local-production.json (else the `config` package defaults to development).
	make_wrapper "${PN}" "env NODE_ENV=production electron-${ELECTRON_SLOT} ${dest}"

	newicon -s 512 build/icons/png/512x512.png "${PN}.png"
	# %u + the sgnl:// / signalcaptcha:// scheme handlers let the browser hand
	# Signal links (contact and group invites, the registration captcha callback)
	# back to the app. Signal registers both via app.setAsDefaultProtocolClient and
	# reads the URL off argv on second-instance (the Linux path), so the launcher
	# only has to pass it (%u) and advertise the MIME types.
	#
	# StartupWMClass must equal the app_id Electron emits so the shell ties the
	# running window to this .desktop for its icon (native-Wayland Electron has no
	# per-window icon -- the compositor keys off the xdg_toplevel app_id). Electron
	# derives it from the app name lowercased, not productName "Signal": the main
	# process only sets a Windows AUMID, so the Linux fallback is "signal" -- which
	# is exactly the StartupWMClass upstream's own electron-builder config ships.
	make_desktop_entry "${PN} %u" "Signal" "${PN}" "Network;InstantMessaging;Chat;" \
		$'MimeType=x-scheme-handler/sgnl;x-scheme-handler/signalcaptcha;\nStartupWMClass=signal'
}

pkg_postinst() {
	xdg_pkg_postinst
}
