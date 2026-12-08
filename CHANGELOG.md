# Changelog

## [2026-12-08] - ci

### CI/CD
- `scout-cves` prints every fixable MEDIUM+ finding before the HIGH/CRITICAL gate, so mediums show
  in the job log. The gate is unchanged. A fresh build on 2026-12-08 has no fixable MEDIUM+ (Trivy)
  and passes the Scout gate.

## [2026-12-07] - busybox from edge

### Security
- `busybox`, `busybox-binsh`, `ssl_client` 1.37.0-r32 -> **1.38.0-r9** from Alpine edge
  (CVE-2026-140044, HIGH, failed `scout-cves` on master #1065). v3.24 has no fixed build yet;
  the three share one origin and move together, and the build asserts >= 1.38.0-r9. Remove once
  v3.24 ships it.

## [2026-12-07] - spec bump

### Changed
- `AWS_SPEC_VERSION` 273.0.0 -> **275.0.0**. `cfndsl` 1.9.5 is still the latest gem.

## [2026-11-30] - README badges

### Changed
- `README.md`: Publish Docker badge moved to the current `actions/workflows/` URL; added Docker
  pulls, image version, image size, upstream `cfndsl` gem, license, and Trivy / Docker Scout badges.

## [2026-11-23] - spec bump

### Changed
- `AWS_SPEC_VERSION` 272.0.0 -> **273.0.0**. `cfndsl` 1.9.5 is still the latest gem.

## [2026-11-16] - git from edge

### Security
- `git` 2.54.1-r0 -> **2.56.1-r0** from Alpine edge (CVE-2026-105437, HIGH, failed `scout-cves`
  on master). v3.24 has no fixed build yet; git is installed from v3.24 first so its library
  deps stay there, then upgraded alone from edge, and the build asserts >= 2.56.1-r0. Remove
  once v3.24 ships it.

## [2026-11-16] - spec bump

### Changed
- `AWS_SPEC_VERSION` 269.0.0 -> **272.0.0**. `cfndsl` 1.9.5 is still the latest gem.

## [2026-11-10] - ci

### CI/CD
- `docker-scout` pin 1.28.0 -> **1.29.0** in `scout-cves`.

## [2026-11-10] - musl from edge

### Security
- `musl` + `musl-utils` 1.2.6-r3 -> **1.2.6-r6** from Alpine edge (CVE-2026-107891, HIGH,
  the last Scout HIGH). v3.24 has no fixed build yet; the build asserts >= r6. Remove once v3.24
  ships it.
  The step sits after the gem build: `build-base` pulls musl-dev 1.2.6-r3, which would pin musl
  back to r3.

## [2026-11-10] - security rebuild

### Security
- Rebuild only, no Dockerfile change. Alpine v3.24 now ships `zlib` 1.4-r0 (CVE-2026-4738,
  CRITICAL, was 1.3.2-r1) and `libexpat` 2.10.0-r0; `apk upgrade` picks both up.
- `musl` stays 1.2.6-r3 (CVE-2026-107891): no newer build in v3.24 yet.

## [2026-10-28] - ci

### CI/CD
- `docker-scout` pin 1.24.0 -> **1.28.0** in `scout-cves`.
- python3 CVE-2026-115557 cleared by rebuild (pipeline 920): Alpine v3.24 backported 3.14.10-r1
  (peterk/work#50).

## [2026-10-27] - security

### Security
- `json` default gem 2.9.1 -> **2.21.2** (CVE-2026-54696, generator heap overflow; fixed 2.19.9,
  held on 2.x). Loaded via the existing `RUBYLIB` override, and the build asserts the runtime version.
- `py3-pip` removed after installing awscli. Nothing needs pip at runtime; this drops
  CVE-2026-13346 (pip < 26.2.0). Upgrading pip instead was rejected: pip 26.2 ships an SBOM that
  exposes its vendored msgpack/setuptools/urllib3 to Trivy as 4 HIGH findings.
- Not fixed: CVE-2026-115557 (python3 `ssl`, fixed in 3.14.10-r0, Alpine edge only). Waiting for
  the v3.24 backport, peterk/work#50.

## [2026-10-26] - spec bump

### Changed
- `AWS_SPEC_VERSION` 268.0.0 -> **269.0.0**. `cfndsl` 1.9.5 is still the latest gem.
- GitHub and GitLab `master` reconciled. GitHub had PR merges #6 and #7 that GitLab only had as
  content; a no-content merge now records them, so both remotes fast-forward to the same commit.
- Released as `v1.9.5+spec.269.0.0`. Spec-only bumps keep the gem version and add the spec as
  build metadata.

### Fixed
- All GitLab CI jobs pinned to the `fedora-desktop` (x86_64) runner. Untagged jobs were picked up
  by the arm64 `cryptotrader-runner`, which failed `scout-cves` (amd64 binary) and pushed an arm64
  image to the GitLab registry (pipeline 916).

## [2026-10-19] - spec bump

### Changed
- `AWS_SPEC_VERSION` 267.0.0 -> **268.0.0**. `cfndsl` 1.9.5 is still the latest gem.

## [2026-10-12] - spec bump

### Changed
- `AWS_SPEC_VERSION` 265.0.0 -> **267.0.0**. `cfndsl` 1.9.5 is still the latest gem.

## [2026-09-25] - spec bump

### Changed
- `AWS_SPEC_VERSION` 260.0.0 -> **265.0.0**. `cfndsl` 1.9.5 is still the latest gem.

### Security
- **resolv** CVE-2026-80212 (HIGH): default gem 0.6.2 updated to 0.8.0.
- **The erb patch never reached runtime.** erb and resolv are default gems, so a plain
  `require` loaded the stdlib copy (erb 4.0.4, resolv 0.6.2) even with the patched gem installed;
  deleting the stale gemspec only hid them from scanners. `RUBYLIB` now points at the patched
  libs, and the build asserts the loaded versions. rexml, uri and net-imap were already loading
  their patched versions.

The 2026-08-11 entry below was never merged or published, so this is the first release since
2026-06-22 and carries its spec-resolution fix.

## [2026-08-11] - version bump + spec-resolution fix

### Fixed
- **The CloudFormation resource specification download never reached the runtime user.**
  `cfndsl` resolves `$HOME/.cfndsl/resource_specification.json` and silently falls back to the
  spec bundled inside the gem when that file is absent (`lib/cfndsl/globals.rb`). The Dockerfile
  ran `cfndsl -u` as **root**, writing `/root/.cfndsl`, then switched to `USER gocd`
  (`HOME=/home/gocd`) — so the pinned version had no effect and the image used the gem's bundled
  spec. Verified against the published `pkumaschow/cfndsl:latest`: it resolves the bundled
  `cfndsl-1.7.3/lib/cfndsl/aws/resource_specification.json` at **237.0.0**, with `/root/.cfndsl`
  present but unreadable to `gocd` — ~16MB of downloaded spec carried and never used.
  Now written to `/home/gocd/.cfndsl`, chowned to `gocd`, and the version is asserted in the same
  layer so a silent fallback cannot return.

### Changed
- `cfndsl` gem 1.7.3 -> **1.9.5** (`Dockerfile` and `ci.sh`, which both hardcode it)
- `AWS_SPEC_VERSION` 7.1.0 -> **260.0.0**. The old value was the example from cfndsl's README
  (`cfndsl -u 7.1.0 --region ap-southeast-2`) rather than a deliberate pin; it predates most of
  the current AWS resource surface. Latest spec at time of change carries 1,662 resource types.

### Verified
- Image built locally; as the `gocd` runtime user `CfnDsl.specification_file` resolves
  `/home/gocd/.cfndsl/resource_specification.json` at **260.0.0**, with `cfndsl 1.9.5`.

## [2026-06-22] - security rebuild (`pkumaschow/cfndsl:latest`, `gitlab.homelab.com:5050/peterk/cfndsl:latest`)

### Security
- Security refresh — the published image was ~2 months stale and Docker Scout flagged fixable
  HIGH/MEDIUM CVEs. A fresh rebuild clears them; verified with local trivy: **0 fixable
  HIGH/MEDIUM remaining**.
- No Dockerfile change required — the existing `apk upgrade`, `gem update rexml uri net-imap`, erb
  pin (≥4.0.4.1), stale-gemspec removal, and `urllib3>=2.7.0` already remediate the newly-surfaced
  CVEs on rebuild. Cleared: libcrypto3/libssl3, libexpat, musl, nghttp2-libs, libcurl, xz-libs
  (OS); **erb** (CVE-2026-41316); **net-imap** (CVE-2026-42245, CVE-2026-42246, CVE-2026-47240);
  **urllib3** (CVE-2026-44431, CVE-2026-44432). This entry exists to trigger the CI rebuild + push.

## [Unreleased]

### Changed
- Base image updated from `ruby:3-alpine3.17` to `ruby:3-alpine` (EOL Alpine 3.17 replaced with latest)
- `apk upgrade --no-cache` added to apply all OS-level security patches at build time
- cfndsl: 1.4.0 → 1.7.3
- `py-pip` → `py3-pip` (deprecated package removed in newer Alpine)
- `pip install` → `pip3 install --no-cache-dir --break-system-packages` (modern pip invocation)
- `apk add` consolidated and cleaned up; removed separate `apk update` and `apk add --upgrade apk-tools` calls
- `--no-document` added to gem installs (reduces image size)
- aws-sdk pinned to latest at build time

### Security
- **CVE-2025-15467** (CRITICAL) — OpenSSL: Remote code execution via oversized Initialization Vector; fixed by `apk upgrade` → `libcrypto3`/`libssl3`
- **CVE-2025-26519** (HIGH) — musl libc: buffer overflow; fixed by `apk upgrade` → `musl`
- **CVE-2024-49761** (HIGH) — rexml: XDoS via crafted XML; fixed by `gem update rexml`
- **CVE-2025-61594** (HIGH) — uri gem: vulnerability in URI parsing; fixed by `gem update uri`
- **CVE-2026-24049** (HIGH) — wheel/setuptools: Path traversal in `wheel.cli.unpack` — chmod uses unsanitized archive filename; fixed by `pip3 install --upgrade wheel setuptools`

### CI/CD
- Replaced `elgohr/Publish-Docker-Github-Action` with `docker/build-push-action@v6`
- Updated `actions/checkout@master` → `@v4`
- Added Docker layer caching via GitHub Actions cache
- Added SLSA provenance attestation (`provenance: mode=max`) on main branch builds
- Added SBOM attestation (`sbom: true`) on main branch builds
- Integrated Docker Scout: vulnerability comparison on PRs, CVE recording on main
- Publish now triggers only on pushes to `main` (previously all branches/tags)
- Version tag (`pkumaschow/cfndsl:1.7.3`) now pushed alongside `latest`
- `CFNDSL_VERSION` moved to workflow-level `env` (single source of truth)
