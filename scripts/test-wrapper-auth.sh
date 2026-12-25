#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
# Both generated wrappers contain the same installer source; exercise it without
# invoking PowerShell or downloading a real Maven distribution.
awk '/^  cat >"\$javaSource" <<.MVNW_INSTALLER_SOURCE./ {emit=1;next} /^MVNW_INSTALLER_SOURCE$/ {emit=0} emit' mvnw > "$tmp/DistributionInstaller.java"
tr -d '\r' < mvnw.cmd | awk '/^    \$javaSource = @./ {emit=1;next} /^.@$/ {emit=0} emit' > "$tmp/windows.java"
test -s "$tmp/DistributionInstaller.java"
cmp "$tmp/DistributionInstaller.java" "$tmp/windows.java"
jdk="${JAVA_HOME:+$JAVA_HOME/bin/}"
"${jdk}javac" -d "$tmp" "$tmp/DistributionInstaller.java" scripts/WrapperAuthTest.java
"${jdk}keytool" -genkeypair -alias test -keyalg RSA -keysize 2048 -validity 1 \
  -dname 'CN=127.0.0.1' -ext SAN=IP:127.0.0.1 -storetype PKCS12 \
  -keystore "$tmp/test.p12" -storepass fixture-only -keypass fixture-only -noprompt >/dev/null 2>&1
mkdir "$tmp/home"
# Isolate from developer credentials, proxy settings and actual remote systems.
env -u HTTP_PROXY -u HTTPS_PROXY -u ALL_PROXY -u http_proxy -u https_proxy -u all_proxy \
    -u JAVA_TOOL_OPTIONS -u JDK_JAVA_OPTIONS -u _JAVA_OPTIONS -u NETRC \
    MVNW_USERNAME=fixture MVNW_PASSWORD=fixture-only NO_PROXY=127.0.0.1 no_proxy=127.0.0.1 \
    "${jdk}java" -Duser.home="$tmp/home" -Djavax.net.ssl.trustStore="$tmp/test.p12" \
    -Djavax.net.ssl.trustStorePassword=fixture-only -cp "$tmp" WrapperAuthTest "$tmp"
