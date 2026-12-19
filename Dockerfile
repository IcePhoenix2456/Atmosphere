FROM devkitpro/devkita64:20260219

ARG PYTHON_VERSION=2.7.18
ARG PYTHON_SHA256=da3080e3b488f648a3d7a4560ddee895284c3380b11d6de75edb986526b9a814
ARG PYTHON_LZ4_VERSION=2.2.1
ARG PYTHON_LZ4_SHA256=9f529a443f9eb1b49d040f0791bb3934c64b9a927609a30319c3b82f93d9525a

RUN apt update && \
    apt install automake build-essential ca-certificates wget libbz2-dev libffi-dev libgdbm-dev liblz4-dev libncurses5-dev libreadline-dev libsqlite3-dev libssl-dev liblzma-dev sudo tk-dev uuid-dev zlib1g-dev python3-lz4 python3-pip meson ninja-build python3-mako python3-setuptools bison flex bzip2 -y && \
    cd /tmp && \
    wget -q https://www.python.org/ftp/python/${PYTHON_VERSION}/Python-${PYTHON_VERSION}.tgz && \
    echo "${PYTHON_SHA256}  Python-${PYTHON_VERSION}.tgz" | sha256sum --check && \
    tar -xzf Python-${PYTHON_VERSION}.tgz && \
    cd /tmp/Python-${PYTHON_VERSION} && \
    ./configure --prefix=/usr/local --with-ensurepip=install && \
    make -j"$(nproc)" altinstall && \
    cd /tmp && \
    wget -q https://files.pythonhosted.org/packages/86/4f/028a9ff9cfc73f317c22dc3b8f29a7c5c94098d4da590405e6b78af00e57/lz4-${PYTHON_LZ4_VERSION}-cp27-cp27m-manylinux1_x86_64.whl && \
    echo "${PYTHON_LZ4_SHA256}  lz4-${PYTHON_LZ4_VERSION}-cp27-cp27m-manylinux1_x86_64.whl" | sha256sum --check && \
    /usr/local/bin/python2.7 -m pip install --no-deps --no-index lz4-${PYTHON_LZ4_VERSION}-cp27-cp27m-manylinux1_x86_64.whl && \
    ln -fs /usr/local/bin/python2.7 /usr/local/bin/python2 && \
    ln -fs /usr/local/bin/python2.7 /usr/local/bin/python && \
    rm -rf /tmp/Python-${PYTHON_VERSION} /tmp/Python-${PYTHON_VERSION}.tgz /tmp/lz4-${PYTHON_LZ4_VERSION}-cp27-cp27m-manylinux1_x86_64.whl && \
    rm -rf /var/lib/apt/lists/* /var/cache/apt/* /usr/share/doc /usr/share/man
    
# Install latest hactool & switch-tools from dkp pacman & update everything
# RUN dkp-pacman -S switch-tools hactool --noconfirm && dkp-pacman -Syu --noconfirm

# Install latest hactool from Git
ADD https://api.github.com/repos/SciresM/hactool/git/refs/heads/master /tmp/hactool-version.json
RUN cd /tmp && \
    git clone --depth 1 https://github.com/SciresM/hactool.git /tmp/hactool && \
    cd /tmp/hactool && \
    cp config.mk.template config.mk && \
    make -j"$(nproc)" && \
    cp hactool /opt/devkitpro/tools/bin/hactool && \
    cd /tmp && \
    rm -rf /tmp/hactool /tmp/hactool-version.json

# Install latest switch-tools from Git
ADD https://api.github.com/repos/switchbrew/switch-tools/git/refs/heads/master /tmp/switch-tools-version.json
RUN cd /tmp && \
    git clone --depth 1 https://github.com/switchbrew/switch-tools.git /tmp/switch-tools && \
    cd /tmp/switch-tools && \
    ./autogen.sh && ./configure && make -j"$(nproc)" && \
    make install prefix=/opt/devkitpro/tools && \
    cd /tmp && \
    rm -rf /tmp/switch-tools /tmp/switch-tools-version.json

# Install latest libnx from Git
ADD https://api.github.com/repos/switchbrew/libnx/git/refs/heads/master /tmp/libnx-version.json
RUN cd /tmp && \
    git clone --depth 1 https://github.com/switchbrew/libnx.git /tmp/libnx && \
    cd /tmp/libnx && \
    make -j"$(nproc)" && \
    cd nx && \
    make install && \
    cd /tmp && \
    rm -rf /tmp/libnx /tmp/libnx-version.json

# Install uam (shader compiler for deko3d) from Git
RUN cd /tmp && \
    git clone --depth 1 https://github.com/devkitPro/uam.git /tmp/uam && \
    cd /tmp/uam && \
    meson setup build --prefix=/opt/devkitpro/tools && \
    ninja -C build && \
    ninja -C build install && \
    cd /tmp && \
    rm -rf /tmp/uam

# Install dekotools (dekodef, dekomme) needed to build deko3d
RUN cd /tmp && \
    git clone --depth 1 https://github.com/fincs/dekotools.git /tmp/dekotools && \
    cd /tmp/dekotools && \
    meson setup build --prefix=/opt/devkitpro/tools && \
    ninja -C build && \
    cp build/dekodef build/dekomme /opt/devkitpro/tools/bin/ && \
    cd /tmp && \
    rm -rf /tmp/dekotools

# Install latest deko3d from Git
ADD https://api.github.com/repos/devkitPro/deko3d/git/refs/heads/master /tmp/deko3d-version.json
RUN cd /tmp && \
    git clone --depth 1 https://github.com/devkitPro/deko3d.git /tmp/deko3d && \
    cd /tmp/deko3d && \
    make -j"$(nproc)" install && \
    cd /tmp && \
    rm -rf /tmp/deko3d /tmp/deko3d-version.json

RUN useradd -m atmosphere && \
    echo "atmosphere ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/atmosphere && \
    chmod 0440 /etc/sudoers.d/atmosphere && \
    echo "atmosphere:atmosphere" | chpasswd && \
    usermod -aG sudo atmosphere

USER atmosphere
CMD ["/bin/bash"]
