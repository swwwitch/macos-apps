# DayStrip

天気・カレンダー・今日の予定を、画面上端の中央に表示する Mac アプリ。

- 閉じているときの表示は4種類（CompactMode、compactMode に保存。既定は range）：気温と日付、気温（最高-最低。「8°（9-4）」、氷点下があれば「8°（3/-2）」）と日付、気温と次の予定までの時間、次の予定の時刻と件名（設定からだけ）。option＋クリックで前の3つを順に切り替える。カーソルを合わせるかクリックで開く。ピンで開いたままにできる。
- 閉じているときの表示に日付が出ている間（日付の2種類と、次の予定がなくて日付を出しているとき）は、標準の時計の日付と曜日を消す（MenuBarClock、hidesClockDate、既定はオン）。com.apple.menuextra.clock の ShowDate・ShowDayOfWeek を書き換え、元の値は clockDateBefore に控えて、表示の切り替え・終了のときに戻す。消している間に利用者が変えた値は書き換えない。強制終了では戻らず、次に起動して終了したときに戻る。見本モードでは触らない。
- 予定は macOS の「カレンダー」から読む（EventKit）。週の表から追加・編集・削除できる（空きのクリックで追加、ダブルクリックで編集、ドラッグで移動、下端のドラッグで長さ。15分刻み、［取り消す］か ⌘Z で戻す。変えた項目だけを保存し、繰り返しはその回だけ。参加者のいる予定のドラッグは、編集欄で確かめてから保存。削除は編集欄で確認してから。書き込めないカレンダーと、ほかの方が主催の予定は表示だけ）。
- 予定の URL・場所・メモにオンライン会議のリンクがあれば、［参加］を出す（MeetingLink。Zoom・Google Meet・Teams・Webex・FaceTime・Slack のホストだけ）。
- 天気は Open-Meteo（APIキー不要）。初期値は東京、地名か現在地に変更できる。30分ごとに更新。現在・3時間おき・今日から7日間。
- 修飾キーの2度押しで開閉（ModifierTapMonitor、オン・オフは controlDoubleTap、既定はオン）。キーは doubleTapKey（shift／control／option／command、既定は shift、Macごと）で、設定から選ぶ。修飾キーの監視と、キー・クリックの回数の読み取りだけなので、アクセシビリティの許可は不要。
- 予定の色は、設定の「カレンダー」でカレンダーごとに選べる（calendarColors。カレンダーの識別子がMacごとに違うので同期しない。カレンダーAppの色は変えない）。
- 週の表の時間帯（weekStartHour・weekEndHour、初期値は8〜23、0〜24）と週の始まり（weekStartDay、0はmacOSの「言語と地域」、1＝日曜〜7＝土曜。月のカレンダーにも使う）は、設定の「カレンダー」で選ぶ。Macごと。
- 画面はメニューバーのある主ディスプレイだけ。フルスクリーンのアプリには重ねない。ノッチのある画面では、閉じているときの表示をノッチの左右に分ける（左右の幅が違うときは compactShift でずらす）。

