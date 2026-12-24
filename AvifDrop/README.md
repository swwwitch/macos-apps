# AvifDrop

ドロップした画像を AVIF に変換し、元の画像と同じ場所に保存する Mac アプリ。

- 入力：macOS が読める画像（PNG・JPEG・HEIC・TIFF・WebP・PSD・GIF など）とフォルダー（下の階層も含む）。AVIF・PDF・SVG は対象外。
- 出力：`元の名前.avif`。同じ名前があれば `-2`、`-3`…。上書きしない。元の画像は変更しない。
- 画質 30〜95（初期値 65）。4:4:4、速さ 6。透明部分は 80 以上。
- RGB のカラープロファイルと透明を保持。CMYK・グレーは sRGB に変換。16bit は 10bit に。向きは画素に反映し、撮影情報（位置情報を含む）は保存しない。
- 外部への通信なし（更新の確認を除く）。

## しくみ

- 変換は libavif 1.4.2＋libaom 3.15.3（Squoosh と同じ系統のエンコーダー）を静的に組み込む。`Vendor/` は Git 管理外で、`make-vendor.sh` が SHA-256 を照合してソースから作る。ライセンスは `THIRD-PARTY-NOTICES.txt`。
- macOS 標準（ImageIO）の AVIF 書き出しは使わない。2026-12-24 に macOS 26 で実測した理由：
  - 4:2:0 だけ。1920×1082 の告知画像で、約70KB のとき PSNR 35.5dB（libavif 4:4:4 は 38.9dB）。
  - 大きめの画像で幅か高さが奇数のとき（1601×1001 など）と、16bit の透明画像は、libavif が「Invalid image grid」で開けないファイルになる。
- 書きかけは同じフォルダーの不可視ファイルに置き、終わってから名前を付ける。

## ビルド

```
./test.sh     # 生成した画像を変換して読み戻す＋4言語のキー確認。brew の avifdec があれば厳密な検査も
./build.sh    # build/AvifDrop.app（開発Macはここまで）
```

- Bundle ID：jp.dtp-transit.avifdrop
- 対応：macOS 13 以降（Apple Silicon）
- サポート：© 2026 swwwitch
