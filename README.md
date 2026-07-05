# MySQL 5.7 Local Docker Image

> Build a local Docker image for MySQL Community Server 5.7.44 using Oracle-distributed binaries supplied manually by the user.

![Platform](https://img.shields.io/badge/platform-Docker-blue)
![MySQL](https://img.shields.io/badge/MySQL-5.7.44-orange)

---

# Overview

This repository helps you build a **local Docker image for MySQL Community Server 5.7.44**.

It contains only the infrastructure required for building the image:

- Dockerfile
- MySQL configuration
- entrypoint scripts
- build scripts
- Docker Compose configuration

This repository **does not contain MySQL binaries**.

---

# Why this repository exists

MySQL 5.7 reached End of Life in October 2023.

Despite that, many legacy systems still depend on MySQL 5.7 because of:

- legacy application dependencies
- Entity Framework 6 compatibility
- historical SQL behavior
- migration projects
- compatibility testing

Typical use cases:

- local development
- CI pipelines
- migration testing
- maintaining legacy systems

---

# Why MySQL binaries are NOT included

This repository does **not redistribute MySQL binaries**.

MySQL Community Server is distributed by Oracle under GPL licensing.

To avoid redistributing Oracle binaries through GitHub or Docker Hub, this repository only provides build scripts and configuration.

You must download the required MySQL archive manually from Oracle.

---

# Supported version

Currently supported version:

```text
MySQL Community Server 5.7.44
```

Expected archive:

```text
mysql-5.7.44-linux-glibc2.12-x86_64.tar.gz
```

---

# Prerequisites

Required software:

- Docker Desktop / Docker Engine
- Git
- Bash (Linux/macOS) or CMD (Windows)

Optional:

- Docker Compose

---

# Repository structure

```text
mysql57-local-image/
│
├── Dockerfile
├── docker-entrypoint.sh
├── my.cnf
├── build.sh
├── build.cmd
├── compose.yaml
├── compose.override.yaml
├── .env.sample
└── README.md
```

---

# Quick Start

## Step 1: Clone repository

```bash
git clone https://github.com/mokhin-denis/mysql57-local-image.git
cd mysql57-local-image
```

---

## Step 2: Download MySQL archive

Download manually from Oracle MySQL Archives:

```text
mysql-5.7.44-linux-glibc2.12-x86_64.tar.gz
```

Place it in repository root:

```text
mysql57-local-image/
├── Dockerfile
├── mysql-5.7.44-linux-glibc2.12-x86_64.tar.gz
└── build.sh
```

---

## Step 3: Build image

### Linux / macOS

```bash
chmod +x build.sh
./build.sh
```

### Windows

```cmd
build.cmd
```

---

## Step 4: Configure environment

Create `.env` from sample:

### Linux/macOS

```bash
cp .env.sample .env
```

### Windows

```cmd
copy .env.sample .env
```

Default `.env`:

```env
MYSQL_ROOT_PASSWORD=root
MYSQL_PORT=3307
```

---

## Step 5: Run container

```bash
docker compose up -d
```

---

# Docker Compose

Default configuration:

```yaml
services:
  mysql57:
    image: local/mysql:5.7.44
    container_name: mysql57

    env_file:
      - .env

    ports:
      - "${MYSQL_PORT:-3306}:3306"

    volumes:
      - mysql57_data:/var/lib/mysql

    restart: unless-stopped

volumes:
  mysql57_data:
```

---

# Environment Variables

Supported variables:

| Variable | Default | Description |
|----------|---------|-------------|
| MYSQL_ROOT_PASSWORD | root | Root password |
| MYSQL_PORT | 3306 | Host port |

Example:

```env
MYSQL_ROOT_PASSWORD=supersecret
MYSQL_PORT=3307
```

---

# Custom MySQL configuration

To override MySQL configuration, use:

```text
compose.override.yaml
```

Example:

```yaml
services:
  mysql57:
    volumes:
      - mysql57_data:/var/lib/mysql
      - ./my.cnf:/etc/mysql/my.cnf:ro
```

This allows overriding:

- charset
- collation
- SQL mode
- buffer sizes
- bind address

---

# Verify image

```bash
docker images
```

Expected:

```text
local/mysql   5.7.44
```

---

# Verify MySQL

```bash
docker exec -it mysql57 mysql -uroot -p
```

Or:

```bash
docker exec -it mysql57 mysql -uroot -p -e "SELECT VERSION();"
```

Expected output:

```text
5.7.44
```

---

# Data persistence

MySQL data is stored in Docker volume:

```text
mysql57_data
```

Container path:

```text
/var/lib/mysql
```

---

# Troubleshooting

## Container does not start

Check logs:

```bash
docker logs mysql57
```

---

## Root cannot connect

Check:

- MYSQL_ROOT_PASSWORD
- exposed port
- root permissions

---

## Host is not allowed to connect

Usually means missing permissions for:

```sql
'root'@'%'
```

Check grants:

```sql
SHOW GRANTS FOR 'root'@'%';
```

---

## Permission denied during build

Linux/macOS:

```bash
chmod +x build.sh
chmod +x docker-entrypoint.sh
```

---

# Security notice

This image is intended primarily for:

- local development
- testing
- legacy compatibility

Using MySQL 5.7 in production is strongly discouraged.

MySQL 5.7 is no longer officially supported.

---

# Disclaimer

This repository contains only build scripts and configuration.

It does not redistribute MySQL binaries.

MySQL is a product of Oracle Corporation.

This project is an unofficial community utility and is not affiliated with Oracle or MySQL.

---

# License

This repository is licensed under the MIT License.

This repository does not contain or redistribute MySQL binaries.

MySQL is a product of Oracle Corporation and is licensed separately.