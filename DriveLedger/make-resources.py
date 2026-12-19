# -*- coding: utf-8 -*-
from pathlib import Path
import json
root = Path(__file__).parent
APP = 'DriveLedger'
# Japanese, English, Simplified Chinese, Korean. All UI keys share one validated table.
rows = '''
heading|ドライブのカタログ|Drive Catalogs|驱动器目录|드라이브 카탈로그
subtitle|外付けドライブの中身を記録し、つないでいないときもファイルやフォルダーを名前で探せます。|Records what is on your external drives so you can find files and folders by name even when the drives are not connected.|记录外置驱动器中的内容，即使未连接也能按名称查找文件和文件夹。|외장 드라이브의 내용을 기록해, 연결하지 않았을 때도 파일과 폴더를 이름으로 찾을 수 있습니다.
search.all|すべてのドライブから探す|Search all drives|在所有驱动器中查找|모든 드라이브에서 찾기
search.drive|「%@」から探す|Search “%@”|在“%@”中查找|‘%@’에서 찾기
search.clear|検索語を消す|Clear search|清除搜索词|검색어 지우기
kind.all|すべて|All|全部|모두
kind.folder|フォルダー|Folders|文件夹|폴더
kind.image|画像|Images|图像|이미지
kind.video|動画|Video|视频|동영상
kind.audio|音声|Audio|音频|오디오
kind.document|書類|Documents|文稿|문서
kind.adobe|Adobeのデータ|Adobe Files|Adobe 文件|Adobe 파일
kind.font|フォント|Fonts|字体|서체
kind.archive|圧縮・ディスクイメージ|Archives & Disk Images|压缩包与磁盘映像|압축·디스크 이미지
drives.title|ドライブ|Drives|驱动器|드라이브
drives.all|すべてのドライブ（%d）|All Drives (%d)|所有驱动器（%d）|모든 드라이브(%d)
drive.connected|接続中|Connected|已连接|연결됨
drive.disconnected|未接続|Not connected|未连接|연결 안 됨
drive.noCatalog|カタログなし|No catalog|无目录|카탈로그 없음
drive.separator|・| · | · | · 
drive.scanning|読んでいます… %@項目|Reading… %@ items|正在读取… %@ 项|읽는 중… %@개 항목
drive.capacity|%@（空き %@）|%@ (%@ free)|%@（可用 %@）|%@(여유 %@)
drive.counts|%@ファイル、%@フォルダー|%@ files, %@ folders|%@ 个文件，%@ 个文件夹|파일 %@개, 폴더 %@개
drive.scannedAt|カタログ：%@|Catalog: %@|目录：%@|카탈로그: %@
memo.label|保管場所などのメモ|Note, such as where the drive is kept|备注（例如存放位置）|보관 장소 등의 메모
memo.placeholder|メモ（保管場所など）|Note (where it is kept, etc.)|备注（存放位置等）|메모(보관 장소 등)
memo.tip|つないでいないドライブの項目を開こうとしたときにも表示します。|Also shown when you try to open an item on a drive that is not connected.|尝试打开未连接驱动器上的项目时也会显示。|연결하지 않은 드라이브의 항목을 열려고 할 때도 표시합니다.
button.create|カタログを作成|Create Catalog|创建目录|카탈로그 만들기
button.createFor|「%@」のカタログを作成|Create Catalog of “%@”|创建“%@”的目录|‘%@’의 카탈로그 만들기
button.update|カタログを更新|Update Catalog|更新目录|카탈로그 업데이트
button.deleteCatalog|カタログを削除…|Delete Catalog…|删除目录…|카탈로그 삭제…
button.eject|ドライブを取り出す|Eject Drive|推出驱动器|드라이브 추출
tip.eject|「%@」を取り出す|Eject “%@”|推出“%@”|‘%@’ 추출
drive.ejecting|取り出しています…|Ejecting…|正在推出…|추출하는 중…
list.separator|、|, |、|, 
status.ejected|「%@」を取り出しました。取り外せます。|“%@” was ejected. You can disconnect it now.|已推出“%@”。现在可以断开连接。|‘%@’을(를) 추출했습니다. 이제 분리해도 됩니다.
status.unmounted|「%1$@」を取り出しましたが、同じドライブの「%2$@」が残っています。取り外す前に、こちらも取り出してください。|“%1$@” was ejected, but “%2$@” on the same drive is still in use. Eject it too before disconnecting.|已推出“%1$@”，但同一驱动器上的“%2$@”仍处于连接状态。断开前请一并推出。|‘%1$@’을(를) 추출했지만 같은 드라이브의 ‘%2$@’이(가) 남아 있습니다. 분리하기 전에 함께 추출하세요.
status.ejectInUseBy|「%1$@」は「%2$@」が使っているため、取り出せません。ファイルを閉じてから、もう一度お試しください。|“%1$@” could not be ejected because “%2$@” is using it. Close its files and try again.|“%2$@”正在使用“%1$@”，因此无法推出。请关闭文件后再试。|‘%2$@’에서 사용하고 있어 ‘%1$@’을(를) 추출할 수 없습니다. 파일을 닫은 뒤 다시 시도하세요.
status.ejectInUse|「%@」は使用中のため、取り出せません。開いているファイルを閉じてから、もう一度お試しください。|“%@” could not be ejected because it is in use. Close any open files and try again.|“%@”正在使用中，无法推出。请关闭打开的文件后再试。|‘%@’이(가) 사용 중이어서 추출할 수 없습니다. 열려 있는 파일을 닫은 뒤 다시 시도하세요.
status.ejectFailed|「%1$@」を取り出せませんでした（%2$@）。|“%1$@” could not be ejected (%2$@).|无法推出“%1$@”（%2$@）。|‘%1$@’을(를) 추출할 수 없습니다(%2$@).
button.stop|中止|Stop|停止|중지
button.cancel|キャンセル|Cancel|取消|취소
button.delete|カタログを削除|Delete Catalog|删除目录|카탈로그 삭제
button.ok|OK|OK|好|확인
button.privacy|システム設定を開く|Open System Settings|打开系统设置|시스템 설정 열기
tip.build|ドライブの中を読んで記録します。ドライブには何も書き込みません。|Reads and records the contents of the drive. Nothing is written to the drive.|读取并记录驱动器中的内容。不会向驱动器写入任何数据。|드라이브의 내용을 읽어 기록합니다. 드라이브에는 아무것도 쓰지 않습니다.
tip.connect|ドライブをつなぐと更新できます。|Connect the drive to update its catalog.|连接驱动器后即可更新。|드라이브를 연결하면 업데이트할 수 있습니다.
column.name|名前|Name|名称|이름
column.drive|ドライブ|Drive|驱动器|드라이브
column.folder|場所|Location|位置|위치
column.size|サイズ|Size|大小|크기
column.modified|変更日|Date Modified|修改日期|수정일
table.label|ファイルとフォルダーの一覧|List of files and folders|文件和文件夹列表|파일과 폴더 목록
results.count|%@件|%@ found|找到 %@ 项|%@개 찾음
results.limited|%1$@件（先頭の%2$@件を表示）|%1$@ found (showing the first %2$@)|找到 %1$@ 项（显示前 %2$@ 项）|%1$@개 찾음(처음 %2$@개 표시)
empty.noDrives|外付けのHDDやSSDをつなぐと、ここからカタログを作成できます。|Connect an external hard drive or SSD to create its catalog here.|连接外置硬盘或 SSD 后，可在此创建目录。|외장 HDD나 SSD를 연결하면 여기에서 카탈로그를 만들 수 있습니다.
empty.noCatalogs|カタログはまだありません。作成すると、ドライブを外したあとも探せます。|No catalogs yet. Once created, you can search a drive even after disconnecting it.|还没有目录。创建后，断开驱动器也能查找。|아직 카탈로그가 없습니다. 만들어 두면 드라이브를 분리한 뒤에도 찾을 수 있습니다.
empty.prompt|ファイルやフォルダーの名前を入力してください。\\n左でドライブを選ぶと、中身をたどれます。|Type the name of a file or folder.\\nSelect a drive on the left to browse its contents.|请输入文件或文件夹的名称。\\n在左侧选择驱动器即可浏览其内容。|파일이나 폴더의 이름을 입력하세요.\\n왼쪽에서 드라이브를 선택하면 내용을 살펴볼 수 있습니다.
empty.notCataloged|このドライブのカタログはまだありません。|This drive has no catalog yet.|此驱动器还没有目录。|이 드라이브의 카탈로그가 아직 없습니다.
empty.folder|このフォルダーは空です。|This folder is empty.|此文件夹为空。|이 폴더는 비어 있습니다.
empty.results|見つかりません。|Nothing found.|未找到。|찾을 수 없습니다.
status.created|「%@」のカタログを作成しました（%@ファイル、%@フォルダー）。|Created the catalog of “%@” (%@ files, %@ folders).|已创建“%@”的目录（%@ 个文件，%@ 个文件夹）。|‘%@’의 카탈로그를 만들었습니다(파일 %@개, 폴더 %@개).
status.updated|「%@」のカタログを更新しました（%@ファイル、%@フォルダー）。|Updated the catalog of “%@” (%@ files, %@ folders).|已更新“%@”的目录（%@ 个文件，%@ 个文件夹）。|‘%@’의 카탈로그를 업데이트했습니다(파일 %@개, 폴더 %@개).
status.unreadable|読めなかった項目が%@件あります。|%@ items could not be read.|有 %@ 项无法读取。|읽지 못한 항목이 %@개 있습니다.
status.cancelled|「%@」の読み込みを中止しました。以前のカタログがあれば、そのまま残っています。|Stopped reading “%@”. Any earlier catalog is kept as it was.|已停止读取“%@”。如有以前的目录，则保持不变。|‘%@’ 읽기를 중지했습니다. 이전 카탈로그가 있으면 그대로 남아 있습니다.
status.failed|「%@」のカタログを作成できませんでした。|Could not create the catalog of “%@”.|无法创建“%@”的目录。|‘%@’의 카탈로그를 만들 수 없습니다.
status.deleted|「%@」のカタログをゴミ箱に入れました。|Moved the catalog of “%@” to the Trash.|已将“%@”的目录移到废纸篓。|‘%@’의 카탈로그를 휴지통으로 옮겼습니다.
status.broken|読めないカタログが%d件あります。ドライブをつないで作成し直してください。|%d catalogs could not be read. Connect the drives and create them again.|有 %d 个目录无法读取。请连接驱动器重新创建。|읽을 수 없는 카탈로그가 %d개 있습니다. 드라이브를 연결해 다시 만드세요.
status.connect|「%@」は未接続です。つなぐと開けます。|“%@” is not connected. Connect it to open this item.|“%@”未连接。连接后即可打开。|‘%@’이(가) 연결되어 있지 않습니다. 연결하면 열 수 있습니다.
status.memo|メモ：%@|Note: %@|备注：%@|메모: %@
status.moved|「%@」は見つかりません。カタログの作成後に移動・削除されたようです。カタログを更新してください。|“%@” was not found. It seems to have been moved or deleted since the catalog was created. Update the catalog.|找不到“%@”。可能在创建目录后被移动或删除。请更新目录。|‘%@’을(를) 찾을 수 없습니다. 카탈로그를 만든 뒤 이동하거나 삭제한 것 같습니다. 카탈로그를 업데이트하세요.
status.copied|パスをコピーしました。|Copied the path.|已拷贝路径。|경로를 복사했습니다.
notify.created|「%@」のカタログを作成しました|Created the catalog of “%@”|已创建“%@”的目录|‘%@’의 카탈로그를 만들었습니다
notify.updated|「%@」のカタログを更新しました|Updated the catalog of “%@”|已更新“%@”的目录|‘%@’의 카탈로그를 업데이트했습니다
delete.title|「%@」のカタログを削除しますか？|Delete the catalog of “%@”?|要删除“%@”的目录吗？|‘%@’의 카탈로그를 삭제하시겠습니까?
delete.detail|カタログのファイル（メモを含む）をゴミ箱に入れます。ドライブの中身には触れません。|The catalog file, including its note, is moved to the Trash. The contents of the drive are not touched.|目录文件（包括备注）将移到废纸篓。不会触及驱动器中的内容。|카탈로그 파일(메모 포함)을 휴지통으로 옮깁니다. 드라이브의 내용은 건드리지 않습니다.
quit.title|カタログを作成しています。中止して終了しますか？|A catalog is being created. Stop and quit?|正在创建目录。要停止并退出吗？|카탈로그를 만들고 있습니다. 중지하고 종료하시겠습니까?
quit.detail|以前のカタログがあれば、そのまま残ります。|Any earlier catalog is kept as it was.|如有以前的目录，则保持不变。|이전 카탈로그가 있으면 그대로 남습니다.
quit.stop|中止して終了|Stop and Quit|停止并退出|중지하고 종료
error.cancelled|中止しました。|Stopped.|已停止。|중지했습니다.
error.unreadable|ドライブを読めませんでした（%@）。システム設定の「プライバシーとセキュリティ」＞「ファイルとフォルダ」で、DriveLedgerのリムーバブルボリュームを許可してください。|The drive could not be read (%@). In System Settings > Privacy & Security > Files & Folders, allow Removable Volumes for DriveLedger.|无法读取驱动器（%@）。请在“系统设置”>“隐私与安全性”>“文件与文件夹”中，允许 DriveLedger 访问可移除的宗卷。|드라이브를 읽을 수 없습니다(%@). 시스템 설정 > 개인정보 보호 및 보안 > 파일 및 폴더에서 DriveLedger의 이동식 볼륨을 허용하세요.
error.disconnected|途中でドライブが外れました。つなぎ直して、もう一度お試しください。|The drive was disconnected. Connect it again and retry.|驱动器已断开。请重新连接后再试。|도중에 드라이브가 분리되었습니다. 다시 연결한 뒤 시도하세요.
error.database|カタログのファイルを読み書きできませんでした（%@）。|The catalog file could not be read or written (%@).|无法读写目录文件（%@）。|카탈로그 파일을 읽거나 쓸 수 없습니다(%@).
menu.reveal|Finder で表示|Show in Finder|在访达中显示|Finder에서 보기
menu.open|開く|Open|打开|열기
menu.showInCatalog|カタログの中の場所を表示|Show Location in Catalog|显示在目录中的位置|카탈로그에서 위치 보기
menu.copyPath|パスをコピー|Copy Path|拷贝路径|경로 복사
menu.goUp|上のフォルダーへ|Enclosing Folder|上层文件夹|상위 폴더
menu.find|探す|Find|查找|찾기
settings.catalog|カタログ|Catalogs|目录|카탈로그
settings.autoUpdate|ドライブをつないだら、カタログを自動で更新|Update the catalog when a drive is connected|连接驱动器时自动更新目录|드라이브를 연결하면 카탈로그를 자동으로 업데이트
settings.autoUpdateDetail|DriveLedgerの起動中に、カタログのあるドライブをつないだときだけ更新します。|Only while DriveLedger is running, and only for drives that already have a catalog.|仅在 DriveLedger 运行时，对已有目录的驱动器进行更新。|DriveLedger가 실행 중일 때, 카탈로그가 있는 드라이브를 연결한 경우에만 업데이트합니다.
settings.packages|パッケージの中のファイルも記録|Also record files inside packages|同时记录程序包中的文件|패키지 안의 파일도 기록
settings.packagesDetail|アプリや写真ライブラリなど、Finderで1つのファイルに見えるものの中も探せるようにします。次の作成・更新から反映します。|Makes the contents of apps, photo libraries and other items that look like one file in Finder searchable. Applies from the next time a catalog is created or updated.|使 App、照片图库等在访达中显示为单个文件的项目内容也可查找。从下次创建或更新起生效。|앱이나 사진 보관함처럼 Finder에서 하나의 파일로 보이는 항목의 내용도 찾을 수 있게 합니다. 다음에 만들거나 업데이트할 때부터 적용됩니다.
settings.storage|保存場所|Storage|存储位置|저장 위치
settings.storageDetail|カタログは、このMacの中にドライブごとのファイルで保存しています。|Catalogs are stored on this Mac, one file per drive.|目录以每个驱动器一个文件的形式存储在此 Mac 上。|카탈로그는 드라이브별 파일로 이 Mac에 저장됩니다.
settings.showStorage|保存場所を Finder で表示|Show Storage in Finder|在访达中显示存储位置|Finder에서 저장 위치 보기
settings.notify|カタログの作成・更新が終わったら通知|Notify when a catalog is created or updated|目录创建或更新完成时通知|카탈로그 만들기·업데이트가 끝나면 알림
sync.note|「カタログ」タブの設定を書き出し・同期します。|Exports and syncs the settings in the Catalogs tab.|导出并同步“目录”标签页中的设置。|‘카탈로그’ 탭의 설정을 내보내고 동기화합니다.
sync.perMac|カタログ本体とメモ、起動・常駐、通知、ホットキー、ウインドウの位置はMacごとです。|The catalogs and notes, startup, notifications, shortcuts and window positions stay on each Mac.|目录本身与备注、启动与后台、通知、快捷键和窗口位置按每台 Mac 保存。|카탈로그와 메모, 시작 및 백그라운드, 알림, 단축키, 윈도우 위치는 Mac마다 따로 저장됩니다.
aboutDetail|外付けドライブの中身を記録し、つないでいないときも探せます。サポート：同梱のREADME.md|Records the contents of external drives so you can search them offline. Support: bundled README.md|记录外置驱动器的内容，未连接时也能查找。支持：内置的 README.md|외장 드라이브의 내용을 기록해 연결하지 않았을 때도 찾을 수 있습니다. 지원: 내장된 README.md
openMainWindow|メインウインドウを開く|Open Main Window|打开主窗口|메인 윈도우 열기
settings|設定…|Settings…|设置…|설정…
settingsWindow|設定|Settings|设置|설정
help|{APP}ヘルプ|{APP} Help|{APP} 帮助|{APP} 도움말
helpMenu|ヘルプ|Help|帮助|도움말
quit|{APP}を終了|Quit {APP}|退出 {APP}|{APP} 종료
hide|{APP}を隠す|Hide {APP}|隐藏 {APP}|{APP} 가리기
hideOthers|ほかを隠す|Hide Others|隐藏其他|기타 가리기
showAll|すべてを表示|Show All|全部显示|모두 보기
services|サービス|Services|服务|서비스
fileMenu|ファイル|File|文件|파일
close|ウインドウを閉じる|Close Window|关闭窗口|윈도우 닫기
editMenu|編集|Edit|编辑|편집
undo|取り消す|Undo|撤销|실행 취소
redo|やり直す|Redo|重做|실행 복귀
cut|カット|Cut|剪切|오려두기
copy|コピー|Copy|拷贝|복사하기
paste|ペースト|Paste|粘贴|붙여넣기
selectAll|すべてを選択|Select All|全选|모두 선택
windowMenu|ウインドウ|Window|窗口|윈도우
minimize|しまう|Minimize|最小化|최소화
zoom|拡大／縮小|Zoom|缩放|확대/축소
bringAllToFront|すべてを手前に移動|Bring All to Front|前置全部窗口|모두 앞으로 가져오기
about|{APP}について|About {APP}|关于 {APP}|{APP}에 관하여
resident|ウインドウを閉じても常駐|Keep running after closing the window|关闭窗口后继续运行|윈도우를 닫아도 계속 실행
residentDetail|オンにすると、閉じた後もDockやメニューバーから再表示できます。オフ（初期値）では閉じると終了します。|When on, reopen from the Dock or menu bar. When off (the default), closing the window quits.|开启后可从 Dock 或菜单栏再次打开。关闭（默认）时，关闭窗口即退出。|켜면 Dock 또는 메뉴 막대에서 다시 열 수 있습니다. 끄면(기본값) 창을 닫을 때 종료됩니다.
launchShortcut|アプリ起動のホットキー|App launch keyboard shortcut|启动应用快捷键|앱 실행 키보드 단축키
openShortcuts|ショートカットを開く|Open Shortcuts|打开快捷指令|단축어 열기
shortcutDetail|ショートカットAppで「アプリを開く」に{APP}を指定し、キーを割り当ててください。未起動時も使えます。|In Shortcuts, create an Open App action for {APP} and assign a key. It works even when the app is not running.|在快捷指令中为 {APP} 创建“打开 App”并分配按键，应用未运行时也可使用。|단축어 앱에서 {APP}을 여는 동작을 만들고 키를 지정하세요. 앱이 실행 중이 아니어도 작동합니다.
appHotkeyHint|{APP}の起動中に押すと、どのアプリからでもメインウインドウを表示します。未起動のときは上の「ショートカットを開く」で割り当てたキーを使ってください。|While {APP} is running, press it in any app to show the main window. When it is not running, use the key assigned with Open Shortcuts above.|{APP} 运行时，在任何应用中按下即可显示主窗口。未运行时请使用上方“打开快捷指令”中分配的按键。|{APP}이 실행 중일 때 어느 앱에서든 누르면 메인 윈도우를 표시합니다. 실행 중이 아닐 때는 위의 '단축어 열기'에서 지정한 키를 사용하세요.
'''
# Shared menu / settings rows carry {APP}.
rows = rows.replace('{APP}', APP)
table = [[cell.replace('\\n', '\n') for cell in line.split('|')] for line in rows.splitlines() if line]  # \\n in a row is a line break
assert all(len(r) == 5 for r in table), [r[0] for r in table if len(r) != 5]
assert len({r[0] for r in table}) == len(table), 'duplicate key'

