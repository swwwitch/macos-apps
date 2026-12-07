# -*- coding: utf-8 -*-
from pathlib import Path
import json
root = Path(__file__).parent
APP = 'SkillShelf'
# Japanese, English, Simplified Chinese, Korean. All UI keys share one validated table.
rows = '''
heading|AIアシスタントのスキル|AI Assistant Skills|AI 助手技能|AI 어시스턴트 기술
subtitle|Illustrator の AI アシスタントに登録したスキルを一覧にし、保存場所を Dropbox などに移せます。|Lists the skills saved for the Illustrator AI Assistant and lets you keep them in Dropbox or another folder.|列出为 Illustrator AI 助手存储的技能，并可将其存放到 Dropbox 等文件夹。|Illustrator AI 어시스턴트에 저장된 기술을 나열하고, Dropbox 등의 폴더에 보관할 수 있습니다.
list.title|スキル|Skills|技能|기술
list.count|スキル（%d）|Skills (%d)|技能（%d）|기술(%d)
row.version|バージョン %@|Version %@|版本 %@|버전 %@
row.noSkillFile|SKILL.md がありません|No SKILL.md|没有 SKILL.md|SKILL.md 없음
empty.noFolder|スキルのフォルダーがありません。Illustrator の AI アシスタントでスキルを保存すると作られます。|The skills folder does not exist yet. It is created when you save a skill in the Illustrator AI Assistant.|技能文件夹尚不存在。在 Illustrator AI 助手中存储技能后会创建。|기술 폴더가 아직 없습니다. Illustrator AI 어시스턴트에서 기술을 저장하면 만들어집니다.
empty.noSkills|スキルはまだありません。|No skills yet.|还没有技能。|아직 기술이 없습니다.
button.openFolder|スキルのフォルダーを開く|Open Skills Folder|打开技能文件夹|기술 폴더 열기
tip.openFolder|スキルのフォルダー（シンボリックリンクならリンク先）を Finder で開きます。|Opens the skills folder (or the folder its symbolic link points to) in Finder.|在访达中打开技能文件夹（若为符号链接则打开其指向的文件夹）。|Finder에서 기술 폴더(심볼릭 링크이면 링크 대상)를 엽니다.
empty.broken|リンク先のフォルダーがありません。［リンクを作成…］でリンク先を選び直してください。|The folder the link points to is missing. Choose it again with Create Link….|链接指向的文件夹不存在。请用“创建链接…”重新选择。|링크 대상 폴더가 없습니다. “링크 만들기…”로 다시 선택하세요.
location.label|場所|Location|位置|위치
location.linked|シンボリックリンク|Symbolic link|符号链接|심볼릭 링크
location.broken|リンク切れ（%@）|Broken link (%@)|链接已失效（%@）|끊어진 링크(%@)
location.missing|ありません|None|不存在|없음
button.move|フォルダーを移動…|Move Folder…|移动文件夹…|폴더 이동…
button.change|変更…|Change…|更改…|변경…
button.link|リンクを作成…|Create Link…|创建链接…|링크 만들기…
tip.move|skills フォルダーを Dropbox などに移し、元の場所にシンボリックリンクを作ります。移動先に skills があればマージします。|Moves the skills folder to Dropbox or elsewhere and leaves a symbolic link in its place. If the destination already has skills, they are merged.|将 skills 文件夹移到 Dropbox 等位置，并在原位置创建符号链接。若目标已有 skills，则合并。|skills 폴더를 Dropbox 등으로 옮기고 원래 위치에 심볼릭 링크를 만듭니다. 대상에 skills가 있으면 병합합니다.
tip.change|リンク先の skills フォルダーを別の場所に移し、リンクの向き先を変えます。移動先に skills があればマージします。|Moves the linked skills folder somewhere else and repoints the link. If the destination already has skills, they are merged.|将链接指向的 skills 文件夹移到其他位置，并更改链接的指向。若目标已有 skills，则合并。|링크 대상 skills 폴더를 다른 곳으로 옮기고 링크가 가리키는 곳을 바꿉니다. 대상에 skills가 있으면 병합합니다.
tip.link|何も移さず、選んだフォルダーを指すシンボリックリンクを作ります（ほかの Mac と Dropbox で共有するときなど）。|Creates a symbolic link to the folder you choose without moving anything (for example, to share skills with another Mac through Dropbox).|不移动任何内容，创建指向所选文件夹的符号链接（例如通过 Dropbox 与其他 Mac 共享时）。|아무것도 옮기지 않고 선택한 폴더를 가리키는 심볼릭 링크를 만듭니다(Dropbox로 다른 Mac과 공유할 때 등).
panel.move|skills フォルダーの移動先を選んでください。選んだフォルダーの中に skills を作ります（名前が skills のフォルダーを選ぶと、そのフォルダーを使います）。|Choose where to move the skills folder. A skills folder is created inside the folder you choose (if you choose a folder named skills, that folder is used).|请选择 skills 文件夹的目标位置。将在所选文件夹中创建 skills（若选择名为 skills 的文件夹，则直接使用它）。|skills 폴더를 옮길 위치를 선택하세요. 선택한 폴더 안에 skills를 만듭니다(이름이 skills인 폴더를 선택하면 그 폴더를 사용합니다).
panel.change|リンク先の新しい場所を選んでください。選んだフォルダーの中に skills を作ります（名前が skills のフォルダーを選ぶと、そのフォルダーを使います）。|Choose the new location for the link. A skills folder is created inside the folder you choose (if you choose a folder named skills, that folder is used).|请选择链接的新位置。将在所选文件夹中创建 skills（若选择名为 skills 的文件夹，则直接使用它）。|링크의 새 위치를 선택하세요. 선택한 폴더 안에 skills를 만듭니다(이름이 skills인 폴더를 선택하면 그 폴더를 사용합니다).
panel.link|リンク先にするフォルダーを選んでください。選んだフォルダーの中の skills を使います（無ければ作ります。名前が skills のフォルダーを選ぶと、そのフォルダーを使います）。|Choose the folder to link to. The skills folder inside it is used (created if missing; if you choose a folder named skills, that folder is used).|请选择链接指向的文件夹。将使用其中的 skills（不存在则创建；若选择名为 skills 的文件夹，则直接使用它）。|링크할 폴더를 선택하세요. 그 안의 skills를 사용합니다(없으면 만들고, 이름이 skills인 폴더를 선택하면 그 폴더를 사용합니다).
panel.prompt.move|ここに移動|Move Here|移到此处|여기로 이동
panel.prompt.change|ここに変更|Use This Folder|使用此文件夹|이 폴더 사용
panel.prompt.link|ここにリンク|Link Here|链接到此处|여기에 링크
confirm.move|skills フォルダーを移動しますか？|Move the skills folder?|要移动 skills 文件夹吗？|skills 폴더를 이동하시겠습니까?
confirm.move.detail|%1$@ を %2$@ に移し、元の場所にそこを指すシンボリックリンクを作ります。|%1$@ is moved to %2$@, and a symbolic link to it is left in the original place.|将 %1$@ 移到 %2$@，并在原位置创建指向它的符号链接。|%1$@을(를) %2$@(으)로 옮기고 원래 위치에 그곳을 가리키는 심볼릭 링크를 만듭니다.
confirm.change|リンク先を変更しますか？|Change where the link points?|要更改链接的位置吗？|링크 위치를 변경하시겠습니까?
confirm.change.detail|リンク先の %1$@ を %2$@ に移し、リンクの向き先を変えます。|The linked folder %1$@ is moved to %2$@, and the link is repointed there.|将链接指向的 %1$@ 移到 %2$@，并更改链接的指向。|링크 대상 %1$@을(를) %2$@(으)로 옮기고 링크가 그곳을 가리키도록 바꿉니다.
confirm.merge|選んだ場所に skills フォルダーがあります。マージしますか？|The chosen location already has a skills folder. Merge them?|所选位置已有 skills 文件夹。要合并吗？|선택한 위치에 이미 skills 폴더가 있습니다. 병합하시겠습니까?
confirm.merge.detail|今：%1$@（%2$@）\\n選んだ場所：%3$@（%4$@）\\n\\n選んだ場所に無いスキルを写します。同じ名前で中身が異なるスキルは、中のファイルの更新日が新しい方を残します。今の skills は丸ごとバックアップのフォルダーに移し、置き換えたスキルも同じフォルダーに残します（何も消しません）。そのあと、元の場所のリンクを選んだ場所に向けます。|Current: %1$@ (%2$@)\\nChosen: %3$@ (%4$@)\\n\\nSkills missing in the chosen location are copied there. For a skill with the same name but different contents, the side with the newer files is kept. The current skills folder is moved whole into a backup folder, and replaced skills are kept there too (nothing is deleted). The link in the original place then points to the chosen location.|当前：%1$@（%2$@）\\n所选：%3$@（%4$@）\\n\\n将所选位置没有的技能复制过去。同名但内容不同的技能，保留其中文件更新日期较新的一方。当前的 skills 会整个移入备份文件夹，被替换的技能也保留在该文件夹中（不会删除任何内容）。随后，原位置的链接将指向所选位置。|현재: %1$@(%2$@)\\n선택한 위치: %3$@(%4$@)\\n\\n선택한 위치에 없는 기술을 복사합니다. 이름은 같고 내용이 다른 기술은 파일 수정일이 더 최근인 쪽을 남깁니다. 현재 skills는 통째로 백업 폴더로 옮기고, 대체된 기술도 같은 폴더에 남깁니다(아무것도 삭제하지 않습니다). 그런 다음 원래 위치의 링크가 선택한 위치를 가리키게 합니다.
confirm.link|シンボリックリンクを作成しますか？|Create a symbolic link?|要创建符号链接吗？|심볼릭 링크를 만드시겠습니까?
confirm.link.detail|%2$@ に、%1$@ を指すシンボリックリンクを作ります。何も移しません。|A symbolic link to %1$@ is created at %2$@. Nothing is moved.|在 %2$@ 创建指向 %1$@ 的符号链接。不移动任何内容。|%2$@에 %1$@을(를) 가리키는 심볼릭 링크를 만듭니다. 아무것도 옮기지 않습니다.
confirm.linkNew.detail|%1$@ を作り、%2$@ にそこを指すシンボリックリンクを作ります。何も移しません。|%1$@ is created, and a symbolic link to it is created at %2$@. Nothing is moved.|创建 %1$@，并在 %2$@ 创建指向它的符号链接。不移动任何内容。|%1$@을(를) 만들고 %2$@에 그곳을 가리키는 심볼릭 링크를 만듭니다. 아무것도 옮기지 않습니다.
button.cancel|キャンセル|Cancel|取消|취소
button.moveDo|移動|Move|移动|이동
button.changeDo|変更|Change|更改|변경
button.merge|マージ|Merge|合并|병합
button.linkDo|リンクを作成|Create Link|创建链接|링크 만들기
count.skills|スキル %d 件|%d skills|%d 个技能|기술 %d개
done.title|完了しました|Done|已完成|완료했습니다
done.move.detail|skills フォルダーは %@ にあります。元の場所はそこを指すシンボリックリンクです。|The skills folder is now at %@. The original place is a symbolic link to it.|skills 文件夹现在位于 %@。原位置是指向它的符号链接。|skills 폴더는 이제 %@에 있습니다. 원래 위치는 그곳을 가리키는 심볼릭 링크입니다.
done.merge.detail|%1$@ にマージしました。\\n\\n写したスキル：%2$d\\n新しい方で置き換えたスキル：%3$d\\nマージ先の方が新しかったスキル：%4$d\\n同じだったスキル：%5$d\\n\\nバックアップ：%6$@|Merged into %1$@.\\n\\nSkills copied: %2$d\\nSkills replaced with the newer one: %3$d\\nSkills kept because the destination was newer: %4$d\\nIdentical skills: %5$d\\n\\nBackup: %6$@|已合并到 %1$@。\\n\\n复制的技能：%2$d\\n替换为较新版本的技能：%3$d\\n目标较新而保留的技能：%4$d\\n相同的技能：%5$d\\n\\n备份：%6$@|%1$@에 병합했습니다.\\n\\n복사한 기술: %2$d\\n더 최근 것으로 대체한 기술: %3$d\\n대상이 더 최근이라 남긴 기술: %4$d\\n같았던 기술: %5$d\\n\\n백업: %6$@
done.link.detail|%@ を指すシンボリックリンクを作りました。|Created a symbolic link to %@.|已创建指向 %@ 的符号链接。|%@을(를) 가리키는 심볼릭 링크를 만들었습니다.
error.title|実行できませんでした|Could not complete the operation|无法完成操作|작업을 완료할 수 없습니다
error.noSource|skills フォルダーがありません。|There is no skills folder.|没有 skills 文件夹。|skills 폴더가 없습니다.
error.brokenLink|skills はリンク切れです（%@）。［リンクを作成…］でリンク先を選び直してください。|skills is a broken link (%@). Choose its folder again with Create Link….|skills 是失效的链接（%@）。请用“创建链接…”重新选择。|skills가 끊어진 링크입니다(%@). “링크 만들기…”로 다시 선택하세요.
error.sourceExists|skills フォルダーがすでにあります。|A skills folder already exists.|skills 文件夹已存在。|skills 폴더가 이미 있습니다.
error.alreadyLinked|skills はすでに %@ を指すリンクです。|skills is already a link to %@.|skills 已是指向 %@ 的链接。|skills는 이미 %@을(를) 가리키는 링크입니다.
error.noTarget|%@ を使えません（フォルダーではないか、作れません）。|%@ cannot be used (it is not a folder or cannot be created).|无法使用 %@（不是文件夹或无法创建）。|%@을(를) 사용할 수 없습니다(폴더가 아니거나 만들 수 없음).
error.sameFolder|選んだ場所は今の skills フォルダーそのものです。|The chosen location is the current skills folder itself.|所选位置就是当前的 skills 文件夹。|선택한 위치가 현재 skills 폴더 자체입니다.
error.insideSource|今の skills フォルダーの中や、それを含むフォルダーは選べません。|You cannot choose a folder inside the current skills folder or one that contains it.|不能选择当前 skills 文件夹内部或包含它的文件夹。|현재 skills 폴더 안이나 그것을 포함하는 폴더는 선택할 수 없습니다.
error.destinationExists|%@ がすでにあります。|%@ already exists.|%@ 已存在。|%@이(가) 이미 있습니다.
error.failed|移動できませんでした。\\n%@|The folder could not be moved.\\n%@|无法移动文件夹。\\n%@|폴더를 옮길 수 없습니다.\\n%@
error.linkFailed|シンボリックリンクを作れませんでした。移したフォルダーは元に戻しました。\\n%@|The symbolic link could not be created. Any moved folder was moved back.\\n%@|无法创建符号链接。已移动的文件夹已移回。\\n%@|심볼릭 링크를 만들 수 없습니다. 옮긴 폴더는 원래대로 되돌렸습니다.\\n%@
menu.reload|読み直す|Reload|重新读取|다시 읽기
menu.openSkillFile|SKILL.md を開く|Open SKILL.md|打开 SKILL.md|SKILL.md 열기
menu.reveal|Finder で表示|Show in Finder|在访达中显示|Finder에서 보기
aboutDetail|Illustrator の AI アシスタントのスキルを一覧にし、保存場所を移します。サポート：同梱のREADME.md|Lists the Illustrator AI Assistant skills and moves where they are stored. Support: bundled README.md|列出 Illustrator AI 助手的技能并更改其存放位置。支持：内置的 README.md|Illustrator AI 어시스턴트의 기술을 나열하고 보관 위치를 옮깁니다. 지원: 내장된 README.md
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
for i, lang in enumerate(['ja', 'en', 'zh-Hans', 'ko']):
    p = root / 'Resources' / f'{lang}.lproj'
    p.mkdir(parents=True, exist_ok=True)
    (p / 'Localizable.strings').write_text('\n'.join(f'{json.dumps(r[0], ensure_ascii=False)} = {json.dumps(r[i + 1], ensure_ascii=False)};' for r in table) + '\n')
    (p / 'InfoPlist.strings').write_text(f'"CFBundleDisplayName" = "{APP}";\n')
    (p / 'Help.txt').write_text(HELP[lang])
print('resources written')
