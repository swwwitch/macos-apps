# ExtensionLinker 0.3.4（57）開発検証

- 実装日：2026-11-28 JST。検証再開・Git確定：2026-11-29 JST。
- 担当：開発Mac MacBook-Pro-14-2024-sw (7)。ブランチ：codex/extensionlinker-avif-20261128。基点：196a205a。
- 元worktreeの未コミット変更を保持し、専用worktreeで開発。ビルドの共通同期による他アプリの差分はコミット対象外。ExtensionLinkerのSettingsSyncは既存ビルド経路が同期する共通部品に一致させた（説明表示の既定値はtrueで従来どおり）。
- 配布版照合：/ApplicationsとLatest Buildsは0.3.3（56）、GitHub swwwitch/ExtensionLinker最新Releaseは0.3.3（53）。
- 変更：AVIFを初期一覧に追加し、既定プリセットをPhotoshopに設定。起動時には既存の関連付けを変更しない。追加済みAVIFの重複、削除設定、カスタム拡張子の保持をテスト。
- 自動テスト：swift test --disable-sandbox、30件中28件成功・2件スキップ・失敗0。スキップは削除済みHomebrewインストール機能の既存テスト。
- ビルド：NO_DEPLOY=1で成功。4言語121キーとヘルプ整合チェック成功。codesign --verify --deep --strict成功（サンドボックス内では信頼判定エラー、外で成功）。更新フィード未設定のため更新配信稼働とは扱わない。
- 成果物：ExtensionLinker/ExtensionLinker.app（Git管理外）。ファイルSHA-256・権限・symlink一覧：BUILD57-MANIFEST.json。
- 実機確認：起動を操作ツールで試みたが中断。再接続もunknown or expired node_repl continuationで失敗。起動成功・AVIF表示・Photoshopへの実適用・設定保持・再表示・終了・B24の設定初回/再表示/最小化復元/クリック往復は未確認。ウインドウレベルを変更する実装はなく既存SwiftUI動作を維持、適用済みとは扱わない。
- 公証・配布・公開は未実施。工程2は実機確認を残すため未完了。

## 2026-11-29 08:44 JST 実機確認の再開

- ユーザー「ExtensionLinkerの実機確認を再開して」で再開。対象ソースSHA：8315b93dedbdbbb916789ef87df0215b06b52e75、版/buildは0.3.4（57）のまま。
- フルパス指定で検証版を起動。プロセス26464の実行パスが専用worktree内の検証.appであることと、sample出力のVersion 0.3.4 (57)を確認。プロセス起動を確認済みに更新する。
- CUAの画面取得は2回ともtimeoutReached。Bundle ID指定も複数の同一IDアプリがあるため曖昧と判定。画面表示成功・AVIF表示・実適用・設定保持・再表示・終了・B24は引き続き未確認。
- 2秒間のsampleではメインスレッドは主にAppKitのイベント待機にあり、一部の設定同期処理も観測。少なくとも採取時に継続的なメインスレッド停止は観測せず、UI接続エラーの原因は未確定。
- アプリの強制終了やOS関連付け変更は行わず、検証版は起動状態で残した。公証・配置は未実施。
