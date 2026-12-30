# DocklessLauncher 1.13.0（build 32）開発検証記録

- 日時：2026-11-19T08:15:56.676570+09:00
- 開発Mac：MacBook-Pro-14-2024-sw.local。
- ブランチ：codex/filesorter-screenshot-rename-20261101。基点8bafa97615cf183f5d2dc14da9664a55bef02ee8＋既存コンパニオン対応・共通SettingsSync差分＋今回の変更（未コミット）。リリース対象SHAは未確定。
- 追加：Hide Others ⌃⌥⌘H、Show Desktop ⌃⌥⇧⌘H、Hide Front ⌘H。個別ON/OFF、全体無効・一時停止・対象外判定、既存有効行優先、登録エラー表示、HotkeyManifestと設定同期、4言語ヘルプ。設定の最小化復元も追加。
- 保全：.local/docklesslauncher-validation-20261119/before、before.patch。
- ビルド：同ディレクトリのDocklessLauncher/DocklessLauncher.app。NO_DEPLOY=1で成功。Apple Distribution署名、codesign deep/strict成功。Developer ID公証版ではない。
- 自動テスト：81ルール、起動方針、キー記録、4言語173キー・書式チェックPASS。
- 実機で確認済み：build32起動、35件の一覧・コンパニオン登録の読み込み、設定の3操作・指定キー・ON表示、37件のキー登録（既存34＋追加3）、終了・修正版の再起動。設定エクスポート比較で35件の登録内容一致。
- 初回実機操作中に「操作を実行できませんでした。」表示を観測。操作ツールの入力と前面状態の対応を確定できず、原因断定なし。デスクトップは短命のMission ControlアプリをNSWorkspaceの戻り値で判定する方式から、標準ヘルパーを直接呼び終了コードで判定する方式へ変更。最終ビルドは成功。
- 未確認：最終ビルドでの実キーボード3操作の効果（Hide Othersの対象と前面保持、Hide Front、Show Desktop往復）、OFF・対象外・一時停止時のキー通過、設定のON/OFF保存と再起動、設定最小化復元・クリック往復。操作ツールで複合キーを送っても処理結果が変わらず、物理キーの成功として扱わない。
- コンパニオンの前回QAはBUILD-NOTES-20261118.md参照。今回の既存コンパニオン登録は変更・削除していない。
- /ApplicationsとDropbox共有版は1.11.0（30）を読み取り確認。配布先・公証・DMG・GitHub Release・noteは未変更。バージョン一覧の配布版は更新しない。検証情報の反映は公証担当へ引継ぎ待ち。
- commit/push：必要な実キーQA未完了のため未実施。既存の他アプリ差分もそのまま保持。再開でbuildを増やさない。
- 根拠：.local/docklesslauncher-validation-20261119/QA のbuild.log、tests.log、signature.txt、app-manifest.json、source-hashes.json、settings-before/after.plist。
