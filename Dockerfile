# Dockerfile
FROM centos:7
ENV BUNDLER_VERSION=1.17.3
ENV MATRIX_SITE_NAME='test'
ENV MATRIX_ENABLE_CALSIL=''
ENV MATRIX_ENABLE_SPHERES=''
ENV MYSQL_USER='root'
ENV MYSQL_PASS='abc123'
ENV MYSQL_HOST='dbmysql'
ENV MYSQL_PORT=3306
ENV MYSQL_SOCKET=''
ENV MYSQL_DBNAME='matrix_test'
ENV RAILS_ENV='development'
# Install packages
RUN yum -y install https://packages.endpointdev.com/rhel/7/os/x86_64/endpoint-repo.x86_64.rpm && \
    yum install -y epel-release && \
    yum update -y && \
    yum install -y R autoconf bzip2-devel cpio curl dnf expat gcc gcc-c++ gcc-gfortran gettext git gnupg2 \
        libSM libXmu libXt libaio-devel libcurl-devel libicu-devel libtiff libyaml-devel lsof make nano \
        openblas-threads openssl openssl-devel pango pcre-devel pcre2-devel perl-ExtUtils-MakeMaker \
        readline-devel tcl tk tmux unzip wget which xz-devel zile zip zlib-devel  bzip2 bzip2-devel && \
    yum clean all
# Install MySQL
RUN rpm --import https://repo.mysql.com/RPM-GPG-KEY-mysql-2022 && \
    yum localinstall -y https://dev.mysql.com/get/mysql57-community-release-el7-11.noarch.rpm && \
    yum install -y mysql-community-server mysql-community-devel && \
    yum clean all
# Start MySQL service and setup initial password
RUN systemctl enable mysqld
# Install Ruby
ARG RUBY_VERSION
ENV RUBY_VERSION="1.9.3-p551"
RUN mkdir /build && \
    cd /build && \
    wget https://github.com/postmodern/ruby-install/releases/download/v0.9.3/ruby-install-0.9.3.tar.gz && \
    tar -xzvf ruby-install-0.9.3.tar.gz && \
    cd ruby-install-0.9.3/ && \
    make install
 
RUN cd /build && \
    wget https://github.com/postmodern/chruby/releases/download/v0.3.9/chruby-0.3.9.tar.gz && \
    tar -xzvf chruby-0.3.9.tar.gz && \
    cd chruby-0.3.9/ && \
    make install
#RUN yum install -y bzip2 bzip2-devel
RUN ruby-install 1.9.3-p551	
RUN echo 'source /usr/local/share/chruby/chruby.sh' >> ~/.bashrc && \
    echo 'source /usr/local/share/chruby/auto.sh' >> ~/.bashrc
# Install nvm
RUN curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.0/install.sh | bash && \
    /bin/bash -c "source /root/.nvm/nvm.sh && nvm install 16 && nvm use 16 && nvm alias default 16"

 
# Ensure Node.js and npm are in the PATH
ENV NODE_VERSION=16
ENV NVM_DIR=/root/.nvm
ENV NODE_PATH=$NVM_DIR/versions/node/v$NODE_VERSION/lib/node_modules
ENV PATH=$NVM_DIR/versions/node/v$NODE_VERSION/bin:$PATH
ENV PATH=${PATH}:/opt/rubies/ruby-1.9.3-p551/bin
# Copy binaries to /usr/bin
COPY . /app/
RUN ls -la
WORKDIR /app
# Crear directorio de logs y archivo development.log
RUN /bin/bash -l -c "mkdir -p /app/log && touch /app/log/development.log"
RUN gem install bundler -v 1.17.3
#RUN bundle install
#RUN /bin/bash -c "source /root/.nvm/nvm.sh && bundle exec rake assets:precompile"
 
# Expose ports
EXPOSE 3000
# Switch to non-root user
#USER mysql
CMD ["/usr/sbin/init"]
#CMD ["mysqld"] 
