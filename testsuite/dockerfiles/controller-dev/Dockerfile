FROM docker.io/opensuse/leap:15.6@sha256:b084d6e29d975ce9123fd52bd201ac020628797f2772e9171ef76f33cc92d591
# Ruby 3 devel repos
RUN zypper -n ar -f --no-gpgcheck http://download.opensuse.org/repositories/devel:/languages:/ruby/15.6/ ruby_devel
RUN zypper -n ar -f --no-gpgcheck http://download.opensuse.org/repositories/devel:/languages:/ruby:/extensions/15.6/ rubey_devel_extensions

# libopenssl-3-devel provides the OpenSSL headers the openssl gem (pulled in by net-ssh) is compiled against
RUN zypper ref -f && \
    zypper -n ar --no-gpgcheck http://download.opensuse.org/repositories/systemsmanagement:/sumaform:/tools/openSUSE_Leap_15.6/ tools && \
    zypper -n install nmap tar gzip iputils \
      gcc \
      make \
      wget \
      ruby4.0 \
      ruby4.0-devel \
      python-devel \
      autoconf \
      ca-certificates-mozilla \
      automake \
      libtool \
      apache2-worker \
      cantarell-fonts \
      git-core \
      aaa_base-extras \
      zlib-devel \
      libxslt-devel \
      mozilla-nss-tools \
      postgresql14-devel \
      chromium \
      libgbm-devel \
      npm \
      openssh-server \
      openssh-clients \
      hostname \
      iproute2 \
      libopenssl-3-devel \
      && \
    zypper -n install libssh4 && \
    zypper -n install libssh-devel && \
    zypper -n clean -a
COPY etc_pam.d_sshd /etc/pam.d/sshd
CMD ssh-keygen -A && /usr/sbin/sshd -De

### Ruby 3 changes ###
RUN export GEM_PATH="/usr/lib64/ruby/gems/4.0.0"
RUN echo 'GEM_PATH="/usr/lib64/ruby/gems/4.0.0"' >> ./root/.bashrc
RUN ln -sf /usr/bin/ruby.ruby4.0 /usr/bin/ruby
RUN ln -sf /usr/bin/gem.ruby4.0 /usr/bin/gem
RUN ln -sf /usr/bin/irb.ruby4.0 /usr/bin/irb
RUN ln -sf /usr/bin/rake.ruby.ruby4.0 /usr/bin/rake
RUN ln -sf /usr/bin/bundle.ruby.ruby4.0 /usr/bin/bundle
RUN ln -sf /usr/bin/rdoc.ruby.ruby4.0 /usr/bin/rdoc
RUN ln -sf /usr/bin/ri.ruby.ruby4.0 /usr/bin/ri

# debug
RUN ruby -v
RUN gem env

# Playwright CLI + Chromium for the Capybara Playwright driver.
# NOTE: no --with-deps — Playwright only supports apt/dnf for OS deps, not zypper.
# The distro `chromium` package (installed above) provides the required shared libraries.
# Keep PLAYWRIGHT_VERSION aligned with the `playwright-ruby-client` gem pin in testsuite/Gemfile.
ARG PLAYWRIGHT_VERSION=1.65.1
RUN npm install -g playwright@${PLAYWRIGHT_VERSION} && \
    playwright install chromium
ENV PLAYWRIGHT_CLI_EXECUTABLE_PATH=/usr/local/bin/playwright

ARG GEMFILE_BRANCH=master
RUN curl https://raw.githubusercontent.com/uyuni-project/uyuni/${GEMFILE_BRANCH}/testsuite/Gemfile -o Gemfile && bundle.ruby4.0 install --verbose && rm Gemfile
RUN gem list
