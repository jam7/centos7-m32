FROM centos:7.9.2009

# CentOS 7 is EOL - switch to vault mirrors
RUN sed -i 's/mirrorlist/#mirrorlist/g' /etc/yum.repos.d/CentOS-*.repo && \
    sed -i 's|#baseurl=http://mirror.centos.org|baseurl=http://vault.centos.org|g' /etc/yum.repos.d/CentOS-*.repo

# Install gcc, g++, make and 32-bit / 64-bit multilib development files
RUN yum -y install \
        gcc \
        gcc-c++ \
        make \
        glibc-devel \
        glibc-devel.i686 \
        glibc.i686 \
        libgcc.i686 \
        glibc-static \
        glibc-static.i686 \
        libstdc++-devel \
        libstdc++-devel.i686 \
    && yum clean all