# Help text lives in help_text.py (markup rendered by Shared/AppStandards/HelpDocument.swift).
from help_text import HELP
# Shown by macOS when it asks for access to a removable volume.
USAGE = ['カタログを作るために、このドライブのファイルの名前・サイズ・日付を読みます。ドライブには何も書き込みません。',
         'DriveLedger reads the names, sizes and dates of the files on this drive to create its catalog. Nothing is written to the drive.',
         'DriveLedger 会读取此驱动器上文件的名称、大小和日期以创建目录。不会向驱动器写入任何数据。',
         '카탈로그를 만들기 위해 이 드라이브의 파일 이름, 크기, 날짜를 읽습니다. 드라이브에는 아무것도 쓰지 않습니다.']
# Only touch files that change, so a build and a test can run at the same time.
def write(path, text):
    if not path.exists() or path.read_text() != text: path.write_text(text)
for i, lang in enumerate(['ja', 'en', 'zh-Hans', 'ko']):
    p = root / 'Resources' / f'{lang}.lproj'
    p.mkdir(parents=True, exist_ok=True)
    write(p / 'Localizable.strings', '\n'.join(f'{json.dumps(r[0], ensure_ascii=False)} = {json.dumps(r[i + 1], ensure_ascii=False)};' for r in table) + '\n')
    write(p / 'InfoPlist.strings', f'"CFBundleDisplayName" = "{APP}";\n"NSRemovableVolumesUsageDescription" = {json.dumps(USAGE[i], ensure_ascii=False)};\n')
    write(p / 'Help.txt', HELP[lang])
print('resources written')
