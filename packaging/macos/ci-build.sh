#!/usr/bin/env bash
# Builds Emutastic.app for Apple Silicon and zips it as Emutastic-<ver>-osx-arm64.zip.
# The asset name is a contract with Services/UpdateService.cs.
#
#   SIGN_ID=HASH   the certificate to sign with; without it the app is signed ad hoc, for testing only
set -euo pipefail
cd "$(dirname "$0")/../.."
VER=$(sed -n 's:.*<Version>\(.*\)</Version>.*:\1:p' src/Emutastic/Emutastic.csproj | head -1)
OUT=$PWD/packaging/out; APP=$OUT/Emutastic.app; BIN=$APP/Contents/MacOS
rm -rf "$OUT" src/Emutastic/bin src/Emutastic/obj
mkdir -p "$BIN" "$APP/Contents/Resources"

# SDL3, the Vulkan loader and MoltenVK are the same files as in release 1.9.7.
BASE=https://github.com/codingncaffeine/Emutastic-for-Mac/releases/download/v1.9.7/Emutastic-1.9.7-osx-arm64.zip
curl -sfL -o "$OUT/base.zip" "$BASE"
echo "2191a46a5deac7068e3f2053ae610a3aec05d43362804ca351a4bbb80143e747  $OUT/base.zip" | shasum -a 256 -c -
ditto -x -k "$OUT/base.zip" "$OUT/base"

export MACOSX_DEPLOYMENT_TARGET=13.0
dotnet publish src/Emutastic/Emutastic.csproj -c Release -r osx-arm64 --self-contained true -o "$BIN"
for lib in rcheevos/librcheevos libchdr/libchdr snapvideo/libsnapvideo avrec/libavrec retrolog/libretrolog \
           machwgl/libwlpresent vkpresent/libvkpresent emusurface/libemusurface; do
    cp -Lf "native/$lib.dylib" "$BIN/"
done
for lib in libSDL3 libvulkan.1 libMoltenVK; do
    rm -f "$BIN/$lib.dylib"; cp "$OUT/base/Emutastic.app/Contents/MacOS/$lib.dylib" "$BIN/"
done
chmod u+w "$BIN"/*.dylib
cp packaging/macos/MoltenVK_icd.json "$BIN/"
cp packaging/macos/Emutastic.icns "$APP/Contents/Resources/"
sed "s/@VERSION@/$VER/" packaging/macos/Info.plist > "$APP/Contents/Info.plist"

# Everything 1.9.7 shipped has to be here too.
missing=$(comm -23 <(cd "$OUT/base/Emutastic.app" && find . -type f ! -name '._*' | sort) \
                   <(cd "$APP" && find . -type f | sort) | grep -v _CodeSignature || true)
[ -z "$missing" ] || { echo "not in the new app:"; echo "$missing"; }
for f in Emutastic.dll libSDL3.dylib libvkpresent.dylib librcheevos.dylib libcoreclr.dylib; do
    [ -f "$BIN/$f" ] || { echo "ERROR: $f is missing" >&2; exit 1; }
done
# Nothing may depend on a library from the build machine.
for f in "$BIN"/*.dylib "$BIN/Emutastic"; do
    own=$(otool -D "$f" | tail -n 1)   # a library also lists its own name
    needs=$(otool -L "$f" | awk '/^\t/{print $1}' | grep -vxF "$own" | grep -E '^(/opt|/usr/local)' || true)
    [ -z "$needs" ] || { echo "ERROR: $(basename "$f") needs $needs" >&2; exit 1; }
done

xattr -cr "$APP"
codesign --force --deep --sign "${SIGN_ID:--}" "$APP"
codesign --verify --deep --strict "$APP"
codesign -d -r- "$APP"
rm -rf "$OUT/base" "$OUT/base.zip"
ditto -c -k --keepParent "$APP" "$OUT/Emutastic-$VER-osx-arm64.zip"
ls -l "$OUT"
