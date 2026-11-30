#!/bin/bash
set -xe
sudo -i podman exec controller bash -c 'export GEM_PATH="/usr/lib64/ruby/gems/4.0.0"'
sudo -i podman exec controller bash -c "cd /testsuite && bundle.ruby4.0 install --gemfile Gemfile --verbose"
sudo -i podman exec controller bash -c "cd /testsuite; bundle.ruby4.0 check || bundle.ruby4.0 install --gemfile Gemfile --verbose"
sudo -i podman exec controller bash -c "cd /testsuite; bundle.ruby4.0 check"
sudo -i podman exec controller bash -c "gem env"
sudo -i podman exec controller bash -c "gem list"