- 今週の予定を、横に7日・縦に時刻の表で表示。日付を選ぶとその週に切り替わる。今日を含む週は、見出しに天気の印を付ける。過ぎた日は記録から出す（WeatherLog。2026-12-30 から、~/Library/Application Support/DayStrip/weather-log.json に日付ごとに保存。過ぎた日は past_days=7 の実績で確定し、場所を変えても前の場所の記録は書き換えない。recordsWeather がオフなら新しく記録せず、保存済みの分は残して表示する。既定はオン、Macごと）。表の下かパネルの下端のハンドルのドラッグで表の高さ（1時間の幅）を変える（weekHeight。画面に入る範囲、300〜。ダブルクリックで初期値の505）。opensFullHeight がオンなら、いつも画面の高さいっぱいで開く。
- 今日のタスクを下の段に表示。読み込み元は、設定で Things・リマインダー・表示しない から選ぶ（taskSource。初期値は Things があれば Things、なければリマインダー）。すべて並べ、5行を超えたらスクロール。
- Things のときは、右に「インボックス」も出す（TaskStore(inbox: true)、showsThingsInbox、既定はオン）。「今日」を読めたときだけ読み込む。
- リマインダー：EventKit で、今日が期限のものと過ぎたものを読む。追加は今日が期限・時刻なしで、追加先のリストは設定で選ぶ（reminderList）。完了にでき、ほかの変更はしない。項目を開く x-apple-reminderkit は非公開の URL。
- Things：「今日」のタスクを表示（JXA で読む。追加は AppleScript、日時つきの追加は URL スキーム things:///add（ThingsLink。時刻は AppleScript で渡せない。Things URL の有効化が必要、認証トークンは不要。結果は返らないので、同じ件名の新しいタスクを JXA で探して確かめる）、完了は JXA の status。ほかの変更は、下の TaskLinks のゴミ箱への移動だけ。オートメーションの許可が必要）。Things が起動していないときは読まない。設定 launchesThings（既定はオン、Macごと）がオンなら、DayStrip の起動時とパネルを開いたときに、隠したまま起動する。
- Things と同時に作る予定（TaskLinks・LinkedTask）：日時つきの追加で「カレンダーにも入れる」（addsToCalendar、既定はオフ）を選ぶと、30分の予定も作る。保存先は linkCalendar（移動の予定は travelCalendar）。未設定なら自動で、名前が「リマインダー」「移動・宿泊」などのカレンダーを選ぶ（CalendarNames）。予定の URL に things:///show?id= を入れる。組は linkedTasks に保存（Macごと、予定から90日まで）。1分ごとに確かめ、Things で完了のまま約1分たつと予定を削除、予定が約2分続けて見つからなければ（カレンダーに予定が1つも見えないときは1時間）タスクを Things のゴミ箱へ。カレンダー自体が見えないとき・許可がないときは判断しない。繰り返し・参加者のある予定は削除しない。Things でのキャンセル・ゴミ箱への移動では何もしない。
- キーボードショートカット（PanelKey・Shortcuts.swift）：Google カレンダーと同じキー。N・J／P・K：週の移動、T：今日、G：日付を指定して移動（DateEntry）、C：追加、E・Delete：カーソルを重ねた予定（CalendarStore.hovered）の編集・削除（削除は確認を出す）、⌘S：保存、Z・⌘Z：移動の取り消し、R：読み直し、S：設定、?：一覧。入力中は受けない。C・E・Delete は「今週の予定」を表示しているときだけ。表示の切り替えと検索のキーは、機能がないので対象外。
- セミナー出演予定のデータベース（SeminarWindow.swift・Milestone）：別ウインドウの表で、日付・開始・終了・本編（分）・タイトル・形式（format：online・real、未選択は保存しない）・地域・告知URL（url）・アーカイブURL（archive）・フォローアップURL（followUp）・出張旅費対象・旅費カウントを管理。保存先は以前と同じ milestones（文字の辞書の配列、入力した項目だけを足す。設定の同期の対象）。1.37 以前の DayStrip で編集すると、増えた項目は消える。開始＋終了→本編、開始＋本編→終了を自動で計算する（Milestone.complete。欄を離れたときに、空欄だけ。自動で入れた欄は MilestoneStore.filled に起動中だけ覚え、もとの値を直すと計算し直す）。
- 服装の記録（OutfitWindow.swift・Outfit・OutfitRow）：別ウインドウの表で、外出した日・着ていたもの・会った人・場所や用件を管理。「人ごと」は会った人1人を1行にする。保存先は ~/Library/Application Support/DayStrip/outfits.json（写真は OutfitPhotos）。人の名前を含むので、設定の同期の対象にしない。iPhone 版とは iCloud Drive で同期する（下の「iPhone 版」）。
- 体重の記録（WeightWindow.swift・ScaleReceiver・ScalePacket・WeighIn）：eufy Smart Scale P2（T9148）・P2 Pro（T9149）が Bluetooth の広告（manufacturer data）に載せる体重を受け取る。接続・認証・クラウドは使わない。receivesScale（既定はオフ、Macごと）をオンにすると Bluetooth の許可を求める。前の記録と5kgを超えて異なるものは確かめてから記録。保存先は ~/Library/Application Support/DayStrip/weights.json（この Mac だけ、同期しない）。データの形は eufylife-ble-client（bdr99、MIT）を参考にした。
- eufy Life からの取り込み（EufyCloud.swift・CloudWeight・WeightMerge）：体脂肪率などを、起動時と、パネルか「体重の記録」を開いたときに取得（5分に1回まで）。公開されていない API で、止まることがある。通信の形は eufylife-api-hacs（m4ary、MIT）と eufy-sync を参考にした。ログイン情報はキーチェーン（jp.dtp-transit.daystrip.eufylife）だけ。転送（リダイレクト）には従わない。ログインを拒まれたら、入力し直すまで繰り返さない。2人以上の記録があれば選ぶ（eufyProfile）。同じ計測（10分・0.15kg以内）は Bluetooth の記録にまとめる。削除した記録は removedWeights に控え、取り込み直しても戻さない。
- 体重のグラフの近似曲線（TrendCurve）：局所回帰（ガウスの重み、幅は表示期間の1/10、最短2日）。showsWeightTrend（既定はオン、Macごと）。
- 閉じているときの上端の表示は、録画・スクリーンショットに写さない（スクリーンショットは NSWindow.sharingType、録画中は CaptureWatch で検知して表示を消す。設定 hidesFromCapture、既定はオン）。CaptureWatch は非公開の SkyLight を使うので、App Store 版を作るときは外す。
- 開いたパネルの外観は、ダーク（既定）・ライト・システムに合わせる（Theme.swift、panelTheme）。閉じているときの表示は背景を透過し、文字は macOS の外観がライトなら黒、ダークなら白（ClearStrip・SystemLook。clearInLight・clearInDark、どちらも既定はオン。オフなら黒い背景に白い文字）。天気の欄は、背景の色が濃いのでどちらでも白い文字。
- 開いている間は、パネル以外の画面（全ディスプレイ）をぼかすか、黒を重ねる（Backdrop。設定 backdropStyle：blur・black・none、既定は blur。黒の不透明度は backdropOpacity、既定は30。パネルを開いているときは ⌘B・⌘D・⌘T でも切り替える）。ピンで開いたままのときと、ほかのアプリへ移ったあとは、そのまま表示する。覆った部分のクリックは、下の画面に渡さず閉じるだけ。ぼかしは「透明度を下げる」がオンでも効くように、非公開の CGSSetWindowBackgroundBlurRadius を使うので、App Store 版を作るときは NSVisualEffectView だけにする。
- 予定のリマインド（ReminderCenter、初期値オフ）：〓分前（1〜120、初期値5）に全ディスプレイへ重ねる。分の変わり目・予定の読み直し・復帰で確かめ、始まる前なら遅れても出す。知らせるのは1回だけで、時刻が変わればもう一度。録画・スクリーンショットにはいつも写る（hidesFromCapture は、閉じているときの表示だけが対象）。開始の5分後に自動で消える。Esc は、表示中だけ Carbon のホットキーでも受ける。予定ごとの分は編集欄に数字で入力し（Reminder.typed。空欄は設定どおり、0はなし）、eventReminders に保存（キーは calendarItemExternalIdentifier、0 はなし。Macごと。カレンダーには書かない）。
- 下の段の幅は、3つ並ぶときは 2:2:3、2つのときは半分ずつ（BottomLayout）。間のハンドルのドラッグで変え、ダブルクリックで元に戻す。並ぶ欄の組み合わせごとに bottomWidths.* に保存（Macごと）。タスクの列の数は幅で決まる。
- 設定・ヘルプを出すとアプリが前面に出直す（Dock の表示の切り替え）ので、見えている間は AppSwitcherWindowReveal でパネルを開かない。
- セミナー出演予定（カウントダウン。あと何日・日付・タイトル）を右下に5件まで。クリックでデータベース（上記）の該当項目を開く。

