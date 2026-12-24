#!/bin/zsh
# ./test.sh   unit tests + localization checks
set -euo pipefail
cd "${0:A:h}"
[[ -f Vendor/lib/libavif.a ]] || ./make-vendor.sh
stage=$(mktemp -d /private/tmp/AvifDrop-test.XXXXXX)
trap 'rm -rf "$stage"' EXIT
xcrun swiftc -swift-version 5 -module-cache-path "$stage/cache" -target arm64-apple-macosx13.0 -import-objc-header Source/Bridging.h -I Vendor/include -L Vendor/lib -lavif -laom Source/Encoder.swift Tests/main.swift -o "$stage/tests"
"$stage/tests" $(command -v avifdec || true)   # avifdec（brew の libavif）があれば厳密な検査もする
python3 make-resources.py >/dev/null
python3 - <<'PY'
import re, pathlib
root = pathlib.Path('.')
keys = set()
for p in (root / 'Source').glob('*.swift'):
    text = p.read_text()
    keys.update(re.findall(r'L\("([^"\\]+)"\)', text))
    keys.update(re.findall(r'LF\("([^"]+)"', text))
    for a, b in re.findall(r'LF?\([^()"]*\?\s*"([^"]+)"\s*:\s*"([^"]+)"\)', text): keys.update([a, b])
sets = []
for p in (root / 'Resources').glob('*.lproj/Localizable.strings'):
    text = p.read_text()
    present = dict(re.findall(r'^"([^"]+)"\s*=\s*"(.*)";$', text, re.M)); sets.append(present)
    assert keys <= set(present), (p, keys - set(present))
for s in sets:
    for k, v in s.items():
        assert sorted(re.findall(r'%(?:\d\$)?([@d])', v)) == sorted(re.findall(r'%(?:\d\$)?([@d])', sets[0][k])), ('placeholder mismatch', k)
assert len(sets) == 4 and all(set(s) == set(sets[0]) for s in sets)
for p in (root / 'Resources').glob('*.lproj'):
    assert (p / 'Help.txt').stat().st_size > 1000, p
print(f'PASS: localization keys ({len(keys)}) and placeholders (4 languages), help present')
PY
