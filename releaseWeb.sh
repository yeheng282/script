#!/bin/bash
if [ $(id -u) -ne 0 ]; then
  echo 'This script must be run as root'
  exit 1
fi

if [ -n "$*" ]; then
  for arg in $*; do
    if [ -d "/mnt/shareDir/$arg" ]; then
      echo "项目[$arg] 文件同步中..."
      rsync -azrv --exclude='.git' /mnt/shareDir/$arg/ /opt/apps/$arg/
    fi
  done
else
  echo "文件同步中..."
  rsync -azrv --exclude='.git' /mnt/shareDir/ /opt/apps/
fi

echo "服务重启中..."
systemctl restart tomcat9
echo "服务重启完成."
