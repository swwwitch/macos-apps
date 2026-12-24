# -*- coding: utf-8 -*-
# AvifDrop help (markup rendered by Shared/AppStandards/HelpDocument.swift). Keep the 4 languages parallel.
HELP = {
 "ja": """## 基本操作
画像やフォルダーをウインドウにドロップすると、すぐにAVIFへ変換します。
- DockのAvifDropのアイコンにドロップしても変換できます。［ファイル］＞［ファイルを選択…］（⌘O）でも選べます。
- フォルダーをドロップすると、下の階層も含めて中の画像をすべて変換します。
- 変換したファイルは、元の画像と同じ場所に「元の名前.avif」で保存します。同じ名前のファイルがあるときは「-2」「-3」を付け、上書きしません。
- 元の画像は変更も削除もしません。
## 画質
スライダーで30〜95から選びます（初期値は65）。数字が小さいほどファイルが軽く、大きいほどきれいです。変更は、次にドロップする画像から反映します。
- 文字やロゴの色がにじみにくいよう、色の情報を間引かない形式（4:4:4）で保存します。
- 写真は50〜65、グラデーションや細かい文字のある画像は75以上が目安です。
## 引き継ぐもの・引き継がないもの
- 透明部分と、RGBのカラープロファイルは引き継ぎます。CMYKとグレースケールの画像はsRGBに変換します。
- 1色あたり16bitの画像は10bitで保存します。
- 撮影日時や位置情報などは保存しません。写真の向きは、見た目どおりに反映します。
- アニメーションGIFや複数ページのTIFFは、最初の1枚だけを変換します。HDRの明るさは引き継ぎません。
- AVIF、PDF、SVG、Illustratorのファイルは変換しません。
## 中止する
［中止］を押すと、待っている画像の変換をやめます。変換中の画像は最後まで保存します。
## 設定とホットキー
設定（⌘,）の「起動・常駐」で、ログイン時の起動、ウインドウを閉じても常駐、メニューバーのアイコン、アプリを呼び出すホットキーを選べます。「設定の共有」では、画質の設定をほかのMacと共有できます。
## 権限とデータ
変換はこのMacの中だけで行い、画像をどこにも送信しません。デスクトップや書類フォルダーに初めて保存するとき、macOSがアクセスの確認を表示することがあります。
## 困ったときは
- 「元の画像と同じ場所に保存できませんでした」：書き込めない場所の画像です。別の場所にコピーしてから変換してください。アクセスを許可しなかったときは、システム設定＞プライバシーとセキュリティ＞ファイルとフォルダで、AvifDropをオンにします。
- 「元の画像より大きくなりました」：すでに強く圧縮された画像です。画質を下げるか、元の画像を使ってください。
- 終了：［AvifDrop］＞［AvifDropを終了］（⌘Q）。常駐がオフのときは、ウインドウを閉じても終了します。
- 削除：アプリをゴミ箱に入れます。
""",
 "en": """## Basics
Drop images or folders on the window to convert them to AVIF right away.
- You can also drop them on the AvifDrop icon in the Dock, or use File > Choose Files… (⌘O).
- Dropping a folder converts every image in it, including subfolders.
- Results are saved next to the originals as “original name.avif”. If that name is taken, “-2”, “-3” and so on is added. Nothing is overwritten.
- Originals are never changed or deleted.
## Quality
Choose from 30 to 95 with the slider (65 by default). Lower numbers make smaller files, higher numbers look finer. Changes apply to the next images you drop.
- Full color detail (4:4:4) is kept so colored text and logos stay sharp.
- As a guide, use 50–65 for photos, and 75 or more for gradients and small text.
## What is kept
- Transparency and RGB color profiles are kept. CMYK and grayscale images are converted to sRGB.
- Images with 16 bits per channel are saved with 10 bits.
- Dates, locations and other metadata are not saved. Photo orientation is applied to the image.
- For animated GIFs and multipage TIFFs, only the first frame is converted. HDR brightness is not kept.
- AVIF, PDF, SVG and Illustrator files are not converted.
## Stopping
Stop cancels the images that are still waiting. Images already being converted are finished and saved.
## Settings and shortcuts
In Settings (⌘,), the startup tab has login launch, staying open after the window closes, the menu bar icon and a shortcut that shows the app. The sharing tab shares the quality setting with your other Macs.
## Privacy
Everything is converted on this Mac and images are never sent anywhere. macOS may ask for access the first time a result is saved to the Desktop or Documents folder.
## Troubleshooting
- “Could not save next to the original”: the location is not writable. Copy the image elsewhere and try again. If you denied access, turn on AvifDrop in System Settings > Privacy & Security > Files & Folders.
- “Larger than the original”: the image was already heavily compressed. Lower the quality or keep the original.
- To quit: AvifDrop > Quit AvifDrop (⌘Q). Closing the window also quits unless the app is set to keep running.
- To remove: move the app to the Trash.
""",
 "zh-Hans": """## 基本操作
将图像或文件夹拖到窗口中，即可立即转换为 AVIF。
- 也可以拖到程序坞中的 AvifDrop 图标上，或使用“文件”>“选取文件…”（⌘O）。
- 拖入文件夹时，会转换其中（包括子文件夹）的所有图像。
- 转换后的文件以“原名称.avif”存储在原图像所在位置。如有同名文件，会添加“-2”“-3”，不会覆盖。
- 不会更改或删除原图像。
## 质量
使用滑块在 30 至 95 之间选择（默认为 65）。数值越小文件越小，数值越大越精细。更改从下次拖入的图像起生效。
- 以不缩减颜色信息的格式（4:4:4）存储，使彩色文字和标志保持清晰。
- 照片建议使用 50–65，含渐变或小字的图像建议使用 75 以上。
## 保留与不保留的内容
- 保留透明部分和 RGB 颜色描述文件。CMYK 和灰度图像会转换为 sRGB。
- 每通道 16 位的图像以 10 位存储。
- 不保存拍摄日期、位置等信息。照片方向会按显示效果应用。
- 动画 GIF 和多页 TIFF 仅转换第一帧。不保留 HDR 亮度。
- 不转换 AVIF、PDF、SVG 和 Illustrator 文件。
## 停止
点按“停止”会取消等待中的图像。正在转换的图像会完成并存储。
## 设置与快捷键
在设置（⌘,）的启动标签页中，可以选择登录时启动、关闭窗口后继续运行、菜单栏图标以及显示应用的快捷键。在共享标签页中，可以与其他 Mac 共享质量设置。
## 权限与数据
转换仅在此 Mac 上进行，不会发送图像。首次存储到桌面或文稿文件夹时，macOS 可能会询问是否允许访问。
## 疑难解答
- “无法存储到原图像所在位置”：该位置不可写入。请将图像拷贝到其他位置后再转换。如果拒绝了访问，请在“系统设置”>“隐私与安全性”>“文件与文件夹”中打开 AvifDrop。
- “比原图像更大”：图像已经过高度压缩。请降低质量或使用原图像。
- 退出：“AvifDrop”>“退出 AvifDrop”（⌘Q）。未设为继续运行时，关闭窗口也会退出。
- 删除：将应用移到废纸篓。
""",
 "ko": """## 기본 조작
이미지나 폴더를 윈도우에 놓으면 바로 AVIF로 변환합니다.
- Dock의 AvifDrop 아이콘에 놓거나 '파일' > '파일 선택…'(⌘O)을 사용해도 됩니다.
- 폴더를 놓으면 하위 폴더를 포함해 안에 있는 모든 이미지를 변환합니다.
- 변환한 파일은 원본과 같은 위치에 '원래 이름.avif'로 저장합니다. 같은 이름이 있으면 '-2', '-3'을 붙이며 덮어쓰지 않습니다.
- 원본은 변경하거나 삭제하지 않습니다.
## 화질
슬라이더로 30~95에서 선택합니다(기본값 65). 숫자가 작을수록 파일이 가볍고, 클수록 선명합니다. 변경한 값은 다음에 놓는 이미지부터 적용됩니다.
- 색상 글자나 로고가 번지지 않도록 색 정보를 줄이지 않는 형식(4:4:4)으로 저장합니다.
- 사진은 50~65, 그라데이션이나 작은 글자가 있는 이미지는 75 이상을 권장합니다.
## 유지되는 것과 유지되지 않는 것
- 투명한 부분과 RGB 색상 프로파일은 유지합니다. CMYK와 회색조 이미지는 sRGB로 변환합니다.
- 채널당 16비트 이미지는 10비트로 저장합니다.
- 촬영 날짜나 위치 등의 정보는 저장하지 않습니다. 사진 방향은 보이는 대로 적용합니다.
- 움직이는 GIF와 여러 페이지 TIFF는 첫 번째 프레임만 변환합니다. HDR 밝기는 유지하지 않습니다.
- AVIF, PDF, SVG, Illustrator 파일은 변환하지 않습니다.
## 중지하기
'중지'를 누르면 대기 중인 이미지의 변환을 취소합니다. 변환 중인 이미지는 끝까지 저장합니다.
## 설정과 단축키
설정(⌘,)의 시작 탭에서 로그인 시 실행, 윈도우를 닫아도 계속 실행, 메뉴 막대 아이콘, 앱을 불러오는 단축키를 선택할 수 있습니다. 공유 탭에서는 화질 설정을 다른 Mac과 공유할 수 있습니다.
## 권한과 데이터
변환은 이 Mac에서만 이루어지며 이미지를 어디에도 보내지 않습니다. 데스크탑이나 문서 폴더에 처음 저장할 때 macOS가 접근 허용을 물을 수 있습니다.
## 문제 해결
- '원본과 같은 위치에 저장할 수 없습니다': 쓸 수 없는 위치입니다. 이미지를 다른 곳에 복사한 뒤 변환하세요. 접근을 거부했다면 시스템 설정 > 개인정보 보호 및 보안 > 파일 및 폴더에서 AvifDrop을 켜세요.
- '원본보다 커졌습니다': 이미 강하게 압축된 이미지입니다. 화질을 낮추거나 원본을 사용하세요.
- 종료: 'AvifDrop' > 'AvifDrop 종료'(⌘Q). 계속 실행이 꺼져 있으면 윈도우를 닫아도 종료됩니다.
- 삭제: 앱을 휴지통에 넣으세요.
""",
}
