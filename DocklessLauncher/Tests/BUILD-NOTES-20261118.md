# DocklessLauncher 1.12.0 (31) 検証記録 — 2026-11-18 JST

担当：開発Mac MacBook-Pro-14-2024-sw、本チャット。
基点：8bafa97615cf183f5d2dc14da9664a55bef02ee8、codex/filesorter-screenshot-rename-20261101。
既存DocklessLauncherとSharedの未コミット差分をコピーした検証用成果物。確定リリースSHAではない。再採番なし。

## ビルド

通常実行環境で既存Apple Distribution署名ID 301A41C0A37B6B578B7477229015992E8AA34E44が利用可能。前回の署名ID 0件・SwiftUIマクロ・actoolの停止は実行環境の制限に起因。ソース修正・SDKダウングレードなしで既存build.shが成功。
隔離コピー `.local/docklesslauncher-validation-20261118` で `NO_DEPLOY=1`。アイコンAssets.car生成、アプリ署名、codesign deep/strict成功。ルール74件、起動判定、ホットキー単体テスト、4言語164キー検査PASS。

## 実機確認

- /Applications版1.11.0 (30)を通常終了後、隔離コピーの1.12.0 (31)を起動。ヘッダーの版と既存35件の登録を確認。
- InDesign行のコンパニオン追加画面から /Applications/LayoutMate.app を一時登録。画面に表示。
- 一覧の「今すぐ起動」でInDesign 2027とLayoutMateが新規起動。実PID 97660 / 97668。アプリ内にInDesign起動成功表示。
- 再呼び出しでも同PID・各1プロセスを維持し、前面アプリ com.adobe.InDesign を確認。
- DocklessLauncher通常終了・再起動後もコンパニオン登録保持を確認。
- 一時登録を復元：旧35件と比較し、変更がcompanionフィールドだけであることを確認後、entriesをバックアップからバイト一致で復元。再起動した検証版でInDesign行にコンパニオン表示がないことを確認。
- 検証版を起動したまま。/ApplicationsのDocklessLauncherとDropbox配布物は未変更。

## 未確認・限界

物理ホットキーによる起動、GUI解除メニューの実行、主アプリ新規起動時の前面維持の連続観測、主アプリ終了後にコンパニオンだけ起動済みのケース、失敗時表示は未確認。キー送信は検索欄への入力となったため成功扱いしない。解除メニューは自動操作で確定できず設定バックアップで復元した。
公証・DMG・配布・公開・commit/pushは未実施。未コミットShared/SettingsSync差分を含むため配布時は確定ソースから再ビルドが必要。

根拠：`.local/docklesslauncher-validation-20261118/QA/` のbuild.log、tests.log、signature.txt、app-manifest.json、settings-before.plist、settings-after-test.plist。
