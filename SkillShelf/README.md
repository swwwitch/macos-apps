# SkillShelf

Illustrator の AI アシスタントに保存したスキル（`~/Library/Preferences/Adobe Illustrator/skills/<スキル名>/SKILL.md`）を一覧にし、skills フォルダーを Dropbox などに移す Mac アプリ。ai-scripts の AiSkillManager.jsx（v1.1.0）と同じことを、Illustrator も補助アプリも無しでできる。

- 一覧の項目はスキルのフォルダー名。SKILL.md の先頭の `version`・`description` を名前の下に表示する。
- ［スキルのフォルダーを開く］（⇧⌘O）で skills フォルダー（リンクならリンク先）を Finder で開く。
- 行の右クリックで「SKILL.md を開く」「Finder で表示」。
- フォルダーの変化を見張って自動で読み直す。［ファイル］→［読み直す］（⌘R）でも。
- 「場所」の行に、実フォルダー・シンボリックリンク・リンク切れ・無しを表示し、状態に合ったボタンを1つ出す。
  - ［フォルダーを移動…］（実フォルダー）：選んだ場所へ移し、元の場所にシンボリックリンクを作る。
  - ［変更…］（リンク）：リンク先を選んだ場所へ移し、リンクの向き先を変える。
  - ［リンクを作成…］（無し・リンク切れ）：何も移さずリンクだけ作る。リンク先が無ければ作る（親フォルダーは要る）。
  - 移動先に skills があればマージ：相手に無いスキルは写し、同じ名前で中身が異なるものはファイルの更新日が新しい方を残す。今の skills は丸ごと `skills-merge-backup-<日時>/source` へ、置き換えた相手のスキルは同じフォルダーの `overwritten` へ（何も消さない）。
  - リンクを作れなかったときは、移したフォルダーを元に戻す。
- 処理は Source/FolderOps.swift（FileManager）。テストは一時フォルダーの中だけで行う。

## ビルド

```
./test.sh     # 単体テスト＋4言語のキー確認
./build.sh    # build/SkillShelf.app
```

- 試すときは `open -n build/SkillShelf.app --args -SkillsFolderPath <パス>` で skills の場所を差し替えられる（設定には残らない）。

- Bundle ID：jp.dtp-transit.skillshelf
- 対応：macOS 13 以降（Apple Silicon）
- サポート：© 2026 swwwitch
