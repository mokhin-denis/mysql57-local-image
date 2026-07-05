@echo off
setlocal

set IMAGE_NAME=local/mysql
set IMAGE_TAG=5.7.44

set MYSQL_VERSION=5.7.44
set MYSQL_TAR=mysql-%MYSQL_VERSION%-linux-glibc2.12-x86_64.tar.gz

if not exist "%MYSQL_TAR%" (
    echo File not found: %MYSQL_TAR%
    echo.
    echo Download it manually from Oracle MySQL Archives
    echo and put it next to this script.
    exit /b 1
)

docker build ^
  --build-arg MYSQL_TAR="%MYSQL_TAR%" ^
  -t "%IMAGE_NAME%:%IMAGE_TAG%" ^
  .

echo.
echo Image built:
echo %IMAGE_NAME%:%IMAGE_TAG%

endlocal
