# -*- coding: utf-8 -*-
# SkillShelf help (markup rendered by Shared/AppStandards/HelpDocument.swift). Keep the 4 languages parallel.
HELP = {
 "ja": """## 基本操作
SkillShelfは、Illustrator の AI アシスタントに保存したスキルを一覧にし、その保存場所を Dropbox などに移します。スキルのファイルの中身を書き換えることはありません。
- スキルは ~/Library/Preferences/Adobe Illustrator/skills の中に、スキルごとのフォルダーとして保存されています。一覧にはフォルダーの名前が並びます。
- 各フォルダーの SKILL.md の先頭にあるバージョン（version）と説明（description）を、名前の下に表示します。
- SKILL.md が無いフォルダーには「SKILL.md がありません」と表示します。
- 右下の［スキルのフォルダーを開く］（⇧⌘O）で、skills フォルダー（シンボリックリンクならリンク先）を Finder で開きます。
- 行を右クリックすると、SKILL.md を開く・Finder で表示を選べます。
## 保存場所
一覧の下の「場所」に、skills フォルダーが今どこにあるかを表示します。右のボタンは状態によって変わります（［ファイル］メニューからも選べます）。
- ［フォルダーを移動…］：skills が実フォルダーのとき。選んだフォルダーの中へ skills を移し、元の場所にそこを指すシンボリックリンクを作ります。Illustrator からは今までどおり見えます。
- ［変更…］：skills がシンボリックリンクのとき。リンク先の skills を選んだ場所へ移し、リンクの向き先を変えます。
- ［リンクを作成…］：skills が無いとき、またはリンク切れのとき。何も移さず、選んだフォルダーを指すリンクだけを作ります。ほかの Mac で Dropbox に移したスキルを、この Mac でも使うときに選びます。
- 名前が skills のフォルダーを選ぶと、そのフォルダーを使います。ほかのフォルダーを選ぶと、その中の skills を使います（無ければ作ります）。
- どれも実行の前に確認します。
## マージ
移動先・変更先に skills フォルダーがすでにあるときは、2つをマージしてからリンクを向けます。
- 選んだ場所に無いスキルは写します。
- 同じ名前で中身が異なるスキルは、中のファイルの更新日が新しい方を残します。
- 中身が同じスキルはそのままです（.DS_Store は比べません）。
- 今の skills は丸ごと、その隣の skills-merge-backup-<日時>/source に移します。置き換えた相手のスキルは同じフォルダーの overwritten に残します。何も消しません。
- 終わると、写した数・置き換えた数・相手の方が新しかった数・同じだった数と、バックアップの場所を表示します。
## 一覧の更新
- skills フォルダーの中身が変わると、一覧は自動で新しくなります。SkillShelfに戻ったときにも読み直します。
- 手で読み直すときは［ファイル］→［読み直す］（⌘R）です。
## 設定・ホットキー
設定（⌘,）の「起動・常駐」で、ログイン時の起動、ウインドウを閉じた後の常駐、メニューバーの表示、アプリを呼び出すホットキーを選べます。初期値はどれもオフで、ホットキーは未設定です。ウインドウを閉じると終了します。常駐をオンにすると、Dockやメニューバーから再表示できます。
## 権限・データ
特別な許可は要りません。書き込むのは、保存場所を移したとき（skills フォルダーの移動、マージ、バックアップ、シンボリックリンク）だけです。外部への送信はしません（更新確認を除く）。
## 困ったとき
- 「スキルのフォルダーがありません」：Illustrator の AI アシスタントでスキルを1つ保存すると、フォルダーが作られます。Dropbox などにあるスキルを使うときは［リンクを作成…］を選びます。
- 「リンク切れ」：リンク先のフォルダーが移されたか、Dropbox がまだ同期していません。同期を待つか、［リンクを作成…］でリンク先を選び直します。
- マージの結果を戻したいとき：バックアップのフォルダーの source が、マージ前の skills そのものです。
- 一覧が古いとき：［ファイル］→［読み直す］（⌘R）を選びます。
- 終了：［SkillShelf］メニューの「SkillShelfを終了」または⌘Qです。
- 削除：アプリをゴミ箱に入れます。設定は ~/Library/Preferences/jp.dtp-transit.skillshelf.plist にあります。スキルとシンボリックリンクはそのまま残ります。
""",
 "en": """## Basics
SkillShelf lists the skills saved for the Illustrator AI Assistant and moves where they are stored, for example to Dropbox. It never changes the contents of the skill files.
- Skills are saved as one folder each in ~/Library/Preferences/Adobe Illustrator/skills. The list shows the folder names.
- The version and description at the top of each folder’s SKILL.md appear under the name.
- Folders without SKILL.md show “No SKILL.md”.
- Open Skills Folder (⇧⌘O) at the bottom right opens the skills folder (or the folder its symbolic link points to) in Finder.
- Right-click a row to open SKILL.md or show it in Finder.
## Storage location
Location, below the list, shows where the skills folder is now. The button next to it depends on the state (it is also in the File menu).
- Move Folder…: when skills is a real folder. It is moved into the folder you choose, and a symbolic link to it is left in its place. Illustrator sees it as before.
- Change…: when skills is a symbolic link. The linked skills folder is moved to the place you choose and the link is repointed.
- Create Link…: when skills is missing or a broken link. Nothing is moved; only a link to the folder you choose is created. Use it on another Mac to use skills you already moved to Dropbox.
- If you choose a folder named skills, that folder is used. Otherwise the skills folder inside it is used (created if missing).
- Every action asks for confirmation first.
## Merging
If the destination already has a skills folder, the two are merged before the link is pointed there.
- Skills missing in the chosen location are copied there.
- For a skill with the same name but different contents, the side with the newer files is kept.
- Identical skills are left as they are (.DS_Store is ignored).
- The current skills folder is moved whole to skills-merge-backup-<time>/source next to it. Replaced skills from the other side are kept in overwritten in the same folder. Nothing is deleted.
- When done, the counts of copied, replaced, kept (the other side was newer) and identical skills and the backup location are shown.
## Keeping the list current
- The list updates automatically when the contents of the skills folder change. It is also reread when you switch back to SkillShelf.
- To reread it yourself, choose File > Reload (⌘R).
## Settings and shortcuts
In Settings (⌘,) > Startup & Background you can launch at login, keep running after the window closes, show the menu bar icon and set a shortcut to show the app. All are off by default and no shortcut is set. Closing the window quits; with Keep running on, reopen from the Dock or the menu bar.
## Permissions and data
No special permission is needed. Files are written only when you change the storage location (moving the skills folder, merging, the backup and the symbolic link). Nothing is sent anywhere (except update checks).
## Troubleshooting
- “The skills folder does not exist yet”: save a skill in the Illustrator AI Assistant and the folder is created. To use skills kept in Dropbox, choose Create Link….
- “Broken link”: the linked folder was moved, or Dropbox has not synced yet. Wait for the sync, or choose the folder again with Create Link….
- To undo a merge: source in the backup folder is the skills folder exactly as it was before the merge.
- The list looks out of date: choose File > Reload (⌘R).
- Quit: SkillShelf menu > Quit SkillShelf, or ⌘Q.
- Uninstall: move the app to the Trash. Settings are in ~/Library/Preferences/jp.dtp-transit.skillshelf.plist. Your skills and the symbolic link stay as they are.
""",
 "zh-Hans": """## 基本操作
SkillShelf 列出为 Illustrator AI 助手存储的技能，并可将其存放位置移到 Dropbox 等处。它不会改动技能文件的内容。
- 技能以每个技能一个文件夹的形式存储在 ~/Library/Preferences/Adobe Illustrator/skills 中。列表显示文件夹名称。
- 各文件夹中 SKILL.md 开头的版本（version）和说明（description）显示在名称下方。
- 没有 SKILL.md 的文件夹显示“没有 SKILL.md”。
- 右下角的“打开技能文件夹”（⇧⌘O）在访达中打开 skills 文件夹（若为符号链接则打开其指向的文件夹）。
- 右键点按某一行，可打开 SKILL.md 或在访达中显示。
## 存放位置
列表下方的“位置”显示 skills 文件夹当前所在之处。旁边的按钮随状态变化（也可从“文件”菜单选择）。
- “移动文件夹…”：skills 是实际文件夹时。将其移入所选文件夹，并在原位置创建指向它的符号链接。Illustrator 仍可照常使用。
- “更改…”：skills 是符号链接时。将链接指向的 skills 移到所选位置，并更改链接的指向。
- “创建链接…”：skills 不存在或链接已失效时。不移动任何内容，只创建指向所选文件夹的链接。在另一台 Mac 上使用已移到 Dropbox 的技能时选择此项。
- 若选择名为 skills 的文件夹，则直接使用它；否则使用其中的 skills（不存在则创建）。
- 每项操作执行前都会确认。
## 合并
若目标位置已有 skills 文件夹，会先将两者合并，再让链接指向那里。
- 所选位置没有的技能会被复制过去。
- 同名但内容不同的技能，保留其中文件更新日期较新的一方。
- 内容相同的技能保持不变（不比较 .DS_Store）。
- 当前的 skills 会整个移到旁边的 skills-merge-backup-<日期时间>/source。被替换的对方技能保留在同一文件夹的 overwritten 中。不会删除任何内容。
- 完成后显示复制、替换、保留（对方较新）、相同的数量以及备份位置。
## 保持列表最新
- skills 文件夹的内容变化时，列表会自动更新。切换回 SkillShelf 时也会重新读取。
- 若要手动重新读取，请选择“文件”>“重新读取”（⌘R）。
## 设置与快捷键
在设置（⌘,）的“启动与后台”中，可设置登录时启动、关闭窗口后继续运行、显示菜单栏图标，以及显示应用的快捷键。默认全部关闭，也未设置快捷键。关闭窗口即退出；开启继续运行后，可从 Dock 或菜单栏再次打开。
## 权限与数据
不需要特别的权限。只有在更改存放位置时（移动 skills 文件夹、合并、备份和符号链接）才会写入文件。不会向外部发送任何内容（检查更新除外）。
## 疑难解答
- “技能文件夹尚不存在”：在 Illustrator AI 助手中存储一个技能后即会创建。要使用存放在 Dropbox 中的技能，请选择“创建链接…”。
- “链接已失效”：链接指向的文件夹已被移动，或 Dropbox 尚未同步。请等待同步，或用“创建链接…”重新选择。
- 要撤销合并：备份文件夹中的 source 就是合并前的 skills 文件夹。
- 列表看起来不是最新：选择“文件”>“重新读取”（⌘R）。
- 退出：SkillShelf 菜单 >“退出 SkillShelf”，或按 ⌘Q。
- 卸载：将应用移到废纸篓。设置位于 ~/Library/Preferences/jp.dtp-transit.skillshelf.plist。技能和符号链接会保留。
""",
 "ko": """## 기본 조작
SkillShelf는 Illustrator AI 어시스턴트에 저장된 기술을 나열하고, 보관 위치를 Dropbox 등으로 옮깁니다. 기술 파일의 내용은 바꾸지 않습니다.
- 기술은 ~/Library/Preferences/Adobe Illustrator/skills 안에 기술마다 하나의 폴더로 저장됩니다. 목록에는 폴더 이름이 표시됩니다.
- 각 폴더의 SKILL.md 앞부분에 있는 버전(version)과 설명(description)이 이름 아래에 표시됩니다.
- SKILL.md가 없는 폴더에는 'SKILL.md 없음'이 표시됩니다.
- 오른쪽 아래의 '기술 폴더 열기'(⇧⌘O)로 skills 폴더(심볼릭 링크이면 링크 대상)를 Finder에서 엽니다.
- 행을 오른쪽 클릭하면 SKILL.md 열기, Finder에서 보기를 선택할 수 있습니다.
## 보관 위치
목록 아래의 '위치'에 skills 폴더가 지금 어디에 있는지 표시됩니다. 옆의 버튼은 상태에 따라 바뀝니다('파일' 메뉴에서도 선택할 수 있습니다).
- '폴더 이동…': skills가 실제 폴더일 때. 선택한 폴더 안으로 옮기고, 원래 위치에 그곳을 가리키는 심볼릭 링크를 만듭니다. Illustrator에서는 그대로 보입니다.
- '변경…': skills가 심볼릭 링크일 때. 링크 대상 skills를 선택한 곳으로 옮기고 링크가 가리키는 곳을 바꿉니다.
- '링크 만들기…': skills가 없거나 끊어진 링크일 때. 아무것도 옮기지 않고, 선택한 폴더를 가리키는 링크만 만듭니다. 다른 Mac에서 Dropbox로 옮긴 기술을 이 Mac에서도 쓸 때 선택합니다.
- 이름이 skills인 폴더를 선택하면 그 폴더를 사용합니다. 다른 폴더를 선택하면 그 안의 skills를 사용합니다(없으면 만듭니다).
- 모든 작업은 실행 전에 확인합니다.
## 병합
옮길 곳에 이미 skills 폴더가 있으면 두 폴더를 병합한 뒤 링크를 그곳으로 향하게 합니다.
- 선택한 위치에 없는 기술은 복사합니다.
- 이름은 같고 내용이 다른 기술은 파일 수정일이 더 최근인 쪽을 남깁니다.
- 내용이 같은 기술은 그대로 둡니다(.DS_Store는 비교하지 않습니다).
- 현재 skills는 통째로 옆의 skills-merge-backup-<날짜시간>/source로 옮깁니다. 대체된 상대편 기술은 같은 폴더의 overwritten에 남깁니다. 아무것도 삭제하지 않습니다.
- 끝나면 복사한 수, 대체한 수, 상대편이 더 최근이라 남긴 수, 같았던 수와 백업 위치를 표시합니다.
## 목록 갱신
- skills 폴더의 내용이 바뀌면 목록이 자동으로 갱신됩니다. SkillShelf로 돌아올 때도 다시 읽습니다.
- 직접 다시 읽으려면 '파일' > '다시 읽기'(⌘R)를 선택합니다.
## 설정과 단축키
설정(⌘,)의 '시작 및 백그라운드'에서 로그인 시 실행, 윈도우를 닫은 뒤 계속 실행, 메뉴 막대 아이콘 표시, 앱을 불러오는 단축키를 설정할 수 있습니다. 기본값은 모두 꺼져 있고 단축키도 지정되어 있지 않습니다. 윈도우를 닫으면 종료되며, 계속 실행을 켜면 Dock이나 메뉴 막대에서 다시 열 수 있습니다.
## 권한과 데이터
특별한 권한은 필요하지 않습니다. 보관 위치를 바꿀 때(skills 폴더 이동, 병합, 백업, 심볼릭 링크)에만 파일을 씁니다. 외부로 아무것도 보내지 않습니다(업데이트 확인 제외).
## 문제 해결
- '기술 폴더가 아직 없습니다': Illustrator AI 어시스턴트에서 기술을 하나 저장하면 폴더가 만들어집니다. Dropbox 등에 있는 기술을 쓰려면 '링크 만들기…'를 선택합니다.
- '끊어진 링크': 링크 대상 폴더가 옮겨졌거나 Dropbox가 아직 동기화되지 않았습니다. 동기화를 기다리거나 '링크 만들기…'로 다시 선택합니다.
- 병합을 되돌리려면: 백업 폴더의 source가 병합 전 skills 폴더 그대로입니다.
- 목록이 오래된 것 같으면: '파일' > '다시 읽기'(⌘R)를 선택합니다.
- 종료: SkillShelf 메뉴 > 'SkillShelf 종료' 또는 ⌘Q.
- 삭제: 앱을 휴지통으로 옮깁니다. 설정은 ~/Library/Preferences/jp.dtp-transit.skillshelf.plist에 있습니다. 기술과 심볼릭 링크는 그대로 남습니다.
""",
}
