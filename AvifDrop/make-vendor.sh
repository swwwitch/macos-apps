#!/bin/zsh
# ./make-vendor.sh   Vendor/（Git 管理外）に libavif・libaom の静的ライブラリを作る。macOS 13 以降・Apple Silicon・書き出し専用。
set -euo pipefail
cd "${0:A:h}"
AVIF=1.4.2 AVIF_SHA=2b645287340ba5a631d268b551dc2d72bd73ac33335962dd36dcdb6d8366921d
AOM=3.15.3 AOM_SHA=12c01dc731ed7b5a999e28120b45bf58a002ba3435a4ba2cfbc1e084a27c9c04
w=$(mktemp -d /private/tmp/AvifDrop-vendor.XXXXXX); trap 'rm -rf "$w"' EXIT
mkdir -p "$w"/{aom,avif}
curl -fsSL -o "$w/avif.tgz" "https://github.com/AOMediaCodec/libavif/archive/refs/tags/v$AVIF.tar.gz" &
curl -fsSL -o "$w/aom.tgz" "https://storage.googleapis.com/aom-releases/libaom-$AOM.tar.gz" &
wait
print "$AVIF_SHA  $w/avif.tgz\n$AOM_SHA  $w/aom.tgz" | shasum -a 256 -c -
tar xzf "$w/aom.tgz" -C "$w/aom" --strip-components 1; tar xzf "$w/avif.tgz" -C "$w/avif" --strip-components 1
if ! command -v cmake >/dev/null || ! command -v ninja >/dev/null; then   # 一時的な環境にだけ入れる
  python3 -m venv "$w/venv"; "$w/venv/bin/pip" -q install cmake ninja; export PATH="$w/venv/bin:$PATH"
fi
common=(-G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_OSX_ARCHITECTURES=arm64 -DCMAKE_OSX_DEPLOYMENT_TARGET=13.0 -DBUILD_SHARED_LIBS=0 "-DCMAKE_INSTALL_PREFIX=$w/out")
cmake "${common[@]}" -S "$w/aom" -B "$w/aom-b" -DENABLE_TESTS=0 -DENABLE_EXAMPLES=0 -DENABLE_TOOLS=0 -DENABLE_DOCS=0 -DCONFIG_AV1_DECODER=0 >/dev/null
cmake --build "$w/aom-b" --target install >/dev/null
cmake "${common[@]}" -S "$w/avif" -B "$w/avif-b" -DAVIF_CODEC_AOM=SYSTEM -DAVIF_CODEC_AOM_DECODE=OFF -DAVIF_CODEC_AOM_ENCODE=ON "-DAOM_INCLUDE_DIR=$w/out/include" "-DAOM_LIBRARY=$w/out/lib/libaom.a" \
  -DAVIF_LIBYUV=OFF -DAVIF_LIBSHARPYUV=OFF -DAVIF_BUILD_APPS=OFF -DAVIF_BUILD_TESTS=OFF >/dev/null
cmake --build "$w/avif-b" --target install >/dev/null
mkdir -p Vendor/include Vendor/lib
ditto "$w/out/include/avif" Vendor/include/avif
cp "$w/out/lib/libavif.a" "$w/out/lib/libaom.a" Vendor/lib/
print "Built Vendor/ (libavif $AVIF, libaom $AOM)"
