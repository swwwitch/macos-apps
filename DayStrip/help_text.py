# -*- coding: utf-8 -*-
# DayStrip help (markup rendered by Shared/AppStandards/HelpDocument.swift). Keep the 4 languages parallel.
HELP = {
 "ja": """## 基本操作
画面の上端の中央に、天気と今日の日付を小さく表示します。カーソルを合わせるかクリックすると、天気・カレンダー・今日の予定が開きます。
- shiftキーだけをすばやく2回押しても、開閉できます。設定の「起動・常駐」で、キーをcontrol・option・commandに変更したり、オフにしたりできます。予定やタスクの入力中は閉じません。
- カーソルを外すか、ほかの場所をクリックすると閉じます。Escでも閉じます。
- 開いている間は、パネル以外の画面をぼかします。設定の「表示」で、黒を重ねる表示（不透明度を0〜100%で指定。ドラッグしている間は、画面で濃さを確かめられます）や、そのままの表示に切り替えられます。パネルを開いているときは、⌘Bでぼかす、⌘Dで黒を重ねる、⌘Tでそのままに切り替わります。
- パネルの外観は、設定の「表示」でダーク・ライト・システムに合わせる から選べます。閉じているときの表示は、背景を透過してメニューバーになじませ、文字はmacOSの外観がライトなら黒、ダークなら白になります。設定の「表示」で、ライトとダークのそれぞれを黒い背景に変えられます。
- パネルを開いている間は、上の段の中央に現在の日付・曜日・時刻を表示します（ノッチのある画面では、ノッチの左）。
- ピンのボタンを押すと、開いたままになります。ほかの作業ができるように、ぼかしや黒は消えます。設定やヘルプを開いている間は、クリックした方が手前に出ます。
- 閉じているときの「8°（9-4）」は、いまの気温と、今日の最高・最低気温です。氷点下になる日は「8°（3/-2）」のように表示します。
- 閉じているときの表示をoption＋クリックすると、「気温と日付」「気温（最高-最低）と日付」「気温と、次の予定までの時間」が順に切り替わります。設定の「表示」の「閉じているときの表示」では、次の予定の時刻と件名も選べます。今日の残りの予定がないときは、日付を表示します。
- 閉じているときの表示に日付が出ている間は、メニューバー右端の標準の時計から日付と曜日を隠します。ほかの表示に切り替えたときと、DayStripを終了したときは、元の設定に戻します。設定の「表示」でオフにできます。DayStripを強制終了して時計の日付が戻らないときは、DayStripを開き直してから終了するか、システム設定の「コントロールセンター」の「時計のオプション」で戻してください。
- フルスクリーンのアプリの上には表示しません。複数のディスプレイでは、メニューバーのある主ディスプレイに表示します。
## 天気
現在の気温と天気、今日の最高・最低気温と降水確率、3時間おきの予報、今日から7日間の天気（降水確率・最高・最低気温）を表示します。初期値は東京です。場所の名前をクリックすると設定が開き、地名の入力か現在地で変更できます。
## カレンダーと予定
macOSの「カレンダー」に登録されている予定を表示します。GoogleカレンダーやExchangeは、システム設定＞インターネットアカウントに追加すると表示できます。
- 日付をクリックすると、その日の予定に切り替わります。［今日］で戻ります。
- 「今週の予定」には、1週間の予定を表で表示します。表の時間帯は、初期値が8:00〜23:00で、設定の「カレンダー」の「1日の開始時刻」「1日の終了時刻」で変えられます。それより早い・遅い予定は、終日の予定と一緒に日付の下に出ます。週の始まりの曜日も、同じ欄で選べます。パネルの上にカーソルがあるときに、Nキーで翌週、Pキーで前の週に切り替わり、Tキーで今日に戻ります。別の週の日付をクリックしても切り替わります。［今日］でも戻ります。設定の「表示」でオフにできます。
- 「今週の予定」の下かパネルの下端の短い線を上下にドラッグすると、「今週の予定」の1時間の幅が変わります。高さは次に開いたときも残り、ダブルクリックで元に戻ります。いつも画面の高さいっぱいで開くには、設定の「表示」で「画面の高さいっぱいで開く」をオンにします。
- 「今日のタスク」「インボックス」「セミナー出演予定」の間の短い線を左右にドラッグすると、両側の欄の幅が変わります。幅は次に開いたときも残り、ダブルクリックで元に戻ります。
- 今日を含む週には、日付と曜日の横にその日の天気を表示します。2026年12月30日からの天気は毎日記録し、過ぎた日にはその日の実際の天気を表示します（前の週に戻っても見られます）。天気の印にカーソルを合わせると、最高・最低気温が出ます。Macを使わなかった日の分は、7日以内に開けば補います。記録は、設定の「天気」の「天気を記録する」でオフにできます。
- 祝日のカレンダーを登録していると、祝日を赤で表示します。
- 「今日の予定」の予定をクリックすると、カレンダーAppで開きます。
- オンライン会議のリンク（Zoom・Google Meet・Teams・Webex・FaceTime・Slack）が予定のURL・場所・メモにあると、「今日の予定」と予定の編集欄に［参加］が出ます。押すと会議を開きます。終わった予定では、編集欄だけに出ます。
- 「今週の予定」の予定をダブルクリックすると、その場で件名・日付・時刻・カレンダーを編集できます。繰り返しの予定は、その回だけが変わります。書き込めないカレンダーの予定と、ほかの方が主催の予定は、内容の表示だけです。
- 「今週の予定」の予定をドラッグすると、日付と時刻を15分刻みで変えられます。下端をドラッグすると、長さが変わります。途中でEscを押すと中止し、放したあとは［取り消す］か⌘Zで戻せます（パネルを閉じるまで）。参加者のいる予定は、編集欄で確かめてから保存します。終日の予定と、表の時間帯の外の予定は、ダブルクリックで編集してください。
- 予定を削除するには、編集欄の［削除…］を押し、［削除する］で確定します。繰り返しの予定は、その回だけを削除します。削除した予定は元に戻せません。
- 予定を追加するには、「今週の予定」の空いている時間をクリックします。ドラッグすると、時間の長さを決められます。右上の［＋］からも追加できます。件名を入力し、保存先のアカウントとカレンダーを選んで［追加］を押します。次からは、前回の保存先が選ばれています。
- 終了を開始より早い時刻にすると、翌日までの予定になります。
- 保存先に出るのは、表示しているカレンダーのうち、書き込めるものです。
- 表示するカレンダーは、設定の「カレンダー」で選べます。辞退した予定は表示しません。
- 同じ欄の右の色をクリックすると、予定の色をカレンダーごとに選べます。［元の色に戻す］で、カレンダーAppの色に戻ります。
- 予定の前に、画面全体へお知らせを表示できます。設定の「カレンダー」の「予定のリマインド」で「予定の前に、画面全体に表示」をオンにします。初めは「なし」なので、知らせたい予定に分を決めてください。それには、「今週の予定」で予定をダブルクリックし、「リマインド」に1〜120の数字を入力します（追加するときも同じです）。0か［なし］で知らせません。すべての予定に知らせたいときは、設定の「予定ごとに決めていないとき」に1〜120を入れます。そのときは［設定どおり］も選べます。右に、リマインドが出る時刻を表示します。繰り返しの予定は、すべての回に使います。この設定はこのMacだけに残り、カレンダーには書き込みません。Escか［閉じる］で消え、オンライン会議のある予定では、そのまま参加できます。閉じないときは、予定が始まって5分ほどで消えます。
- 予定に間に合う出発時刻を計算し、移動の予定として追加できます。「今週の予定」で予定をダブルクリックし、［移動を追加…］を押して、出発する駅・行き先・何分前に着くかを入力し、［計算］を押します。時刻を確かめてから［予定に追加］を押すと、設定の「カレンダー」の「予定の保存先」で選んだカレンダーに入ります（初めは自動で、「移動・宿泊」か「移動」という名前のカレンダーがあればそこに、なければ元の予定と同じカレンダーに入ります）。追加したあとは、［保存して閉じる］で元の予定の変更も保存、［閉じる］で保存せずに閉じます（追加した移動の予定は残ります）。移動の予定は、カレンダーの色によらず専用の色で表示し、色は設定の「カレンダー」で変えられます（カレンダーAppではカレンダーの色のままです）。［予定のあと］に切り替えると、予定が終わって〓分後に出発する帰りの移動を計算します。前とあとの両方を追加するときは、1つ追加してから切り替えてください。列車の予約（Train to 〓〓）では、〓〓に着いてからの移動になります。エクスプレス予約などから届いた、編集できない予定でも使えます。約1か月より先の予定は、近い週の同じ曜日・時刻で計算します。時刻は目安です。電車と乗り換えは［Yahoo!乗換案内で経路を見る］でご確認ください。設定の「カレンダー」で最寄駅を登録すると、出発する駅に最初から入ります。別の駅に書き換えたあとも、［最寄駅（駅名）から］で戻せます。登録していないときは、前に計算した駅が入ります。どちらもこのMacだけに保存します。
## 今日のタスク
設定の「表示」で、Things・リマインダー・表示しない から選びます。
リマインダーを選ぶと、今日が期限のものと、期限を過ぎたものを表示します。［＋］で追加したものは今日が期限になり、設定で選んだリストに入ります。
以下は、Thingsを選んだときの説明です。
「今日」のタスクをパネルの下に表示します。初回に［Thingsと連携…］を押して許可してください。
- 入りきらないときは、スクロールすると続きを確認できます。右上のボタンを押すと、Thingsの「今日」が開きます。
- 右には「インボックス」を表示します。「今日」と同じように、追加・完了・Thingsで開く操作ができます。設定の「表示」でオフにできます。
- ［＋］を押して件名を入力し、Returnを押すと、Thingsの「今日」に追加します。続けて入力でき、Escで閉じます。
- 時計のボタンを押すと、日付と時刻を指定して追加できます。Thingsでは、その時刻のリマインダーが付きます。今日のものは「今日」、明日以降のものは「予定」に入ります（インボックスから追加したときも同じです）。追加すると、日時の指定は外れます。使うには、Thingsの設定の「詳細」でThings URLを有効にしてください。認証トークンは不要です。リマインダーを選んでいるときは、日時を指定できません。
- 日時を指定するときに「カレンダーにも入れる」を選ぶと、同じ件名の30分の予定も作ります（選択は次回も残ります）。Thingsでタスクを完了すると、約1分後に予定を削除します。カレンダーで予定を削除すると、数分後にタスクをThingsのゴミ箱に入れます（DayStripの中で削除したときは、すぐに入れます）。連動するのは同時に作ったものだけで、日時や件名の変更は連動しません。記録は作ったMacだけに残り、DayStripとThingsが起動している間に働きます。予定の日時から90日たつと連動を終えます。繰り返しや参加者をあとから付けた予定は、タスクを完了しても削除しません。保存先は、「リマインダー」という名前のカレンダーがあれば自動でそこになり、設定の「カレンダー」の「予定の保存先」で変えられます。
- タスクの左の○を押すと、完了になります。パネルを閉じるまでは一覧に残り、もう一度押すと未完了に戻ります（繰り返しのリマインダーは戻せません）。リマインダーも同じです。
- タスクをクリックすると、元のアプリで開きます。件名や期限の変更は、元のアプリで行ってください。
- Thingsが起動しているときだけ読み込み、パネルが開いている間は1分ごとに更新します。設定の「表示」で「Thingsが起動していなければ、自動で起動」をオンにすると、DayStripの起動時とパネルを開いたときに、Thingsを手前に出さずに起動します（初めはオン）。
## セミナー出演予定（カウントダウン）
セミナーに出演する日までの日数を、パネルの右下に近い順で5件まで表示します。表のボタンか項目をクリックすると、一覧のウインドウが開きます（ファイルメニューの「セミナー出演予定を開く」、設定の「セミナー出演予定」からも開けます）。
- 一覧では、日付・開始時刻・終了時刻・本編の時間（分）・タイトル・形式（オンライン／リアル）・地域・告知URL・アーカイブURL・フォローアップURL・出張旅費対象・旅費カウントを、1件ずつ記録できます。［追加］か⌘Nで追加し、選ぶと右の欄で編集できます。変更はすぐに保存します。
- 開始と終了を入れると本編の時間を、開始と本編を入れると終了時刻を、自動で計算します。計算するのは空欄のときだけで、入力した値は変えません。自動で入れた値は、もとの値をすぐに直すと計算し直します。
- 表のURLの列のアイコンは、左から告知・アーカイブ・フォローアップです。クリックするとページを開きます。
- 見出しをクリックすると並べ替え、「今後・過去・すべて」と年で絞り込めます。下に、表示している分の件数と、旅費カウントの合計が出ます。
- 日付を過ぎたものは、パネルには表示せず、一覧に残ります。
## 服装の記録
外出した日の服装と、その日に会った人を記録し、「誰と会ったとき、何を着ていたか」を一覧で確認できます。パネル右上の服のボタンか、ファイルメニューの「服装の記録を開く」で開きます。
- ［追加］か⌘Nで今日の記録を追加し、右の欄に着ていたもの・会った人・場所や用件を入力します。変更はすぐに保存します。
- 会った人が2人以上のときは「、」で区切ります。前に入力した人は、名前のボタンを押すと追加できます。
- 「人ごと」では、会った人の名前順に、日付の新しいものから並びます。2人に会った日は、それぞれの行に表示します。「日付順」では、1回の外出を1行で表示します。
- 人・服装・場所で検索できます。名前で検索すると、その人と会った日の服装だけが並びます。
- iPhone版のDayStripで撮った服装の写真は、同じApple AccountのiCloud Driveから届き、右の欄に表示されます。クリックすると大きく開きます。同期するのは、このウインドウを開いている間です。
## 体重の記録
eufyの体重計「Smart Scale P2」（T9148）・「P2 Pro」（T9149）で測った体重を、自動で記録します。パネル右上の体重計のボタンか、ファイルメニューの「体重の記録を開く」で開きます。
- 「自動で記録」をオンにし、Bluetoothの使用を許可してから、体重計に乗ってください。eufy Lifeへのログインは不要です。
- 記録できるのは、DayStripの起動中に、Macの近くで測った分だけです。Macのスリープ中に測った分は、下の欄に日時と体重を入力して追加できます。
- 前の記録と5kgを超えて異なるときは、ほかの人や荷物の重さが混ざらないよう、記録する前に確認します。
- 一覧には、選んだ期間の新しいものから10件を表示します。「すべて表示」をオンにすると、残りも確認・削除できます。
- グラフのオレンジの線は近似曲線です。日ごとの上下をならし、増減の傾向を示します。表示している期間の記録が3件以上あるときに出ます。「近似曲線」でオフにできます。
- Bluetoothで記録するのは体重だけです。体脂肪率・筋肉量・BMIなどは、［ログイン…］からeufy Lifeにログインすると、DayStripの起動時と、パネルか「体重の記録」を開いたときに取り込みます（5分に1回まで）。過去の記録も入ります。
- eufy Lifeの記録は、スマートフォンのアプリを開いて同期したあとに届きます。Bluetoothで受けた体重と同じ計測なら、1件にまとめます。
- この取り込みはeufyが公開している方法ではないため、予告なく使えなくなることや、アカウントが制限されることがあります。GoogleやAppleのアカウントで登録した場合は、先にeufy Lifeでパスワードを設定してください。
## キーボードショートカット
Googleカレンダーと同じキーが使えます。パネルの上にカーソルがあり、入力中でないときに働きます。?で一覧を表示します。
- NかJ：次の週／PかK：前の週／T：今日に戻る
- G：日付を指定して移動（「15」「1/15」「2027/1/15」のように入力。年を省くと、今日に近い年になります）
- C：予定を追加
- E：カーソルを重ねた予定を編集／Delete：カーソルを重ねた予定を削除（確認が出ます）
- ⌘S：編集中の予定を保存
- Zか⌘Z：予定の移動を取り消す（削除は戻せません）
- R：予定とタスクを読み直す／S：設定を開く
C・E・Deleteは、「今週の予定」を表示しているときだけ使えます。表示の切り替え（1〜5、D・W・M・X・A）と検索（/）は、対応する機能がないので使えません。
## 設定とホットキー
設定は、パネルの歯車のボタンか、上端の表示の右クリックから開きます。「起動・常駐」で、ログイン時の起動、メニューバーのアイコン、パネルを開閉するホットキーを選べます。
上端の表示は、録画・スクリーンショットに写りません。録画・画面共有の間は画面からも消えるので、パネルはホットキーで開いてください。開いたパネルと、リマインドの全画面表示は写ります。上端の表示も写すときは、設定の「表示」でオフにします。
## 権限とデータ
- カレンダー：予定の表示・追加・編集・削除に使います。変更は、そのアカウントのカレンダーに保存・同期されます。会議のリンクは、このMacの中だけで探します。
- リマインダー：選んだときだけ、今日のタスクの表示・追加・完了に使います。
- 位置情報：「現在地を使う」をオンにしたときだけ使います。
- 天気の取得のため、約1km単位に丸めた緯度・経度をOpen-Meteoに送信します。入力した地名と現在地の地名は、Appleのサービスで調べます。移動の［計算］を押すと、入力した場所と到着の時刻をAppleの「マップ」に送ります。乗換案内を開くと、駅名と日時がYahoo!に送られます。
- 天気の記録：日付ごとの天気・気温・場所を、このMacの中だけに保存します。
- 服装の記録：服装・会った人・場所や用件・写真を、このMacと、iPhone版を使う場合はご自分のiCloud Driveに保存します。設定の書き出し・同期には含みません。
- 体重の記録：体重・体脂肪率などと測った日時を、このMacの中だけに保存します。設定の書き出し・同期には含みません。
- eufy Life：ログインしたときだけ、メールアドレスとパスワードをeufy Lifeのサーバーに送ります。ログイン情報はこのMacのキーチェーンだけに保存し、［ログアウト］で削除します。
- Bluetooth：体重の自動記録をオンにしたときだけ、体重計の知らせを受け取るために使います。
- 天気の情報：Open-Meteo.com（CC BY 4.0）
## 困ったときは
- 予定が出ない：システム設定＞プライバシーとセキュリティ＞カレンダーで、DayStripを「フルアクセス」にします。
- 天気が出ない：ネットワーク接続を確認してください。5分ごとに自動で再試行します。
- アプリのメニューと重なる：メニューの多いアプリでは、上端の表示が一部のメニューに重なることがあります。
- 終了：上端の表示を右クリックして［DayStripを終了］を選びます。
- 削除：終了してから、アプリをゴミ箱に入れます。
""",
 "en": """## Basics
A small display at the top center of the screen shows the weather and today's date. Point at it or click it to open the weather, calendar and today's events.
- You can also press Shift twice quickly to open or close it. In the startup tab of Settings, you can choose Control, Option or Command instead, or turn this off. It does not close while you are entering an event or to-do.
- Move the pointer away or click elsewhere to close it. Esc also closes it.
- Everything else on screen is blurred while the panel is open. In Settings > Display you can switch to a black overlay (opacity 0–100%, previewed on screen while you drag) or no change. While the panel is open, press ⌘B for blur, ⌘D for the black overlay or ⌘T for no change.
- Choose Dark, Light or Match System for the panel in Settings > Display. While closed, the small display has a transparent background that blends into the menu bar, with black text when macOS is in light mode and white text in dark mode. In Settings > Display you can switch either one to a black background.
- While the panel is open, the current date and time appear at the top center (to the left of the notch, if there is one).
- Click the pin to keep it open. The blur or overlay goes away so you can keep working. While Settings or Help is open, whichever you click comes to the front.
- When closed, “8° (9-4)” means the current temperature and today’s high and low. On days below zero it looks like “8° (3/-2)”.
- Option-click the closed display to cycle through the temperature and date, the temperature with the high and low, and the time until your next event. In Settings > Display you can also choose the next event’s time and title. When nothing is left today, the date is shown.
- While the closed display shows the date, the date and day of the week are hidden from the clock at the right of the menu bar. Your original setting returns when you switch to another display or quit DayStrip. You can turn this off in Settings > Display. If the date does not return after a force quit, reopen and quit DayStrip, or change it in System Settings > Control Center > Clock Options.
- It does not cover full-screen apps. With several displays, it appears on the main display with the menu bar.
## Weather
Shows the current temperature and conditions, today's high, low and chance of rain, a forecast every 3 hours, and a 7-day forecast starting today. The default location is Tokyo. Click the location name to open Settings and enter a place or use your current location.
## Calendar and events
Shows the events in the macOS Calendar app. To see Google Calendar or Exchange, add the account in System Settings > Internet Accounts.
- Click a date to see its events. Click Today to return.
- This Week shows your week as a table, from 8:00 to 23:00 by default. Change the day’s start and end times and the first day of the week in Settings > Calendar. Earlier and later events appear under the date with all-day events. With the pointer over the panel, press N for the next week and P for the previous one or T to return to today, or click a date in another week. Clicking Today also returns. You can turn it off in Settings > Display.
- Drag the short line below This Week, or at the bottom edge of the panel, up or down to change the height of each hour. The height is remembered. Double-click the line to reset it. To always use the whole height of the screen, turn on Open at full screen height in Settings > Display.
- Drag the short line between Today’s To-Dos, Inbox and Upcoming Talks left or right to change the widths of the lists on either side. The widths are remembered. Double-click the line to reset them.
- In the week that includes today, each date also shows that day's weather. Weather is recorded daily from December 30, 2026, so past days, including earlier weeks, show what it actually was. Point at the symbol for the high and low. Days when the Mac was off are filled in if you open DayStrip within 7 days. To stop recording, turn off “Record the weather” in the Weather tab of Settings.
- Holidays are red when you subscribe to a holiday calendar.
- Click an event in the list for the day to open it in Calendar.
- When the URL, location or notes of an event contain an online meeting link (Zoom, Google Meet, Teams, Webex, FaceTime or Slack), Join appears in the list for the day and in the edit form. Click it to open the meeting. For past events it appears only in the form.
- Double-click an event in This Week to edit its title, date, time and calendar right there. For a repeating event, only that occurrence changes. Events in read-only calendars, and those organized by someone else, are shown but cannot be edited.
- Drag an event in This Week to change its date and time in 15-minute steps, or drag its bottom edge to change its length. Press Esc while dragging to cancel. Afterwards, click Undo or press ⌘Z until you close the panel. For events with guests, you confirm in the edit form before saving. All-day events and those outside 8:00–23:00 can be changed with a double-click.
- To delete an event, click Delete… in the edit form, then Delete. For a repeating event, only that occurrence is deleted. This cannot be undone.
- To add an event, click an empty time in This Week, or drag to set its length. You can also click +. Enter a title, choose the account and calendar, then click Add. Your last choice is selected next time.
- An end time earlier than the start time means the next day.
- You can choose any calendar that is shown and can be written to.
- Choose which calendars to show in Settings > Calendar. Declined events are hidden.
- Click the color on the right of a calendar there to choose the color of its events. Reset Color returns to the color in the Calendar app.
- DayStrip can show a full-screen reminder before events. In Settings > Calendar, turn on Show a full-screen reminder before events. The default is none, so set the minutes on the events you want to be reminded of: double-click the event in This Week and enter 1–120 minutes under Reminder; you can also do this when adding an event. Enter 0 or click None for no reminder. To be reminded of every event, enter 1–120 in Settings under For events without their own setting; you can then also click Default. The time the reminder will appear is shown next to it. For repeating events it applies to every occurrence. This choice stays on this Mac and is not written to your calendar. Press Esc or click Close to dismiss it. For online meetings you can join from the reminder. Otherwise it disappears about 5 minutes after the event starts.
- DayStrip can work out when to leave for an event and add the trip to your calendar. Double-click the event in This Week, click Add Travel…, enter where you start, where you are going and how early to arrive, then click Calculate. Check the times and click Add to Calendar. Then Save and Close also saves any changes to the original event; Close discards them. The added trip stays either way. It goes to the calendar set under Where Events Are Saved in Settings > Calendar. Trips are shown in their own color, which you can change in Settings > Calendar; the Calendar app still uses the calendar’s color. Switch to After Event to plan the trip back, leaving a set number of minutes after the event ends. To add both, add one and then switch. For train bookings (Train to …), the trip starts from the arrival station. It also works for events you cannot edit, such as train bookings added by other services. For dates more than about a month ahead, the same weekday and time in a nearer week is used. Times are estimates; within Japan, check trains and transfers with See Route in Yahoo! Transit. Set your home station in Settings > Calendar to have it filled in as the starting place; if you type another one, From Home Station puts it back. Without a home station, the last place you used is filled in. Both are saved only on this Mac.
## To-dos for today
In Settings > Display, choose Things, Reminders or Hide.
With Reminders, you see reminders due today and overdue ones. Those you add with + are due today and go to the list chosen in Settings.
The rest of this section is about Things.
Its Today list appears at the bottom of the panel. The first time, click Connect to Things… and allow access.
- Scroll to see the rest when they don’t all fit. Click the button at the top right to open Today in Things.
- Inbox appears on the right. You can add, complete and open to-dos there just like in Today. Turn it off in Settings > Display.
- Click +, type a title and press Return to add it to Today in Things. Keep typing to add more, or press Esc to close.
- Click the clock button to add a to-do with a date and time. Things sets a reminder for that time. It goes to Today, or to Upcoming if it is for a later day, even when added from Inbox. The date and time are cleared after each one. Enable Things URLs in the Things settings first; no authorization token is needed. This is not available with Reminders.
- Choose Also Add to Calendar when setting a date and time to create a 30-minute event with the same title (your choice is remembered). Completing the to-do in Things deletes the event after about a minute. Deleting the event moves the to-do to the Trash in Things within a few minutes, or right away if you delete it in DayStrip. Only pairs created together are linked, and changes to the date or title are not carried over. The link is kept on the Mac that created it, works while DayStrip and Things are running, and ends 90 days after the event. Events you later made recurring or added guests to are not deleted. A calendar named “Reminders” is used automatically if there is one; change it under Where Events Are Saved in Settings > Calendar.
- Click the circle to complete a to-do. It stays in the list until you close the panel, and another click marks it incomplete (repeating reminders cannot be undone). Reminders work the same way.
- Click a to-do to open it in its app, where you can change its title or date.
- To-dos are read only while Things is running, and every minute while the panel is open. To start Things in the background when DayStrip starts or the panel opens, turn on “Start Things automatically if it is not running” in Settings > Display (on at first).
## Upcoming Talks (Countdown)
The next five talks appear at the bottom right of the panel with the days left. Click the table button or a talk to open the list (also in the File menu and in Settings > Talks).
- For each talk you can record the date, start and end times, length of the main part in minutes, title, format (online or in person), region, event, archive, and follow-up URLs, whether travel is paid, and the travel count. Click Add or press ⌘N, then edit on the right. Changes are saved right away.
- Enter a start and end to fill in the main part, or a start and main part to fill in the end. Only blank fields are filled; values you typed are never changed. A filled value is recalculated if you then correct the values it came from.
- The icons in the URL column are, from left, the event, archive, and follow-up pages. Click one to open it.
- Click a heading to sort, and filter by Upcoming, Past or All and by year. The number of talks shown and the total travel count appear at the bottom.
- Past talks leave the panel but stay in the list.
## Outfit Log
Record what you wore and who you met when you went out, then see what you wore each time you met someone. Open it with the T-shirt button at the top right of the panel, or with Open Outfit Log in the File menu.
- Click Add or press Command-N to add an entry for today, then fill in the outfit, people and place or occasion on the right. Changes are saved at once.
- Separate names with commas. Click a name button to add someone you entered before.
- By Person lists entries by name, newest first. A day with two people appears under each of them. By Date shows one row per outing.
- Search by person, outfit or place. Search for a name to see only what you wore when you met that person.
- Outfit photos taken with DayStrip for iPhone arrive through iCloud Drive on the same Apple Account and appear on the right. Click one to open it. Syncing runs while this window is open.
## Weight Log
Records the weight you measure on a eufy Smart Scale P2 (T9148) or P2 Pro (T9149). Open it with the scale button at the top right of the panel, or with Open Weight Log in the File menu.
- Turn on automatic recording, allow Bluetooth, then step on the scale. No eufy Life sign-in is needed.
- Only weights measured near the Mac while DayStrip is running are recorded. To add one measured while the Mac was asleep, enter the date and weight at the bottom.
- If a weight is more than 5 kg from your last entry, you are asked before it is recorded, so other people and luggage stay out.
- The list shows the 10 newest entries in the selected period. Turn on Show All to see or delete the rest.
- The orange line on the chart is a trend curve. It smooths daily ups and downs to show the overall direction, and appears when the period has three or more entries. Turn it off with Trend Curve.
- Bluetooth provides weight only. To import body fat, muscle, BMI and more, including past entries, click Sign In and sign in to eufy Life. Entries are imported when DayStrip starts and when you open the panel or Weight Log, at most every 5 minutes.
- eufy Life entries arrive after the app on your phone has synced. An entry for the same weigh-in as a Bluetooth reading is combined with it.
- This import is not an official eufy feature. It may stop working without notice, and your account could be restricted. If you signed up with Google or Apple, set a password in eufy Life first.
## Keyboard shortcuts
DayStrip uses the same keys as Google Calendar. They work while the pointer is over the panel and you are not typing. Press ? to see the list.
- N or J: next week / P or K: previous week / T: back to today
- G: go to a date (type 15, 1/15 or 2027/1/15; without a year, the one closest to today is used)
- C: add an event
- E: edit the event under the pointer / Delete: delete the event under the pointer (you are asked to confirm)
- ⌘S: save the event being edited
- Z or ⌘Z: undo moving an event (deletions cannot be undone)
- R: reload events and to-dos / S: open Settings
C, E and Delete work only while This Week is shown. The view keys (1–5, D, W, M, X, A) and search (/) are not available because DayStrip has no matching features.
## Settings and shortcuts
Open Settings with the gear in the panel, or by right-clicking the display. The startup tab has login launch, the menu bar icon and a shortcut that opens and closes the panel.
The menu bar display is left out of recordings and screenshots. While you record or share the screen it also disappears from your screen, so open the panel with its shortcut. The open panel and full-screen event reminders are captured. To include the display, change this in Settings > Display.
## Privacy
- Calendars: used to show, add, edit and delete events. Changes are saved to, and synced with, the account of that calendar. Meeting links are found on this Mac only.
- Reminders: used only if you choose Reminders, to show, add and complete tasks for today.
- Location: used only when you turn on “Use my current location”.
- The latitude and longitude, rounded to about 1 km, are sent to Open-Meteo to get the weather. Place names are looked up with Apple's service. When you click Calculate under Add Travel, the places and arrival time are sent to Apple Maps. Opening the route planner sends the stations, date and time to Yahoo! Japan.
- Weather log: the weather, temperatures and place for each day are kept on this Mac only.
- Outfit log: outfits, people, places and photos are kept on this Mac and, if you use the iPhone app, in your own iCloud Drive. They are not included in settings export or sync.
- Weight log: weights, body values and times are kept on this Mac only, and are not included in settings export or sync.
- eufy Life: your email address and password are sent to eufy Life only if you sign in. They are stored only in the keychain on this Mac, and Sign Out deletes them.
- Bluetooth: used only when automatic weight recording is on, to receive readings from the scale.
- Weather data by Open-Meteo.com (CC BY 4.0)
## Troubleshooting
- No events: give DayStrip Full Access in System Settings > Privacy & Security > Calendars.
- No weather: check your network connection. DayStrip tries again every 5 minutes.
- Overlapping menus: in apps with many menus, the display may cover some of them.
- To quit: right-click the display and choose Quit DayStrip.
- To remove: quit, then move the app to the Trash.
""",
 "zh-Hans": """## 基本操作
屏幕顶部中央会以小尺寸显示天气和今天的日期。将指针移到上面或点按，即可打开天气、日历和今日日程。
- 快速连按两次 Shift 键也可打开或关闭。可在设置的启动标签页中改为 Control、Option 或 Command 键，或关闭此功能。正在输入日程或待办事项时不会关闭。
- 移开指针或点按其他位置即可关闭。也可按 Esc 关闭。
- 打开期间，面板以外的画面会变模糊。可在设置的“显示”中改为叠加黑色（不透明度 0–100%，拖移时可在屏幕上预览）或保持不变。面板打开时，按 ⌘B 模糊，按 ⌘D 叠加黑色，按 ⌘T 保持不变。
- 可在设置的“显示”中为面板选择深色、浅色或跟随系统。关闭时的显示使用透明背景，与菜单栏融为一体；macOS 为浅色外观时文字为黑色，深色外观时为白色。可在设置的“显示”中分别将浅色和深色改为黑色背景。
- 面板打开时，顶部中央显示当前日期、星期和时间（有刘海的屏幕则显示在刘海左侧）。
- 点按图钉按钮可保持打开。此时不再模糊或变暗，方便继续其他工作。打开设置或帮助时，点按哪一个，哪一个就显示在前面。
- 关闭时显示的“8°（9-4）”是当前气温和今日最高、最低气温。零下的日子显示为“8°（3/-2）”。
- 按住 Option 点按收起时的显示，可依次切换“气温和日期”“气温（最高-最低）和日期”“气温和距下一日程的时间”。在设置的“显示”中还可选择下一日程的时间和标题。今天没有剩余日程时显示日期。
- 收起时的显示中有日期时，菜单栏右端的系统时钟会隐藏日期和星期。切换到其他显示或退出 DayStrip 时，会恢复原来的设置。可在设置的“显示”中关闭。如果强制退出后日期没有恢复，请重新打开并退出 DayStrip，或在“系统设置”>“控制中心”>“时钟选项”中更改。
- 不会显示在全屏应用上方。使用多台显示器时，显示在带菜单栏的主显示器上。
## 天气
显示当前气温和天气、今日最高和最低气温、降水概率，每 3 小时的预报，以及从今天起 7 天的天气。默认地点为东京。点按地点名称可打开设置，输入地名或使用当前位置。
## 日历与日程
显示 macOS“日历”中的日程。要显示 Google 日历或 Exchange，请在“系统设置”>“互联网账户”中添加账户。
- 点按日期可查看当天日程。点按“今天”返回。
- “本周日程”以表格显示一周的日程。默认时间范围为 8:00 至 23:00，可在设置的“日历”中更改一天的开始和结束时间，也可选择每周开始日。更早或更晚的日程与全天日程一起显示在日期下方。指针位于面板上时，按 N 键切换到下一周，按 P 键切换到上一周，按 T 键返回今天，也可点按其他周的日期。点按“今天”也可返回。可在设置的“显示”中关闭。
- 上下拖移“本周日程”下方或面板底边的短线，可更改每小时的高度。高度会保留，连按两次短线可还原。要始终以屏幕全高打开，请在设置的“显示”中打开“以屏幕全高打开”。
- 左右拖动“今日待办”“收件箱”“讲座出演安排”之间的短线，可更改两侧栏目的宽度。宽度会保留，连按两次可还原。
- 在包含今天的一周中，日期旁会显示当天的天气。自 2026 年 12 月 30 日起每天记录天气，已过去的日期（包括之前的周）会显示当天的实际天气。将指针移到图标上可查看最高和最低气温。未使用 Mac 的日期，在 7 天内打开即可补全。可在设置的“天气”中关闭“记录天气”。
- 如已订阅节假日日历，节假日以红色显示。
- 点按当天日程列表中的日程，可在“日历”中打开。
- 如果日程的 URL、地点或备注中有线上会议链接（Zoom、Google Meet、Teams、Webex、FaceTime、Slack），当天日程列表和编辑栏中会显示“加入”。点按即可打开会议。已结束的日程仅在编辑栏中显示。
- 连按两次“本周日程”中的日程，可直接编辑标题、日期、时间和日历。重复日程仅更改本次。只读日历中的日程和他人组织的日程只能查看。
- 拖移“本周日程”中的日程，可按 15 分钟为单位更改日期和时间；拖移底边可更改时长。拖移时按 Esc 取消，松开后可点按“撤销”或按 ⌘Z 恢复（直到关闭面板）。有参与者的日程需在编辑栏中确认后保存。全天日程和表格时间范围以外的日程请连按两次进行编辑。
- 要删除日程，请在编辑栏中点按“删除…”，再点按“删除”确认。重复日程仅删除本次。删除后无法恢复。
- 要添加日程，请在“本周日程”中点按空闲时间，拖移可设定时长，也可点按“+”。输入标题，选择要保存到的账户和日历，然后点按“添加”。下次会自动选中上次使用的日历。
- 结束时间早于开始时间时，视为次日。
- 可选择正在显示且可写入的日历。
- 可在设置的“日历”中选择要显示的日历。已拒绝的日程不显示。
- 点按日历右侧的颜色，可为每个日历选择日程的颜色。“恢复原来的颜色”会恢复为“日历”App 中的颜色。
- 可在日程开始前全屏提醒。在设置的“日历”中打开“日程开始前全屏提醒”。初始为“无”，请为需要提醒的日程设置分钟数：在“本周日程”中连按该日程，在“提醒”中输入 1–120（添加日程时也可输入）。输入 0 或点按“无”则不提醒。如需对所有日程提醒，请在设置的“未单独设置的日程”中输入 1–120，此时也可点按“按设置”。右侧会显示提醒出现的时间。重复日程的每一次都会使用。此设置仅保存在这台 Mac 上，不会写入日历。按 Esc 或点按“关闭”即可关闭；有线上会议的日程可直接加入。未关闭时，会在日程开始约 5 分钟后消失。
- 可计算赶上日程所需的出发时间，并添加为行程。在“本周日程”中连按日程，点按“添加行程…”，输入出发地、目的地和提前几分钟到达，然后点按“计算”。确认时间后点按“添加到日历”。之后，“保存并关闭”会同时保存原日程的更改，“关闭”则不保存；已添加的行程都会保留。保存位置可在设置的“日历”的“日程保存位置”中选择。行程以专用颜色显示，可在设置的“日历”中更改；“日历”App 中仍为日历的颜色。切换到“日程之后”，可计算日程结束若干分钟后出发的返程。要两者都添加，请先添加一个再切换。对于列车预订（Train to …），会从到达站出发。对于无法编辑的日程（例如其他服务添加的列车预订）也可使用。约一个月之后的日程，会以较近一周的同一星期和时间计算。时间仅供参考，请在 Yahoo! 换乘中确认车次。在设置的“日历”中登记最近的车站后，会自动填入出发地；改成其他车站后，也可点按“从最近的车站出发”恢复。未登记时填入上次使用的地点。两者都仅保存在这台 Mac 上。
## 今日待办
可在设置的“显示”中选择 Things、提醒事项或不显示。
选择提醒事项时，显示今天到期和已过期的事项。用“+”添加的事项以今天为到期日，并保存到设置中所选的列表。
以下为选择 Things 时的说明。
面板底部会显示“今天”列表。首次使用时请点按“连接 Things…”并允许访问。
- 显示不下时，可滚动查看其余项目。点按右上角的按钮可打开 Things 的“今天”。
- 右侧显示“收件箱”，可像“今天”一样添加、完成或在 Things 中打开。可在设置的“显示”中关闭。
- 点按“+”，输入标题并按回车键，即可添加到 Things 的“今天”。可连续输入，按 Esc 关闭。
- 点按时钟按钮，可指定日期和时间后添加，Things 会在该时间提醒。今天的事项进入“今天”，之后的进入“计划”（从收件箱添加时也一样）。每次添加后会清除日期和时间。请先在 Things 的设置中启用 Things URL，无需授权令牌。选择提醒事项时无法使用。
- 指定日期和时间时选择“同时添加到日历”，会创建同名的 30 分钟日程（会记住您的选择）。在 Things 中完成待办事项后，约 1 分钟后会删除日程。在日历中删除日程后，几分钟内会将待办事项移到 Things 的废纸篓（在 DayStrip 中删除时立即移动）。仅同时创建的项目会联动，日期和标题的更改不会联动。记录仅保存在创建时所用的 Mac 上，在 DayStrip 和 Things 运行期间生效，日程时间过后 90 天结束联动。之后设为重复或添加了参与者的日程不会被删除。如有名为“提醒事项”的日历会自动使用，可在设置的“日历”的“日程保存位置”中更改。
- 点按左侧的圆圈即可标记为完成。关闭面板前会保留在列表中，再次点按可恢复为未完成（重复的提醒事项无法恢复）。提醒事项也是如此。
- 点按待办事项可在原应用中打开，标题和日期请在原应用中更改。
- 仅在 Things 运行时读取，面板打开期间每分钟更新一次。在设置的“显示”中打开“Things 未运行时自动启动”后，DayStrip 启动时和打开面板时会在后台启动 Things（默认打开）。
## 讲座出演安排（倒计时）
面板右下方按日期由近及远最多显示 5 项，并显示剩余天数。点按表格按钮或项目可打开列表窗口（也可从“文件”菜单或设置的“讲座出演”打开）。
- 可逐项记录日期、开始和结束时间、正式内容时长（分钟）、标题、形式（线上／线下）、地区、宣传 URL、存档 URL、后续跟进 URL、差旅费对象和差旅费计数。点按“添加”或按 ⌘N 添加，选择后在右侧编辑。更改会立即保存。
- 输入开始和结束时间后会自动计算正式内容时长，输入开始时间和正式内容时长后会自动计算结束时间。仅填写空白栏，不会更改您输入的值。随后修改原来的值时，会重新计算自动填写的值。
- URL 列中的图标从左到右依次为宣传、存档和后续跟进页面，点按即可打开。
- 点按标题栏可排序，并可按今后、过去、全部以及年份筛选。底部显示当前项目数和差旅费计数合计。
- 已过日期的项目不在面板中显示，但会保留在列表中。
## 着装记录
记录外出时的着装和当天见到的人，并可列表查看“见某人时穿了什么”。点按面板右上角的衣服按钮，或选择“文件”菜单中的“打开着装记录”。
- 点按“添加”或按 ⌘N 添加今天的记录，然后在右侧输入着装、见到的人、地点或事由。更改会立即保存。
- 多人时请用逗号分隔。点按姓名按钮可添加以前输入过的人。
- “按人”按姓名排列，日期新的在前。同一天见到两人时，会分别显示在各自的行中。“按日期”每次外出显示一行。
- 可按人物、着装或地点搜索。搜索姓名时，仅显示与此人见面时的着装。
- 用 iPhone 版 DayStrip 拍摄的着装照片会通过同一 Apple 账户的 iCloud 云盘同步，并显示在右侧。点按可打开大图。仅在此窗口打开时同步。
## 体重记录
自动记录用 eufy 体重秤 Smart Scale P2（T9148）或 P2 Pro（T9149）测量的体重。点按面板右上角的体重秤按钮，或选择“文件”菜单中的“打开体重记录”。
- 打开自动记录并允许使用蓝牙，然后站上体重秤。无需登录 eufy Life。
- 仅记录 DayStrip 运行期间在 Mac 附近测量的体重。Mac 睡眠时测量的数据，可在下方输入日期和体重进行添加。
- 与上次记录相差超过 5 kg 时，会先询问再记录，以免混入他人或行李的重量。
- 列表显示所选期间内最新的 10 条记录。打开“显示全部”可查看或删除其余记录。
- 图表中的橙色线是趋势曲线，平滑每天的波动以显示变化趋势。所选期间有 3 条以上记录时显示，可通过“趋势曲线”关闭。
- 蓝牙仅记录体重。点按“登录…”登录 eufy Life 后，会在 DayStrip 启动时以及打开面板或“体重记录”时（最多每 5 分钟一次）导入体脂率、肌肉量、BMI 等数据，也包括过去的记录。
- 手机上的应用同步后，eufy Life 的记录才会到达。与蓝牙接收的体重属于同一次测量时，会合并为一条。
- 此导入不是 eufy 官方提供的方式，可能会在不另行通知的情况下失效，账户也可能受到限制。如果使用 Google 或 Apple 账户注册，请先在 eufy Life 中设置密码。
## 键盘快捷键
可使用与 Google 日历相同的按键。指针位于面板上且未在输入时有效。按 ? 可显示列表。
- N 或 J：下一周／P 或 K：上一周／T：返回今天
- G：前往指定日期（输入 15、1/15 或 2027/1/15；省略年份时使用最接近今天的年份）
- C：添加日程
- E：编辑指针所在的日程／Delete：删除指针所在的日程（会要求确认）
- ⌘S：保存正在编辑的日程
- Z 或 ⌘Z：撤销移动日程（删除无法撤销）
- R：重新读取日程和待办／S：打开设置
C、E、Delete 仅在显示“本周日程”时可用。由于没有对应功能，无法使用切换视图（1–5、D、W、M、X、A）和搜索（/）的按键。
## 设置与快捷键
点按面板中的齿轮按钮，或右键点按顶部显示区域可打开设置。在启动标签页中，可以选择登录时启动、菜单栏图标以及打开和关闭面板的快捷键。
顶部显示不会出现在录屏和截屏中。录屏或共享屏幕期间，屏幕上也不显示，请使用快捷键打开面板。打开的面板和全屏日程提醒会被拍到。如需包含，可在设置的“显示”中关闭此选项。
## 权限与数据
- 日历：用于显示、添加、编辑和删除日程。更改会保存并同步到相应账户的日历。会议链接仅在本机上查找。
- 提醒事项：仅在选择提醒事项时，用于显示、添加和完成今天的事项。
- 位置：仅在开启“使用当前位置”时使用。
- 为获取天气，会将精确到约 1 公里的经纬度发送至 Open-Meteo。地名通过 Apple 的服务查询。在添加行程时点按“计算”，会将地点和到达时间发送给 Apple 地图。打开换乘查询时，车站名和日期时间会发送给 Yahoo! Japan。
- 天气记录：每天的天气、气温和地点仅保存在本机上。
- 着装记录：着装、见到的人、地点和照片保存在本机上；如果使用 iPhone 版，还会保存在您自己的 iCloud 云盘中。不包含在设置的导出和同步中。
- 体重记录：体重、体脂率等数据和测量时间仅保存在本机上，不包含在设置的导出和同步中。
- eufy Life：仅在登录时，将邮箱地址和密码发送到 eufy Life 服务器。登录信息仅保存在这台 Mac 的钥匙串中，退出登录时删除。
- 蓝牙：仅在打开体重自动记录时，用于接收体重秤的数据。
- 天气数据：Open-Meteo.com（CC BY 4.0）
## 疑难解答
- 不显示日程：请在“系统设置”>“隐私与安全性”>“日历”中将 DayStrip 设为“完全访问”。
- 不显示天气：请检查网络连接。每 5 分钟自动重试。
- 与菜单重叠：在菜单较多的应用中，可能会遮挡部分菜单。
- 退出：右键点按顶部显示区域，选择“退出 DayStrip”。
- 删除：退出后将应用移到废纸篓。
""",
 "ko": """## 기본 조작
화면 위쪽 가운데에 날씨와 오늘 날짜를 작게 표시합니다. 포인터를 올리거나 클릭하면 날씨, 캘린더, 오늘 일정이 열립니다.
- Shift 키만 빠르게 두 번 눌러도 여닫을 수 있습니다. 설정의 시작 탭에서 Control, Option, Command 키로 바꾸거나 끌 수 있습니다. 일정이나 할 일을 입력하는 동안에는 닫히지 않습니다.
- 포인터를 치우거나 다른 곳을 클릭하면 닫힙니다. Esc로도 닫을 수 있습니다.
- 열려 있는 동안 패널 이외의 화면을 흐리게 표시합니다. 설정의 '표시'에서 검은색 겹치기(불투명도 0~100%, 드래그하는 동안 화면에서 미리보기)나 그대로 표시로 바꿀 수 있습니다. 패널이 열려 있을 때 ⌘B는 흐리게, ⌘D는 검은색 겹치기, ⌘T는 그대로로 바꿉니다.
- 설정의 '표시'에서 패널을 다크, 라이트, 시스템에 맞춤 중에서 선택할 수 있습니다. 닫혀 있을 때의 표시는 배경이 투명해 메뉴 막대와 어우러지며, 글자는 macOS가 라이트 모드이면 검은색, 다크 모드이면 흰색입니다. 설정의 '표시'에서 라이트와 다크를 각각 검은색 배경으로 바꿀 수 있습니다.
- 패널이 열려 있는 동안 위쪽 가운데에 현재 날짜, 요일, 시각을 표시합니다(노치가 있는 화면에서는 노치 왼쪽).
- 핀 버튼을 누르면 열린 상태로 유지됩니다. 다른 작업을 할 수 있도록 흐림 효과나 검은색은 사라집니다. 설정이나 도움말이 열려 있는 동안에는 클릭한 쪽이 앞에 표시됩니다.
- 닫혀 있을 때의 ‘8° (9-4)’는 현재 기온과 오늘의 최고·최저 기온입니다. 영하인 날에는 ‘8° (3/-2)’처럼 표시합니다.
- 닫혀 있을 때의 표시를 Option-클릭하면 ‘기온과 날짜’, ‘기온(최고-최저)과 날짜’, ‘기온과 다음 일정까지 남은 시간’이 차례로 바뀝니다. 설정의 '표시'에서는 다음 일정의 시간과 제목도 선택할 수 있습니다. 오늘 남은 일정이 없으면 날짜를 표시합니다.
- 닫혀 있을 때의 표시에 날짜가 나오는 동안에는 메뉴 막대 오른쪽 끝의 기본 시계에서 날짜와 요일을 숨깁니다. 다른 표시로 바꾸거나 DayStrip을 종료하면 원래 설정으로 돌아갑니다. 설정의 '표시'에서 끌 수 있습니다. 강제 종료한 뒤 날짜가 돌아오지 않으면 DayStrip을 다시 열었다가 종료하거나, 시스템 설정 > 제어 센터 > 시계 옵션에서 바꾸세요.
- 전체 화면 앱 위에는 표시하지 않습니다. 디스플레이가 여러 개이면 메뉴 막대가 있는 주 디스플레이에 표시합니다.
## 날씨
현재 기온과 날씨, 오늘의 최고·최저 기온과 강수 확률, 3시간 간격 예보, 오늘부터 7일간의 날씨를 표시합니다. 기본 위치는 도쿄입니다. 위치 이름을 클릭하면 설정이 열리며, 지명을 입력하거나 현재 위치를 사용할 수 있습니다.
## 캘린더와 일정
macOS '캘린더'에 등록된 일정을 표시합니다. Google 캘린더나 Exchange는 시스템 설정 > 인터넷 계정에 추가하면 표시됩니다.
- 날짜를 클릭하면 그날의 일정을 표시합니다. '오늘'로 돌아옵니다.
- '이번 주 일정'은 한 주의 일정을 표로 표시합니다. 기본 시간 범위는 8:00~23:00이며, 설정의 '캘린더'에서 하루 시작 시간과 종료 시간, 한 주의 시작 요일을 바꿀 수 있습니다. 더 이르거나 늦은 일정은 종일 일정과 함께 날짜 아래에 표시합니다. 포인터가 패널 위에 있을 때 N 키를 누르면 다음 주, P 키를 누르면 이전 주로 바뀌고, T 키를 누르면 오늘로 돌아옵니다. 다른 주의 날짜를 클릭해도 됩니다. '오늘'을 클릭해도 돌아옵니다. 설정의 '표시'에서 끌 수 있습니다.
- '이번 주 일정' 아래나 패널 아래쪽 가장자리의 짧은 선을 위아래로 드래그하면 한 시간 높이가 바뀝니다. 높이는 유지되며 이중 클릭하면 원래대로 돌아갑니다. 항상 화면 높이에 맞춰 열려면 설정의 '표시'에서 '화면 높이에 맞춰 열기'를 켜세요.
- ‘오늘의 할 일’, ‘수신함’, ‘세미나 출연 예정’ 사이의 짧은 선을 좌우로 드래그하면 양쪽 목록의 너비가 바뀝니다. 너비는 유지되며 이중 클릭하면 원래대로 돌아갑니다.
- 오늘이 포함된 주에는 날짜 옆에 그날의 날씨를 표시합니다. 2026년 12월 30일부터 날씨를 매일 기록하며, 지난 날짜(이전 주 포함)에는 그날의 실제 날씨를 표시합니다. 기호에 포인터를 올리면 최고·최저 기온이 나옵니다. Mac을 사용하지 않은 날은 7일 안에 열면 채워집니다. 설정의 '날씨'에서 '날씨 기록하기'를 끄면 기록하지 않습니다.
- 공휴일 캘린더를 구독하면 공휴일을 빨간색으로 표시합니다.
- 그날의 일정 목록에서 일정을 클릭하면 캘린더 앱에서 엽니다.
- 일정의 URL, 위치, 메모에 온라인 회의 링크(Zoom, Google Meet, Teams, Webex, FaceTime, Slack)가 있으면 그날의 일정 목록과 편집 화면에 '참가'가 표시됩니다. 누르면 회의를 엽니다. 끝난 일정은 편집 화면에만 표시합니다.
- '이번 주 일정'의 일정을 이중 클릭하면 제목, 날짜, 시간, 캘린더를 바로 편집할 수 있습니다. 반복 일정은 해당 일정만 바뀝니다. 읽기 전용 캘린더의 일정과 다른 사람이 주최한 일정은 내용만 표시합니다.
- '이번 주 일정'의 일정을 드래그하면 날짜와 시간을 15분 단위로 바꿀 수 있습니다. 아래쪽 가장자리를 드래그하면 길이가 바뀝니다. 드래그 중 Esc를 누르면 취소되고, 놓은 뒤에는 패널을 닫을 때까지 '실행 취소'나 ⌘Z로 되돌릴 수 있습니다. 참석자가 있는 일정은 편집 화면에서 확인한 뒤 저장합니다. 종일 일정과 표의 시간 범위 밖의 일정은 이중 클릭하여 편집하세요.
- 일정을 삭제하려면 편집 화면에서 '삭제…'를 누르고 '삭제'로 확정합니다. 반복 일정은 해당 일정만 삭제합니다. 삭제한 일정은 되돌릴 수 없습니다.
- 일정을 추가하려면 이번 주 일정에서 빈 시간을 클릭합니다. 드래그하면 길이를 정할 수 있으며 +를 눌러도 됩니다. 제목을 입력하고 저장할 계정과 캘린더를 선택한 뒤 '추가'를 누릅니다. 다음에는 마지막으로 사용한 캘린더가 선택됩니다.
- 종료 시간이 시작 시간보다 이르면 다음 날로 처리합니다.
- 표시 중이며 쓸 수 있는 캘린더를 선택할 수 있습니다.
- 표시할 캘린더는 설정의 '캘린더'에서 선택합니다. 거절한 일정은 표시하지 않습니다.
- 캘린더 오른쪽의 색상을 클릭하면 캘린더마다 일정 색상을 선택할 수 있습니다. '원래 색상으로'를 누르면 캘린더 앱의 색상으로 돌아갑니다.
- 일정 전에 전체 화면으로 알림을 표시할 수 있습니다. 설정의 '캘린더'에서 '일정 전에 전체 화면으로 표시'를 켭니다. 처음에는 ‘없음’이므로 알림이 필요한 일정에 분을 정하세요. ‘이번 주 일정’에서 일정을 이중 클릭하고 ‘알림’에 1~120을 입력합니다(추가할 때도 같습니다). 0을 입력하거나 ‘없음’을 누르면 알리지 않습니다. 모든 일정에 알리려면 설정의 ‘일정마다 정하지 않았을 때’에 1~120을 입력하세요. 그러면 ‘설정대로’도 선택할 수 있습니다. 오른쪽에 알림이 나타날 시간이 표시됩니다. 반복 일정은 모든 회차에 적용됩니다. 이 설정은 이 Mac에만 저장되며 캘린더에는 기록하지 않습니다. Esc 키나 ‘닫기’로 닫고, 온라인 회의가 있는 일정은 바로 참가할 수 있습니다. 닫지 않으면 일정이 시작되고 약 5분 뒤에 사라집니다.
- 일정에 맞춰 출발할 시간을 계산하고 이동 일정으로 추가할 수 있습니다. ‘이번 주 일정’에서 일정을 이중 클릭하고 ‘이동 추가…’를 누른 뒤 출발지, 도착지, 몇 분 전에 도착할지를 입력하고 ‘계산’을 누릅니다. 시간을 확인하고 ‘일정에 추가’를 누르세요. 그런 다음 ‘저장하고 닫기’는 원래 일정의 변경 내용도 저장하고, ‘닫기’는 저장하지 않고 닫습니다. 추가한 이동 일정은 그대로 남습니다. 저장할 캘린더는 설정의 ‘캘린더’에 있는 ‘일정 저장 위치’에서 선택합니다. 이동 일정은 전용 색상으로 표시되며 설정의 ‘캘린더’에서 바꿀 수 있습니다. 캘린더 앱에서는 캘린더 색상 그대로입니다. ‘일정 후’로 바꾸면 일정이 끝나고 몇 분 뒤에 출발하는 이동을 계산합니다. 둘 다 추가하려면 하나를 추가한 뒤 전환하세요. 열차 예약(Train to …)은 도착 역에서 출발합니다. 다른 서비스에서 추가한 열차 예약처럼 편집할 수 없는 일정에도 사용할 수 있습니다. 약 한 달 이후의 일정은 가까운 주의 같은 요일과 시간으로 계산합니다. 시간은 예상치이므로 열차는 Yahoo! 환승 안내에서 확인하세요. 설정의 ‘캘린더’에서 가까운 역을 등록하면 출발지에 미리 입력되며, 다른 역으로 바꾼 뒤에도 ‘가까운 역에서 출발’로 되돌릴 수 있습니다. 등록하지 않으면 지난번 출발지가 입력됩니다. 모두 이 Mac에만 저장됩니다.
## 오늘 할 일
설정의 '표시'에서 Things, 미리 알림, 표시 안 함 중에서 선택합니다.
미리 알림을 선택하면 오늘 마감인 항목과 기한이 지난 항목을 표시합니다. +로 추가한 항목은 오늘이 마감일이며 설정에서 선택한 목록에 저장됩니다.
다음은 Things를 선택했을 때의 설명입니다.
패널 아래쪽에 '오늘' 할 일을 표시합니다. 처음에는 'Things 연결…'을 눌러 허용하세요.
- 다 들어가지 않으면 스크롤하여 나머지를 볼 수 있습니다. 오른쪽 위 버튼을 누르면 Things의 '오늘'이 열립니다.
- 오른쪽에는 '수신함'이 표시됩니다. '오늘'과 마찬가지로 추가, 완료, Things에서 열기를 할 수 있습니다. 설정의 '표시'에서 끌 수 있습니다.
- +를 누르고 제목을 입력한 뒤 Return을 누르면 Things의 '오늘'에 추가됩니다. 계속 입력할 수 있고 Esc로 닫습니다.
- 시계 버튼을 누르면 날짜와 시간을 지정해 추가할 수 있으며, Things에서 그 시간에 알림이 설정됩니다. 오늘 항목은 '오늘'에, 내일 이후 항목은 '예정'에 들어갑니다(수신함에서 추가해도 같습니다). 추가하면 날짜와 시간 지정은 해제됩니다. 먼저 Things 설정에서 Things URL을 켜세요. 인증 토큰은 필요 없습니다. 미리 알림을 선택한 경우에는 사용할 수 없습니다.
- 날짜와 시간을 지정할 때 '캘린더에도 추가'를 선택하면 같은 제목의 30분 일정도 만듭니다(선택은 다음에도 유지됩니다). Things에서 할 일을 완료하면 약 1분 뒤 일정이 삭제됩니다. 캘린더에서 일정을 삭제하면 몇 분 안에 할 일이 Things의 휴지통으로 이동합니다(DayStrip에서 삭제하면 바로 이동합니다). 함께 만든 항목만 연동되며 날짜나 제목 변경은 연동되지 않습니다. 기록은 만든 Mac에만 남고 DayStrip과 Things가 실행 중일 때 작동하며, 일정 시간에서 90일이 지나면 연동이 끝납니다. 나중에 반복이나 참석자를 추가한 일정은 삭제하지 않습니다. 이름이 '미리 알림'인 캘린더가 있으면 자동으로 사용하며, 설정의 '캘린더'에 있는 '일정 저장 위치'에서 바꿀 수 있습니다.
- 왼쪽 동그라미를 누르면 완료됩니다. 패널을 닫을 때까지 목록에 남으며, 다시 누르면 미완료로 돌아갑니다(반복 미리 알림은 되돌릴 수 없습니다). 미리 알림도 같습니다.
- 할 일을 클릭하면 원래 앱에서 엽니다. 제목과 날짜는 원래 앱에서 변경하세요.
- Things가 실행 중일 때만 읽으며, 패널이 열려 있는 동안 1분마다 업데이트합니다. 설정의 '표시'에서 'Things가 실행 중이 아니면 자동으로 실행'을 켜면 DayStrip을 시작할 때와 패널을 열 때 Things를 백그라운드에서 실행합니다(처음에는 켜짐).
## 세미나 출연 예정(카운트다운)
패널 오른쪽 아래에 가까운 순서로 5개까지 남은 일수를 표시합니다. 표 버튼이나 항목을 클릭하면 목록 윈도우가 열립니다(파일 메뉴와 설정의 '세미나 출연'에서도 열 수 있습니다).
- 날짜, 시작·종료 시간, 본편 길이(분), 제목, 형식(온라인/오프라인), 지역, 안내 URL, 아카이브 URL, 팔로업 URL, 출장비 대상, 출장비 횟수를 항목별로 기록할 수 있습니다. '추가'나 ⌘N으로 추가하고, 선택하면 오른쪽에서 편집할 수 있습니다. 변경 내용은 바로 저장됩니다.
- 시작과 종료를 입력하면 본편 길이를, 시작과 본편을 입력하면 종료 시간을 자동으로 계산합니다. 빈 칸만 채우며 입력한 값은 바꾸지 않습니다. 이어서 원래 값을 고치면 자동으로 채운 값을 다시 계산합니다.
- URL 열의 아이콘은 왼쪽부터 안내, 아카이브, 팔로업 페이지이며 클릭하면 열립니다.
- 제목 줄을 클릭하면 정렬되고, 예정·지난 항목·전체와 연도로 걸러 볼 수 있습니다. 아래에 표시 중인 개수와 출장비 횟수 합계가 나옵니다.
- 날짜가 지난 항목은 패널에는 표시하지 않고 목록에 남습니다.
## 옷차림 기록
외출한 날의 옷차림과 만난 사람을 기록하고, 누구를 만났을 때 무엇을 입었는지 목록으로 볼 수 있습니다. 패널 오른쪽 위의 옷 버튼이나 파일 메뉴의 '옷차림 기록 열기'로 엽니다.
- '추가' 또는 ⌘N으로 오늘 기록을 추가하고, 오른쪽에 옷차림, 만난 사람, 장소나 용건을 입력합니다. 변경 내용은 바로 저장됩니다.
- 여러 명이면 쉼표로 구분합니다. 전에 입력한 사람은 이름 버튼을 눌러 추가할 수 있습니다.
- '사람별'에서는 이름순으로, 최근 날짜부터 표시합니다. 두 명을 만난 날은 각각의 행에 표시합니다. '날짜순'에서는 외출 한 번을 한 행으로 표시합니다.
- 사람, 옷차림, 장소로 검색할 수 있습니다. 이름으로 검색하면 그 사람을 만난 날의 옷차림만 표시합니다.
- iPhone용 DayStrip으로 찍은 옷차림 사진은 같은 Apple 계정의 iCloud Drive로 전달되어 오른쪽에 표시됩니다. 클릭하면 크게 열립니다. 이 창이 열려 있는 동안 동기화합니다.
## 체중 기록
eufy 체중계 Smart Scale P2(T9148), P2 Pro(T9149)로 잰 체중을 자동으로 기록합니다. 패널 오른쪽 위의 체중계 버튼이나 파일 메뉴의 '체중 기록 열기'로 엽니다.
- 자동 기록을 켜고 블루투스 사용을 허용한 뒤 체중계에 올라가세요. eufy Life 로그인은 필요 없습니다.
- DayStrip이 실행 중일 때 Mac 근처에서 잰 체중만 기록합니다. Mac이 잠자는 동안 잰 것은 아래에 날짜와 체중을 입력해 추가할 수 있습니다.
- 이전 기록과 5kg 넘게 차이 나면 다른 사람이나 짐의 무게가 섞이지 않도록 기록하기 전에 확인합니다.
- 목록에는 선택한 기간의 최근 기록 10개를 표시합니다. '모두 표시'를 켜면 나머지도 보거나 삭제할 수 있습니다.
- 그래프의 주황색 선은 추세선입니다. 매일의 오르내림을 고르게 하여 전체 흐름을 보여 주며, 표시 기간의 기록이 3개 이상일 때 나타납니다. '추세선'에서 끌 수 있습니다.
- 블루투스로는 체중만 기록합니다. '로그인…'에서 eufy Life에 로그인하면 체지방률, 근육량, BMI 등을 DayStrip을 시작할 때와 패널이나 체중 기록을 열 때(5분에 한 번까지) 가져오며 과거 기록도 포함합니다.
- eufy Life 기록은 스마트폰 앱을 동기화한 뒤에 도착합니다. 블루투스로 받은 체중과 같은 측정이면 하나로 합칩니다.
- 이 기능은 eufy가 공식적으로 제공하는 방법이 아니므로 예고 없이 사용할 수 없게 되거나 계정이 제한될 수 있습니다. Google이나 Apple 계정으로 가입했다면 먼저 eufy Life에서 비밀번호를 설정하세요.
## 키보드 단축키
Google 캘린더와 같은 키를 사용할 수 있습니다. 포인터가 패널 위에 있고 입력 중이 아닐 때 작동합니다. ?를 누르면 목록이 표시됩니다.
- N 또는 J: 다음 주 / P 또는 K: 이전 주 / T: 오늘로 돌아가기
- G: 날짜로 이동(15, 1/15, 2027/1/15처럼 입력. 연도를 생략하면 오늘과 가장 가까운 연도)
- C: 일정 추가
- E: 포인터 아래 일정 편집 / Delete: 포인터 아래 일정 삭제(확인 메시지가 표시됨)
- ⌘S: 편집 중인 일정 저장
- Z 또는 ⌘Z: 일정 이동 취소(삭제는 되돌릴 수 없음)
- R: 일정과 할 일 다시 읽기 / S: 설정 열기
C, E, Delete는 '이번 주 일정'을 표시할 때만 사용할 수 있습니다. 보기 전환(1~5, D, W, M, X, A)과 검색(/)은 해당 기능이 없어 사용할 수 없습니다.
## 설정과 단축키
패널의 톱니바퀴 버튼이나 위쪽 표시의 오른쪽 클릭으로 설정을 엽니다. 시작 탭에서 로그인 시 실행, 메뉴 막대 아이콘, 패널을 여닫는 단축키를 선택할 수 있습니다.
위쪽 표시는 화면 기록과 스크린샷에 찍히지 않습니다. 화면을 기록하거나 공유하는 동안에는 화면에서도 사라지므로 단축키로 패널을 여세요. 열린 패널과 전체 화면 일정 알림은 찍힙니다. 포함하려면 설정의 '표시'에서 끄세요.
## 권한과 데이터
- 캘린더: 일정을 표시, 추가, 편집, 삭제하는 데 사용합니다. 변경 내용은 해당 계정의 캘린더에 저장되고 동기화됩니다. 회의 링크는 이 Mac에서만 찾습니다.
- 미리 알림: 선택했을 때만 오늘 할 일을 표시, 추가, 완료하는 데 사용합니다.
- 위치: '현재 위치 사용'을 켰을 때만 사용합니다.
- 날씨를 가져오기 위해 약 1km 단위로 반올림한 위도와 경도를 Open-Meteo에 전송합니다. 지명은 Apple 서비스로 찾습니다. 이동 추가에서 ‘계산’을 누르면 장소와 도착 시간을 Apple 지도에 보냅니다. 환승 안내를 열면 역 이름과 날짜, 시간이 Yahoo! Japan에 전송됩니다.
- 날씨 기록: 날짜별 날씨, 기온, 위치를 이 Mac에만 저장합니다.
- 옷차림 기록: 옷차림, 만난 사람, 장소, 사진은 이 Mac에 저장하며, iPhone 버전을 사용하면 본인의 iCloud Drive에도 저장합니다. 설정 내보내기와 동기화에는 포함하지 않습니다.
- 체중 기록: 체중, 체지방률 등과 측정 시각을 이 Mac에만 저장하며 설정 내보내기와 동기화에는 포함하지 않습니다.
- eufy Life: 로그인한 경우에만 이메일 주소와 비밀번호를 eufy Life 서버로 보냅니다. 로그인 정보는 이 Mac의 키체인에만 저장하고 로그아웃하면 삭제합니다.
- 블루투스: 체중 자동 기록을 켰을 때만 체중계의 데이터를 받는 데 사용합니다.
- 날씨 정보: Open-Meteo.com(CC BY 4.0)
## 문제 해결
- 일정이 보이지 않음: 시스템 설정 > 개인정보 보호 및 보안 > 캘린더에서 DayStrip을 '전체 접근'으로 설정하세요.
- 날씨가 보이지 않음: 네트워크 연결을 확인하세요. 5분마다 자동으로 다시 시도합니다.
- 메뉴와 겹침: 메뉴가 많은 앱에서는 일부 메뉴를 가릴 수 있습니다.
- 종료: 위쪽 표시를 오른쪽 클릭하고 'DayStrip 종료'를 선택합니다.
- 삭제: 종료한 뒤 앱을 휴지통에 넣으세요.
""",
}
