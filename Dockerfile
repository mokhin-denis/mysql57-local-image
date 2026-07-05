FROM debian:11-slim

ARG MYSQL_TAR

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        libaio1 \
        libnuma1 \
        libncurses5 \
        ca-certificates \
        tzdata \
    && rm -rf /var/lib/apt/lists/*

RUN groupadd -r mysql && useradd -r -g mysql mysql

COPY ${MYSQL_TAR} /tmp/mysql.tar.gz

RUN mkdir -p /usr/local/mysql \
    && tar -xzf /tmp/mysql.tar.gz -C /usr/local/mysql --strip-components=1 \
    && rm /tmp/mysql.tar.gz \
    && mkdir -p /var/lib/mysql /var/run/mysqld \
    && chown -R mysql:mysql /var/lib/mysql /var/run/mysqld /usr/local/mysql

ENV PATH="/usr/local/mysql/bin:${PATH}"

COPY my.cnf /etc/mysql/my.cnf
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh

RUN chmod +x /usr/local/bin/docker-entrypoint.sh

EXPOSE 3306

ENTRYPOINT ["docker-entrypoint.sh"]
CMD ["mysqld"]