## iPhone 版（iOS/）

- 服装の撮影と記録・一覧、天気、今日の予定（表示だけ）。iOS 17 以上、iPhone だけ、縦向きだけ。体重・タスク・セミナー出演予定はない。Mac 版とは版番号を分ける。
- iOS/DayStripMobile.xcodeproj。画面は iOS/App。Source の Core・OutfitStore・WeatherStore と、Resources の文言は Mac 版と共用（文言の追加は make-resources.py）。アイコンは iOS/make-icon.sh で作る。
- 撮影（CameraView）：全身の枠、タイマー（なし・3秒・10秒）、前面・背面の切り替え。写真は長い辺1600ピクセルの JPEG に描き直すので、撮影場所などの情報は残らない。iPhone の「写真」には保存しない。
- 会う人を選ぶと、前に会ったときの服装を並べる（Outfit.previous）。
- 同期（OutfitStore・OutfitFolder・OutfitMerge）：iCloud Drive の「DayStrip」フォルダー（コンテナ iCloud.jp.dtp-transit.daystrip）の Documents/Outfits に、1件1ファイルの JSON と、1枚1ファイルの JPEG を置く。文字と日付は新しい編集を採り、写真は両方を残す。削除は印（deleted・removedPhotos）で伝え、ファイルがないだけでは削除とみなさない。読めないファイルは上書きしない。
- Mac 版はサンドボックスなしで ~/Library/Mobile Documents/iCloud~jp~dtp-transit~daystrip を直接読み書きするので、iCloud のエンタイトルメントもプロファイルも不要。このフォルダーがなければ（iPhone 版を使っていなければ）何もしない。同期するのは「服装の記録」を開いている間と、編集したとき。
- 署名なしの確認：`xcodebuild -project iOS/DayStripMobile.xcodeproj -target DayStripMobile -sdk iphoneos CODE_SIGNING_ALLOWED=NO build`。実機に入れるには、App ID と iCloud コンテナの登録が必要（自動署名）。

