#!/bin/bash
# Úsalo en una Mac con Xcode (por ejemplo, en el laboratorio):
#   chmod +x compilar_ipa.sh && ./compilar_ipa.sh
set -e
cd "$(dirname "$0")"
rm -rf build Payload MotoRuta.ipa MotoRuta-Appetize.zip

# 1) Build de simulador para Appetize
xcodebuild -project MotoRuta.xcodeproj -scheme MotoRuta -configuration Release \
  -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath build/sim CODE_SIGNING_ALLOWED=NO build
(cd build/sim/Build/Products/Release-iphonesimulator && zip -qr ../../../../../MotoRuta-Appetize.zip MotoRuta.app)

# 2) IPA para iPhone (sin firmar)
xcodebuild -project MotoRuta.xcodeproj -scheme MotoRuta -configuration Release \
  -sdk iphoneos -destination 'generic/platform=iOS' -derivedDataPath build/device \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" build
mkdir -p Payload && cp -R build/device/Build/Products/Release-iphoneos/MotoRuta.app Payload/
zip -qr MotoRuta.ipa Payload

echo "Listo: MotoRuta.ipa y MotoRuta-Appetize.zip"
