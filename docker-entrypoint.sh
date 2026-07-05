#!/bin/bash
set -e

DATADIR="/var/lib/mysql"
SOCKET="/var/run/mysqld/mysqld.sock"

if [ "$1" = "mysqld" ]; then
    chown -R mysql:mysql "$DATADIR" /var/run/mysqld

    if [ ! -d "$DATADIR/mysql" ]; then
        echo "Initializing MySQL data directory..."

        mysqld --initialize-insecure \
            --user=mysql \
            --datadir="$DATADIR"

        mysqld \
            --user=mysql \
            --datadir="$DATADIR" \
            --skip-networking \
            --socket="$SOCKET" &

        pid="$!"

        until mysqladmin --socket="$SOCKET" ping --silent; do
            sleep 1
        done

        ROOT_PASSWORD="${MYSQL_ROOT_PASSWORD:-root}"

        mysql --socket="$SOCKET" <<EOSQL

ALTER USER 'root'@'localhost'
IDENTIFIED BY '${ROOT_PASSWORD}';

CREATE USER IF NOT EXISTS 'root'@'%'
IDENTIFIED BY '${ROOT_PASSWORD}';

GRANT ALL PRIVILEGES ON *.* TO 'root'@'%'
WITH GRANT OPTION;

FLUSH PRIVILEGES;

EOSQL

        mysqladmin --socket="$SOCKET" shutdown -uroot -p"${ROOT_PASSWORD}"

        wait "$pid" || true
    fi
fi

if [ "$1" = "mysqld" ]; then
    shift

    exec mysqld \
        --user=mysql \
        --datadir="$DATADIR" \
        --socket="$SOCKET" \
        "$@"
fi

exec "$@"