## 外部との通信

- api.open-meteo.com：約1km単位に丸めた緯度・経度だけ。
- 地名の検索：Apple（CLGeocoder）。
- 服装の記録と写真：iPhone 版を使っているときだけ、利用者自身の iCloud Drive。
- 移動の時刻（Travel.swift）：［計算］を押したときだけ、入力した2つの場所と到着の時刻を Apple（MKLocalSearch・MKDirections の交通機関の所要時間）へ。電車・乗り換えの内訳は返らないので、Yahoo!乗換案内を到着時刻（予定のあとの移動は出発時刻）つきで開く（押したときだけ、駅名と日時が URL に入る。追加した予定のメモにも同じ URL を残す）。最寄駅（UserDefaults `homeStation`）は設定の「カレンダー」で変え、設定の共有には含めない。英語表示では駅名が英語で返るので、漢字の読みと比べる。
- Weather data by Open-Meteo.com（CC BY 4.0）。無料の API は非営利の利用が条件なので、有料で配布するときは契約か別の情報元が必要。

## ビルド

```
./test.sh     # 月の表・予定・天気の単体テスト＋4言語のキー確認
./build.sh    # build/DayStrip.app（開発Macはここまで）
```

- Bundle ID：jp.dtp-transit.daystrip
- 対応：macOS 14 以降（Apple Silicon）
- Hardened Runtime で署名するときも DayStrip.entitlements（カレンダーとリマインダー・位置情報・オートメーション）が必要
- サポート：© 2026 swwwitch
