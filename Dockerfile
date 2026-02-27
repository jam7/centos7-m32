FROM centos:7.9.2009

# CentOS 7 is EOL - switch to vault mirrors
RUN sed -i 's/mirrorlist/#mirrorlist/g' /etc/yum.repos.d/CentOS-*.repo && \
    sed -i 's|#baseurl=http://mirror.centos.org|baseurl=http://vault.centos.org|g' /etc/yum.repos.d/CentOS-*.repo

# Install 32bit (i686) glibc-devel for /usr/lib/crt1.o, crti.o, crtn.o, and etc.
RUN yum -y install \
        glibc-devel.i686 \
        glibc.i686 \
        libgcc.i686 \
        libstdc++-devel.i686 \
    && yum clean all

# Install everything in a single layer to minimize image size
RUN yum install -y epel-release centos-release-scl && \
    sed -i 's/mirrorlist/#mirrorlist/g' /etc/yum.repos.d/CentOS-SCL*.repo && \
    sed -ri 's|#\s*baseurl=http://mirror.centos.org|baseurl=http://vault.centos.org|g' /etc/yum.repos.d/CentOS-SCL*.repo && \
    # Install devtoolset-11, rh-python38, and build dependencies (skip docs)
    yum install -y --setopt=tsflags=nodocs \
        devtoolset-11-gcc \
        devtoolset-11-gcc-c++ \
        devtoolset-11-binutils \
        devtoolset-11-make \
    && yum clean all

# Create empty 32-bit libstdc++_nonshared.a (i686 package not available in SCL)
# The dangling symlink 32/libstdc++_nonshared.a -> i686-redhat-linux/11/ needs this
RUN mkdir -p /opt/rh/devtoolset-11/root/usr/lib/gcc/i686-redhat-linux/11 && \
    ar rcs /opt/rh/devtoolset-11/root/usr/lib/gcc/i686-redhat-linux/11/libstdc++_nonshared.a

# Enable devtoolset-11 by default
ENV PATH="/opt/rh/devtoolset-11/root/usr/bin:${PATH}" \
    LD_LIBRARY_PATH="/opt/rh/devtoolset-11/root/usr/lib64:/opt/rh/devtoolset-11/root/usr/lib"
