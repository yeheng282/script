#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

JAVA_HOME=${JAVA_HOME:-/usr/lib/jvm/java-8-openjdk}
TOMCAT=${TOMCAT:-$HOME/.local/share/apache-tomcat-9.0.119}
CLASSES=WebContent/WEB-INF/classes
LIB=WebContent/WEB-INF/lib

for d in "$JAVA_HOME" "$TOMCAT" "$CLASSES" "$LIB" resources src; do
  [[ -d "$d" ]] || { echo "ERROR: $d 不存在" >&2; exit 1; }
done

cp -r resources/* "$CLASSES/"
cp -n "${TOMCAT}/lib/servlet-api.jar" "${JAVA_HOME}/jre/lib/rt.jar" "$LIB/" 2>/dev/null || true

while IFS= read -r -d '' c; do
  f="src/${c#$CLASSES/}"; f="${f%.class}"; f="${f%%\$*}.java"
  [[ -f "$f" ]] || rm "$c"
done < <(find "$CLASSES" -name '*.class' -print0)

TO_COMPILE=()
while IFS= read -r -d '' j; do
  c="$CLASSES/${j#src/}"; c="${c%.java}.class"
  [[ -f "$c" && "$c" -nt "$j" ]] || TO_COMPILE+=("$j")
done < <(find src -name '*.java' ! -path '*/test/*' -print0)

if ((${#TO_COMPILE[@]})); then
  echo "编译 ${#TO_COMPILE[@]} 个文件..."
  "$JAVA_HOME/bin/javac" -cp "$LIB/*" -sourcepath src -proc:none -d "$CLASSES/" "${TO_COMPILE[@]}"
else
  echo "无变更，跳过编译"
fi

ln -sfn "$PWD/WebContent" "$TOMCAT/webapps/ROOT"
echo "部署 → $TOMCAT/webapps/ROOT"
