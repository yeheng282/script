#!/bin/bash
# 用法: ./debug.sh {start|stop|run}  (默认 start)
set -euo pipefail
cd "$(dirname "$0")"

export JAVA_HOME=${JAVA_HOME:-/usr/lib/jvm/java-8-openjdk}
TOMCAT=${TOMCAT:-$HOME/.local/share/apache-tomcat-9.0.119}
export JPDA_TRANSPORT=dt_socket JPDA_ADDRESS=${JPDA_ADDRESS:-5005} JPDA_SUSPEND=${JPDA_SUSPEND:-n}

case "${1:-start}" in
  start) ./build.sh && "$TOMCAT/bin/catalina.sh" jpda start ;;
  run)   ./build.sh && "$TOMCAT/bin/catalina.sh" jpda run ;;
  stop)  "$TOMCAT/bin/catalina.sh" stop ;;
  *) echo "用法: $0 {start|stop|run}" >&2; exit 1 ;;
esac
