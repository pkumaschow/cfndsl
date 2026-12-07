FROM ruby:3-alpine

ARG CFNDSL_VERSION="1.9.5"
ARG AWS_SPEC_VERSION="275.0.0"

# Cache-bust the apk-upgrade layer so each CI build pulls the latest
# Alpine security patches (CI passes APK_REFRESH=${{ github.run_id }}).
ARG APK_REFRESH=daily

# Upgrade OS packages (fixes libcrypto3/libssl3 CRITICAL, musl HIGH CVEs)
RUN apk upgrade --no-cache

# Patch bundled Ruby gem CVEs:
#   rexml      CVE-2024-49761
#   uri        CVE-2025-61594
#   erb        CVE-2026-41316   (4.0.4.1 has a native extension — needs build-base + ruby-dev)
#   net-imap   CVE-2026-42246, CVE-2026-42256
#   resolv     CVE-2026-80212
#   json       CVE-2026-54696   (fixed 2.19.9; held on 2.x, native extension)
#
# `gem update` installs the new versions under /usr/local/bundle/, but Ruby's
# bundled default/system gemspecs in /usr/local/lib/ruby/gems/.../specifications/
# (and /specifications/default/) are left behind — SCA scanners (Docker Scout,
# trivy) still flag those old gemspec files. Remove the stale ones so reports
# are clean.
#
# erb, resolv and json ship as default gems, and a plain `require` loads the stdlib
# copy even when a newer gem is installed — so the update alone never reaches
# runtime. RUBYLIB puts the patched libs ahead of stdlib (via stable symlinks,
# so the ENV survives version bumps); the final check fails the build otherwise.
ENV RUBYLIB=/opt/gem-overrides/erb:/opt/gem-overrides/resolv:/opt/gem-overrides/json
RUN apk add --no-cache --virtual .gem-build-deps build-base ruby-dev && \
    gem update rexml uri net-imap resolv --no-document && \
    gem install erb -v ">= 4.0.4.1, < 5.0" --no-document && \
    gem install json -v ">= 2.19.9, < 3.0" --no-document && \
    mkdir -p /opt/gem-overrides && \
    for g in erb resolv json; do \
      ln -s "$(ruby -e "puts Gem::Specification.select { |s| s.name == '$g' }.max_by(&:version).full_gem_path")/lib" /opt/gem-overrides/$g; \
    done && \
    RUBY_GEM_DIR=$(ruby -e 'puts Gem.default_dir') && \
    rm -f "$RUBY_GEM_DIR"/specifications/default/erb-*.gemspec && \
    rm -f "$RUBY_GEM_DIR"/specifications/default/resolv-*.gemspec && \
    rm -f "$RUBY_GEM_DIR"/specifications/default/json-*.gemspec && \
    rm -f "$RUBY_GEM_DIR"/specifications/net-imap-*.gemspec && \
    apk del .gem-build-deps && \
    ruby -rerb -rresolv -rjson -e 'abort "stale erb/resolv/json at runtime" if Gem::Version.new(ERB.version) < Gem::Version.new("4.0.4.1") || Gem::Version.new(Resolv::VERSION) < Gem::Version.new("0.8.0") || Gem::Version.new(JSON::VERSION) < Gem::Version.new("2.19.9")'

# musl CVE-2026-107891 (HIGH) is fixed in 1.2.6-r6, which only edge has; v3.24 is stuck on r3.
# Take musl + musl-utils (no deps) from edge alone, and assert the version so it can't no-op.
# Must come AFTER the gem build above: build-base pulls musl-dev 1.2.6-r3, which pins musl back to r3.
# Drop this once v3.24 ships >= 1.2.6-r6.
RUN apk upgrade --no-cache --repository=https://dl-cdn.alpinelinux.org/alpine/edge/main musl musl-utils && \
    test "$(apk version -t "$(apk info -e -v musl | sed 's/^musl-//')" 1.2.6-r6)" != "<"

# busybox CVE-2026-140044 (HIGH) is fixed in 1.38.0-r9, which only edge has; v3.24 is stuck on 1.37.0-r32.
# busybox, busybox-binsh and ssl_client share one origin and busybox-binsh pins busybox exactly,
# so all three move together (musl from edge above satisfies their libc dep). Assert the version.
# Drop this once v3.24 ships >= 1.38.0-r9.
RUN apk upgrade --no-cache --repository=https://dl-cdn.alpinelinux.org/alpine/edge/main busybox busybox-binsh ssl_client && \
    test "$(apk version -t "$(apk info -e -v busybox | sed 's/^busybox-//')" 1.38.0-r9)" != "<"

# urllib3>=2.7.0 pinned to fix CVE-2026-44431, CVE-2026-44432 (pulled in as awscli dep)
# py3-pip is removed once awscli is in: nothing needs pip at runtime, and it carries
# CVE-2026-13346 (pip < 26.2.0) plus vendored msgpack/setuptools/urllib3 that 26.2's SBOM exposes.
RUN apk add --no-cache bash groff less python3 py3-pip git zip && \
    pip3 install --no-cache-dir --break-system-packages awscli 'urllib3>=2.7.0' && \
    pip3 install --no-cache-dir --break-system-packages --upgrade wheel setuptools && \
    apk del --no-cache py3-pip && \
    ! python3 -m pip --version 2>/dev/null && \
    adduser -D -u 1000 gocd

# git CVE-2026-105437 (HIGH) is fixed in 2.56.1-r0, which only edge has; v3.24 is stuck on 2.54.1-r0.
# Installed from v3.24 above so git's library deps stay on v3.24; take git alone from edge
# (same sonames) and assert the version so it can't no-op.
# Drop this once v3.24 ships >= 2.56.1-r0.
RUN apk upgrade --no-cache --repository=https://dl-cdn.alpinelinux.org/alpine/edge/main git && \
    test "$(apk version -t "$(apk info -e -v git | sed 's/^git-//')" 2.56.1-r0)" != "<"

# Install gems and download spec as root (/usr/local/bundle is root-owned in ruby:3-alpine)
RUN gem install cfndsl -v $CFNDSL_VERSION --no-document && \
    gem install aws-sdk --no-document

# Download the CloudFormation resource specification into the RUNTIME user's home.
# cfndsl resolves $HOME/.cfndsl/resource_specification.json and silently falls back to the
# spec bundled inside the gem when that path is missing (lib/cfndsl/globals.rb). Running this
# as root writes /root/.cfndsl, which the gocd runtime user never reads — so the pinned version
# had no effect and the image used whatever spec the gem shipped. Write it to /home/gocd and
# chown it, then assert the version so a silent fallback can't return.
RUN HOME=/home/gocd cfndsl -u $AWS_SPEC_VERSION && \
    chown -R gocd:gocd /home/gocd/.cfndsl && \
    test "$(ruby -rjson -e 'puts JSON.parse(File.read("/home/gocd/.cfndsl/resource_specification.json"))["ResourceSpecificationVersion"]')" = "$AWS_SPEC_VERSION"

# Switch to non-root user for runtime only
USER gocd

WORKDIR /home/gocd/templates

ENTRYPOINT ["/usr/local/bundle/bin/cfndsl"]

CMD ["--help"]
