#!/usr/bin/env bash
# Creates the signing key ONCE. Keep keystore/galaxy.jks and its password safe (back them up!): all future updates and every
# customer's phone "Machine ID" depend on always signing with this same key.
set -e
cd "$(dirname "$0")"
mkdir -p keystore
[ -f keystore/galaxy.jks ] && { echo "keystore/galaxy.jks already exists - not overwriting."; exit 1; }
read -r -s -p "Choose a password for the signing key (6+ characters): " PW; echo
keytool -genkeypair -v -storetype PKCS12 -keystore keystore/galaxy.jks -alias galaxy -keyalg RSA -keysize 2048 -validity 36500 \
  -storepass "$PW" -keypass "$PW" -dname "CN=GalaxyAutomation, O=GalaxyAutomation, C=IN"
echo
echo "Done. For GitHub Actions add two secrets (Settings > Secrets and variables > Actions):"
echo "  ANDROID_KEYSTORE_PASSWORD = the password you just typed"
echo "  ANDROID_KEYSTORE_B64      = the text printed below"
base64 -w0 keystore/galaxy.jks 2>/dev/null || base64 keystore/galaxy.jks
echo
