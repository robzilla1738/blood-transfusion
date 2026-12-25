#!/bin/sh
# Signs and notarizes the Mac download in the given folder, and redoes the checksums. Needs IDENTITY,
# a Developer ID Application certificate, and PROFILE, credentials saved with `notarytool`. Mac only.
set -eu
cd "$1"
name=blood-transfusion-macos-arm64
app="$name/Blood Transfusion.app"
shasum -a 256 -c SHA256SUMS.txt
tar -xzf "$name.tar.gz"
# The programs inside the app first, then the app around them.
for part in "$name/transfuse" "$app/Contents/MacOS/transfuse" "$app"; do
  codesign --force --options runtime --timestamp --sign "$IDENTITY" "$part"
done
ditto -c -k --sequesterRsrc --keepParent "$name" "$name.zip"
xcrun notarytool submit "$name.zip" --keychain-profile "$PROFILE" --wait
xcrun stapler staple "$app"
codesign --verify --deep --strict "$app"
spctl --assess --type execute "$app"
COPYFILE_DISABLE=1 tar -czf "$name.tar.gz" "$name"
rm -r "$name" "$name.zip"
shasum -a 256 ./*.tar.gz | sed 's|\./||' > SHA256SUMS.txt
