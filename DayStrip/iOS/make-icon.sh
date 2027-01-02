#!/bin/zsh
# iOS/make-icon.sh  Assets/GenerateIcon.swift から、角丸と透過のない iPhone 用のアイコンを作る
set -euo pipefail
cd "${0:A:h}"
stage=$(mktemp -d /private/tmp/DayStrip-ios-icon.XXXXXX); trap 'rm -rf "$stage"' EXIT
sed -e 's/roundedRect: NSRect(x: 80, y: 80, width: 864, height: 864), xRadius: 220, yRadius: 220/rect: NSRect(x: 0, y: 0, width: 1024, height: 1024)/' -e '/box.stroke()/s/^/\/\//' ../Assets/GenerateIcon.swift > "$stage/main.swift"
xcrun swiftc -module-cache-path "$stage/cache" "$stage/main.swift" -o "$stage/gen" && "$stage/gen" "$stage"
# JPEG を経由して、透過を取り除く
sips -z 1024 1024 -s format jpeg -s formatOptions 100 "$stage/DayStrip.png" --out "$stage/a.jpg" >/dev/null
sips -s format png "$stage/a.jpg" --out App/Assets.xcassets/AppIcon.appiconset/AppIcon.png >/dev/null
