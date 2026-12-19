# -*- coding: utf-8 -*-
# DriveLedger help (markup rendered by Shared/AppStandards/HelpDocument.swift). Keep the 4 languages parallel.
HELP = {
 "ja": """## 基本操作
DriveLedgerは、外付けのHDDやSSDに入っているファイルとフォルダーの名前・サイズ・変更日を記録し（カタログ）、ドライブをつないでいないときも探せるようにします。
1. ドライブをつなぎ、［「（ドライブ名）」のカタログを作成］を押します。はじめてのときはmacOSが「リムーバブルボリューム」へのアクセスを確認するので、許可してください。
2. 終わったら、ドライブは取り外してかまいません。
3. 上の欄にファイルやフォルダーの名前の一部を入力すると、すべてのドライブから探します。
## 探す
- 空白で区切ると、すべての言葉を名前に含むものだけを出します。
- 大文字と小文字、全角と半角は区別しません。拡張子（.aiなど）でも探せます。
- 欄の下のボタンで、フォルダー・画像・動画・Adobeのデータなどに絞れます。言葉を入力せずにボタンだけを選ぶこともできます。
- 左でドライブを選ぶと、そのドライブだけから探します。
- 表の見出しを押すと、名前・サイズ・変更日で並べ替えます。多いときは、その並び順で先頭の5,000件を表示します。
- ⌘Fで検索の欄に移ります。Escで検索語を消します。
## 中身をたどる
左でドライブを選び、検索の欄を空にすると、フォルダーの中身を表示します。
- フォルダーはダブルクリックかReturnで開きます。⌘↑で1つ上へ戻ります。表の上に並ぶ名前を押しても戻れます。
- 検索結果のファイルは、［ファイル］＞［カタログの中の場所を表示］（⌘L）で、入っているフォルダーを開けます。
## ファイルを開く
ドライブをつないでいるときは、ファイルのダブルクリックか［Finder で表示］（⇧⌘R）でFinderに表示し、⌘Oで開きます。つないでいないときは、どのドライブが必要かとメモを表示します。
## メモ
ドライブを選ぶと、左下に保管場所などのメモを書けます。「棚の2段目、青いケース」のように書いておくと、必要なドライブをすぐ取り出せます。メモは容量と一緒に左の一覧にも表示するので、同じ名前のドライブも見分けられます。
## カタログを更新する
カタログは作成したときの内容です。ファイルを足したり消したりしたら、ドライブをつないで［カタログを更新］（⌘R）を押してください。
- 途中で中止したり、ドライブが外れたりしても、前のカタログは残ります。
- 設定の「カタログ」で、ドライブをつないだときに自動で更新するようにできます（初期値はオフ）。
- カタログが不要になったら、［ファイル］＞［カタログを削除…］でゴミ箱に入れます。ドライブの中身はそのままです。
## ドライブを取り出す
左の一覧でドライブ名の右にある取り出しボタンを押すか、ドライブを選んで［ファイル］＞［ドライブを取り出す］（⌘E）を選びます。
- 使用中で取り出せないときは、使っているアプリの名前（わかる場合）を表示します。
- 1台のドライブに複数のボリュームがあるときは、選んだボリュームだけを取り出します。残りがあればお知らせするので、すべて取り出してから外してください。
- カタログを作成・更新している間は取り出せません。先に［中止］を押してください。
## 記録しないもの
- 不可視のファイルとフォルダー、ゴミ箱、macOSやWindowsの管理用のフォルダー、Time Machineの「Backups.backupdb」。
- アプリや写真ライブラリなど（パッケージ）の中身。全体を1つのファイルとして記録します。設定の「カタログ」で中も記録するようにできます。
- ファイルの内容や画像の縮小版。
- 対象は外付けのドライブ、USBメモリ、SDカードです。内蔵ドライブ、ネットワーク上のドライブ、ディスクイメージは対象外です。
## 設定とホットキー
設定（⌘,）の「起動・常駐」で、ログイン時の起動、ウインドウを閉じても常駐、メニューバーのアイコン、アプリを呼び出すホットキーを選べます。どれも初期値はオフ・未設定です。「通知」では、作成・更新が終わったときの通知をオンにできます。
## 権限とデータ
ドライブは読むだけで、何も書き込みません。カタログはこのMacの ~/Library/Application Support/DriveLedger/Catalogs に保存し、どこにも送信しません（更新の確認を除く）。
## 困ったときは
- 「ドライブを読めませんでした」：システム設定＞プライバシーとセキュリティ＞ファイルとフォルダで、DriveLedgerの「リムーバブルボリューム」をオンにしてください。
- 「読めなかった項目があります」：アクセス権のないフォルダーなどです。ほかの項目は記録しています。
- 左にドライブが出ない：Finderに表示されているか確かめてください。
- ドライブを初期化すると、別のドライブとして扱います。古いカタログは削除してください。
- 終了：［DriveLedger］＞［DriveLedgerを終了］（⌘Q）。常駐がオフなら、ウインドウを閉じても終了します。
""",
 "en": """## Basics
DriveLedger records the names, sizes and modification dates of the files and folders on your external hard drives and SSDs (a catalog), so you can search them even when the drives are not connected.
1. Connect a drive and click Create Catalog. The first time, macOS asks for access to removable volumes; allow it.
2. When it finishes, you can disconnect the drive.
3. Type part of a file or folder name in the field at the top to search all drives.
## Searching
- Separate words with spaces to find only names that contain all of them.
- Upper and lower case, and full-width and half-width characters, are treated as the same. You can also search by extension, such as .ai.
- The buttons below the field narrow the results to folders, images, video, Adobe files and so on. You can use a button without typing anything.
- Select a drive on the left to search only that drive.
- Click a column heading to sort by name, size or date. When there are many results, the first 5,000 in that order are shown.
- Press ⌘F to go to the search field and Esc to clear it.
## Browsing
Select a drive on the left and leave the search field empty to see the contents of its folders.
- Open a folder with a double-click or Return. Press ⌘↑ to go up one level, or click a name in the path above the table.
- For a search result, File > Show Location in Catalog (⌘L) opens the folder that contains it.
## Opening files
When the drive is connected, double-click a file or choose Show in Finder (⇧⌘R) to show it in Finder, or press ⌘O to open it. When it is not connected, the app tells you which drive you need, with your note.
## Notes
Select a drive to write a note at the bottom left, such as where it is kept. “Second shelf, blue case” helps you find the right drive quickly. The note also appears in the list with the capacity, so you can tell drives with the same name apart.
## Updating a catalog
A catalog shows the drive as it was when the catalog was created. After adding or deleting files, connect the drive and click Update Catalog (⌘R).
- If you stop it or the drive is disconnected, the previous catalog is kept.
- In Settings > Catalogs you can update automatically when a drive is connected (off by default).
- To remove a catalog, choose File > Delete Catalog…. It is moved to the Trash, and the drive itself is not touched.
## Ejecting a drive
Click the eject button to the right of the drive name in the list, or select the drive and choose File > Eject Drive (⌘E).
- If the drive is in use, the name of the app using it is shown when known.
- If one drive has several volumes, only the selected volume is ejected. The app tells you what is left; eject all of them before disconnecting.
- You cannot eject a drive while its catalog is being created or updated. Click Stop first.
## What is not recorded
- Hidden files and folders, the trash, system folders made by macOS or Windows, and the Time Machine folder Backups.backupdb.
- The contents of packages such as apps and photo libraries. Each is recorded as one file. You can include their contents in Settings > Catalogs.
- The contents of files, and thumbnails.
- External drives, USB sticks and SD cards are supported. Internal drives, network drives and disk images are not.
## Settings and shortcuts
In Settings (⌘,) > Startup & Background you can launch at login, keep running after the window closes, show the menu bar icon and set a shortcut to show the app. All are off or unset by default. In Notifications you can be notified when a catalog is finished.
## Permissions and data
Drives are only read; nothing is written to them. Catalogs are stored on this Mac in ~/Library/Application Support/DriveLedger/Catalogs and are not sent anywhere (except update checks).
## Troubleshooting
- “The drive could not be read”: turn on Removable Volumes for DriveLedger in System Settings > Privacy & Security > Files & Folders.
- “Items could not be read”: these are folders you have no permission for, and so on. Everything else is recorded.
- A drive is missing from the list: check that it appears in Finder.
- An erased drive is treated as a different drive. Delete the old catalog.
- Quit: DriveLedger > Quit DriveLedger (⌘Q). If Keep running is off, closing the window also quits.
""",
 "zh-Hans": """## 基本操作
DriveLedger 会记录外置硬盘和 SSD 中文件与文件夹的名称、大小和修改日期（目录），即使未连接驱动器也能查找。
1. 连接驱动器，点按“创建目录”。首次使用时，macOS 会询问是否允许访问可移除的宗卷，请允许。
2. 完成后即可断开驱动器。
3. 在上方栏中输入文件或文件夹名称的一部分，即可在所有驱动器中查找。
## 查找
- 用空格分隔多个词，只显示名称中包含所有词的项目。
- 不区分大小写和全角、半角。也可以按扩展名（如 .ai）查找。
- 使用栏下方的按钮，可将结果限定为文件夹、图像、视频、Adobe 文件等。不输入文字也可以只选按钮。
- 在左侧选择驱动器，则只在该驱动器中查找。
- 点按表头可按名称、大小、修改日期排序。结果较多时，按该顺序显示前 5,000 项。
- 按 ⌘F 移到搜索栏，按 Esc 清除搜索词。
## 浏览内容
在左侧选择驱动器并清空搜索栏，即可显示文件夹中的内容。
- 连按或按 Return 打开文件夹。按 ⌘↑ 返回上一层，也可以点按表格上方的名称。
- 对于搜索结果，选择“文件”>“显示在目录中的位置”（⌘L），可打开其所在的文件夹。
## 打开文件
驱动器已连接时，连按文件或选择“在访达中显示”（⇧⌘R）可在访达中显示，按 ⌘O 可打开。未连接时，会显示需要哪个驱动器以及您的备注。
## 备注
选择驱动器后，可在左下方填写存放位置等备注。例如写上“第二层架子，蓝色盒子”，就能很快找到所需的驱动器。备注会与容量一起显示在左侧列表中，因此同名的驱动器也能区分。
## 更新目录
目录反映的是创建时的内容。添加或删除文件后，请连接驱动器并点按“更新目录”（⌘R）。
- 即使中途停止或驱动器断开，以前的目录也会保留。
- 在设置的“目录”中，可以选择连接驱动器时自动更新（默认关闭）。
- 不再需要目录时，选择“文件”>“删除目录…”将其移到废纸篓。驱动器中的内容保持不变。
## 推出驱动器
点按列表中驱动器名称右侧的推出按钮，或选择驱动器后选择“文件”>“推出驱动器”（⌘E）。
- 驱动器正在使用时，如能确定，会显示正在使用它的应用名称。
- 一个驱动器包含多个宗卷时，只推出所选的宗卷。如有剩余会提示，请全部推出后再断开。
- 创建或更新目录期间无法推出。请先点按“停止”。
## 不记录的内容
- 隐藏的文件和文件夹、废纸篓、macOS 或 Windows 的管理用文件夹，以及时间机器的“Backups.backupdb”。
- App、照片图库等程序包中的内容。整体记录为一个文件。可在设置的“目录”中选择同时记录其中的内容。
- 文件的内容和缩略图。
- 支持外置驱动器、U 盘和 SD 卡。不支持内置驱动器、网络驱动器和磁盘映像。
## 设置与快捷键
在设置（⌘,）的“启动与后台”中，可选择登录时启动、关闭窗口后继续运行、菜单栏图标以及调出应用的快捷键。默认均为关闭或未设置。在“通知”中，可开启创建或更新完成时的通知。
## 权限与数据
只读取驱动器，不写入任何数据。目录保存在此 Mac 的 ~/Library/Application Support/DriveLedger/Catalogs 中，不会发送到任何地方（检查更新除外）。
## 疑难解答
- “无法读取驱动器”：请在“系统设置”>“隐私与安全性”>“文件与文件夹”中，为 DriveLedger 打开“可移除的宗卷”。
- “有项目无法读取”：例如没有访问权限的文件夹。其他项目已记录。
- 左侧没有显示驱动器：请确认它是否显示在访达中。
- 抹掉后的驱动器会被视为另一个驱动器。请删除旧目录。
- 退出：“DriveLedger”>“退出 DriveLedger”（⌘Q）。如果未开启继续运行，关闭窗口也会退出。
""",
 "ko": """## 기본 사용법
DriveLedger는 외장 HDD와 SSD에 들어 있는 파일과 폴더의 이름, 크기, 수정일을 기록해(카탈로그), 드라이브를 연결하지 않았을 때도 찾을 수 있게 합니다.
1. 드라이브를 연결하고 '카탈로그 만들기'를 누릅니다. 처음에는 macOS가 이동식 볼륨 접근을 확인하므로 허용하세요.
2. 끝나면 드라이브를 분리해도 됩니다.
3. 위의 칸에 파일이나 폴더 이름의 일부를 입력하면 모든 드라이브에서 찾습니다.
## 찾기
- 공백으로 구분하면 모든 단어가 이름에 들어 있는 항목만 표시합니다.
- 대문자와 소문자, 전각과 반각을 구분하지 않습니다. 확장자(.ai 등)로도 찾을 수 있습니다.
- 칸 아래의 버튼으로 폴더, 이미지, 동영상, Adobe 파일 등으로 좁힐 수 있습니다. 단어를 입력하지 않고 버튼만 선택해도 됩니다.
- 왼쪽에서 드라이브를 선택하면 그 드라이브에서만 찾습니다.
- 표의 머리글을 누르면 이름, 크기, 수정일로 정렬합니다. 결과가 많으면 그 순서로 처음 5,000개를 표시합니다.
- ⌘F로 검색 칸으로 이동하고, Esc로 검색어를 지웁니다.
## 내용 살펴보기
왼쪽에서 드라이브를 선택하고 검색 칸을 비우면 폴더의 내용을 표시합니다.
- 폴더는 이중 클릭하거나 Return으로 엽니다. ⌘↑로 한 단계 위로 돌아갑니다. 표 위의 이름을 눌러도 돌아갈 수 있습니다.
- 검색 결과에서 '파일' > '카탈로그에서 위치 보기'(⌘L)를 선택하면 들어 있는 폴더를 엽니다.
## 파일 열기
드라이브가 연결되어 있으면 파일을 이중 클릭하거나 'Finder에서 보기'(⇧⌘R)로 Finder에 표시하고, ⌘O로 엽니다. 연결되어 있지 않으면 어떤 드라이브가 필요한지와 메모를 표시합니다.
## 메모
드라이브를 선택하면 왼쪽 아래에 보관 장소 등의 메모를 쓸 수 있습니다. '선반 두 번째 칸, 파란 상자'처럼 적어 두면 필요한 드라이브를 바로 꺼낼 수 있습니다. 메모는 용량과 함께 왼쪽 목록에도 표시되므로 이름이 같은 드라이브도 구분할 수 있습니다.
## 카탈로그 업데이트
카탈로그는 만들었을 때의 내용입니다. 파일을 추가하거나 삭제했으면 드라이브를 연결하고 '카탈로그 업데이트'(⌘R)를 누르세요.
- 도중에 중지하거나 드라이브가 분리되어도 이전 카탈로그는 남습니다.
- 설정의 '카탈로그'에서 드라이브를 연결했을 때 자동으로 업데이트하도록 할 수 있습니다(기본값은 꺼짐).
- 카탈로그가 필요 없으면 '파일' > '카탈로그 삭제…'로 휴지통에 넣습니다. 드라이브의 내용은 그대로입니다.
## 드라이브 추출
목록에서 드라이브 이름 오른쪽의 추출 버튼을 누르거나, 드라이브를 선택하고 '파일' > '드라이브 추출'(⌘E)을 선택합니다.
- 사용 중이어서 추출할 수 없으면, 알 수 있는 경우 사용 중인 앱의 이름을 표시합니다.
- 드라이브 하나에 볼륨이 여러 개 있으면 선택한 볼륨만 추출합니다. 남은 볼륨이 있으면 알려 주므로 모두 추출한 뒤 분리하세요.
- 카탈로그를 만들거나 업데이트하는 동안에는 추출할 수 없습니다. 먼저 '중지'를 누르세요.
## 기록하지 않는 것
- 가려진 파일과 폴더, 휴지통, macOS나 Windows의 관리용 폴더, Time Machine의 'Backups.backupdb'.
- 앱이나 사진 보관함 같은 패키지의 내용. 전체를 하나의 파일로 기록합니다. 설정의 '카탈로그'에서 내용도 기록하도록 할 수 있습니다.
- 파일의 내용과 축소 이미지.
- 외장 드라이브, USB 메모리, SD 카드를 지원합니다. 내장 드라이브, 네트워크 드라이브, 디스크 이미지는 지원하지 않습니다.
## 설정과 단축키
설정(⌘,)의 '시작 및 백그라운드'에서 로그인 시 실행, 윈도우를 닫아도 계속 실행, 메뉴 막대 아이콘, 앱을 불러오는 단축키를 선택할 수 있습니다. 기본값은 모두 꺼짐 또는 지정 안 함입니다. '알림'에서 만들기·업데이트가 끝났을 때의 알림을 켤 수 있습니다.
## 권한과 데이터
드라이브는 읽기만 하며 아무것도 쓰지 않습니다. 카탈로그는 이 Mac의 ~/Library/Application Support/DriveLedger/Catalogs에 저장되며 어디에도 보내지 않습니다(업데이트 확인 제외).
## 문제 해결
- '드라이브를 읽을 수 없습니다': 시스템 설정 > 개인정보 보호 및 보안 > 파일 및 폴더에서 DriveLedger의 '이동식 볼륨'을 켜세요.
- '읽지 못한 항목이 있습니다': 접근 권한이 없는 폴더 등입니다. 다른 항목은 기록했습니다.
- 왼쪽에 드라이브가 없음: Finder에 표시되는지 확인하세요.
- 드라이브를 지우면(초기화) 다른 드라이브로 취급합니다. 이전 카탈로그는 삭제하세요.
- 종료: 'DriveLedger' > 'DriveLedger 종료'(⌘Q). 계속 실행이 꺼져 있으면 윈도우를 닫아도 종료됩니다.
""",
}
