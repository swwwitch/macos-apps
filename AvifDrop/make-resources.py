# -*- coding: utf-8 -*-
from pathlib import Path
import json
root = Path(__file__).parent
APP = 'AvifDrop'
# Japanese, English, Simplified Chinese, Korean. All UI keys share one validated table.
rows = '''
heading|画像をAVIFに変換|Convert Images to AVIF|将图像转换为 AVIF|이미지를 AVIF로 변환
subtitle|ドロップした画像を変換し、元の画像と同じ場所に保存します。元の画像はそのまま残ります。|Drop images to convert them. The results are saved next to the originals, which are kept.|转换拖入的图像，并存储在原图像所在位置。原图像保持不变。|놓은 이미지를 변환해 원본과 같은 위치에 저장합니다. 원본은 그대로 남습니다.
quality.title|画質|Quality|质量|화질
quality.small|軽い|Smaller|较小|가볍게
quality.fine|きれい|Finer|精细|선명하게
quality.tip|次にドロップする画像から反映します。|Applies to the next images you drop.|从下次拖入的图像起生效。|다음에 놓는 이미지부터 적용됩니다.
drop.title|ここに画像やフォルダーをドロップ|Drop images or folders here|将图像或文件夹拖到此处|여기에 이미지나 폴더를 놓으세요
drop.detail|PNG・JPEG・HEIC・TIFF・WebP・PSDなど|PNG, JPEG, HEIC, TIFF, WebP, PSD and more|PNG、JPEG、HEIC、TIFF、WebP、PSD 等|PNG, JPEG, HEIC, TIFF, WebP, PSD 등
button.choose|ファイルを選択…|Choose Files…|选取文件…|파일 선택…
menu.choose|ファイルを選択…|Choose Files…|选取文件…|파일 선택…
button.convert|変換|Convert|转换|변환
panel.message|AVIFに変換する画像やフォルダーを選んでください。|Choose the images or folders to convert to AVIF.|请选取要转换为 AVIF 的图像或文件夹。|AVIF로 변환할 이미지나 폴더를 선택하세요.
button.stop|中止|Stop|停止|중지
button.cancel|キャンセル|Cancel|取消|취소
button.clear|一覧を消去|Clear List|清除列表|목록 지우기
menu.reveal|Finder で表示|Show in Finder|在访达中显示|Finder에서 보기
status.progress|変換しています… %d／%d|Converting… %d of %d|正在转换… %d／%d|변환 중… %d/%d
status.done|%d枚を変換しました。%@ → %@（%@）|Converted: %d. %@ → %@ (%@)|已转换 %d 张。%@ → %@（%@）|%d장을 변환했습니다. %@ → %@(%@)
status.failed|%d枚を変換できませんでした。|Could not convert: %d|%d 张无法转换。|%d장을 변환할 수 없습니다.
state.waiting|待機中|Waiting|等待中|대기 중
state.working|変換中|Converting|转换中|변환 중
state.done|変換済み|Converted|已转换|변환됨
state.failed|失敗|Failed|失败|실패
state.cancelled|中止しました。|Stopped.|已停止。|중지했습니다.
state.firstFrame|最初の1枚だけを変換しました。|Only the first frame was converted.|仅转换了第一帧。|첫 번째 프레임만 변환했습니다.
state.larger|元の画像より大きくなりました。|Larger than the original.|比原图像更大。|원본보다 커졌습니다.
note.noImages|変換できる画像がありませんでした。|No images that can be converted were found.|没有可转换的图像。|변환할 수 있는 이미지가 없습니다.
note.skipped|変換できない%d項目は除きました。|Skipped items that cannot be converted: %d|已跳过 %d 个无法转换的项目。|변환할 수 없는 %d개 항목은 제외했습니다.
note.notFile|Webページの画像は、Finderに保存してからドロップしてください。|Save images from web pages to Finder first, then drop them.|请先将网页中的图像存储到访达，再拖入。|웹 페이지의 이미지는 Finder에 저장한 뒤 놓으세요.
quit.title|変換を中止して終了しますか？|Stop converting and quit?|要停止转换并退出吗？|변환을 중지하고 종료할까요?
quit.detail|変換中の画像は保存してから終了します。残りの画像は変換しません。|Images being converted are saved before quitting. The rest are not converted.|正在转换的图像会在存储后退出，其余图像不会转换。|변환 중인 이미지는 저장한 뒤 종료합니다. 나머지 이미지는 변환하지 않습니다.
quit.stop|中止して終了|Stop and Quit|停止并退出|중지하고 종료
error.unreadable|画像を読み込めませんでした。|The image could not be read.|无法读取图像。|이미지를 읽을 수 없습니다.
error.tooLarge|画像が大きすぎます。|The image is too large.|图像过大。|이미지가 너무 큽니다.
error.encode|変換できませんでした（%@）。|Conversion failed (%@).|无法转换（%@）。|변환할 수 없습니다(%@).
error.write|元の画像と同じ場所に保存できませんでした。%@|Could not save next to the original. %@|无法存储到原图像所在位置。%@|원본과 같은 위치에 저장할 수 없습니다. %@
sync.note|画質の設定を書き出し・同期します。|Exports and syncs the quality setting.|导出并同步质量设置。|화질 설정을 내보내고 동기화합니다.
sync.perMac|起動・常駐、ホットキー、ウインドウの位置はMacごとです。|Startup, shortcuts and window positions stay on each Mac.|启动与后台、快捷键和窗口位置按每台 Mac 保存。|시작 및 백그라운드, 단축키, 윈도우 위치는 Mac마다 따로 저장됩니다.
aboutDetail|画像をAVIFに変換します。libavif・libaomを使用しています。サポート：同梱のREADME.md|Converts images to AVIF. Uses libavif and libaom. Support: bundled README.md|将图像转换为 AVIF。使用 libavif 和 libaom。支持：内置的 README.md|이미지를 AVIF로 변환합니다. libavif와 libaom을 사용합니다. 지원: 내장된 README.md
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
# Shown by macOS when it asks for access to Desktop, Documents, etc.
USAGE = ['変換した画像を、元の画像と同じ場所に保存します。', 'AvifDrop saves the converted images next to the originals.', 'AvifDrop 会将转换后的图像存储在原图像所在位置。', '변환한 이미지를 원본과 같은 위치에 저장합니다.']
USAGE_KEYS = ['DesktopFolder', 'DocumentsFolder', 'DownloadsFolder', 'RemovableVolumes', 'NetworkVolumes']
# Only touch files that change, so a build and a test can run at the same time.
def write(path, text):
    if not path.exists() or path.read_text() != text: path.write_text(text)
for i, lang in enumerate(['ja', 'en', 'zh-Hans', 'ko']):
    p = root / 'Resources' / f'{lang}.lproj'
    p.mkdir(parents=True, exist_ok=True)
    write(p / 'Localizable.strings', '\n'.join(f'{json.dumps(r[0], ensure_ascii=False)} = {json.dumps(r[i + 1], ensure_ascii=False)};' for r in table) + '\n')
    usage = ''.join(f'"NS{k}UsageDescription" = {json.dumps(USAGE[i], ensure_ascii=False)};\n' for k in USAGE_KEYS)
    write(p / 'InfoPlist.strings', f'"CFBundleDisplayName" = "{APP}";\n' + usage)
    write(p / 'Help.txt', HELP[lang])
print('resources written')
