# 全アプリのアップデート履歴

最終更新：2026-10-27（日本時間）

日付・バージョン・build番号付きの箇条書きで記録します。今後は機能変更・修正・ビルド更新の都度、該当アプリの先頭へ追記します。

今回の初期整理は、通常版のビルド経路を持つ43アプリが対象です。各アプリの直近12件のGit記録を取り込み、既存READMEの詳しい履歴は保持しています。過去の項目の日付は日本時間に換算したコミット日、版はそのコミットのソースに記載された値です。公開日・公開版を示すものではありません。同じ版の項目が複数ある場合も、番号を推測で変更しません。

作業ツリーの現在版は未コミット変更を含む場合があります。ビルド・配置・公証・公開の確認結果は各リリース記録を参照してください。App Store版の履歴は通常版へ混在させず、今後は区分を明記します。

## DayStrip

- 2027-01-02｜iPhone版 v1.0.0（build 1）｜新規（開発Macで署名なしのビルドのみ）：服装の撮影と記録（全身の枠、3秒・10秒のタイマー）、人ごと・日付順の一覧、前に会ったときの服装の表示、天気と今日の予定。iCloud DriveでMac版と同期。実機・iCloudの同期は未確認。
- 2027-01-02｜v1.48.0（build 56）｜通常版（開発Macでビルド、公証なし）：「服装の記録」をiPhone版とiCloud Driveで同期し、写真を表示。公証・公開は未実施。
- 2027-01-02｜v1.47.0（build 55）｜通常版（開発Macでビルド、公証なし）：「体重の記録」の一覧を新しいものから10件にし（「すべて表示」で残りも表示）、グラフを高く。eufy Lifeからの取り込みを、30分ごとから、パネルを開いたときに変更。公証・公開は未実施。
- 2027-01-02｜v1.46.0（build 54）｜通常版（開発Macでビルド、公証なし）：「体重の記録」のグラフに近似曲線を追加（オフにもできる）。公証・公開は未実施。
- 2027-01-02｜v1.45.0（build 53）｜通常版（開発Macでビルド、公証なし）：「体重の記録」で、eufy Lifeから体脂肪率・筋肉量・BMIなどと過去の記録を自動で取り込めるように（ログインしたときだけ）。公証・公開は未実施。
- 2027-01-02｜v1.44.0（build 52）｜通常版（開発Macでビルド、公証なし）：「体重の記録」を追加。eufyの体重計（Smart Scale P2／P2 Pro）からBluetoothで自動で記録し、グラフと一覧で表示。公証・公開は未実施。
- 2027-01-02｜v1.43.0（build 51）｜通常版（開発Macでビルド、公証なし）：「服装の記録」を追加。外出した日の服装と会った人を記録し、人ごと・日付順で一覧表示、検索できる。公証・公開は未実施。
- 2027-01-02｜v1.42.1（build 50）｜通常版（開発Macでビルド、公証なし）：設定のタブの上にアキを追加。公証・公開は未実施。
- 2027-01-02｜v1.42.0（build 49）｜通常版（開発Macでビルド、公証なし）：2度押しで開閉するキーを shift に変更し、shift・control・option・command から選べるように。Thingsの自動起動を初期値でオンに。設定の「天気」に「天気を記録する」を追加（初期値はオン）。公証・公開は未実施。
- 2027-01-01｜v1.41.0（build 48）｜通常版（開発Macでビルド、公証なし）：セミナー出演予定に、アーカイブURLとフォローアップURLを追加。表では、告知URLと合わせて1つの列にアイコンで表示。公証・公開は未実施。
- 2027-01-01｜v1.40.0（build 47）｜通常版（開発Macでビルド、公証なし）：セミナー出演予定で、開始と終了から本編の時間を、開始と本編から終了時刻を自動計算（空欄のときだけ）。公証・公開は未実施。
- 2027-01-01｜v1.39.0（build 46）｜通常版（開発Macでビルド、公証なし）：セミナー出演予定に、形式（オンライン／リアル）のラジオボタンと列を追加。公証・公開は未実施。
- 2027-01-01｜v1.38.1（build 45）｜通常版（開発Macでビルド、公証なし）：セミナー出演予定の表で、見出し行の地を少し濃く。公証・公開は未実施。
- 2027-01-01｜v1.38.0（build 44）｜通常版（開発Macでビルド、公証なし）：セミナー出演予定を、別ウインドウの一覧（データベース）で管理できるように。開始・終了の時刻、本編の時間、地域、告知URL、出張旅費対象、旅費カウントを記録し、過ぎたものも残す。公証・公開は未実施。
- 2027-01-01｜v1.37.0（build 43）｜通常版（開発Macでビルド、公証なし）：Googleカレンダーと同じキーボードショートカットを追加（J・K・C・E・Delete・G・R・S・Z・⌘S・?）。移動の予定と、タスクと同時に作る予定の保存先を、設定の「カレンダー」で選べるように（初めは自動で、「移動・宿泊」「リマインダー」という名前のカレンダーを使う）。公証・公開は未実施。
- 2027-01-01｜v1.36.0（build 42）｜通常版（開発Macでビルド、公証なし）：日時を指定してThingsに追加するときに、カレンダーにも30分の予定を作れるように（「カレンダーにも入れる」。初期値はオフ、保存先は設定の「表示」）。Thingsで完了すると予定を削除し、予定を削除するとタスクをThingsのゴミ箱に入れる。公証・公開は未実施。
- 2027-01-01｜v1.35.0（build 41）｜通常版（開発Macでビルド、公証なし）：Thingsが起動していなければ、DayStripの起動時とパネルを開いたときに、手前に出さずに起動する設定を追加（設定の「表示」、初期値はオフ、Macごと）。公証・公開は未実施。
- 2027-01-01｜v1.34.0（build 40）｜通常版（開発Macでビルド、公証なし）：Thingsへの追加で、時計のボタンから日付と時刻（リマインダー）を指定できるようにした。ThingsのURLスキームを使うので、Thingsの設定の「詳細」でThings URLを有効にする必要がある（認証トークンは不要）。リマインダーを読み込み元にしているときは対象外。実際のThingsへの追加は未確認。配置・公証・公開は未実施。
- 2026-12-31｜v1.33.0（build 39）｜通常版（開発Macでビルド、公証なし）：閉じているときの表示の背景を透過し、メニューバーになじませる（初期値はオン）。文字は、macOSの外観がライトなら黒、ダークなら白。設定の「表示」で、ライト・ダークのそれぞれを黒い背景に変えられる。鷹野さんの指示で開発Macの /Applications と Latest Builds に配置。公証・公開は未実施。
- 2026-12-30｜v1.32.0（build 38）｜通常版（開発Macでビルド、公証なし）：設定の「黒を重ねる」の不透明度をドラッグしている間、実際の画面に黒を重ねてプレビュー。指を離すと消える。鷹野さんの指示で開発Macの /Applications と Latest Builds に配置。公証・公開は未実施。
- 2026-12-30｜v1.31.0（build 37）｜通常版（開発Macでビルド、公証なし）：［移動を追加…］で「予定の前」「予定のあと」を選べるように。あとは、予定が終わって〓分後に出発し、最寄駅へ着く時刻を計算。列車の予約（Train to 〓〓）は、着く駅から出発。鷹野さんの指示で開発Macの /Applications と Latest Builds に配置。公証・公開は未実施。
- 2026-12-30｜v1.30.0（build 36）｜通常版（開発Macでビルド、公証なし）：エクスプレス予約などの予定から移動を計算できるように。場所が「東京」「名古屋」のように駅名だけのとき、都・市でなく駅として探す。約1か月より先の予定は、近い週の同じ曜日・時刻で計算。鷹野さんの指示で開発Macの /Applications と Latest Builds に配置。公証・公開は未実施。
- 2026-12-30｜v1.29.0（build 35）｜通常版（開発Macでビルド、公証なし）：移動の予定を、カレンダーの色によらず専用の色（初めは青緑）で表示。色は設定の「カレンダー」で変更できる。追加済みの移動の予定にも適用。リマインドの初めの値を「なし」に変更（分を決めた予定だけに知らせる。設定で1〜120分前にすると、すべての予定に知らせる）。鷹野さんの指示で開発Macの /Applications と Latest Builds に配置。公証・公開は未実施。
- 2026-12-30｜v1.28.0（build 34）｜通常版（開発Macでビルド、公証なし）：移動の予定を追加したあとのボタンを［閉じる］（保存しない）と［保存して閉じる］の2つに。どちらも編集欄ごと閉じる。所要時間が、表示の時刻の差より1分多く出ることがあった点を修正。鷹野さんの指示で開発Macの /Applications と Latest Builds に配置。公証・公開は未実施。
- 2026-12-30｜v1.27.0（build 33）｜通常版（開発Macでビルド、公証なし）：設定の「カレンダー」に最寄駅を追加。［移動を追加…］の出発する駅に最初から入り、別の駅に書き換えたあともボタンで戻せる。Macの言語が英語のとき、日本語で入力した駅が見つからない不具合を修正。鷹野さんの指示で開発Macの /Applications と Latest Builds に配置。公証・公開は未実施。
- 2026-12-30｜v1.26.0（build 32）｜通常版（開発Macの検証用ビルドのみ）：予定の編集欄に［移動を追加…］。出発する駅・行き先・何分前に着くかから、Appleの「マップ」で出発時刻を計算し、移動の予定として追加。経路はYahoo!乗換案内を到着時刻つきで開く。公証・配置・公開は未実施。
- 2026-12-30｜v1.25.0（build 31）｜通常版（開発Macでビルド、公証なし）：予定ごとのリマインドを、ポップアップメニューでなく数字（1〜120分前）で入力するように。［設定どおり］［なし］はボタンで選ぶ。鷹野さんの指示で開発Macの /Applications と Latest Builds に配置。公証・公開は未実施。
- 2026-12-30｜v1.24.0（build 30）｜通常版（開発Macでビルド、公証なし）：予定の追加・編集欄の「リマインド」の右に、リマインドが出る時刻を表示（前の日になるときは日付も）。鷹野さんの指示で開発Macの /Applications と Latest Builds に配置。公証・公開は未実施。
- 2026-12-30｜v1.23.0（build 29）｜通常版（開発Macでビルド、公証なし）：閉じているときの表示に日付が出ている間、メニューバーの標準の時計から日付と曜日を隠すように。ほかの表示に切り替えたときと終了時に元の設定へ戻す。設定の「表示」でオフにできる（初期値オン）。鷹野さんの指示で開発Macの /Applications と Latest Builds に配置。公証・公開は未実施。
- 2026-12-30｜v1.22.0（build 28）｜通常版（開発Macでビルド、公証なし）：パネルの上にカーソルがあるとき、Tキーで今日に戻れるように（N＝翌週、P＝前の週に追加）。鷹野さんの指示で開発Macの /Applications と Latest Builds に配置。公証・公開は未実施。
- 2026-12-30｜v1.21.1（build 27）｜通常版（開発Macでビルド、公証なし）：録画・スクリーンショットに含めない設定の対象を、閉じているときの表示だけに。予定のリマインドの全画面表示は、いつも写り、録画・画面共有の間も表示。1.21.0 の変更を含む。鷹野さんの指示で開発Macの /Applications と Latest Builds に配置。公証・公開は未実施。
- 2026-12-30｜v1.21.0（build 26）｜通常版（開発Macでビルド、公証なし）：閉じているときの表示をoption＋クリックで切り替え（気温と日付／最高・最低気温つき／次の予定までの時間）。次の予定の時刻と件名は設定で選択。パネルを開いている間、上の段の中央に日付・曜日・時刻（西暦入り）を表示。ほかのアプリがキーを受け取っているときも、リマインドの全画面表示をEscで閉じられるように。［表示を試す］の画面をスクリーンショットに写せるように。鷹野さんの指示で開発Macの /Applications と Latest Builds に配置。公証・公開は未実施。
- 2026-12-30｜v1.20.0（build 25）｜通常版（開発Macでビルド、公証なし）：リマインドの「何分前」を予定ごとに選べるように（予定の追加・編集欄の「リマインド」。設定どおり・なし・1〜120分前）。編集できない予定でも選べ、繰り返しの予定はすべての回に使う。このMacだけに保存し、カレンダーには書き込まない。鷹野さんの指示で開発Macの /Applications と Latest Builds に配置。公証・公開は未実施。
- 2026-12-30｜v1.19.0（build 24）｜通常版（開発Macでビルド、公証なし）：予定のリマインドを追加（初期値オフ）。設定の「カレンダー」でオンにすると、予定の1〜120分前（初期値5分）に、件名・時刻・場所を画面全体へ表示。Escか［閉じる］で消え、オンライン会議のある予定はそのまま参加できる。録画・画面共有の間は、上端の表示を写さない設定がオンなら出さない。鷹野さんの指示で開発Macの /Applications と Latest Builds に配置。公証・公開は未実施。
- 2026-12-30｜v1.18.0（build 23）｜通常版（開発Macでビルド、公証なし）：下の段の「今日のタスク」「インボックス」「セミナー出演予定」の幅を2:2:3に変更し、間の線のドラッグで幅を変えられるように（幅は保存、ダブルクリックで元に戻す）。閉じているときの気温に、今日の最高・最低気温を「8°（9-4）」のように表示。⌘, などで設定・ヘルプを開いた直後に、パネルが手前に出る不具合を修正。ピンで開いたままのとき、設定・ヘルプがパネルの後ろに隠れる不具合を修正。鷹野さんの指示で開発Macの /Applications と Latest Builds に配置。公証・公開は未実施。
- 2026-12-30｜v1.17.1（build 22）｜通常版（開発Macでビルド、公証なし）：閉じているときの上端の表示で、次の予定を出さない設定（初期値）のときは、時刻も出さず日付を表示するように。設定の名前を「閉じているときに、次の予定の時刻と件名を表示」に変更。1.17.0 の変更を含む。鷹野さんの指示で開発Macの /Applications と Latest Builds に配置。公証・公開は未実施。
- 2026-12-30｜v1.17.0（build 21）｜通常版（開発Macの検証用ビルドのみ）：「今週の予定」の時間帯（1日の開始・終了時刻、0〜24時）と週の始まりの曜日を設定で選べるように。「今日のタスク」を10件で切らずにすべて並べ、多いときはスクロール。Things のときは右に「インボックス」を表示（追加・完了もできる。設定でオフにできる）。この版は配置せず、変更は1.17.1に含めて配置。
- 2026-12-30｜v1.16.0（build 20）｜通常版（開発Macでビルド、公証なし）：予定の色をカレンダーごとに選べるように（設定の「カレンダー」。元の色に戻せる。カレンダーAppの色は変えない）。パネルを開いているときの ⌘, を、入力の種類によらず受け付けるようにし、設定ウインドウがほかのアプリの後ろに隠れないように変更。カレンダーのアクセスの説明を、予定の削除に対応した内容に修正。鷹野さんの指示で開発Macの /Applications と Latest Builds に配置。公証・公開は未実施。
- 2026-12-30｜v1.15.0（build 19）｜通常版（開発Macでビルド、公証なし）：controlキーの2度押しでパネルを開閉できるように（設定でオフにできる。ほかのキーとの組み合わせでは反応せず、入力中は閉じない）。1.13.0〜1.14.0 の変更を含む。鷹野さんの指示で開発Macの /Applications と Latest Builds に配置。公証・公開は未実施。
- 2026-12-30｜v1.14.0（build 18）｜通常版（開発Macの検証用ビルドのみ）：2026-12-30 からの天気を日付ごとに記録し、「今週の予定」の過ぎた日にその日の実際の天気を表示（前の週も）。1.13.0・1.13.1 の変更を含む。この版は配置せず、変更は1.15.0に含めて配置。
- 2026-12-30｜v1.13.1（build 17）｜通常版（開発Macの検証用ビルドのみ）：月のカレンダーの、予定がある日の点を非表示に。1.13.0 の変更を含む。この版は配置せず、変更は1.15.0に含めて配置。
- 2026-12-30｜v1.13.0（build 16）｜通常版（開発Macの検証用ビルドのみ）：今日のタスクを○で完了にできるように（Things・リマインダー。閉じるまで一覧に残り、もう一度押すと戻る）。「今週の予定」の予定をドラッグで移動、下端のドラッグで長さを変更（15分刻み、［取り消す］か⌘Zで戻す。参加者のいる予定は編集欄で確かめてから保存）。今日を含む週の見出しに天気の印を追加。オンライン会議のリンクがある予定に［参加］を追加。編集欄に［削除…］を追加（確認あり、繰り返しはその回だけ）。ノッチのある画面で、次の予定の件名を表示すると一部がノッチに隠れる不具合を修正。この版は配置せず、変更は1.15.0に含めて配置。
- 2026-12-30｜v1.12.0（build 15）｜通常版（開発Macでビルド、公証なし）：「今週の予定」の予定をダブルクリックして、アプリ内で件名・日付・時刻・カレンダーを編集できるように（クリックだけでは何もしない。繰り返しはその回だけ。書き込めない予定・ほかの方が主催の予定は表示だけ。削除はしない）。鷹野さんの指示で開発Macの /Applications と Latest Builds に配置。公証・公開は未実施。
- 2026-12-30｜v1.11.0（build 14）｜通常版（開発Macの検証用ビルドのみ）：開いたパネルの外観をダーク・ライト・システムに合わせる から選べるように（閉じているときの表示はいつも黒）。画面の高さいっぱいで開く設定を追加。週の表の下にも高さを変えるハンドルを追加。⌘B・⌘D・⌘T で、パネル以外の画面の「ぼかす／黒を重ねる／そのまま」を切り替え。ダークの欄を少し明るくし、パネルと欄に枠を追加。この版は配置せず、変更は1.12.0に含めて配置。
- 2026-12-30｜v1.10.0（build 13）｜通常版（開発Macでビルド、公証なし）：パネルの下端のドラッグで「今週の予定」の高さ（1時間の幅）を変えられるように（高さは保存、ダブルクリックで元に戻す）。週の見出しを「日付・曜日」の順に変更。鷹野さんの指示で開発Macの /Applications と Latest Builds に配置。公証・公開は未実施。
- 2026-12-30｜v1.9.0（build 12）｜通常版（開発Macでビルド、公証なし）：「今日のタスク」の読み込み元を、Things・標準のリマインダー・表示しない から選べるように（リマインダーは今日が期限のものと過ぎたものを表示、追加先のリストを設定で選択）。鷹野さんの指示で開発Macの /Applications と Latest Builds に配置。公証・公開は未実施。
- 2026-12-30｜v1.8.0（build 11）｜通常版（開発Macでビルド、公証なし）：パネルを開いている間、パネル以外の画面をぼかすか、黒（K100）を重ねるように（設定の「表示」で「ぼかす／黒を重ねる／そのまま」を切り替え、黒の不透明度は0〜100%、初期値30%。ピンで開いたままのときは、そのまま表示）。鷹野さんの指示で開発Macの /Applications と Latest Builds に配置。公証・公開は未実施。
- 2026-12-30｜v1.7.0（build 10）｜通常版（開発Macでビルド、公証なし）：Things の「今日」にタスクを追加できるように（［＋］から件名を入力、Return で続けて追加）。鷹野さんの指示で開発Macの /Applications と Latest Builds に配置。公証・公開は未実施。
- 2026-12-30｜v1.6.0（build 9）｜通常版（開発Macでビルド、公証なし）：今週の予定から予定を追加できるように（空いている時間のクリック・ドラッグ、または［＋］。保存先のアカウントとカレンダーを選び、次回は前回の保存先を選んだ状態で開く）。鷹野さんの指示で開発Macの /Applications と Latest Builds に配置。公証・公開は未実施。
- 2026-12-30｜v1.5.2（build 8）｜通常版（開発Macでビルド、公証なし）：アプリを開いた直後に N・P・Esc キーが効かない不具合を修正。鷹野さんの指示で開発Macの /Applications と Latest Builds に配置。公証・公開は未実施。
- 2026-12-30｜v1.5.1（build 7）｜通常版（開発Macでビルド、公証なし）：ScreenFlow の録画に上端の表示が写る不具合を修正（録画・画面共有の間は、上端の表示を画面からも消す）。鷹野さんの指示で開発Macの /Applications と Latest Builds に配置。公証・公開は未実施。
- 2026-12-30｜v1.5.0（build 6）｜通常版（開発Macの検証用ビルドのみ）：Nキーで翌週、Pキーで前の週に切り替え（カーソルがパネルの上にある間だけキーを受け取る）。「マイルストーン」の表示名を「セミナー出演予定（カウントダウン）」に変更。上端の表示を録画・スクリーンショットに写さない設定を追加（既定はオン、開いたパネルは写る）。Escでパネルが閉じない不具合を修正。鷹野さんの指示で開発Macの /Applications に配置（公証なし）。公証・Latest Builds への配置・公開は未実施。
- 2026-12-30｜v1.4.0（build 5）｜通常版（開発Macの検証用ビルドのみ）：下の段の右半分にマイルストーン（あと何日・日付・タイトル）を追加し、Things の今日のタスクを左半分に。設定で追加・変更・削除、設定の共有の対象。公証・配置・公開は未実施。
- 2026-12-30｜v1.3.0（build 4）｜通常版（開発Macの検証用ビルドのみ）：今週の予定を、横に7日・縦に8:00〜23:00の表で追加（スクロールなし。範囲の外の予定は日付の下に時刻つきで表示。重なる予定は横に並べ、日をまたぐ予定は日ごとに分ける。設定でオフにできる）。Things の今日のタスクは最大10件の表示に変更。公証・配置・公開は未実施。
- 2026-12-30｜v1.2.0（build 3）｜通常版（開発Macの検証用ビルドのみ）：Things の「今日」のタスクをパネルの下の段に表示（読み取りだけ、クリックで Things を開く、設定でオフにできる）。公証・配置・公開は未実施。
- 2026-12-30｜v1.1.0（build 2）｜通常版（開発Macの検証用ビルドのみ）：天気の欄に、今日から7日間の天気（降水確率・最高・最低気温）を追加。日付が変わったら天気を取り直す。公証・配置・公開は未実施。
- 2026-12-30｜v1.0.0（build 1）｜通常版・新規（開発Macの検証用ビルドのみ）：画面上端の中央に天気と次の予定の時刻を表示し、カーソルを合わせるかクリックで、天気・カレンダー・今日の予定のパネルを開く。月の移動、日付ごとの予定、固定表示、表示するカレンダーの選択、天気の場所の変更（地名・現在地）。日英中韓の画面とヘルプ、共通の設定。公証・配置・公開は未実施。

## VectorFX

- 2026-11-01｜v1.3.0（build 5）｜通常版：項目ごとのカラー（Finderのタグの7色、パレットと一覧に表示）。文字入力中（文字ツール・ダイアログボックス表示中）は修飾キーなしのホットキーを実行しない（イベントタップ、アクセシビリティ）。主画面の右に「しくみ」（手順と送るExtendScript）。ダイアログボックスが開く項目の名前に「…」。オープンパスは［変形］と［パスファインダー：アウトライン］をXMLで付け、変形→アウトラインの順・塗りのないアートワークを残す。「オープンパスにする」を［その他］へ。8項目を削除（変形：つぶして線にする、変形：テキストを線にする、リセット黒／白、テキストの塗り黒／白＋アウトライン、新規塗り・線を追加）、49項目。開発用検証ビルド。Illustratorでの実行・公証・配置・公開は未実施。
- 2026-11-01｜v1.1.0（build 2）｜通常版：KM「Ai-アピアランス」の抜けていたマクロ24本を追加（パスファインダー5種、楕円形・角丸長方形、3D 3種、ランダム・ひねり、旋回、ラスタライズ、塗り・線の追加、項目を複製、リセット白・黒、テキストの塗り白・黒＋アウトライン、グラフィックスタイルを適用（最後）、アピアランスを分割（グループ解除）、オープンパスにする、変形：つぶして線にする）。KM内のアクションを同梱、保存済みキーに新項目の既定キーを追加。開発用検証ビルド。Illustratorでの実行・公証・配置・公開は未実施。
- 2026-11-01｜v1.0.0（build 1）｜通常版：新規。Keyboard Maestroの「Ai-アピアランス」パレット（オンの33項目・ホットキー17）を移植。Illustrator前面時だけのパレット（⌃A）、パレット表示中だけ有効な項目ホットキー、値を指定して適用する効果（Option＋クリックでダイアログボックス）、一時アクション、スクリプトファイルの場所変更、4言語ヘルプ。開発用検証ビルド。Illustratorでの実行・公証・配置・公開は未実施。

## 目次

- [BreaklineTrimmer](#breaklinetrimmer)
- [BrowserSwitcher](#browserswitcher)
- [BundleIDInspector](#bundleidinspector)
- [CCAutoUpdateOff](#ccautoupdateoff)
- [CarmaChameleon](#carmachameleon)
- [ClipTidy](#cliptidy)
- [CommandDee](#commanddee)
- [ControlMate](#controlmate)
- [DocklessLauncher](#docklesslauncher)
- [EventDocMaker](#eventdocmaker)
- [ExtensionLinker](#extensionlinker)
- [FavoriteFolders](#favoritefolders)（旧 FavoritesTidy）
- [FileCaravan](#filecaravan)
- [FileSorter](#filesorter)
- [FnNumpad](#fnnumpad)
- [FolderHopper](#folderhopper)
- [HotkeyHound](#hotkeyhound)
- [IdBackgroundOff](#idbackgroundoff)
- [IncrementPaste](#incrementpaste)
- [KageTrimmer](#kagetrimmer)
- [KakkoReplace](#kakkoreplace)
- [KeynoteMaestro](#keynotemaestro)
- [KeynoteSweeper](#keynotesweeper)
- [LinkMaker](#linkmaker)
- [ListMatch](#listmatch)
- [MarkdownKitchen](#markdownkitchen)
- [MenuShot](#menushot)
- [MightyEdit](#mightyedit)
- [NotMyType](#notmytype)
- [NotMyType Lite](#notmytype-lite)
- [PDF2Keynote](#pdf2keynote)
- [PasteInARow](#pasteinarow)
- [PasteMatchStyle](#pastematchstyle)
- [PrefsPreset](#prefspreset)
- [ProjectFolder](#projectfolder)
- [ScreenTake](#screentake)
- [SettingsCourier](#settingscourier)
- [SettingsHop](#settingshop)
- [ShotSorter](#shotsorter)
- [SiteMirror](#sitemirror)
- [SpreadsheetHelper](#spreadsheethelper)
- [VectorKeys](#vectorkeys)
- [VectorMaestro](#vectormaestro)
- [VectorMate](#vectormate)
- [YohakuTrimmer](#yohakutrimmer)
- [note2markdown](#note2markdown)

## BreaklineTrimmer

- 2026-10-27｜v1.4.0（build 15）｜通常配布版：既存のローカル変更と共通部品を統合して再ビルド。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v1.4.0（build 12）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-25｜v1.4.0（build 12）｜Record Dock menu release build numbers and verified distribution history（ソース変更記録：`ccff0cc6`）
- 2026-10-25｜v1.4.0（build 11）｜Keep application menus available while Dock-hidden apps have regular windows（ソース変更記録：`41725ff4`）
- 2026-10-24｜v1.4.0（build 11）｜Unify manual and login startup window behavior（ソース変更記録：`f8d68894`）
- 2026-10-23｜v1.4.0（build 11）｜Document GitHub links and note article update history（ソース変更記録：`d7ee4568`）
- 2026-10-23｜v1.4.0（build 11）｜Set dedicated note article for BreaklineTrimmer（ソース変更記録：`a6bd17f4`）
- 2026-10-23｜v1.4.0（build 11）｜Publish current app sources and GitHub links in About（ソース変更記録：`857ef286`）
- 2026-10-20｜v1.4.0（build 10）｜全アプリ：設定［起動・常駐］に「Dockとアプリケーションスイッチャーに表示しない」を追加（ソース変更記録：`454ed18d`）
- 2026-10-19｜v1.3.2（build 9）｜BreaklineTrimmer 1.3.2（build 9）：リポジトリに追加（ソース変更記録：`2dcbc4ed`）

既存の詳細：[README](BreaklineTrimmer/README.md)。

## BrowserSwitcher

- 2026-10-27｜v1.7.0（build 64）｜通常配布版：共通ホットキー欄をクリックして記録開始する方式へ反映し、［変更…］ボタンを廃止。既存のローカル変更も統合。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v1.7.0（build 61）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-25｜v1.7.0（build 61）｜Record Dock menu release build numbers and verified distribution history（ソース変更記録：`ccff0cc6`）
- 2026-10-25｜v1.7.0（build 60）｜Keep application menus available while Dock-hidden apps have regular windows（ソース変更記録：`41725ff4`）
- 2026-10-24｜v1.7.0（build 60）｜Build all apps with Developer ID signing and record verification（ソース変更記録：`aa6e829d`）
- 2026-10-24｜v1.7.0（build 60）｜Unify manual and login startup window behavior（ソース変更記録：`f8d68894`）
- 2026-10-23｜v1.7.0（build 60）｜Standardize accessibility settings assistance and prepare approved releases（ソース変更記録：`f042d344`）
- 2026-10-23｜v1.7.0（build 59）｜Publish individual app repository index and route About links（ソース変更記録：`b21db6b8`）
- 2026-10-23｜v1.7.0（build 59）｜Publish current app sources and GitHub links in About（ソース変更記録：`857ef286`）
- 2026-10-20｜v1.7.0（build 58）｜全アプリ：設定［起動・常駐］に「Dockとアプリケーションスイッチャーに表示しない」を追加（ソース変更記録：`454ed18d`）
- 2026-10-20｜v1.6.37（build 57）｜BrowserSwitcher 1.6.37（build 57）：バージョン表示と ⌘Tab・Dock の表示条件（ソース変更記録：`269096d1`）
- 2026-10-17｜v1.6.35（build 55）｜各アプリの更新：設定の共有・ホットキー記録欄・対象外アプリなどを共通部品に（2026-10-16〜17）（ソース変更記録：`d490fb01`）
- 2026-10-13｜v1.6.31（build 51）｜記事のあるアプリのソースを公開・更新（ソース変更記録：`3c636ba5`）
- 2026-10-12｜v1.6.30（build 50）｜PodiumAssist 3.2.19〜3.2.21: PodiumFlightから改名、メインウインドウをプリセット・個別操作・タイマーのタブに（ソース変更記録：`37b8594b`）

既存の詳細：[README](BrowserSwitcher/README.md)。

## BundleIDInspector

- 2026-10-27｜v1.1.0（build 16）｜通常配布版：既存のローカル変更と共通部品を統合して再ビルド。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v1.1.0（build 14）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-25｜v1.1.0（build 14）｜Record Dock menu release build numbers and verified distribution history（ソース変更記録：`ccff0cc6`）
- 2026-10-25｜v1.1.0（build 13）｜Keep application menus available while Dock-hidden apps have regular windows（ソース変更記録：`41725ff4`）
- 2026-10-24｜v1.1.0（build 13）｜Build all apps with Developer ID signing and record verification（ソース変更記録：`aa6e829d`）
- 2026-10-24｜v1.1.0（build 13）｜Unify manual and login startup window behavior（ソース変更記録：`f8d68894`）
- 2026-10-23｜v1.1.0（build 13）｜Publish individual app repository index and route About links（ソース変更記録：`b21db6b8`）
- 2026-10-23｜v1.1.0（build 13）｜Publish current app sources and GitHub links in About（ソース変更記録：`857ef286`）
- 2026-10-20｜v1.1.0（build 13）｜全アプリ：設定［起動・常駐］に「Dockとアプリケーションスイッチャーに表示しない」を追加（ソース変更記録：`454ed18d`）
- 2026-10-20｜v1.0.11（build 12）｜BundleIDInspector 1.0.11（build 12）：メインウインドウにバージョンを表示（ソース変更記録：`f1da4f5c`）
- 2026-10-17｜v1.0.10（build 11）｜各アプリの更新：設定の共有・ホットキー記録欄・対象外アプリなどを共通部品に（2026-10-16〜17）（ソース変更記録：`d490fb01`）
- 2026-10-12｜v1.0.10（build 11）｜PodiumAssist 3.2.19〜3.2.21: PodiumFlightから改名、メインウインドウをプリセット・個別操作・タイマーのタブに（ソース変更記録：`37b8594b`）
- 2026-10-10｜v1.0.10（build 11）｜BundleIDInspector: アイコンを作り直し、Sandbox 版の動作確認記録とnote掲載画像を追加（ソース変更記録：`60ecf359`）
- 2026-10-10｜v1.0.10（build 11）｜11アプリ: 「情報」タブの解説記事をアプリ専用の note 記事に（ソース変更記録：`ff0cebcd`）

既存の詳細：[README](BundleIDInspector/README.md)。

## CCAutoUpdateOff

- 2026-10-27｜v1.4.0（build 20）｜通常配布版：既存のローカル変更と共通部品を統合して再ビルド。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v1.4.0（build 18）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-25｜v1.4.0（build 18）｜Record Dock menu release build numbers and verified distribution history（ソース変更記録：`ccff0cc6`）
- 2026-10-25｜v1.4.0（build 17）｜Keep application menus available while Dock-hidden apps have regular windows（ソース変更記録：`41725ff4`）
- 2026-10-24｜v1.4.0（build 17）｜Build all apps with Developer ID signing and record verification（ソース変更記録：`aa6e829d`）
- 2026-10-24｜v1.4.0（build 17）｜Unify manual and login startup window behavior（ソース変更記録：`f8d68894`）
- 2026-10-24｜v1.4.0（build 17）｜Unify notification settings and establish baseline B32（ソース変更記録：`fcb72ea8`）
- 2026-10-23｜v1.4.0（build 16）｜Publish current app sources and GitHub links in About（ソース変更記録：`857ef286`）
- 2026-10-20｜v1.4.0（build 15）｜全アプリ：設定［起動・常駐］に「Dockとアプリケーションスイッチャーに表示しない」を追加（ソース変更記録：`454ed18d`）
- 2026-10-20｜v1.3.3（build 14）｜CCAutoUpdateOff 1.3.3（build 14）：メインウインドウにバージョンを表示（ソース変更記録：`c7a90048`）
- 2026-10-19｜v1.3.2（build 13）｜各アプリ：メインウインドウの［ヘルプ］ボタンを削除（ソース変更記録：`84f443ff`）
- 2026-10-17｜v1.3.2（build 13）｜各アプリの更新：設定の共有・ホットキー記録欄・対象外アプリなどを共通部品に（2026-10-16〜17）（ソース変更記録：`d490fb01`）
- 2026-10-15｜v1.3.0（build 11）｜各アプリの更新と一覧の整理（2026-10-14〜15）（ソース変更記録：`920a63be`）
- 2026-10-14｜v1.2.7（build 10）｜CCAutoUpdateOff 1.2.7: 値のないアプリの扱いをCreative Cloudの画面に合わせる（ソース変更記録：`4666f58f`）

既存の詳細：[README](CCAutoUpdateOff/README.md)。

## CarmaChameleon

- 2026-10-27｜v0.15.0（build 51）｜通常配布版：既存のローカル変更と共通部品を統合して再ビルド。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v0.15.0（build 49）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-25｜v0.15.0（build 49）｜Record Dock menu release build numbers and verified distribution history（ソース変更記録：`ccff0cc6`）
- 2026-10-25｜v0.15.0（build 48）｜Keep application menus available while Dock-hidden apps have regular windows（ソース変更記録：`41725ff4`）
- 2026-10-24｜v0.15.0（build 48）｜Build all apps with Developer ID signing and record verification（ソース変更記録：`aa6e829d`）
- 2026-10-24｜v0.15.0（build 48）｜Unify manual and login startup window behavior（ソース変更記録：`f8d68894`）
- 2026-10-23｜v0.15.0（build 48）｜Publish current app sources and GitHub links in About（ソース変更記録：`857ef286`）
- 2026-10-20｜v0.15.0（build 47）｜全アプリ：設定［起動・常駐］に「Dockとアプリケーションスイッチャーに表示しない」を追加（ソース変更記録：`454ed18d`）
- 2026-10-20｜v0.14.3（build 46）｜開発先の移行：配布先を distribution_paths.py に一元化（ソース変更記録：`e6304d5e`）
- 2026-10-20｜v0.14.3（build 46）｜CarmaChameleon 0.14.3（build 46）：App Store版のフォルダアクセス・同梱エンジンの文言（ソース変更記録：`a48bb2a5`）
- 2026-10-17｜v0.14.2（build 45）｜各アプリの更新：設定の共有・ホットキー記録欄・対象外アプリなどを共通部品に（2026-10-16〜17）（ソース変更記録：`d490fb01`）
- 2026-10-14｜v0.14.0（build 43）｜CarmaChameleon: App Store構成（Sandbox・Typst同梱）と設定の同期（ソース変更記録：`ee008e50`）
- 2026-10-12｜v0.14.0（build 43）｜CarmaChameleon 0.12.0〜0.14.0: PDF→テキストを pdftotext で、ラスター画像に「余白を削除」「影」（ソース変更記録：`172af573`）
- 2026-10-12｜v0.11.4（build 40）｜PodiumAssist 3.2.19〜3.2.21: PodiumFlightから改名、メインウインドウをプリセット・個別操作・タイマーのタブに（ソース変更記録：`37b8594b`）

既存の詳細：[README](CarmaChameleon/README.md)。

## ClipTidy

- 2026-10-27｜v1.0.1（build 3）｜通常配布版：共通ホットキー欄をクリックして記録開始する方式へ反映し、［変更…］ボタンを廃止。既存のローカル変更も統合。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v1.0.1（build 3）｜設定「情報」の解説記事（note）リンクを公開済み個別記事へ更新。

- 2026-10-26｜v1.0.0（build 2）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-26｜v1.0.0（build 2）｜ClipTidy・ShotSorter・FileSorter：リリース工程2の実機確認を記録（ソース変更記録：`e8abf214`）
- 2026-10-26｜v1.0.0（build 2）｜ClipTidy 1.0.0（build 2）：コピーした文字をルールで自動で書き換える新規アプリ（ソース変更記録：`4e7fce0c`）

既存の詳細：[README](ClipTidy/README.md)。

## CommandDee

- 2026-10-27｜v1.9.0（build 60）｜通常配布版：共通ホットキー欄をクリックして記録開始する方式へ反映し、［変更…］ボタンを廃止。既存のローカル変更も統合。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v1.9.0（build 58）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-25｜v1.9.0（build 58）｜Record Dock menu release build numbers and verified distribution history（ソース変更記録：`ccff0cc6`）
- 2026-10-25｜v1.9.0（build 57）｜Keep application menus available while Dock-hidden apps have regular windows（ソース変更記録：`41725ff4`）
- 2026-10-24｜v1.9.0（build 57）｜Build all apps with Developer ID signing and record verification（ソース変更記録：`aa6e829d`）
- 2026-10-24｜v1.9.0（build 57）｜Unify manual and login startup window behavior（ソース変更記録：`f8d68894`）
- 2026-10-23｜v1.9.0（build 57）｜Standardize accessibility settings assistance and prepare approved releases（ソース変更記録：`f042d344`）
- 2026-10-23｜v1.9.0（build 56）｜Publish individual app repository index and route About links（ソース変更記録：`b21db6b8`）
- 2026-10-23｜v1.9.0（build 56）｜Publish current app sources and GitHub links in About（ソース変更記録：`857ef286`）
- 2026-10-20｜v1.9.0（build 55）｜全アプリ：設定［起動・常駐］に「Dockとアプリケーションスイッチャーに表示しない」を追加（ソース変更記録：`454ed18d`）
- 2026-10-20｜v1.8.27（build 54）｜CommandDee 1.8.27（build 54）：メインウインドウにバージョンを表示（ソース変更記録：`d1a058dd`）
- 2026-10-17｜v1.8.26（build 53）｜各アプリの更新：設定の共有・ホットキー記録欄・対象外アプリなどを共通部品に（2026-10-16〜17）（ソース変更記録：`d490fb01`）
- 2026-10-13｜v1.8.23（build 50）｜記事のあるアプリのソースを公開・更新（ソース変更記録：`3c636ba5`）
- 2026-10-12｜v1.8.22（build 49）｜PodiumAssist 3.2.19〜3.2.21: PodiumFlightから改名、メインウインドウをプリセット・個別操作・タイマーのタブに（ソース変更記録：`37b8594b`）

既存の詳細：[README](CommandDee/README.md)。

## ControlMate

- 2026-10-27｜v1.3.2（build 6）｜通常配布版：共通ホットキー欄をクリックして記録開始する方式へ反映し、［変更…］ボタンを廃止。既存のローカル変更も統合。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v1.3.1（build 5）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-26｜v1.3.1（build 5）｜ControlMate 1.3.1: pass browser Control-I and Control-K to Spreadsheet Helper（ソース変更記録：`df13440a`）
- 2026-10-26｜v1.3.0（build 4）｜ControlMate 1.3.0（build 4）：InDesign 対応、コピー系のキーを Z に（ソース変更記録：`4865bbaf`）
- 2026-10-26｜v1.2.0（build 3）｜ControlMate 1.2.0（build 3）：⌃⌥⌘X 文章の末尾まで選択してコピー、⌃Z を削除（ソース変更記録：`ddf1e42b`）
- 2026-10-26｜v1.1.0（build 2）｜ControlMate 1.1.0（build 2）を追加、FnNumpad 1.1.0（build 8）（ソース変更記録：`76e0f52b`）

既存の詳細：[README](ControlMate/README.md)。

## DocklessLauncher

- 2026-10-27｜v1.11.0（build 30）｜通常配布版：既存のローカル変更と共通部品を統合して再ビルド。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v1.11.0（build 28）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-25｜v1.11.0（build 28）｜Record Dock menu release build numbers and verified distribution history（ソース変更記録：`ccff0cc6`）
- 2026-10-25｜v1.11.0（build 27）｜Keep application menus available while Dock-hidden apps have regular windows（ソース変更記録：`41725ff4`）
- 2026-10-24｜v1.11.0（build 27）｜Build all apps with Developer ID signing and record verification（ソース変更記録：`aa6e829d`）
- 2026-10-24｜v1.11.0（build 27）｜Unify manual and login startup window behavior（ソース変更記録：`f8d68894`）
- 2026-10-23｜v1.11.0（build 27）｜Standardize accessibility settings assistance and prepare approved releases（ソース変更記録：`f042d344`）
- 2026-10-23｜v1.11.0（build 26）｜Publish individual app repository index and route About links（ソース変更記録：`b21db6b8`）
- 2026-10-23｜v1.11.0（build 26）｜Publish current app sources and GitHub links in About（ソース変更記録：`857ef286`）
- 2026-10-21｜v1.11.0（build 25）｜配布一覧と共通移行ルール・各アプリのアイコンを更新（ソース変更記録：`96e94012`）
- 2026-10-20｜v1.11.0（build 25）｜全アプリ：設定［起動・常駐］に「Dockとアプリケーションスイッチャーに表示しない」を追加（ソース変更記録：`454ed18d`）
- 2026-10-20｜v1.10.4（build 24）｜DocklessLauncher 1.10.4（build 24）：キーのダブルクリックで起動・バージョン表示（ソース変更記録：`ae2d5760`）
- 2026-10-19｜v1.10.2（build 22）｜各アプリ：メインウインドウの［ヘルプ］ボタンを削除（ソース変更記録：`84f443ff`）
- 2026-10-17｜v1.10.2（build 22）｜各アプリの更新：設定の共有・ホットキー記録欄・対象外アプリなどを共通部品に（2026-10-16〜17）（ソース変更記録：`d490fb01`）

既存の詳細：[README](DocklessLauncher/README.md)。

## EventDocMaker

- 2026-10-27｜v1.1.0（build 2）｜通常配布版：共通ホットキー欄をクリックして記録開始する方式へ反映し、［変更…］ボタンを廃止。既存のローカル変更も統合。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v1.1.0（build 2）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-26｜v1.1.0（build 2）｜EventDocMaker 1.1.0（build 2）：イベント管理とExcelからの取り込み（ソース変更記録：`417d17c1`）
- 2026-10-26｜v1.0.0（build 1）｜EventDocMaker 1.0.0（build 1）：イベントの表からテンプレートの文書をまとめて書き出す新規アプリ（ソース変更記録：`f40b35cb`）

既存の詳細：[README](EventDocMaker/README.md)。

## ExtensionLinker

- 2026-10-27｜v0.3.3（build 56）｜通常配布版：既存のローカル変更と共通部品を統合して再ビルド。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v0.3.3（build 54）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-25｜v0.3.3（build 54）｜docs: organize workspace navigation and development entry points（ソース変更記録：`12314874`）
- 2026-10-25｜v0.3.3（build 54）｜Record Dock menu release build numbers and verified distribution history（ソース変更記録：`ccff0cc6`）
- 2026-10-25｜v0.3.3（build 53）｜Keep application menus available while Dock-hidden apps have regular windows（ソース変更記録：`41725ff4`）
- 2026-10-24｜v0.3.3（build 53）｜Build all apps with Developer ID signing and record verification（ソース変更記録：`aa6e829d`）
- 2026-10-24｜v0.3.3（build 53）｜Unify manual and login startup window behavior（ソース変更記録：`f8d68894`）
- 2026-10-23｜v0.3.3（build 53）｜Standardize accessibility settings assistance and prepare approved releases（ソース変更記録：`f042d344`）
- 2026-10-23｜v0.3.3（build 52）｜Publish individual app repository index and route About links（ソース変更記録：`b21db6b8`）
- 2026-10-23｜v0.3.3（build 52）｜Publish current app sources and GitHub links in About（ソース変更記録：`857ef286`）
- 2026-10-22｜v0.3.3（build 51）｜公証ビルドの検証修正とKeynoteHelper公開情報を反映（ソース変更記録：`a9891f10`）
- 2026-10-22｜v0.3.3（build 51）｜GitHub最新版のアプリ更新をローカルの配布変更と統合（ソース変更記録：`065407d0`）
- 2026-10-21｜v0.3.3（build 51）｜ExtensionLinker 0.3.3（build 51）：インストールタブ削除・バージョンタブで拡張子を選択・.html変更時の注意（ソース変更記録：`60213c6d`）
- 2026-10-21｜v0.3.2（build 49）｜ExtensionLinker 0.3.2（build 49）：.applescript／.scpt を1組に、反映確認を最大5秒に（ソース変更記録：`95b059a2`）

既存の詳細：[README](ExtensionLinker/README.md)。

## FavoriteFolders

- 2026-10-29｜v1.3.9（build 15）｜通常配布版：公証済みDMGを作成し、GitHub Releaseと個人note記事で公開。両公開先のDMGのSHA-256一致、現行Latest BuildsへのDMG配置を確認。

- 2026-10-27｜v1.3.9（build 15）｜通常配布版：ソースbee83bcをDeveloper ID署名・Apple公証。旧版をバックアップして/ApplicationsとLatest Buildsへ配置し、署名・全内容一致、Gatekeeper受入、/Applications版の起動と21件の表示を確認。別Macでの書き出し・読み込みは未確認。

- 2026-10-27｜v1.3.9（build 15）｜通常版・検証用：DFXの表示名「デフォルト設定」と保存先Default Setの差による読み込み失敗を修正。DFXの翻訳名から既存保存先を解決し、同名の実フォルダーがある場合はそちらを優先。データ移動なし。

- 2026-10-27｜v1.3.8（build 14）｜通常版・検証用：設定ファイルに選択中のセットのお気に入り一覧・並び順・区切り線・ホットキーを追加。読み込みは一覧に復元し、保存でDFXに反映。Option＋クリックでDFXの設定を開き、既存AX許可の範囲で「フォルダ」を選択。公証・配置・公開は未実施。

- 2026-10-27｜v1.3.7（build 13）｜通常配布版：共通ホットキー欄をクリックして記録開始する方式へ反映し、［変更…］ボタンを廃止。既存のローカル変更も統合。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

旧名 FavoritesTidy（1.2.0まで）。

- 2026-10-26｜v1.3.7（build 13）｜FavoriteFolders 1.3.7（build 13）：カテゴリ見出しの上の線を≡アイコンの位置から引く（各カテゴリの最後の行の区切り線を左端から）
- 2026-10-26｜v1.3.6（build 12）｜FavoriteFolders 1.3.6（build 12）：メモのある行で区切り線が短くなる不具合を修正（メモのアイコンを外し、区切り線の開始位置を名前に固定）
- 2026-10-26｜v1.3.5（build 11）｜FavoriteFolders 1.3.5（build 11）：カテゴリ見出しの上の二重線を解消（一覧の区切り線と見出しの線が重なっていた）、ここで終了した Default Folder X を FavoriteFolders の終了時に起動し直せていなかった不具合を修正（起動を待ってから終了）、狭い幅でボタンが「…」に省略されないよう［キーボード］をアイコンだけに
- 2026-10-26｜v1.3.4（build 10）｜FavoriteFolders 1.3.4（build 10）：主画面の見出しを「Default Folder Xのお気に入りフォルダーを整理」に、補足説明を「並べ替え・カテゴリ分け・メモ・使用回数で、よく使うフォルダーを管理します。」に（日英中韓）
- 2026-10-26｜v1.3.3（build 9）｜FavoriteFolders 1.3.3（build 9）：使用回数のリセットを追加（行の右クリックで選んだフォルダーだけ、［ファイル］＞［使用回数をすべてリセット…］で全件。全件は確認あり）
- 2026-10-26｜v1.3.2（build 8）｜FavoriteFolders 1.3.2（build 8）：カテゴリ名を編集できないことがある不具合を修正（一覧の行内の入力欄が選択・ドラッグにクリックを取られ、1文字ごとの保存で再描画されていた）。鉛筆ボタン・ダブルクリック・右クリックから名前の入力画面を開き、［完了］で保存
- 2026-10-26｜v1.3.1（build 7）｜FavoriteFolders 1.3.1（build 7）：設定の［一般］に「Dropbox 内のパスを短く表示する」（初期値オン、Dropbox のフォルダーからの位置で表示）、検索窓の案内を「名前・パス・メモで検索」に
- 2026-10-26｜v1.3.0（build 6）｜FavoriteFolders 1.3.0（build 6）：表示の切り替え（フルパス・メモ・使用回数・ファイル数・サイズ）、フォルダーのメモ（⌘I、検索対象）、ファイル数とサイズの表示（裏で計算）、使用回数の記録（設定でオン、DFX への Apple event、オートメーションの許可）とよく使う順の並べ替え、ホットキーの割り当てをキーボードの図で表示（⇧⌘K）
- 2026-10-26｜v1.2.2（build 5）｜FavoriteFolders 1.2.2（build 5）：保存前のバックアップが作成直後に消えていた不具合を修正（1.0.0〜1.2.1。整理処理の dropFirst がコメントに入っていた）。整理を Backups.pruned に分けて単体テストを追加
- 2026-10-26｜v1.2.1（build 4）｜FavoritesTidy から FavoriteFolders に改名（Bundle ID jp.dtp-transit.favoritestidy・設定は維持）。バックアップの保存先を ~/Library/Application Support/FavoriteFolders/Backups にし、旧フォルダーから起動時に移す
- 2026-10-26｜v1.2.0（build 3）｜FavoritesTidy 1.2.0（build 3）：Default Folder X の起動中に編集しようとすると［終了して編集］を確認、上部に検索窓（⌘F、名前・パス）、Dropbox 内の項目に「Dropbox」の印とフォルダーからの相対パス
- 2026-10-26｜v1.1.0（build 2）｜FavoritesTidy 1.1.0（build 2）：お気に入りのホットキーの変更・解除（⌘K、共通 HotkeyField、重複拒否、Default Folder X の書式で保存）、［Default Folder X を終了／起動］ボタン（ここで終了したら保存時・終了時に起動し直す）、［読み直す］ボタンでも未保存の確認
- 2026-10-26｜v1.0.0（build 1）｜FavoritesTidy 1.0.0（build 1）新規：Default Folder X のお気に入りの並べ替え（名前・パス・追加日）、区切り線でのカテゴリ分け（見出しの名前はアプリ内のみ）、カテゴリへ移動・カテゴリの上下移動、保存時に Default Folder X を終了→外部変更の確認→バックアップ→書き込み→起動し直し

既存の詳細：[README](FavoriteFolders/README.md)。

## FileCaravan

- 2026-10-27｜v1.1.0（build 37）｜通常配布版：既存のローカル変更と共通部品を統合して再ビルド。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v1.1.0（build 35）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-25｜v1.1.0（build 35）｜Record Dock menu release build numbers and verified distribution history（ソース変更記録：`ccff0cc6`）
- 2026-10-25｜v1.1.0（build 34）｜Keep application menus available while Dock-hidden apps have regular windows（ソース変更記録：`41725ff4`）
- 2026-10-24｜v1.1.0（build 34）｜Build all apps with Developer ID signing and record verification（ソース変更記録：`aa6e829d`）
- 2026-10-24｜v1.1.0（build 34）｜Unify manual and login startup window behavior（ソース変更記録：`f8d68894`）
- 2026-10-23｜v1.1.0（build 34）｜Publish individual app repository index and route About links（ソース変更記録：`b21db6b8`）
- 2026-10-23｜v1.1.0（build 34）｜Publish current app sources and GitHub links in About（ソース変更記録：`857ef286`）
- 2026-10-20｜v1.1.0（build 33）｜全アプリ：設定［起動・常駐］に「Dockとアプリケーションスイッチャーに表示しない」を追加（ソース変更記録：`454ed18d`）
- 2026-10-20｜v1.0.17（build 32）｜FileCaravan 1.0.17（build 32）：メインウインドウにバージョンを表示（ソース変更記録：`91de0ee3`）
- 2026-10-19｜v1.0.16（build 31）｜各アプリ：メインウインドウの［ヘルプ］ボタンを削除（ソース変更記録：`84f443ff`）
- 2026-10-17｜v1.0.16（build 31）｜各アプリの更新：設定の共有・ホットキー記録欄・対象外アプリなどを共通部品に（2026-10-16〜17）（ソース変更記録：`d490fb01`）
- 2026-10-14｜v1.0.14（build 29）｜ワークスペース整理（2026-10-14）：資料をDocsへ、README追加、一覧を25本に（ソース変更記録：`183ed4c7`）
- 2026-10-14｜v1.0.14（build 29）｜FolderHopper・FileCaravan: App Store版のヘルプを差し替えてビルド（ソース変更記録：`e01f5ee7`）

既存の詳細：[README](FileCaravan/README.md)。

## FileSorter

- 2026-10-27｜v1.0.1（build 2）｜通常配布版：共通ホットキー欄をクリックして記録開始する方式へ反映し、［変更…］ボタンを廃止。既存のローカル変更も統合。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v1.0.1（build 2）｜設定「情報」の解説記事（note）リンクを公開済み個別記事へ更新。

- 2026-10-26｜v1.0.0（build 1）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-26｜v1.0.0（build 1）｜ClipTidy・ShotSorter・FileSorter：リリース工程2の実機確認を記録（ソース変更記録：`e8abf214`）
- 2026-10-26｜v1.0.0（build 1）｜FileSorter 1.0.0（build 1）：追加されたファイルをルールで振り分ける新規アプリ（ソース変更記録：`f391aeb7`）

既存の詳細：[README](FileSorter/README.md)。

## FnNumpad

- 2026-10-27｜v1.1.0（build 8）｜通常配布版：既存のローカル変更と共通部品を統合して再ビルド。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v1.1.0（build 8）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-26｜v1.1.0（build 8）｜ControlMate 1.1.0（build 2）を追加、FnNumpad 1.1.0（build 8）（ソース変更記録：`76e0f52b`）
- 2026-10-25｜v1.0.0（build 5）｜Record Dock menu release build numbers and verified distribution history（ソース変更記録：`ccff0cc6`）
- 2026-10-25｜v1.0.0（build 4）｜Keep application menus available while Dock-hidden apps have regular windows（ソース変更記録：`41725ff4`）
- 2026-10-24｜v1.0.0（build 4）｜Unify manual and login startup window behavior（ソース変更記録：`f8d68894`）
- 2026-10-23｜v1.0.0（build 4）｜Standardize accessibility settings assistance and prepare approved releases（ソース変更記録：`f042d344`）
- 2026-10-23｜v1.0.0（build 3）｜Publish current app sources and GitHub links in About（ソース変更記録：`857ef286`）
- 2026-10-22｜v1.0.0（build 2）｜GitHub最新版のアプリ更新をローカルの配布変更と統合（ソース変更記録：`065407d0`）
- 2026-10-21｜v1.0.0（build 2）｜FnNumpad：公証済みbuild 2とnote公開情報を反映（ソース変更記録：`10ab0fdd`）
- 2026-10-21｜v1.0.0（build 2）｜FnNumpad 1.0.0（build 2）：ビルド番号を更新（ソース変更記録：`d4cecf33`）
- 2026-10-21｜v1.0.0（build 1）｜FnNumpad：Fn＋Tab でテンキーの =（ソース変更記録：`ccd5c9d6`）
- 2026-10-21｜v1.0.0（build 1）｜FnNumpad：切り替えキー（Fn／Caps Lock／両方）、Fn＋Return で Enter、キーボード表示の調整（ソース変更記録：`315c949e`）
- 2026-10-21｜v1.0.0（build 1）｜FnNumpad 1.0.0（build 1）：Fnキーでテンキーを入力する常駐アプリを新規作成（ソース変更記録：`74ae0fc0`）

既存の詳細：[README](FnNumpad/README.md)。

## FolderHopper

- 2026-10-27｜v0.2.0（build 125）｜通常配布版：共通ホットキー欄をクリックして記録開始する方式へ反映し、［変更…］ボタンを廃止。既存のローカル変更も統合。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v0.2.0（build 123）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-25｜v0.2.0（build 123）｜docs: organize workspace navigation and development entry points（ソース変更記録：`12314874`）
- 2026-10-25｜v0.2.0（build 123）｜Record Dock menu release build numbers and verified distribution history（ソース変更記録：`ccff0cc6`）
- 2026-10-25｜v0.2.0（build 122）｜Keep application menus available while Dock-hidden apps have regular windows（ソース変更記録：`41725ff4`）
- 2026-10-24｜v0.2.0（build 122）｜Build all apps with Developer ID signing and record verification（ソース変更記録：`aa6e829d`）
- 2026-10-24｜v0.2.0（build 122）｜Unify manual and login startup window behavior（ソース変更記録：`f8d68894`）
- 2026-10-24｜v0.2.0（build 122）｜Unify notification settings and establish baseline B32（ソース変更記録：`fcb72ea8`）
- 2026-10-23｜v0.2.0（build 121）｜Standardize accessibility settings assistance and prepare approved releases（ソース変更記録：`f042d344`）
- 2026-10-23｜v0.2.0（build 120）｜Publish individual app repository index and route About links（ソース変更記録：`b21db6b8`）
- 2026-10-23｜v0.2.0（build 120）｜Publish current app sources and GitHub links in About（ソース変更記録：`857ef286`）
- 2026-10-20｜v0.2.0（build 118）｜全アプリ：設定［起動・常駐］に「Dockとアプリケーションスイッチャーに表示しない」を追加（ソース変更記録：`454ed18d`）
- 2026-10-20｜v0.1.102（build 117）｜FolderHopper 0.1.102（build 117）：複数ディスプレイでウインドウを出す画面を選べるように（ソース変更記録：`074c195e`）
- 2026-10-17｜v0.1.97（build 112）｜各アプリの更新：設定の共有・ホットキー記録欄・対象外アプリなどを共通部品に（2026-10-16〜17）（ソース変更記録：`d490fb01`）

既存の詳細：[README](FolderHopper/README.md)。

## HotkeyHound

- 2026-10-27｜v0.4.0（build 20）｜通常配布版：既存のローカル変更と共通部品を統合して再ビルド。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v0.4.0（build 18）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-25｜v0.4.0（build 18）｜Record Dock menu release build numbers and verified distribution history（ソース変更記録：`ccff0cc6`）
- 2026-10-25｜v0.4.0（build 17）｜Keep application menus available while Dock-hidden apps have regular windows（ソース変更記録：`41725ff4`）
- 2026-10-24｜v0.4.0（build 17）｜Build all apps with Developer ID signing and record verification（ソース変更記録：`aa6e829d`）
- 2026-10-24｜v0.4.0（build 17）｜Unify manual and login startup window behavior（ソース変更記録：`f8d68894`）
- 2026-10-23｜v0.4.0（build 17）｜Standardize accessibility settings assistance and prepare approved releases（ソース変更記録：`f042d344`）
- 2026-10-23｜v0.4.0（build 16）｜Publish individual app repository index and route About links（ソース変更記録：`b21db6b8`）
- 2026-10-23｜v0.4.0（build 16）｜Publish current app sources and GitHub links in About（ソース変更記録：`857ef286`）
- 2026-10-20｜v0.4.0（build 15）｜全アプリ：設定［起動・常駐］に「Dockとアプリケーションスイッチャーに表示しない」を追加（ソース変更記録：`454ed18d`）
- 2026-10-20｜v0.3.5（build 14）｜HotkeyHound 0.3.5（build 14）：フルディスクアクセスの設定・バージョン表示（ソース変更記録：`dee056e2`）
- 2026-10-17｜v0.3.3（build 12）｜各アプリの更新：設定の共有・ホットキー記録欄・対象外アプリなどを共通部品に（2026-10-16〜17）（ソース変更記録：`d490fb01`）
- 2026-10-15｜v0.3.1（build 10）｜各アプリの更新と一覧の整理（2026-10-14〜15）（ソース変更記録：`920a63be`）
- 2026-10-14｜v0.3.0（build 9）｜新規アプリ FolderMaker・IncrementPaste・PasteMatchStyle・YohakuTrimmer を追加（ソース変更記録：`dcc7741a`）

既存の詳細：[README](HotkeyHound/README.md)。

## IdBackgroundOff

- 2026-10-27｜v1.1.2（build 22）｜通常配布版：既存のローカル変更と共通部品を統合して再ビルド。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v1.1.2（build 20）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-25｜v1.1.2（build 20）｜Record Dock menu release build numbers and verified distribution history（ソース変更記録：`ccff0cc6`）
- 2026-10-25｜v1.1.2（build 19）｜Keep application menus available while Dock-hidden apps have regular windows（ソース変更記録：`41725ff4`）
- 2026-10-24｜v1.1.2（build 19）｜Build all apps with Developer ID signing and record verification（ソース変更記録：`aa6e829d`）
- 2026-10-24｜v1.1.2（build 19）｜Unify manual and login startup window behavior（ソース変更記録：`f8d68894`）
- 2026-10-23｜v1.1.2（build 19）｜Publish individual app repository index and route About links（ソース変更記録：`b21db6b8`）
- 2026-10-23｜v1.1.2（build 19）｜Document GitHub links and note article update history（ソース変更記録：`d7ee4568`）
- 2026-10-23｜v1.1.2（build 19）｜Publish current app sources and GitHub links in About（ソース変更記録：`857ef286`）
- 2026-10-20｜v1.1.2（build 18）｜全アプリ：設定［起動・常駐］に「Dockとアプリケーションスイッチャーに表示しない」を追加（ソース変更記録：`454ed18d`）
- 2026-10-20｜v1.1.2（build 18）｜IdBackgroundOff 1.1.2（build 18）：メインウインドウにバージョンを表示（ソース変更記録：`265a1ab7`）
- 2026-10-19｜v1.1.1（build 17）｜各アプリ：メインウインドウの［ヘルプ］ボタンを削除（ソース変更記録：`84f443ff`）
- 2026-10-17｜v1.1.1（build 17）｜各アプリの更新：設定の共有・ホットキー記録欄・対象外アプリなどを共通部品に（2026-10-16〜17）（ソース変更記録：`d490fb01`）
- 2026-10-15｜v1.1.1（build 17）｜各アプリの更新と一覧の整理（2026-10-14〜15）（ソース変更記録：`920a63be`）

既存の詳細：[README](IdBackgroundOff/README.md)。

## IncrementPaste

- 2026-10-27｜v1.1.0（build 12）｜通常配布版：共通ホットキー欄をクリックして記録開始する方式へ反映し、［変更…］ボタンを廃止。既存のローカル変更も統合。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v1.1.0（build 11）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-25｜v1.1.0（build 11）｜Record Dock menu release build numbers and verified distribution history（ソース変更記録：`ccff0cc6`）
- 2026-10-25｜v1.1.0（build 10）｜Keep application menus available while Dock-hidden apps have regular windows（ソース変更記録：`41725ff4`）
- 2026-10-24｜v1.1.0（build 10）｜Build all apps with Developer ID signing and record verification（ソース変更記録：`aa6e829d`）
- 2026-10-24｜v1.1.0（build 10）｜Unify manual and login startup window behavior（ソース変更記録：`f8d68894`）
- 2026-10-23｜v1.1.0（build 10）｜Standardize accessibility settings assistance and prepare approved releases（ソース変更記録：`f042d344`）
- 2026-10-23｜v1.1.0（build 9）｜Publish individual app repository index and route About links（ソース変更記録：`b21db6b8`）
- 2026-10-23｜v1.1.0（build 9）｜Publish current app sources and GitHub links in About（ソース変更記録：`857ef286`）
- 2026-10-21｜v1.1.0（build 8）｜配布一覧と共通移行ルール・各アプリのアイコンを更新（ソース変更記録：`96e94012`）
- 2026-10-20｜v1.1.0（build 8）｜全アプリ：設定［起動・常駐］に「Dockとアプリケーションスイッチャーに表示しない」を追加（ソース変更記録：`454ed18d`）
- 2026-10-20｜v1.0.6（build 7）｜IncrementPaste 1.0.6（build 7）：メインウインドウにバージョンを表示（ソース変更記録：`73f3414c`）
- 2026-10-19｜v1.0.5（build 6）｜各アプリ：メインウインドウの［ヘルプ］ボタンを削除（ソース変更記録：`84f443ff`）
- 2026-10-17｜v1.0.5（build 6）｜各アプリの更新：設定の共有・ホットキー記録欄・対象外アプリなどを共通部品に（2026-10-16〜17）（ソース変更記録：`d490fb01`）

既存の詳細：[README](IncrementPaste/README.md)。

## KageTrimmer

- 2026-10-27｜v1.4.0（build 75）｜通常配布版：共通ホットキー欄をクリックして記録開始する方式へ反映し、［変更…］ボタンを廃止。既存のローカル変更も統合。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v1.4.0（build 74）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-25｜v1.4.0（build 74）｜docs: organize workspace navigation and development entry points（ソース変更記録：`12314874`）
- 2026-10-25｜v1.4.0（build 74）｜Record Dock menu release build numbers and verified distribution history（ソース変更記録：`ccff0cc6`）
- 2026-10-25｜v1.4.0（build 73）｜Keep application menus available while Dock-hidden apps have regular windows（ソース変更記録：`41725ff4`）
- 2026-10-24｜v1.4.0（build 73）｜Build all apps with Developer ID signing and record verification（ソース変更記録：`aa6e829d`）
- 2026-10-24｜v1.4.0（build 73）｜Unify manual and login startup window behavior（ソース変更記録：`f8d68894`）
- 2026-10-23｜v1.4.0（build 73）｜Standardize accessibility settings assistance and prepare approved releases（ソース変更記録：`f042d344`）
- 2026-10-23｜v1.4.0（build 72）｜Publish individual app repository index and route About links（ソース変更記録：`b21db6b8`）
- 2026-10-23｜v1.4.0（build 72）｜Publish current app sources and GitHub links in About（ソース変更記録：`857ef286`）
- 2026-10-20｜v1.4.0（build 71）｜全アプリ：設定［起動・常駐］に「Dockとアプリケーションスイッチャーに表示しない」を追加（ソース変更記録：`454ed18d`）
- 2026-10-20｜v1.3.7（build 70）｜KageTrimmer 1.3.7（build 70）：ホットキーの譲り合い・⌘Tab と Dock の表示条件（ソース変更記録：`d5bbd04a`）
- 2026-10-17｜v1.3.4（build 67）｜各アプリの更新：設定の共有・ホットキー記録欄・対象外アプリなどを共通部品に（2026-10-16〜17）（ソース変更記録：`d490fb01`）
- 2026-10-15｜v1.3.0（build 63）｜各アプリの更新と一覧の整理（2026-10-14〜15）（ソース変更記録：`920a63be`）

既存の詳細：[README](KageTrimmer/README.md)。

## KakkoReplace

- 2026-10-27｜v0.4.0（build 71）｜通常配布版：共通ホットキー欄をクリックして記録開始する方式へ反映し、［変更…］ボタンを廃止。既存のローカル変更も統合。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v0.4.0（build 70）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-25｜v0.4.0（build 70）｜Record Dock menu release build numbers and verified distribution history（ソース変更記録：`ccff0cc6`）
- 2026-10-25｜v0.4.0（build 69）｜Keep application menus available while Dock-hidden apps have regular windows（ソース変更記録：`41725ff4`）
- 2026-10-24｜v0.4.0（build 69）｜Build all apps with Developer ID signing and record verification（ソース変更記録：`aa6e829d`）
- 2026-10-24｜v0.4.0（build 69）｜Unify manual and login startup window behavior（ソース変更記録：`f8d68894`）
- 2026-10-23｜v0.4.0（build 69）｜Standardize accessibility settings assistance and prepare approved releases（ソース変更記録：`f042d344`）
- 2026-10-23｜v0.4.0（build 68）｜Publish individual app repository index and route About links（ソース変更記録：`b21db6b8`）
- 2026-10-23｜v0.4.0（build 68）｜Publish current app sources and GitHub links in About（ソース変更記録：`857ef286`）
- 2026-10-21｜v0.4.0（build 67）｜配布一覧と共通移行ルール・各アプリのアイコンを更新（ソース変更記録：`96e94012`）
- 2026-10-20｜v0.4.0（build 67）｜全アプリ：設定［起動・常駐］に「Dockとアプリケーションスイッチャーに表示しない」を追加（ソース変更記録：`454ed18d`）
- 2026-10-20｜v0.3.46（build 66）｜KakkoReplace 0.3.46（build 66）：囲んだ後は常に閉じ括弧の後ろへ（ソース変更記録：`4d6772ae`）
- 2026-10-19｜v0.3.38（build 58）｜各アプリ：メインウインドウの［ヘルプ］ボタンを削除（ソース変更記録：`84f443ff`）
- 2026-10-17｜v0.3.38（build 58）｜各アプリの更新：設定の共有・ホットキー記録欄・対象外アプリなどを共通部品に（2026-10-16〜17）（ソース変更記録：`d490fb01`）

既存の詳細：[README](KakkoReplace/README.md)。

## KeynoteMaestro

- 2026-10-27｜v1.2.2（build 30）｜通常配布版：共通ホットキー欄をクリックして記録開始する方式へ反映し、［変更…］ボタンを廃止。既存のローカル変更も統合。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v1.2.2（build 29）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-25｜v1.2.2（build 29）｜Record Dock menu release build numbers and verified distribution history（ソース変更記録：`ccff0cc6`）
- 2026-10-25｜v1.2.2（build 28）｜Keep application menus available while Dock-hidden apps have regular windows（ソース変更記録：`41725ff4`）
- 2026-10-24｜v1.2.2（build 28）｜Build all apps with Developer ID signing and record verification（ソース変更記録：`aa6e829d`）
- 2026-10-24｜v1.2.2（build 17）｜Unify manual and login startup window behavior（ソース変更記録：`f8d68894`）
- 2026-10-23｜v1.2.2（build 17）｜Standardize accessibility settings assistance and prepare approved releases（ソース変更記録：`f042d344`）
- 2026-10-23｜v1.2.2（build 17）｜Publish individual app repository index and route About links（ソース変更記録：`b21db6b8`）
- 2026-10-23｜v1.2.2（build 17）｜Publish current app sources and GitHub links in About（ソース変更記録：`857ef286`）

既存の詳細：[README](KeynoteMaestro/README.md)。

## KeynoteSweeper

- 2026-10-27｜v1.2.0（build 15）｜通常配布版：既存のローカル変更と共通部品を統合して再ビルド。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v1.2.0（build 14）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-25｜v1.2.0（build 14）｜Record Dock menu release build numbers and verified distribution history（ソース変更記録：`ccff0cc6`）
- 2026-10-25｜v1.2.0（build 13）｜Keep application menus available while Dock-hidden apps have regular windows（ソース変更記録：`41725ff4`）
- 2026-10-24｜v1.2.0（build 13）｜Unify manual and login startup window behavior（ソース変更記録：`f8d68894`）
- 2026-10-23｜v1.2.0（build 13）｜Standardize accessibility settings assistance and prepare approved releases（ソース変更記録：`f042d344`）
- 2026-10-23｜v1.2.0（build 12）｜Publish current app sources and GitHub links in About（ソース変更記録：`857ef286`）
- 2026-10-21｜v1.2.0（build 11）｜KeynoteSweeper 1.2.0（build 11）：マジックムーブ以外のトランジションを削除（ソース変更記録：`cfbf3fb5`）
- 2026-10-20｜v1.1.0（build 10）｜全アプリ：設定［起動・常駐］に「Dockとアプリケーションスイッチャーに表示しない」を追加（ソース変更記録：`454ed18d`）
- 2026-10-20｜v1.0.8（build 9）｜KeynoteSweeper 1.0.8（build 9）：メインウインドウにバージョンを表示（ソース変更記録：`ea33071e`）
- 2026-10-17｜v1.0.7（build 8）｜各アプリの更新：設定の共有・ホットキー記録欄・対象外アプリなどを共通部品に（2026-10-16〜17）（ソース変更記録：`d490fb01`）
- 2026-10-10｜v1.0.5（build 6）｜共通: アイコン適用・App Store 手動ビルド・配置テスト・Updater 設定を追加、作業記録を除外（ソース変更記録：`e05ba3bb`）
- 2026-10-10｜v1.0.5（build 6）｜11アプリ: 「情報」タブの解説記事をアプリ専用の note 記事に（ソース変更記録：`ff0cebcd`）
- 2026-10-10｜v1.0.4（build 5）｜全アプリ: ⌘1、情報タブ・目印・証明書署名、UX点検の反映、基準書 B23〜B28（ソース変更記録：`d1606b50`）

既存の詳細：[README](KeynoteSweeper/README.md)。

## LinkMaker

- 2026-10-27｜v1.3.5（build 40）｜通常配布版：共通ホットキー欄をクリックして記録開始する方式へ反映し、［変更…］ボタンを廃止。既存のローカル変更も統合。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v1.3.5（build 39）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-25｜v1.3.5（build 39）｜Record Dock menu release build numbers and verified distribution history（ソース変更記録：`ccff0cc6`）
- 2026-10-25｜v1.3.5（build 38）｜Keep application menus available while Dock-hidden apps have regular windows（ソース変更記録：`41725ff4`）
- 2026-10-24｜v1.3.5（build 38）｜Build all apps with Developer ID signing and record verification（ソース変更記録：`aa6e829d`）
- 2026-10-24｜v1.3.5（build 38）｜Unify manual and login startup window behavior（ソース変更記録：`f8d68894`）
- 2026-10-23｜v1.3.5（build 38）｜GitHub最新版をローカルのLinkMaker・MarkdownKitchen更新と統合（ソース変更記録：`ed67e84e`）
- 2026-10-23｜v1.3.5（build 37）｜LinkMaker: URL操作メニューとホットキー移行を改善（ソース変更記録：`7500fa72`）
- 2026-10-23｜v1.3.0（build 33）｜Standardize accessibility settings assistance and prepare approved releases（ソース変更記録：`f042d344`）
- 2026-10-23｜v1.3.0（build 32）｜Publish individual app repository index and route About links（ソース変更記録：`b21db6b8`）
- 2026-10-23｜v1.3.0（build 32）｜Publish current app sources and GitHub links in About（ソース変更記録：`857ef286`）
- 2026-10-20｜v1.3.0（build 31）｜全アプリ：設定［起動・常駐］に「Dockとアプリケーションスイッチャーに表示しない」を追加（ソース変更記録：`454ed18d`）
- 2026-10-20｜v1.2.27（build 30）｜LinkMaker 1.2.27（build 30）：「ほかのタブを閉じる」と「新規ウインドウで開く」（ソース変更記録：`88b20bb3`）
- 2026-10-19｜v1.2.13（build 16）｜各アプリ：メインウインドウの［ヘルプ］ボタンを削除（ソース変更記録：`84f443ff`）

既存の詳細：[README](LinkMaker/README.md)。

## ListMatch

- 2026-10-27｜v1.6.0（build 14）｜通常配布版：既存のローカル変更と共通部品を統合して再ビルド。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v1.6.0（build 13）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-25｜v1.6.0（build 13）｜Record Dock menu release build numbers and verified distribution history（ソース変更記録：`ccff0cc6`）
- 2026-10-25｜v1.6.0（build 12）｜Keep application menus available while Dock-hidden apps have regular windows（ソース変更記録：`41725ff4`）
- 2026-10-24｜v1.6.0（build 12）｜Build all apps with Developer ID signing and record verification（ソース変更記録：`aa6e829d`）
- 2026-10-24｜v1.6.0（build 12）｜Unify manual and login startup window behavior（ソース変更記録：`f8d68894`）
- 2026-10-23｜v1.6.0（build 12）｜Publish current app sources and GitHub links in About（ソース変更記録：`857ef286`）
- 2026-10-20｜v1.6.0（build 11）｜全アプリ：設定［起動・常駐］に「Dockとアプリケーションスイッチャーに表示しない」を追加（ソース変更記録：`454ed18d`）
- 2026-10-20｜v1.5.3（build 10）｜ListMatch 1.5.3（build 10）：メインウインドウにバージョンを表示（ソース変更記録：`bfc70c4a`）
- 2026-10-19｜v1.5.2（build 9）｜各アプリ：メインウインドウの［ヘルプ］ボタンを削除（ソース変更記録：`84f443ff`）
- 2026-10-17｜v1.5.2（build 9）｜各アプリの更新：設定の共有・ホットキー記録欄・対象外アプリなどを共通部品に（2026-10-16〜17）（ソース変更記録：`d490fb01`）
- 2026-10-15｜v1.5.0（build 7）｜ListMatch: アイコンの差し替えとnote見出し画像の追加（ソース変更記録：`052b377e`）
- 2026-10-15｜v1.5.0（build 7）｜ListMatch: 2つのリストを比較する新規アプリ（旧名 ListDiff）（ソース変更記録：`1a8106f0`）

既存の詳細：[README](ListMatch/README.md)。

## MarkdownKitchen

- 2026-10-27｜v1.47.3（build 125）｜通常配布版：共通ホットキー欄をクリックして記録開始する方式へ反映し、［変更…］ボタンを廃止。既存のローカル変更も統合。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v1.47.3（build 125）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-26｜v1.47.3（build 125）｜Route MarkdownKitchen settings to a resizable AppKit window (125)（ソース変更記録：`597326db`）
- 2026-10-26｜v1.47.3（build 124）｜Fix MarkdownKitchen document lifetimes and settings window in 1.47.3 (124)（ソース変更記録：`42b1886b`）
- 2026-10-25｜v1.47.0（build 118）｜Record Dock menu release build numbers and verified distribution history（ソース変更記録：`ccff0cc6`）
- 2026-10-25｜v1.47.0（build 117）｜Keep application menus available while Dock-hidden apps have regular windows（ソース変更記録：`41725ff4`）
- 2026-10-24｜v1.47.0（build 117）｜Build all apps with Developer ID signing and record verification（ソース変更記録：`aa6e829d`）
- 2026-10-24｜v1.47.0（build 117）｜Unify manual and login startup window behavior（ソース変更記録：`f8d68894`）
- 2026-10-23｜v1.47.0（build 117）｜GitHub最新版をローカルのLinkMaker・MarkdownKitchen更新と統合（ソース変更記録：`ed67e84e`）
- 2026-10-23｜v1.47.0（build 115）｜MarkdownKitchen: テキスト変換とツールのホットキー設定を追加（ソース変更記録：`647cbda5`）
- 2026-10-23｜v1.46.3（build 116）｜Publish individual app repository index and route About links（ソース変更記録：`b21db6b8`）
- 2026-10-23｜v1.46.3（build 116）｜Publish current app sources and GitHub links in About（ソース変更記録：`857ef286`）
- 2026-10-21｜v1.46.2（build 114）｜MarkdownKitchen 1.46.2（build 114）：終了時の原稿の扱いをシステム設定に合わせる（ソース変更記録：`0dc3520b`）
- 2026-10-21｜v1.46.1（build 113）｜MarkdownKitchen 1.46.1（build 113）：メインウインドウも閉じると原稿を消す（ソース変更記録：`b6578ab5`）

既存の詳細：[README](MarkdownKitchen/README.md)。

## MenuShot

- 2026-10-29｜v1.4.5（build 19・ソースのみ／再ビルド未実施）｜通常版：「をクリック」付加の未設定時既定値をOFFへ変更し、保存済みの値は保持。

- 2026-10-29｜v1.4.5（build 19）｜通常版テスト用：全角スラッシュの7形式目、設定見本を選択／共通／アピアランスに統一。入力監視を起動・常駐へ移動、アプリ呼出用ホットキーを登録・UIから削除。公証・配布未実施。

- 2026-10-29｜v1.4.4（build 18）｜通常版テスト用：末尾除去機能を削除。6形式と「をクリック」を設定の出力へ移動し、ショートカット後は撮影／テキストのみの2択へ整理。公証・配布未実施。

- 2026-10-29｜v1.4.3（build 17）｜通常版テスト用：ショートカット後の出力選択画面で、実際の取得経路を使った6形式と「をクリック」の有無を選択・保存。公証・配布未実施。

- 2026-10-29｜v1.4.2（build 16）｜通常版テスト用：撮影ショートカット後にスクショのみ／経路テキストのみ／両方を選択。公証・配布未実施。

- 2026-10-29｜v1.4.1（build 15）｜通常版テスト用：メニュー経路の空白除去・NFC正規化・単一項目表記、任意の末尾除去と「をクリック」付加を追加。公証・配布未実施。

- 2026-10-29｜v1.4.0（build 14）｜通常版テスト用：撮影直前の選択メニュー経路をAXで読み取り、結果表示とテキストコピーを追加。実機確認・公証・配布未実施。

- 2026-10-28｜v1.3.7（build 13）｜通常版テスト用：メニューバーと親メニュー間の隙間補完を削除し、システムの取得画像をそのまま使用。ユーザーが実機撮影を確認し採用。公証・配布未実施。

- 2026-10-28｜v1.3.6（build 12）｜通常版比較テスト用：build 11で影が出ないため、macOS 26のスクリーンショット専用APIに切替え、影・クリッピング設定を明示。実機の影は未確認、公証・配布未実施。

- 2026-10-28｜v1.3.5（build 11）｜通常版テスト用：システムの影付きでメニューバー・メニューを同じ座標系で一括取得する方式を試験。1ptの透明な隙間を補完。実機検証・公証・配布未実施。

- 2026-10-28｜v1.3.4（build 10）｜通常版：親メニュー・サブメニューの角丸外周に1pxのグレー枠、メニューバー下端に1pxのグレー線を追加。テスト用、公証・配布未実施。

- 2026-10-27｜v1.3.3（build 9）｜通常配布版：共通ホットキー欄をクリックして記録開始する方式へ反映し、［変更…］ボタンを廃止。既存のローカル変更も統合。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v1.3.3（build 9）｜設定「情報」の解説記事（note）リンクを公開済み個別記事へ更新。

- 2026-10-26｜v1.3.2（build 8）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-26｜v1.3.2（build 8）｜MenuShot：入力監視でのホットキー・点滅・Path Finder・Quick Look の実機確認を記録（ソース変更記録：`b81cca74`）
- 2026-10-26｜v1.3.2（build 8）｜MenuShot 1.3.2（build 8）：秒数の変更・入力監視でのホットキー・点滅・Quick Look・影と角丸の改善（ソース変更記録：`842335d6`）
- 2026-10-26｜v1.0.2（build 3）｜MenuShot 1.0.2（build 3）：サブメニューを開くとメニューが二重に写る不具合を修正（ソース変更記録：`150c9189`）
- 2026-10-26｜v1.0.1（build 2）｜MenuShot 1.0.1（build 2）を新規追加：メニューバーと開いたメニューだけを背景透明で撮る（ソース変更記録：`a29f428a`）

既存の詳細：[README](MenuShot/README.md)。

## MightyEdit

- 2026-10-29｜v0.3.4（build 117）｜通常版・検証用：設定のホットキーを機能名・キー表記で検索可能に。カンマ付与⌃⌥⌘,・カンマ除去⌃⌥⌘.・合計⌃⌥⌘=を初期値にし、共通の欄クリック記録UIを使用。公証・配布は未実施。

- 2026-10-27｜v0.3.3（build 116）｜通常配布版：共通ホットキー欄をクリックして記録開始する方式へ反映し、［変更…］ボタンを廃止。既存のローカル変更も統合。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v0.3.3（build 116）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-25｜v0.3.3（build 116）｜Add clipboard text removal and align MightyEdit hotkey settings（ソース変更記録：`728b6e0b`）
- 2026-10-25｜v0.3.0（build 112）｜Record Dock menu release build numbers and verified distribution history（ソース変更記録：`ccff0cc6`）
- 2026-10-25｜v0.3.0（build 111）｜Keep application menus available while Dock-hidden apps have regular windows（ソース変更記録：`41725ff4`）
- 2026-10-24｜v0.3.0（build 111）｜Build all apps with Developer ID signing and record verification（ソース変更記録：`aa6e829d`）
- 2026-10-24｜v0.3.0（build 111）｜Unify manual and login startup window behavior（ソース変更記録：`f8d68894`）
- 2026-10-23｜v0.3.0（build 111）｜Standardize accessibility settings assistance and prepare approved releases（ソース変更記録：`f042d344`）
- 2026-10-23｜v0.3.0（build 110）｜Publish individual app repository index and route About links（ソース変更記録：`b21db6b8`）
- 2026-10-23｜v0.3.0（build 110）｜Publish current app sources and GitHub links in About（ソース変更記録：`857ef286`）
- 2026-10-20｜v0.3.0（build 109）｜全アプリ：設定［起動・常駐］に「Dockとアプリケーションスイッチャーに表示しない」を追加（ソース変更記録：`454ed18d`）
- 2026-10-20｜v0.2.34（build 108）｜MightyEdit 0.2.34（build 108）：「区切り文字で改行」（ソース変更記録：`f225bfef`）
- 2026-10-19｜v0.2.31（build 105）｜各アプリ：メインウインドウの［ヘルプ］ボタンを削除（ソース変更記録：`84f443ff`）
- 2026-10-17｜v0.2.31（build 105）｜各アプリの更新：設定の共有・ホットキー記録欄・対象外アプリなどを共通部品に（2026-10-16〜17）（ソース変更記録：`d490fb01`）

既存の詳細：[README](MightyEdit/README.md)。

## NotMyType

- 2026-12-20｜v1.71.0（build 117）｜「設定」→「フォント」にスマート非アクティブを追加（初期状態はオフ）。6件の先頭一致条件を編集でき、対象確認・手動解除・起動後の自動解除に対応。右クリックでフォント名とPostScript名をコピー可能に。「Finderで表示」の既定キーを⌘⌥Rに変更。カード表示からもコピー可能。

- 2026-12-18｜v1.70.1（build 116）｜Mac再起動後、LETSで再登録された同じPostScript名のFOT-書体を起動後約2分間再確認し、解除状態を復元。再度有効にした書体を保護し、共有ライブラリの競合時は新しい操作日時を優先。

- 2026-12-14｜v1.70.0（build 115）｜非アクティブ化で検索結果が0件になったときだけ検索語を消去。設定の「ホットキー」でサイドバーの「すべてのフォント」へ移動するキーを指定可能に。表示切り替え・比較トレイ・比較操作を横1行に整理。

- 2026-12-10｜通常版v1.69.0（build 114）｜通常版に比較トレイ、入手元・ライセンスメモ、セット／プロジェクトCSVを追加。通常版に使用中セット・プロジェクト間の共通フォント保護を追加。Lite版は変更なし。自由タグ・背景画像比較は対象外。検証用Universalビルド・署名・自動テスト成功。起動確認済み。実機操作ツールのタイムアウトにより変更機能・再表示・終了確認は未完了。配置・公証・公開は未実施。

- 2026-12-05｜v1.68.0（build 113）｜状態差分更新・バックグラウンド検索・走査集約・保存と再計算の軽量化。検証用、公証・公開未実施。

- 2026-12-05｜v1.67.0（build 112）｜大量非アクティブ化の一括解除・一覧更新集約・全件走査抑制。利用者から実環境で高速化確認。開発検証用。公証・公開は未実施。
- 2026-12-05｜v1.66.1（build 111）｜初期ショートカットを⌘⇧A／⌘⇧Dへ変更。保存済み設定を保持。開発検証用。公証・公開は未実施。
- 2026-12-05｜v1.66.0（build 110）｜^AH形式の先頭一致検索を追加。開発検証用。公証・公開は未実施。

- 2026-11-09｜v1.65.0（build 109）｜ウエイト順の新判定、Neokuro VFのバリアブル分類、セット行高、設定再表示を改善。NeokuroのAdobe Fonts分類を追加。検証用、未公証・未配置。

- 2026-11-06｜v1.64.1（build 108）｜SwiftUI初期化前の排他ロックで同時二重起動を防止。起動途中のプロセスを除外して既存アプリへ再表示。再表示と保存設定を保持。初期ショートカット⌘⌥A／⌘⌥D。開発検証用、公証・配布は未実施。

- 2026-11-05｜版・build未割当（未ビルド）｜通常版・Lite版：起動時の排他ロックを追加し、同時起動時の二重起動を防止。起動済みアプリへの再表示処理を保持。

- 2026-11-02｜版・build未割当（未ビルド）｜通常版・Lite版：アクティベート⌘⌥A／ディアクティベート⌘⌥Dを初期値に変更。

- 2026-10-30｜v1.63.3（build 106、ユーザー指定）｜通常版：カードの評価フィルターを指定した星以上に変更。★★★は3・4・5を含み、未評価は0だけを表示。表示対象と数字キーの操作対象を統一。公証・配置・公開は再検証中。


- 2026-10-29｜版・build未割当（未ビルド）｜通常版：カードの5段階評価、評価別フィルター、数字キー1〜5での評価を追加。

- 2026-10-29｜版・build未割当（未ビルド）｜通常版：一覧・サイドバーのお気に入りアイコンを星からハートへ変更。

- 2026-10-27｜v1.62.1（build 102）｜通常配布版：共通ホットキー欄をクリックして記録開始する方式へ反映し、［変更…］ボタンを廃止。既存のローカル変更も統合。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-27｜v1.62.0（build 101）｜検証結果の訂正：ライブラリの二重矢印は利用者確認で未解決。左側の動作を右端へ移して1つにする再修正を受付。

- 2026-10-27｜v1.62.0（build 101）｜検証用：ライブラリ矢印の二重表示を修正、アクティブ操作をトグル化、字形の文字／輪郭コピー、Path Finder優先オープン。OH MY FONT不可視表示は条件付き自動化、手動案内あり。ビルド・配置・起動確認、Adobe貼り付けと一部実機操作は未確認。

- 2026-10-26｜v1.61.2（build 100）｜通常配布版：キャッシュ消去画面の高さ不足を修正。一覧だけスクロールし、見出し・下部ボタンを固定。99／23の追加変更を統合。ビルド・公証・公開の結果はリリース記録を参照。

- 2026-10-26｜v1.61.1（build 99）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-26｜v1.61.1（build 99）｜Record NotMyType local builds 99 and 23; hide debug links behind Option（ソース変更記録：`c786aa74`）
- 2026-10-26｜v1.61.0（build 96）｜NotMyType: add font-folder debug menu and keep All Fonts visible（ソース変更記録：`532b4e3e`）
- 2026-10-26｜v1.61.0（build 96）｜Add font membership drag and project menu; dim active selection action（ソース変更記録：`2a8f2cd8`）
- 2026-10-25｜v1.60.1（build 95）｜Clear search filters with Option-click in both NotMyType editions（ソース変更記録：`7cff96de`）
- 2026-10-25｜v1.60.0（build 94）｜Add project exclusions and vendor search in NotMyType 1.60.0（ソース変更記録：`937bd759`）
- 2026-10-25｜v1.59.0（build 93）｜Support Adobe Fonts activation in NotMyType 1.59.0（ソース変更記録：`9d400eeb`）
- 2026-10-25｜v1.58.3（build 92）｜Record performance release runtime and settings verification（ソース変更記録：`3fb274f5`）
- 2026-10-25｜v1.58.3（build 92）｜Reduce redundant sidebar updates and reuse font list nodes in both editions（ソース変更記録：`7bbb76ed`）
- 2026-10-25｜v1.58.2（build 91）｜Fix sidebar clicks and clear search on category changes with Option override（ソース変更記録：`29c31014`）
- 2026-10-25｜v1.58.1（build 90）｜NotMyType 1.58.1: toggle memberships and improve project row selection（ソース変更記録：`4ba0bdfc`）
- 2026-10-25｜v1.58.0（build 89）｜Record NotMyType release verification and remaining runtime checks（ソース変更記録：`3256de96`）
- 2026-10-25｜v1.58.0（build 89）｜NotMyType 1.58.0: update links preview controls and window reopening（ソース変更記録：`ddb6242d`）

既存の詳細：[README](NotMyType/README.md)。

最新の変更内容・未確認項目：[NotMyType両版の履歴](NotMyType/CHANGELOG.md)。

## NotMyType Lite

- 2026-12-20｜v1.15.0（build 35）｜「設定」→「フォント」にスマート非アクティブを追加（初期状態はオフ）。6件の先頭一致条件を編集でき、対象確認・手動解除・起動後の自動解除に対応。右クリックでフォント名とPostScript名をコピー可能に。「Finderで表示」の既定キーを⌘⌥Rに変更。

- 2026-12-18｜v1.14.1（build 34）｜Mac再起動後、LETSで再登録された同じPostScript名のFOT-書体を起動後約2分間再確認し、解除状態を復元。再度有効にした書体を保護し、共有ライブラリの競合時は新しい操作日時を優先。

- 2026-12-14｜v1.14.0（build 33）｜非アクティブ化で検索結果が0件になったときだけ検索語を消去。設定の「ホットキー」でサイドバーの「すべてのフォント」へ移動するキーを指定可能に。

- 2026-12-05｜v1.13.0（build 32）｜状態差分更新・バックグラウンド検索・走査集約・保存と再計算の軽量化。検証用、公証・公開未実施。

- 2026-12-05｜v1.12.0（build 31）｜大量非アクティブ化の一括解除・一覧更新集約・全件走査抑制。開発検証用。公証・公開は未実施。
- 2026-12-05｜v1.11.1（build 30）｜初期ショートカットを⌘⇧A／⌘⇧Dへ変更。保存済み設定を保持。開発検証用。公証・公開は未実施。
- 2026-12-05｜v1.11.0（build 29）｜^AH形式の先頭一致検索を追加。開発検証用。公証・公開は未実施。

- 2026-11-09｜v1.10.0（build 28）｜ウエイト順の新判定、Neokuro VFのバリアブル分類、セット行高、設定再表示を改善。検証用、未公証・未配置。

- 2026-11-06｜v1.9.2（build 27）｜SwiftUI初期化前の排他ロックで同時二重起動を防止。起動途中のプロセスを除外して既存アプリへ再表示。再表示と保存設定を保持。初期ショートカット⌘⌥A／⌘⌥D。開発検証用、公証・配布は未実施。

- 2026-10-27｜v1.9.0（build 25）｜通常配布版：共通ホットキー欄をクリックして記録開始する方式へ反映し、［変更…］ボタンを廃止。既存のローカル変更も統合。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v1.8.2（build 24）｜通常配布版：キャッシュ消去画面の高さ不足を修正。一覧だけスクロールし、見出し・下部ボタンを固定。99／23の追加変更を統合。ビルド・公証・公開の結果はリリース記録を参照。

- 2026-10-26｜v1.8.1（build 23）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-26｜v1.8.1（build 23）｜Record NotMyType local builds 99 and 23; hide debug links behind Option（ソース変更記録：`c786aa74`）
- 2026-10-26｜v1.8.0（build 21）｜NotMyType: add font-folder debug menu and keep All Fonts visible（ソース変更記録：`532b4e3e`）
- 2026-10-26｜v1.8.0（build 21）｜Add font membership drag and project menu; dim active selection action（ソース変更記録：`2a8f2cd8`）
- 2026-10-25｜v1.7.4（build 20）｜Clear search filters with Option-click in both NotMyType editions（ソース変更記録：`7cff96de`）
- 2026-10-25｜v1.7.3（build 19）｜Record performance release runtime and settings verification（ソース変更記録：`3fb274f5`）
- 2026-10-25｜v1.7.3（build 19）｜Reduce redundant sidebar updates and reuse font list nodes in both editions（ソース変更記録：`7bbb76ed`）
- 2026-10-25｜v1.7.2（build 18）｜Fix sidebar clicks and clear search on category changes with Option override（ソース変更記録：`29c31014`）
- 2026-10-25｜v1.7.1（build 17）｜Record NotMyType release verification and remaining runtime checks（ソース変更記録：`3256de96`）
- 2026-10-25｜v1.7.1（build 17）｜NotMyType Lite: compact preview options and restore window on activation（ソース変更記録：`27aecd5b`）
- 2026-10-25｜v1.7.1（build 14）｜NotMyType Lite 1.7.1: リンク追加とプレビュー配置・オプションを調整（ソース変更記録：`922022b5`）
- 2026-10-25｜v1.7.0（build 11）｜NotMyType Lite 1.7.0: リンク集とカスタムリンク設定、見出しを更新（ソース変更記録：`854e52bd`）
- 2026-10-25｜v1.6.1（build 10）｜NotMyType両版のアイコン更新と不可視フォント対応、Liteのフォント管理復活（ソース変更記録：`9bee2a9a`）

既存の詳細：[README](NotMyType%20Lite/README.md)。

最新の変更内容・未確認項目：[NotMyType両版の履歴](NotMyType/CHANGELOG.md)。

## PDF2Keynote

- 2026-10-27｜v1.2.0（build 25）｜通常配布版：既存のローカル変更と共通部品を統合して再ビルド。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v1.2.0（build 24）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-25｜v1.2.0（build 24）｜Record Dock menu release build numbers and verified distribution history（ソース変更記録：`ccff0cc6`）
- 2026-10-25｜v1.2.0（build 23）｜Keep application menus available while Dock-hidden apps have regular windows（ソース変更記録：`41725ff4`）
- 2026-10-24｜v1.2.0（build 23）｜Unify manual and login startup window behavior（ソース変更記録：`f8d68894`）
- 2026-10-23｜v1.2.0（build 23）｜Publish current app sources and GitHub links in About（ソース変更記録：`857ef286`）
- 2026-10-20｜v1.2.0（build 22）｜全アプリ：設定［起動・常駐］に「Dockとアプリケーションスイッチャーに表示しない」を追加（ソース変更記録：`454ed18d`）
- 2026-10-20｜v1.1.7（build 21）｜開発先の移行：配布先を distribution_paths.py に一元化（ソース変更記録：`e6304d5e`）
- 2026-10-20｜v1.1.7（build 21）｜PDF2Keynote 1.1.7（build 21）：メインウインドウにバージョンを表示（ソース変更記録：`e775647c`）
- 2026-10-17｜v1.1.6（build 20）｜各アプリの更新：設定の共有・ホットキー記録欄・対象外アプリなどを共通部品に（2026-10-16〜17）（ソース変更記録：`d490fb01`）
- 2026-10-10｜v1.1.4（build 18）｜11アプリ: 「情報」タブの解説記事をアプリ専用の note 記事に（ソース変更記録：`ff0cebcd`）
- 2026-10-10｜v1.1.3（build 17）｜全アプリ: ⌘1、情報タブ・目印・証明書署名、UX点検の反映、基準書 B23〜B28（ソース変更記録：`d1606b50`）
- 2026-10-10｜v1.1.1（build 15）｜全アプリ: 設定ウインドウをリサイズ可能に、タブのフォーカス枠とアクセシビリティ欄の修正（ソース変更記録：`f498f8fc`）
- 2026-10-08｜v1.1.0（build 14）｜PDF2Keynote 1.1.0: 各ページの背景を取り除き、テーマとマスターを指定（ソース変更記録：`5993da29`）

既存の詳細：[README](PDF2Keynote/README.md)。

## PasteInARow

- 2026-10-27｜v1.5.0（build 24）｜通常配布版：共通ホットキー欄をクリックして記録開始する方式へ反映し、［変更…］ボタンを廃止。既存のローカル変更も統合。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v1.5.0（build 23）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-25｜v1.5.0（build 23）｜Record Dock menu release build numbers and verified distribution history（ソース変更記録：`ccff0cc6`）
- 2026-10-25｜v1.5.0（build 22）｜Keep application menus available while Dock-hidden apps have regular windows（ソース変更記録：`41725ff4`）
- 2026-10-24｜v1.5.0（build 22）｜Build all apps with Developer ID signing and record verification（ソース変更記録：`aa6e829d`）
- 2026-10-24｜v1.5.0（build 22）｜Unify manual and login startup window behavior（ソース変更記録：`f8d68894`）
- 2026-10-23｜v1.5.0（build 22）｜Standardize accessibility settings assistance and prepare approved releases（ソース変更記録：`f042d344`）
- 2026-10-23｜v1.5.0（build 21）｜Publish individual app repository index and route About links（ソース変更記録：`b21db6b8`）
- 2026-10-23｜v1.5.0（build 21）｜Publish current app sources and GitHub links in About（ソース変更記録：`857ef286`）
- 2026-10-20｜v1.5.0（build 20）｜全アプリ：設定［起動・常駐］に「Dockとアプリケーションスイッチャーに表示しない」を追加（ソース変更記録：`454ed18d`）
- 2026-10-20｜v1.4.9（build 19）｜PasteInARow 1.4.9（build 19）：メインウインドウにバージョンを表示（ソース変更記録：`edcfad9d`）
- 2026-10-19｜v1.4.8（build 18）｜各アプリ：メインウインドウの［ヘルプ］ボタンを削除（ソース変更記録：`84f443ff`）
- 2026-10-17｜v1.4.8（build 18）｜各アプリの更新：設定の共有・ホットキー記録欄・対象外アプリなどを共通部品に（2026-10-16〜17）（ソース変更記録：`d490fb01`）
- 2026-10-15｜v1.4.4（build 14）｜各アプリの更新と一覧の整理（2026-10-14〜15）（ソース変更記録：`920a63be`）

既存の詳細：[README](PasteInARow/README.md)。

## PasteMatchStyle

- 2026-10-27｜v1.1.0（build 13）｜通常配布版：共通ホットキー欄をクリックして記録開始する方式へ反映し、［変更…］ボタンを廃止。既存のローカル変更も統合。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v1.1.0（build 12）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-25｜v1.1.0（build 12）｜Record Dock menu release build numbers and verified distribution history（ソース変更記録：`ccff0cc6`）
- 2026-10-25｜v1.1.0（build 11）｜Keep application menus available while Dock-hidden apps have regular windows（ソース変更記録：`41725ff4`）
- 2026-10-24｜v1.1.0（build 11）｜Build all apps with Developer ID signing and record verification（ソース変更記録：`aa6e829d`）
- 2026-10-24｜v1.1.0（build 11）｜Unify manual and login startup window behavior（ソース変更記録：`f8d68894`）
- 2026-10-23｜v1.1.0（build 11）｜Standardize accessibility settings assistance and prepare approved releases（ソース変更記録：`f042d344`）
- 2026-10-23｜v1.1.0（build 10）｜Publish individual app repository index and route About links（ソース変更記録：`b21db6b8`）
- 2026-10-23｜v1.1.0（build 10）｜Publish current app sources and GitHub links in About（ソース変更記録：`857ef286`）
- 2026-10-21｜v1.1.0（build 9）｜配布一覧と共通移行ルール・各アプリのアイコンを更新（ソース変更記録：`96e94012`）
- 2026-10-20｜v1.1.0（build 9）｜全アプリ：設定［起動・常駐］に「Dockとアプリケーションスイッチャーに表示しない」を追加（ソース変更記録：`454ed18d`）
- 2026-10-20｜v1.0.7（build 8）｜PasteMatchStyle 1.0.7（build 8）：メインウインドウにバージョンを表示（ソース変更記録：`e3db0f2d`）
- 2026-10-19｜v1.0.6（build 7）｜各アプリ：メインウインドウの［ヘルプ］ボタンを削除（ソース変更記録：`84f443ff`）
- 2026-10-17｜v1.0.6（build 7）｜各アプリの更新：設定の共有・ホットキー記録欄・対象外アプリなどを共通部品に（2026-10-16〜17）（ソース変更記録：`d490fb01`）

既存の詳細：[README](PasteMatchStyle/README.md)。

## PrefsPreset

- 2026-10-27｜v1.2.1（build 27）｜通常配布版：既存のローカル変更と共通部品を統合して再ビルド。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v1.2.1（build 23）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-25｜v1.2.1（build 23）｜Record Dock menu release build numbers and verified distribution history（ソース変更記録：`ccff0cc6`）
- 2026-10-25｜v1.2.1（build 22）｜Keep application menus available while Dock-hidden apps have regular windows（ソース変更記録：`41725ff4`）
- 2026-10-24｜v1.2.1（build 22）｜Build all apps with Developer ID signing and record verification（ソース変更記録：`aa6e829d`）
- 2026-10-24｜v1.2.0（build 21）｜Unify manual and login startup window behavior（ソース変更記録：`f8d68894`）
- 2026-10-23｜v1.2.0（build 21）｜Publish individual app repository index and route About links（ソース変更記録：`b21db6b8`）
- 2026-10-23｜v1.2.0（build 21）｜Publish current app sources and GitHub links in About（ソース変更記録：`857ef286`）
- 2026-10-20｜v1.2.0（build 20）｜全アプリ：設定［起動・常駐］に「Dockとアプリケーションスイッチャーに表示しない」を追加（ソース変更記録：`454ed18d`）
- 2026-10-20｜v1.1.16（build 19）｜PrefsPreset 1.1.16（build 19）：バージョン表示・ウィザードの項目の見直し（ソース変更記録：`e2243cdb`）
- 2026-10-17｜v1.1.14（build 17）｜各アプリの更新：設定の共有・ホットキー記録欄・対象外アプリなどを共通部品に（2026-10-16〜17）（ソース変更記録：`d490fb01`）
- 2026-10-15｜v1.1.9（build 12）｜各アプリの更新と一覧の整理（2026-10-14〜15）（ソース変更記録：`920a63be`）
- 2026-10-14｜v1.1.9（build 12）｜PrefsPreset 1.1.9: エッセンシャル設定、壁紙、Mighty Mouse、24時間表示ほか（ソース変更記録：`3ec1b1eb`）
- 2026-10-14｜v1.1.8（build 11）｜PrefsPreset 1.1.7〜1.1.8: 週の始まり、アプリのショートカット（別名で保存・しまう）（ソース変更記録：`a3474f26`）

既存の詳細：[README](PrefsPreset/README.md)。

## ProjectFolder

- 2026-10-27｜v1.12.0（build 28）｜通常配布版：共通ホットキー欄をクリックして記録開始する方式へ反映し、［変更…］ボタンを廃止。既存のローカル変更も統合。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v1.12.0（build 27）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-25｜v1.12.0（build 27）｜Record Dock menu release build numbers and verified distribution history（ソース変更記録：`ccff0cc6`）
- 2026-10-25｜v1.12.0（build 26）｜Keep application menus available while Dock-hidden apps have regular windows（ソース変更記録：`41725ff4`）
- 2026-10-24｜v1.12.0（build 26）｜Build all apps with Developer ID signing and record verification（ソース変更記録：`aa6e829d`）
- 2026-10-24｜v1.12.0（build 26）｜Unify manual and login startup window behavior（ソース変更記録：`f8d68894`）
- 2026-10-23｜v1.12.0（build 26）｜Standardize accessibility settings assistance and prepare approved releases（ソース変更記録：`f042d344`）
- 2026-10-23｜v1.12.0（build 25）｜Publish individual app repository index and route About links（ソース変更記録：`b21db6b8`）
- 2026-10-23｜v1.12.0（build 25）｜Publish current app sources and GitHub links in About（ソース変更記録：`857ef286`）
- 2026-10-20｜v1.12.0（build 23）｜全アプリ：設定［起動・常駐］に「Dockとアプリケーションスイッチャーに表示しない」を追加（ソース変更記録：`454ed18d`）
- 2026-10-20｜v1.11.6（build 22）｜ProjectFolder 1.11.6（build 22）：メインウインドウにバージョンを表示（ソース変更記録：`ffa006d9`）
- 2026-10-17｜v1.11.5（build 21）｜各アプリの更新：設定の共有・ホットキー記録欄・対象外アプリなどを共通部品に（2026-10-16〜17）（ソース変更記録：`d490fb01`）
- 2026-10-15｜v1.11.0（build 16）｜ProjectFolder 1.11.0：シンボリックリンクは1件ずつのときだけ（ソース変更記録：`db535698`）
- 2026-10-14｜v1.9.0（build 13）｜FolderMaker を ProjectFolder 1.9.0 に改名・機能追加（ソース変更記録：`8ac56d0e`）

既存の詳細：[README](ProjectFolder/README.md)。

## ScreenTake

- 2026-10-27｜v1.0.1（build 2）｜通常配布版：共通ホットキー欄をクリックして記録開始する方式へ反映し、［変更…］ボタンを廃止。既存のローカル変更も統合。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v1.0.1（build 2）｜アイコンをカチンコ（画面とポインタ入り）に変更：旧アイコンが日の丸に見えたため
- 2026-10-26｜v1.0.0（build 1）｜ScreenTake 1.0.0（build 1）を新規追加：画面・ウインドウ・音声・カメラの収録と簡易編集、ポインタは別レイヤー（ソース変更記録：`2251e28d`）

既存の詳細：[README](ScreenTake/README.md)。

## SettingsCourier

- 2026-10-27｜v1.3.2（build 9）｜通常配布版：既存のローカル変更と共通部品を統合して再ビルド。 ソースが配布済み版より古いため配置保留。

- 2026-10-26｜ソースのURLのみ｜設定「情報」の解説記事（note）リンクを公開済み個別記事へ更新。配布版1.4.2（13）のソース確認待ち、ビルド・配置は保留。

- 2026-10-26｜v1.4.2（build 13）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-25｜v1.3.2（build 9）｜Keep application menus available while Dock-hidden apps have regular windows（ソース変更記録：`41725ff4`）
- 2026-10-24｜v1.3.2（build 9）｜Build all apps with Developer ID signing and record verification（ソース変更記録：`aa6e829d`）
- 2026-10-24｜v1.3.2（build 9）｜Unify manual and login startup window behavior（ソース変更記録：`f8d68894`）
- 2026-10-24｜v1.3.2（build 9）｜SettingsCourier: record successful notary authentication and saved Safari draft（ソース変更記録：`2272d8a4`）
- 2026-10-24｜v1.3.2（build 9）｜SettingsCourier 1.3.2 build 9: prepare release and document verification blockers（ソース変更記録：`3973ab4b`）
- 2026-10-24｜v1.3.1（build 8）｜SettingsCourier 1.3.1（build 8）：「受け渡しフォルダー」の呼び名を「同期フォルダー」にそろえる（ソース変更記録：`62434b9c`）
- 2026-10-24｜v1.3.0（build 7）｜SettingsCourier 1.3.0（build 7）：まとめて書き出す・取り込む（ソース変更記録：`833c9ab5`）
- 2026-10-24｜v1.2.0（build 6）｜SettingsCourier 1.2.0（build 6）：一緒に運ぶファイルと Default Folder X のお気に入り（ソース変更記録：`d89cdb14`）
- 2026-10-24｜v1.1.0（build 5）｜SettingsCourier 1.1.0（build 5）：受け渡しフォルダーを「設定の共有」の同期フォルダーに統合（ソース変更記録：`cbf71fd1`）
- 2026-10-24｜v1.0.1（build 4）｜SettingsCourier 1.0.1（build 4）：取り込んだ直後に「新しい設定」と出続けるのを修正（ソース変更記録：`24a585ce`）
- 2026-10-24｜v1.0.0（build 3）｜SettingsCourier 1.0.0（build 3）を追加（ソース変更記録：`eb1b522f`）

既存の詳細：[README](SettingsCourier/README.md)。

## SettingsHop

- 2026-10-30｜v1.8.1（build 25）｜通常版：直前のシステム設定画面を保持する前面化処理とAirDrop直下の高速ズーム項目（キーなし）を含むソースの版・buildを更新。ビルド・公証・配布は未実施。

- 2026-10-29｜v1.8.0（build 24）｜呼び出しホットキーは1回でメイン表示、ダブルクリック間隔内の2回で閉じてシステム設定を開く。押しっぱなしのリピートを除外。公開・実キー動作は未確認。

- 2026-10-29｜v1.7.2（build 23）｜通常版検証用：ダブルタップで起動済みのシステム設定を直接前面化し、直前の画面を保持するよう修正。再ビルド・実機確認未実施。

- 2026-10-29｜v1.7.2（build 23）｜通常版の検証用変更：呼び出しキーの2回押しでメインを閉じシステム設定を開く。AirDropの下に高速ズームの範囲設定の入口を追加（キーなし、詳細到達は未確認）。公証・配布未実施。

- 2026-10-27｜v1.7.2（build 23）｜通常配布版：共通ホットキー欄をクリックして記録開始する方式へ反映し、［変更…］ボタンを廃止。既存のローカル変更も統合。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v1.7.2（build 23）｜設定「情報」の解説記事（note）リンクを公開済み個別記事へ更新。

- 2026-10-26｜v1.7.1（build 22）｜通常版：メインウインドウ右下の「直前のアプリ」表示を削除（Option＋クリックの動作は変更なし）。配置済み
- 2026-10-26｜v1.7.0（build 21）｜通常版：設定に［項目］タブを追加し、各項目の表示・非表示とキー（⌘1〜⌘9／なし）を編集できるように（設定の共有の対象）。配置済み
- 2026-10-26｜v1.6.0（build 20）｜通常版：プライバシーとセキュリティの「カメラ」「マイク」を追加（⌘キーなし、Option＋クリックで直前のアプリの行を選択）。配置済み
- 2026-10-26｜v1.5.2（build 19）｜通常版：「プライバシーとセキュリティ」を常に一番上から表示（アクセシビリティ許可時、`?Privacy` で開いてAXで一覧を先頭へスクロール）。配置済み
- 2026-10-26｜v1.5.1（build 18）｜通常版：メインウインドウのリサイズをなくし、中身の大きさに固定（NSHostingController の preferredContentSize）。配置済み
- 2026-10-26｜v1.5.0（build 17）｜SettingsHop 1.5.0（build 17）：プライバシーとセキュリティの「セキュリティ」欄へのリンクを追加（ソース変更記録：`0a96f820`）
- 2026-10-26｜v1.4.1（build 16）｜SettingsHop 1.4.1（build 16）：⌃⌥Q の2回押しを取りやめ、アイコンと余白を調整（ソース変更記録：`ec065133`）
- 2026-10-26｜v1.4.0（build 15）｜SettingsHop 1.4.0（build 15）：設定のホットキー説明を生成元（make-resources.py）で更新（ソース変更記録：`ce757e4a`）
- 2026-10-26｜v1.4.0（build 15）｜SettingsHop 1.4.0（build 15）：⌃⌥Q 1回でシステム設定、2回でウインドウ（ソース変更記録：`fd5366a9`）
- 2026-10-26｜v1.3.1（build 14）｜SettingsHop 1.3.1（build 14）：デフォルトのWebブラウザでポップアップのメニューを開く（ソース変更記録：`866099dd`）
- 2026-10-26｜v1.3.0（build 13）｜SettingsHop 1.3.0（build 13）：システム設定のよく使う画面を直接開く新規アプリ（ソース変更記録：`06465f17`）

既存の詳細：[README](SettingsHop/README.md)。

## ShotSorter

- 2026-10-27｜v1.1.0（build 3）｜通常配布版：共通ホットキー欄をクリックして記録開始する方式へ反映し、［変更…］ボタンを廃止。既存のローカル変更も統合。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-27｜v1.1.0（build 3）｜通常版：複数ウォッチフォルダー、PNGドロップで命名、Visionの文字をコメントとクリップボードへ出力。QRCode専用命名を削除。整形設定を設定画面へ移し改行を保持、範囲OCRの初期ホットキーを⌘⇧1へ変更。開発用ビルド、公証・配布は未実施。

- 2026-10-26｜v1.0.1（build 2）｜設定「情報」の解説記事（note）リンクを公開済み個別記事へ更新。

- 2026-10-26｜v1.0.0（build 1）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-26｜v1.0.0（build 1）｜ClipTidy・ShotSorter・FileSorter：リリース工程2の実機確認を記録（ソース変更記録：`e8abf214`）
- 2026-10-26｜v1.0.0（build 1）｜ShotSorter 1.0.0（build 1）：スクリーンショットの改名と範囲の文字認識の新規アプリ（ソース変更記録：`07848bbf`）

既存の詳細：[README](ShotSorter/README.md)。

## SiteMirror

- 2026-10-27｜v1.5.3（build 16）｜通常配布版：既存のローカル変更と共通部品を統合して再ビルド。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v1.5.3（build 16）｜設定「情報」の解説記事（note）リンクを公開済み個別記事へ更新。

- 2026-10-26｜v1.5.2（build 14）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-25｜v1.5.2（build 14）｜Record Dock menu release build numbers and verified distribution history（ソース変更記録：`ccff0cc6`）
- 2026-10-25｜v1.5.2（build 13）｜Keep application menus available while Dock-hidden apps have regular windows（ソース変更記録：`41725ff4`）
- 2026-10-24｜v1.5.2（build 13）｜Build all apps with Developer ID signing and record verification（ソース変更記録：`aa6e829d`）
- 2026-10-24｜v1.5.2（build 13）｜SiteMirror 1.5.2: add download comparisons and refine main window（ソース変更記録：`d2d9eac7`）
- 2026-10-24｜v1.4.2（build 9）｜Prepare SiteMirror 1.4.1 and VectorMate 2.19.2 with validation records（ソース変更記録：`2a403aff`）
- 2026-10-24｜v1.3.0（build 5）｜Unify manual and login startup window behavior（ソース変更記録：`f8d68894`）
- 2026-10-24｜v1.3.0（build 5）｜SiteMirror 1.3.0（build 5）：wget・HTTrack 相当の機能を追加（1.2.0 を含む）（ソース変更記録：`80893da2`）
- 2026-10-24｜v1.1.0（build 3）｜SiteMirror 1.1.0（build 3）：失敗の確認・上書き・記録ファイル（ソース変更記録：`44c9f32e`）
- 2026-10-24｜v1.0.0（build 1）｜SiteMirror 1.0.0（build 1）：Webサイトを相対リンクで保存する新しいアプリ（ソース変更記録：`b34995ef`）

既存の詳細：[README](SiteMirror/README.md)。

## SpreadsheetHelper

- 2026-10-27｜v1.5.0（build 19）｜通常配布版：共通ホットキー欄をクリックして記録開始する方式へ反映し、［変更…］ボタンを廃止。既存のローカル変更も統合。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v1.5.0（build 18）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-25｜v1.5.0（build 18）｜Record Dock menu release build numbers and verified distribution history（ソース変更記録：`ccff0cc6`）
- 2026-10-25｜v1.5.0（build 17）｜Keep application menus available while Dock-hidden apps have regular windows（ソース変更記録：`41725ff4`）
- 2026-10-24｜v1.5.0（build 17）｜Build all apps with Developer ID signing and record verification（ソース変更記録：`aa6e829d`）
- 2026-10-24｜v1.5.0（build 17）｜Unify manual and login startup window behavior（ソース変更記録：`f8d68894`）
- 2026-10-23｜v1.5.0（build 17）｜Standardize accessibility settings assistance and prepare approved releases（ソース変更記録：`f042d344`）
- 2026-10-23｜v1.5.0（build 16）｜Publish individual app repository index and route About links（ソース変更記録：`b21db6b8`）
- 2026-10-23｜v1.5.0（build 16）｜Publish current app sources and GitHub links in About（ソース変更記録：`857ef286`）
- 2026-10-20｜v1.5.0（build 15）｜全アプリ：設定［起動・常駐］に「Dockとアプリケーションスイッチャーに表示しない」を追加（ソース変更記録：`454ed18d`）
- 2026-10-20｜v1.4.5（build 14）｜SpreadsheetHelper 1.4.5（build 14）：ピボットテーブル・整形スペシャル・バージョン表示（ソース変更記録：`796363d8`）
- 2026-10-19｜v1.4.4（build 13）｜各アプリ：メインウインドウの［ヘルプ］ボタンを削除（ソース変更記録：`84f443ff`）
- 2026-10-17｜v1.4.4（build 13）｜SpreadsheetHelper 1.4.4（build 13）：CellCopyCleaner から改名、表の操作のショートカットを追加（ソース変更記録：`9a2fb1b4`）

既存の詳細：[README](SpreadsheetHelper/README.md)。

## VectorKeys

- 2026-11-01｜v1.21.0（build 38）｜通常版・検証用：コンポーネント所属カテゴリ強調、重複除外のグループ登録数、両モードのグループ順とカテゴリ順のドラッグ保存を追加。コンポーネント行選択のマウス経路・delegate・同期を補強。公証・配布未実施。

- 2026-11-01｜v1.20.2（build 37）｜通常版・検証用：アクション行全体のドラッグ開始を行末ハンドルへ移し、文字・余白からのクリック選択を改善。複数選択・チェック・ドラッグ移動の既存経路を保持。公証・配布未実施。

- 2026-11-01｜v1.20.1（build 36）｜通常版・検証用：アクションの右クリック複製を追加。構成・呼出し別の値と変数名・所属を保持し、ホットキー・使用履歴・KM連動を初期化。複数選択・Undo／Redo対応。公証・配布未実施。

- 2026-11-01｜v1.20.0（build 35）｜通常版・検証用：SW_ユーザー変数をファイル／コードから自動検出し、初期値付きの候補選択を追加。変数名による実行時初期値差し替えを反映。手入力・既存位置引数・保存済み設定・原本ファイルを保持。公証・配布未実施。

- 2026-11-01｜版・build未確定（次回更新向け）｜通常版・ソース実装：「スクリプトに渡す値」に変数名を追加。単純なvar宣言の数値・文字列・真偽値初期値を実行用コピーだけで差し替え。元ファイル保持、不存在・重複等を事前検出、名前なしの位置引数と既存設定を保持。ビルド更新・公証・配布未実施。

- 2026-11-01｜v1.19.0（build 34）｜通常版・検証用：アクションの各コンポーネントに「スクリプトに渡す値」と3欄を追加。呼出し別保存・ファイル／コード引数送信・並べ替え／解除追従。公証・配布未実施。

- 2026-11-01｜版・build未確定（次回更新向け）｜通常版・ソース実装：各コンポーネント呼出しに「スクリプトに渡す値」「値 1／値 2／値 3」を追加。ファイル／コードへ実行引数を渡し、保存・並べ替え・取り外しに追従。既存引数なし動作を保持。検証用アプリ更新・公証・配布は未実施。

- 2026-11-01｜v1.18.2（build 33）｜通常版・検証用：指定の自動31グループを整理しアクションを保持。旧版保存からの再移行で削除済みグループが復活しないよう外部記録を追加。コンポーネント分類と現行版の手動再作成を保持。公証・配布未実施。

- 2026-11-01｜v1.18.1（build 32）｜通常版・検証用：コンポーネント一覧の選択とドラッグをネイティブ処理へ統一。同値の分類更新による選択解除を修正。公証・配布未実施。

- 2026-11-01｜v1.18.0（build 31）｜通常版・検証用：機能点検で確認した名前変更対象、監視対象削除、画面遷移を修正。複数削除・カテゴリ一括変更・左グループ列での作成編集を追加。アクションの手動並べ替え、旧UIと4言語ヘルプを整理。公証・配布未実施。

- 2026-11-01｜v1.17.2（build 30）｜通常版・検証用：コンポーネントのドラッグ元・グループのドロップ先を行全幅に拡大。文字列の受け渡しを統一し、開始・進入・受信・適用を区別する診断ログを追加。ドラッグ実機は公証担当で再検証、公証・配布・公開は未実施。

- 2026-11-01｜v1.17.1（build 29）｜通常版・検証用：追加／削除時の更新通知の再帰クラッシュを修正。更新・保存・Undo経路を整理し、不要なホットキー再登録を抑制。コンポーネントはカテゴリ、アクションはグループに用語分離。コンポーネントを4カラム化し、複数選択・右クリック／ドラッグのグループ一括登録に対応。両モードの詳細を簡素化。公証・配布未実施。

- 2026-11-01｜v1.17.0（build 28）｜通常版・検証用：上部でコンポーネント／アクションの3列編集画面を切替。コンポーネント分類を独立し、ホットキーとグループのパネル設定をアクション側へ集約。既存設定を保持。公証・配布未実施。

- 2026-11-01｜v1.16.0（build 27）｜通常版・検証用：ファイル／ExtendScriptコードを共有コンポーネントへ分離し、アクションに複数を順序指定。グループ・パレット・既存設定を保持して移行。最近使ったスクリプト10件を追加。公証・配布未実施。

- 2026-10-31｜v1.15.1（build 26）｜通常版・検証用：パス常時表示、概要の独立した開閉、スクリプト情報のアニメーション短縮を反映。公証・配布未実施。

- 2026-10-31｜v1.15.0（build 25）｜通常版・検証用：右ペインをコンパクト化、ホットキー説明を削除、パレットの検索・ファイル名追加表示と検索欄の入力対応を追加。公証・配布未実施。

- 2026-10-31｜v1.14.1（build 24）｜通常版・検証用：情報更新の選択項目・選択グループ・全体の3範囲、既存ファイル名へのSCRIPT_DESCRIPTION_JA適用と手動名保護を追加。公証・配布未実施。

- 2026-10-31｜v1.14.0（build 23）｜通常版・検証用：任意ディバイダー、統計のスクリプト名・パス・列表示切替・ソート、SCRIPT_DESCRIPTION_JA命名（ユーザー名保持）、関連付けアプリでのソース表示を追加。公証・配布未実施。

- 2026-10-31｜v1.13.0（build 22）｜通常版・検証用：監視サブディレクトリの自動カテゴリ化オプション、除外フォルダー名の編集・保存を追加。初期除外single-function／backup。公証・配布未実施。

- 2026-10-31｜v1.12.0（build 21）｜通常版・検証用：手動タグと絞り込み、複数ウォッチフォルダーの再帰読み込み・フォルダー名タグの取り込みを追加。公証・配布未実施。

- 2026-10-29｜v1.11.0（build 20）｜通常版・検証用：⌘Delete、パレット名インライン編集、情報再読み込み、解説ページ・コードURL、Finder準拠の7色によるアイテム全体の背景色、Illustrator前面時のみのパレット表示を追加。単体・4言語検証PASS。実機操作・公証・配布は未確認。

- 2026-10-29｜v1.10.0（build 19）｜通常版：アイテム表示オプション・区切り線・選択ソート、カテゴリ右パネルへのパレット設定移動と3動作を実装。単体・4言語検証・署名付き検証ビルド成功。実機UI・公証・配布未実施。

- 2026-10-28｜v1.9.1（build 18）｜検証用：Quick Look・Finder表示・ソースコードを開くボタン、ホットキー欄の一行化（押し方ラベル非表示）、SCRIPT_NAME/VERSION/AUTHOR/RELEASED/UPDATED/README_JA/README_EN/ARTICLE_URLからのメタデータ補完を追加。SCRIPTMETA優先。初回公開と更新日を分離。テスト・署名検証、実機でQuick Look・一行表示・メタ情報表示を確認。公証・配置・公開未実施。

- 2026-10-28｜v1.8.1（build 14）｜検証用：詳細下部へ概要・メモ・版・URL・README・作者などの情報を追加。概要は開閉式、メモは項目ごとに保存。SCRIPTMETA読取と近傍README探索に対応。テスト・ビルド・署名検証、実機の情報表示確認済み。公証・配置・公開未実施。

- 2026-10-28｜v1.8.0（build 13）｜検証用：3カラムの幅調整と保存、カテゴリ別パレット表示ホットキー、アプリ版のアイコン下表示、SCRIPTMETAからのスクリプト版表示を追加。テスト・ビルド・署名検証合格。幅ドラッグ・版表示・設定画面を実機確認。公証・配置・公開未実施。

- 2026-10-28｜v1.7.0（build 12）｜検証用：カテゴリ別パレット、複数カテゴリ表示、実行ボタン、結果表示、位置・サイズ保存を追加。テスト・ビルド・署名検証合格。実機で表示と直書き実行の完了表示を確認。公証・配布・公開未実施。
- 2026-10-28｜v1.6.0（build 11）｜検証用：コード欄を拡幅し、名前と実行ボタンを上段へ配置。追加操作を集約し、説明と履歴を開閉式に整理。実機表示とユーザーの外観確認済み。公証・配布・公開未実施。
- 2026-10-28｜v1.6.0（build 10）｜検証用：コード欄上部の重複見出しを削除。ビルド・署名検証合格。公証・配布・公開未実施。
- 2026-10-28｜v1.6.0（build 9）｜検証用：JavaScript直書き・保存・編集・実行を追加。Illustrator 2026で提示コードによるカーニングのメトリクス変更を実機確認。公証・配布・公開未実施。

- 2026-10-27｜v1.5.1（build 8）｜設定の共有タブに書き出し・読み込み・同期を追加。ホットキー全体の有効状態・使用回数表示・並び順を共有。一覧・実ファイル・Mac固有値は除外。公証・配布未実施。

- 2026-10-27｜v1.5.0（build 7）｜通常配布版：ユーザーの明示指示により、このMacで版・buildを確定。スクリプト専用化のビルド・自動テスト・Apple公証通過。旧版バックアップ後に両配置先の署名・全内容一致と/Applications起動を確認。設定差分なし。実キー・Illustrator実行は未確認。

- 2026-10-27｜次版未確定（現行v1.4.0／build 6で検証）｜スクリプト専用化：メニューコマンドの追加・選択・実行、専用権限設定、同梱コマンド表を削除。旧メニュー手順はデータを保持して項目全体の実行とキー登録を止める。混在KMマクロも全体をスキップ。公証・配置は未実施。

- 2026-10-26｜v1.4.0（build 6）｜アイテムを手順の並びに（スクリプトの実行・メニューコマンドの実行を挿入・並べ替え・削除）。メニューコマンドはIDで実行し、IDで動かないものはメニュー項目名でアクセシビリティ経由で押す。KM取り込みで複数手順・executeMenuCommand・メニュー選択に対応。/ApplicationsとLatest Buildsへ配置。

- 2026-10-27｜v1.3.1（build 5）｜通常配布版：共通ホットキー欄をクリックして記録開始する方式へ反映し、［変更…］ボタンを廃止。既存のローカル変更も統合。 ソースが配布済み版より古いため配置保留。

- 2026-10-26｜v1.3.1（build 5）｜主画面の見出しを「Illustratorでスクリプトを高速実行」に（4言語）。［ツール］＞［アイテム名の検索と置換…］に⌘F。/ApplicationsとLatest Buildsへ配置。
- 2026-10-26｜v1.3.0（build 4）｜3カラム（カテゴリ・一覧・詳細）とカテゴリの作成・名前変更・削除・振り分け（KMのグループ名をカテゴリに）。ホットキーの押し方（1回／2回、KMの2回タップを引き継ぎ）。一覧の並べ替え（手動・名前順・ショートカット順）。詳細欄の見出しを左列に。「使用回数を表示」。ホットキー欄はクリックで記録し［変更…］ボタンを廃止（共通部品）。複数選択（まとめてドラッグ・カテゴリ変更・削除）、ドロップ先のカテゴリを反転表示、［ツール］＞［統計…］（使用順・カテゴリ付き）［アイテム名の検索と置換…］［KMマクロのナンバリングを削除］［KMマクロをオフ／オンに］。⌘Zで削除・名前変更・カテゴリ変更・取り込みを取り消し、削除時はImportedの.jsxをゴミ箱へ。重なるUIを整理（上の追加ボタン・詳細の有効チェック・設定のホットキータブを廃止、使用回数の表示は［表示］メニューへ）。/ApplicationsとLatest Buildsへ配置。
- 2026-10-26｜v1.2.0（build 3）｜Keyboard Maestroの書き出し（.kmmacros）をドラッグ／⌘Iで取り込み。スクリプトを1つ実行するだけのマクロの名前・ホットキー・オン／オフを引き継ぎ、マクロ内のコードはImportedに.jsxで保存（MaestroPackのスクリプトは読まない）。/ApplicationsとLatest Buildsへ配置。
- 2026-10-26｜v1.1.0（build 2）｜使った回数と最終実行日時を一覧・詳細欄に表示（エラーなく終わった実行を数える）。ホットキー欄のクリックで記録開始。/ApplicationsとLatest Buildsへ配置。
- 2026-10-26｜v1.0.0（build 1）｜新規。登録した.jsxをIllustrator前面時だけ効くショートカットで実行。/ApplicationsとLatest Buildsへ配置（公証・公開は未実施）。

## VectorMaestro

- 2026-10-26｜v1.1.0（build 2）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-26｜v1.1.0（build 2）｜VectorMaestro 1.1.0（build 2）：アプリ内でマクロを編集できるように（ソース変更記録：`d03ea4fb`）
- 2026-10-26｜v1.0.0（build 1）｜VectorMaestro 1.0.0（build 1）：KMのIllustratorマクロを取り込んで実行する新規アプリ（ソース変更記録：`ef5630e0`）

既存の詳細：[README](VectorMaestro/README.md)。

## VectorMate

- 2026-11-01｜v2.20.0（build 82）｜通常版：VectorFX 1.3.0 を「アピアランス」タブ・アピアランスパレットとして移植（49項目、3Dカテゴリ、⌃A、文字入力中の抑止、カラー、しくみ）。オープンパスにするは同梱 openpath.ai のグラフィックスタイル「オープンパス化」を取り込んで適用（実機確認済み）。単位セットに裁ち落とし（実機確認済み）。基本UIでアプリケーションバーの前にフレームを切る。メインウインドウ下のボタン名、クイック環境設定パレットの幅、設定の［ホットキー］［環境設定セット］［設定の共有］の見出し統一と説明文の削除。開発用検証ビルド。アピアランスの各項目の実機・公証・配置・公開は未実施。
- 2026-10-27｜v2.19.2（build 81）｜通常配布版：共通ホットキー欄をクリックして記録開始する方式へ反映し、［変更…］ボタンを廃止。既存のローカル変更も統合。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v2.19.2（build 80）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-25｜v2.19.2（build 80）｜Record Dock menu release build numbers and verified distribution history（ソース変更記録：`ccff0cc6`）
- 2026-10-25｜v2.19.2（build 79）｜Keep application menus available while Dock-hidden apps have regular windows（ソース変更記録：`41725ff4`）
- 2026-10-24｜v2.19.2（build 79）｜Prepare SiteMirror 1.4.1 and VectorMate 2.19.2 with validation records（ソース変更記録：`2a403aff`）
- 2026-10-24｜v2.19.1（build 78）｜Unify manual and login startup window behavior（ソース変更記録：`f8d68894`）
- 2026-10-23｜v2.19.1（build 78）｜Standardize accessibility settings assistance and prepare approved releases（ソース変更記録：`f042d344`）
- 2026-10-23｜v2.19.1（build 77）｜Publish current app sources and GitHub links in About（ソース変更記録：`857ef286`）
- 2026-10-21｜v2.19.1（build 76）｜VectorMate 2.19.1（build 76）：関連付けタブに実際に開く方を表示（ソース変更記録：`88cce993`）
- 2026-10-20｜v2.19.0（build 75）｜全アプリ：設定［起動・常駐］に「Dockとアプリケーションスイッチャーに表示しない」を追加（ソース変更記録：`454ed18d`）
- 2026-10-20｜v2.18.5（build 74）｜VectorMate 2.18.5（build 74）：クイック変形・環境設定セット・同期タブの拡充（ソース変更記録：`46b8ed97`）
- 2026-10-19｜v2.7.1（build 50）｜各アプリ：メインウインドウの［ヘルプ］ボタンを削除（ソース変更記録：`84f443ff`）
- 2026-10-19｜v2.7.1（build 50）｜VectorMate 2.7.1（build 50）：「ツール」タブに選択ツールのダブルタップとツールに合わせたパネル表示（ソース変更記録：`b8a2218a`）
- 2026-10-18｜v2.6.1（build 48）｜VectorMate 2.6.1（build 48）：単位の高速切り替え・アプリ起動のホットキー・「その他」タブ（ソース変更記録：`83748f84`）

既存の詳細：[README](VectorMate/README.md)。

## YohakuTrimmer

- 2026-10-27｜v1.2.0（build 13）｜通常配布版：共通ホットキー欄をクリックして記録開始する方式へ反映し、［変更…］ボタンを廃止。既存のローカル変更も統合。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v1.2.0（build 12）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-25｜v1.2.0（build 12）｜Record Dock menu release build numbers and verified distribution history（ソース変更記録：`ccff0cc6`）
- 2026-10-25｜v1.2.0（build 11）｜Keep application menus available while Dock-hidden apps have regular windows（ソース変更記録：`41725ff4`）
- 2026-10-24｜v1.2.0（build 11）｜Build all apps with Developer ID signing and record verification（ソース変更記録：`aa6e829d`）
- 2026-10-24｜v1.2.0（build 11）｜Unify manual and login startup window behavior（ソース変更記録：`f8d68894`）
- 2026-10-23｜v1.2.0（build 11）｜Standardize accessibility settings assistance and prepare approved releases（ソース変更記録：`f042d344`）
- 2026-10-23｜v1.2.0（build 10）｜Publish individual app repository index and route About links（ソース変更記録：`b21db6b8`）
- 2026-10-23｜v1.2.0（build 10）｜Publish current app sources and GitHub links in About（ソース変更記録：`857ef286`）
- 2026-10-20｜v1.2.0（build 9）｜全アプリ：設定［起動・常駐］に「Dockとアプリケーションスイッチャーに表示しない」を追加（ソース変更記録：`454ed18d`）
- 2026-10-20｜v1.1.6（build 8）｜YohakuTrimmer 1.1.6（build 8）：バージョン表示と ⌘Tab・Dock の表示条件（ソース変更記録：`a0684e5e`）
- 2026-10-17｜v1.1.4（build 6）｜各アプリの更新：設定の共有・ホットキー記録欄・対象外アプリなどを共通部品に（2026-10-16〜17）（ソース変更記録：`d490fb01`）
- 2026-10-14｜v1.0.0（build 1）｜ワークスペース整理（2026-10-14）：資料をDocsへ、README追加、一覧を25本に（ソース変更記録：`183ed4c7`）
- 2026-10-14｜v1.0.0（build 1）｜新規アプリ FolderMaker・IncrementPaste・PasteMatchStyle・YohakuTrimmer を追加（ソース変更記録：`dcc7741a`）

既存の詳細：[README](YohakuTrimmer/README.md)。

## note2markdown

- 2026-10-27｜v1.3.0（build 14）｜通常配布版：既存のローカル変更と共通部品を統合して再ビルド。 Apple公証通過、旧版バックアップ後に両配置先の署名・全内容一致と/Applicationsからの起動を確認。全機能実機検証は未確認。

- 2026-10-26｜v1.3.0（build 13）｜ソースの現在版を記録。これは配布・公開の完了記録ではありません。
- 2026-10-25｜v1.3.0（build 13）｜Record Dock menu release build numbers and verified distribution history（ソース変更記録：`ccff0cc6`）
- 2026-10-25｜v1.3.0（build 12）｜Keep application menus available while Dock-hidden apps have regular windows（ソース変更記録：`41725ff4`）
- 2026-10-24｜v1.3.0（build 12）｜Build all apps with Developer ID signing and record verification（ソース変更記録：`aa6e829d`）
- 2026-10-24｜v1.3.0（build 12）｜Unify manual and login startup window behavior（ソース変更記録：`f8d68894`）
- 2026-10-23｜v1.3.0（build 12）｜Standardize accessibility settings assistance and prepare approved releases（ソース変更記録：`f042d344`）
- 2026-10-23｜v1.3.0（build 11）｜Publish current app sources and GitHub links in About（ソース変更記録：`857ef286`）
- 2026-10-20｜v1.3.0（build 10）｜全アプリ：設定［起動・常駐］に「Dockとアプリケーションスイッチャーに表示しない」を追加（ソース変更記録：`454ed18d`）
- 2026-10-20｜v1.2.0（build 9）｜note2markdown 1.2.0（build 9）：ログインして有料部分を読み込み・サイトをエクスポート（ソース変更記録：`4a0b9af0`）
- 2026-10-19｜v1.1.4（build 6）｜各アプリ：メインウインドウの［ヘルプ］ボタンを削除（ソース変更記録：`84f443ff`）
- 2026-10-17｜v1.1.4（build 6）｜各アプリの更新：設定の共有・ホットキー記録欄・対象外アプリなどを共通部品に（2026-10-16〜17）（ソース変更記録：`d490fb01`）
- 2026-10-15｜v1.1.2（build 4）｜各アプリの更新と一覧の整理（2026-10-14〜15）（ソース変更記録：`920a63be`）
- 2026-10-15｜v1.1.2（build 4）｜note2markdown 1.1.2（build 4）：ブラウザーからの読み込み・ドラッグ＆ドロップ・⌘Return（ソース変更記録：`a0be4aad`）

既存の詳細：[README](note2markdown/README.md)。

### NotMyType / NotMyType Lite 検証用更新

- 2026-10-27｜v1.62.1（build 102）｜NotMyType：アクティブ切替の進捗表示、ライブラリ矢印修正、字形16分類とコピー形式を更新。検証用。
- 2026-10-27｜v1.9.0（build 25）｜NotMyType Lite：アクティブ／非アクティブ操作をトグル化し、進捗を表示。検証用。

## InsertSnippets

- 2026-10-27｜v1.11.2（build 28）｜通常配布版：共通部品を反映して再ビルド。Apple公証通過、両配置先の署名・全内容一致と/Applications起動を確認。全機能実機検証は未確認。

## PodiumAssist

- 2026-11-28｜v3.3.19（build 105）｜開発確定用。ビルド中の全アプリ共通ソース同期を除き、確定済みソースを使用。Caps Lock補助ツールも本体と同じ証明書で署名。Keynote状態取得修正を含む。

- 2026-11-26｜v3.3.19（build 104）｜Keynoteを前面にして再生メニューを開き、更新済みの操作可否・選択状態を取得。状態更新時のフォーカス往復による再帰更新を抑制。

- 2026-11-25｜v3.3.19（build 103）｜Keynoteタブの「再生」にフルスクリーン表示／ウインドウ表示のラジオボタンを追加。Keynoteのメニューを操作して変更結果を確認。

- 2026-11-18｜v3.3.19（build 102）｜基本の「集中を妨げるもの」にCaps Lockインジケータの非表示を追加。管理者認証・再起動が必要、関連カーソル表示にも影響。変更前の対象設定を保持しOFFで復元。検証版。

- 2026-11-14｜v3.3.19（build 101）｜最大・最小の共通目盛りを1〜15倍へ変更。大小関係を越えた操作では相手側も同値へ調整。保存値は表示時に変更しない。

- 2026-11-14｜v3.3.19（build 100）｜最大・最小拡大率のスライダーを共通の固定1〜40倍に統一し、端点を表示。大小関係は操作確定時に制限。検証用ビルド。

- 2026-11-01｜v3.3.19（build 99）｜ズーム詳細のAXスクロールが失敗／移動しない場合、表示領域内の余白で通常のピクセルスクロールへ切替。前面アプリと表示領域を検証し、ポインターを復元。公証Macの98診断座標を回帰テストへ追加。アイコンは既存の黄・白・茶を維持したフラットな正面構図へ変更。実機再確認待ち。

- 2026-11-01｜v3.3.19（build 98）｜ズーム倍率のAX識別子が親要素にある場合は配下のスライダーを解決。つまみも子孫から取得。失敗段階、値域、表示領域、スクロール結果、ドラッグ前後値をローカル診断記録へ出力。97の公証Mac実機不具合は再検証待ち。

- 2026-11-01｜v3.3.19（build 97）｜ズーム倍率の操作前に詳細画面内のスライダーをスクロール表示。つまみを役割で特定し、画面外へのドラッグを防止。失敗時は詳細画面をキャンセルし、成功時は保存後の倍率を照合。開発用検証版。公証・配布は別工程。

- 2026-10-29｜v3.3.19（build 91）｜通常配布版準備：画面サイズからズーム倍率を設定する自動設定、キーボードバックライト輝度の操作を追加。ポインターサイズを「基本」タブへ移動。版・buildは開発側確定値を維持。公証・配置・公開は検証記録へ記載。

- 2026-10-27｜v3.3.19（build 85）｜通常配布版：共通部品を反映して再ビルド。Apple公証通過、両配置先の署名・全内容一致と/Applications起動を確認。全機能実機検証は未確認。

## QuickIconExporter

- 2026-10-27｜v1.2.0（build 42）｜通常配布版：共通部品を反映して再ビルド。Apple公証通過、両配置先の署名・全内容一致と/Applications起動を確認。全機能実機検証は未確認。

## SVGExporter

- 2026-10-27｜v1.2.4（build 10）｜通常配布版：共通部品を反映して再ビルド。Apple公証通過、両配置先の署名・全内容一致と/Applications起動を確認。全機能実機検証は未確認。

- 2026-10-27｜バージョン・build未割当（未ビルド）｜NotMyType／Lite：重複解決でユーザーのFontsフォルダー、共通Fontsフォルダーを優先し、手動指定を保持。

- 2026-10-28｜バージョン・build未割当（未ビルド）｜NotMyType／Lite：サイドバーのドロップ先を最低32ptの高さに広げ、背景と枠で強調。

- 2026-10-28｜v1.63.0（build 103）｜NotMyType通常版：共通サンプルテキストによるカード比較を追加。Fontsフォルダーの重複優先とドロップハイライト拡大を含む検証用ビルド。

- 2026-10-28｜バージョン・build未割当（未ビルド）｜NotMyType通常版：文字サイズとカードサイズの調整を両方表示し、独立して保存。

- 2026-10-28｜バージョン・build未割当（未ビルド）｜NotMyType通常版：カード表示にPostScript名の表示設定が反映されない不具合を修正。

- 2026-10-28｜バージョン・build未割当（未ビルド）｜NotMyType通常版：カードのダブルクリックでそのフォントだけのカード画面を開く機能を追加。

- 2026-10-28｜バージョン・build未割当（未ビルド）｜NotMyType通常版：単独画面に日本語／英語／カスタムの長文プレビュー、文字サイズ・行間・カラム数の調整を追加。

- 2026-10-28｜v1.63.1（build 104）｜NotMyType通常版：カードから回転して単独プレビューへ切替。ほかのUIを隠し、戻る／Escで一覧へ復帰。文字・カードサイズ、PostScript名、長文・段組みの調整を含む検証版。

- 2026-10-28｜バージョン・build未割当（未ビルド）｜NotMyType通常版：単独プレビューのオプションを初期表示に変更。

- 2026-10-28｜バージョン・build未割当（未ビルド）｜NotMyType通常版：カードフォーカス表示の表示切替を削除し、行間1.0を文字サイズと同じ行送りに修正。

- 2026-10-28｜バージョン・build未割当（未ビルド）｜NotMyType通常版：カードフォーカス表示に白地に黒／黒地に白／カスタム配色を追加。

- 2026-10-28｜バージョン・build未割当（未ビルド）｜NotMyType通常版：カードフォーカス表示の「テキスト」ラベルを非表示。

- 2026-10-28｜バージョン・build未割当（未ビルド）｜NotMyType通常版：カードフォーカス表示のフォント名の下にウエイト・PostScript名を表示。

- 2026-10-28｜バージョン・build未割当（未ビルド）｜NotMyType通常版：カードフォーカス表示にpaltのON／OFFを追加。

- 2026-10-28｜v1.63.2（build 105）｜NotMyType通常版：カードフォーカス表示の配色・palt・フォント情報を追加し、行送りとオプションの初期表示を修正。検証用。

- 2026-10-28｜バージョン・build未割当（未ビルド）｜NotMyType通常版：行間初期値を1.0に変更し、段落前／後のアキを独立追加。

- 2026-10-28｜バージョン・build未割当（未ビルド）｜NotMyType通常版：カード表示から⌘Returnでカードフォーカス表示へ切替。

- 2026-10-28｜v1.63.3（build 106）｜NotMyType通常版：段落前後のアキを独立追加、行間初期値1.0、⌘Returnによるカードフォーカス表示。検証用。

- 2026-10-28｜バージョン・build未割当（未ビルド）｜NotMyType通常版：段落前後のアキを「段落間のアキ」1つに統合。

- 2026-10-28｜バージョン・build未割当（未ビルド）｜NotMyType通常版：カードフォーカス表示のプレビューオプションを右側へ移動。

- 2026-10-28｜バージョン・build未割当（未ビルド）｜NotMyType／Lite：サイドバーの項目間隔を元に戻し、ドロップ判定とハイライトだけを上下へ拡張。

- 2026-10-28｜バージョン・build未確定（未ビルド）｜NotMyType通常版・Lite版：サイドバーカテゴリ名のクリックで開閉、Option＋クリックで全カテゴリを同じ状態に開閉。

- 2026-10-28｜版・build未確定（未ビルド）｜NotMyType通常版・Lite版：すべてのカテゴリ見出しをライブラリと同じボタン行に統一。

## 2026-10-29 PodiumAssist / MightyEdit 公開検証済み

PodiumAssist 3.3.19（91）・MightyEdit 0.3.4（117）の配布版実機確認はユーザー回答で正常。署名/公証/配置/GitHub/note公開DL検証成功。個別リポジトリ単体再ビルドと開発Mac現物版は未確認。詳細: Shared/BuildTools/ReleaseRecords/20261029-PodiumAssist-MightyEdit.md。

- 2026-10-30｜NotMyType v1.63.3（106、ユーザー指定）｜評価閾値修正版f2862bbのアプリ/DMG公証・両配置・GitHub/note公開と両公開先実DL照合成功。詳細 Shared/BuildTools/ReleaseRecords/20261030-NotMyType106-rating-threshold.md。全機能実キー・Intel実機は未確認。

## PodiumAssist build92 公開 — 2026-10-30T10:42:32.323443+09:00

GitHub Release・既存noteへ3.3.19（92）公証DMGを公開。公開実ダウンロードSHA・内包版/build・署名・公証一致。/Applications・Latest Buildsの全内容一致を再確認。F3実機操作と開発Mac現物版は未確認。全体Doneにはしない。詳細: Shared/BuildTools/ReleaseRecords/20261030-PodiumAssist-build92-publication.md。

## 全更新公証・実機確認で公開停止 2026-11-01T02:20:31.909918+09:00

PodiumAssist3.3.19（96）とVectorKeys1.16.0（27）の確定ソースビルド・署名・app/DMG公証Accepted・内包検証は成功。実機でPodiumのズーム自動設定失敗、VectorKeysコンポーネント追加のdidset再帰クラッシュを確認。後続公開停止。両配置先を直前のPodium95/VectorKeys20へ復元し署名・公証・内容・再起動確認。全体未完了。詳細: Shared/BuildTools/ReleaseRecords/20261101-AllUpdates-blocked.md。


## 2026-11-01T02:36:22.370028+09:00 両開発チャット修正依頼・PodiumAssist97再試験
両チャットに修正依頼送付済み。PodiumAssist97（2348ac42）は再公証成功、/Applications実機で自動設定2回失敗。設定値の変更なし。両配置先は95へ復元し署名/公証/内容一致/起動確認。開発側build98再修正中。VectorKeysはbuild29確定待ち。Latest DMG・Release・note公開は前提失敗のため停止、全体完了にしない。証跡 Shared/ReleasePreparation/20261101-AllUpdates/PodiumAssist97-022900/REPORT.md。


## 2026-11-01T02:45:01.425621+09:00 VectorKeys29 retest
MacBookPro13-M5-2025.local. Source cced17500df7e29e1c5a8e523a971548fb159af0, 1.17.1 (29). Stages3-5 passed. Stage6 /Applications: code add/edit, multi-selection, batch menu registration and one-step Undo passed; previous recursion crash did not recur. Component-to-group drag registration remains unconfirmed after repeated attempts. Requested full-row hit regions and diagnostic build30 from development. All QA components/categories/groups/actions cleaned through UI; original empty library restored. Both destinations restored to signed/notarized 1.11.0(20), content equality and /Applications launch verified. Backup Shared/Backups/Build/20261101-021711-682943. Rejected29 preserved in /Users/takano/Git/macos-apps/Shared/ReleasePreparation/20261101-AllUpdates/VectorKeys29-023828/RejectedDeployment. Evidence: vector-rollback.json, ui-checks.json. Stages7-11 unperformed; individual GitHub repository404 also awaits user response. Stage12 updated provisionally; overall incomplete. PodiumAssist destinations currently3.3.19(95), public GitHub remains92; development Mac install unknown.


## 2026-11-01T02:47:12.524474+09:00 PodiumAssist99 intermediate
MacBookPro13-M5-2025.local. Source5082c0695e8b7ff054bb3205be0401fdba1e982f, 3.3.19(99). Stages3-5 passed: six regression tests, four-language check, Developer ID signing, app/DMG Accepted, stapler/Gatekeeper, readonly DMG content validation. Both /Applications and Latest Builds installed99, full contents equal, signing/notarization/launch verified. Five presets semantically preserved. Feature UI test UNCONFIRMED: Mac locked; manual unlock requested. Do not treat launch as zoom-function verification. Stage7 DMG Latest and stages8-11 publication unchanged/unperformed. GitHub public remains3.3.19(92). Development Mac installed version unknown. Backup/deployment evidence in /Users/takano/Git/macos-apps/Shared/ReleasePreparation/20261101-AllUpdates/PodiumAssist99-024316/Deployment and deployment-results.json; old95 original backup retained. VectorKeys currently installed1.11.0(20); 1.17.2(30) tests/notarization in progress, unpublished. Overall incomplete.


## 2026-11-01T02:48:41.924041+09:00 Repair handoff and release hold
Execution Mac: MacBookPro13-M5-2025.local. Both existing development chats received repair requests and returned fixed commits. PodiumAssist3.3.19(99), SHA5082c0695e8b7ff054bb3205be0401fdba1e982f: stages3-5 SUCCESS; both destinations99, signature/stapler/Gatekeeper/content equality/launch/presets5 verified. Feature UI test NOT PERFORMED because Mac locked. VectorKeys1.17.2(30), SHA516dc6f556f31faf49eb4a63e9f53b6c7003c2a5: source/tests/build/signature SUCCESS; app notarization BLOCKED: notarytool reported No Keychain password item found for profile swwwitch-notary after Mac locked. Do not infer missing signing key or replace identity. DMG/deployment/UI/publication NOT PERFORMED. Both installed VectorKeys destinations remain1.11.0(20). Earlier29 code-add/edit/multi-selection/batch-register/Undo passed, component drag unconfirmed;29 rejected copies and original20 backups preserved. No new DMG entered Notarized DMGs/Latest, no new Release/note published. Stage12 provisional versions updated, development Mac installs unknown. User asked to unlock Mac manually and to identify/authorize new VectorKeys repository because oldURL404. Overall INCOMPLETE; Projects must remain open/In Progress.
Resume exact99/30, do not increment versions on notarization Mac; revalidate source/artifact and resume saved profile after unlock, then installed feature tests before Latest DMG and publication. Source/archive/evidence/backups remain under /Users/takano/Git/macos-apps/Shared/ReleasePreparation/20261101-AllUpdates.


## 2026-11-01T04:22:31.944568+09:00 Current release state

PodiumAssist3.3.19(99): /Applications, Latest Builds, Latest DMG, GitHub public and note public now99. Developer ID/app+DMG notarization/content equality/installed automatic+manual zoom/presets5 passed. Both public actual downloads match SHA256 3c76d5e436fb2901120f97eaf2a16a53b5b6270d0cbb84b704a92f060ad4941a. Release https://github.com/swwwitch/PodiumAssist/releases/tag/v3.3.19-build99; note https://note.com/swwwitch/n/n084fa4c99650. Evidence /Users/takano/Git/macos-apps/Shared/ReleasePreparation/20261101-AllUpdates/PodiumAssist99-024316. Historical/development-Mac unknowns retained; max zoom restoration delta0.014119 documented.

VectorKeys1.17.2(30): source/tests/build/signing/app+DMG notarization SUCCESS after unlock. /Applications and Latest Builds are30; launch/content/signature/notarization verified. New code-add/edit passed. Drag begins but no drop/apply observed in automation. Manual user drag requested; one harmless Release QA component remains for that check. Latest DMG/Release/note publication NOT PERFORMED pending result. New PUBLIC repository created under explicit user authorization: https://github.com/swwwitch/VectorKeys (initial README only). Source prepared locally in /Users/takano/Git/macos-apps/Shared/ReleasePreparation/20261101-AllUpdates/VectorKeys30-024701/public-repo, not pushed. Original20 backup retained; same sourceSHA/build30 will be resumed.

Development Mac installed versions NOT VERIFIED. Overall INCOMPLETE; queue/Projects not Done. Structured stage/evidence record: /Users/takano/Git/macos-apps/Shared/ReleasePreparation/20261101-AllUpdates/current-state.json.


## 2026-11-01T05:33:30.860347+09:00 VectorKeys30 installed QA passed / publication access blocked
Execution Mac MacBookPro13-M5-2025.local. User confirmed manual component drag creates one referenced action. Native pasted code persisted, exact /Applications app quit/relaunch retained it, QA data cleaned to original empty library. Both /Applications and Latest Builds remain1.17.2(30), Developer ID/notarization/content equality verified. Latest DMG30 updated with SHA2565c15b305817d239844552593b7c10a170cd3b7b8df7e2413620e1c5aa1115d82; list/checksums/Records updated. Source SHA516dc6f556f31faf49eb4a63e9f53b6c7003c2a5 unchanged. Standalone extracted-repository build passed. Public source tree547d0ff3a3ca4a8a156040ae0e98c4a66f097ddb ready locally; not pushed. GitHub new repo exists but git push403 and connector create_blob403 Resource not accessible by integration. Safari installation174439552 authentication open; user asked to add only VectorKeys while keeping existing selections. Release/note/public download stages NOT PERFORMED; article and common header ready locally. No duplicate Projects item created, overall incomplete. Development Mac installed version unknown. Preserve original20 backups. Evidence /Users/takano/Git/macos-apps/Shared/ReleasePreparation/20261101-AllUpdates/VectorKeys30-024701/NotarizationRetry.


## 2026-11-01T15:04:05.109366+09:00 公証ビルド6本 作成済み（配置・公開未実施）
- VectorFX 1.3.0 (5): Developer ID/app+DMG Accepted/stapler/Gatekeeper/readonly DMG integrity verified; source f11038f259d80bfee14750bc3a3ca0919aa8f47f
- VectorKeys 1.18.0 (31): Developer ID/app+DMG Accepted/stapler/Gatekeeper/readonly DMG integrity verified; source f11038f259d80bfee14750bc3a3ca0919aa8f47f
- VectorMate 2.20.0 (82): Developer ID/app+DMG Accepted/stapler/Gatekeeper/readonly DMG integrity verified; source f11038f259d80bfee14750bc3a3ca0919aa8f47f
- TextLens 1.1.0 (2): Developer ID/app+DMG Accepted/stapler/Gatekeeper/readonly DMG integrity verified; source e63f3b7c8fd57d4dd1982ca21bfddf41c218fe23
- FileSorter 1.1.0 (3): Developer ID/app+DMG Accepted/stapler/Gatekeeper/readonly DMG integrity verified; source e63f3b7c8fd57d4dd1982ca21bfddf41c218fe23
- PasteMaestro 1.1.0 (3): Developer ID/app+DMG Accepted/stapler/Gatekeeper/readonly DMG integrity verified; source 06d61f52f9e732f25b13290943eb8e6addc68771
記録: /Users/takano/Git/macos-apps/Shared/BuildTools/ReleaseRecords/NewNotarized-20261101-145407.md。実機・配置・公開は未実施、全体リリース完了にしない。

## 6本の配置・起動確認 2026-11-01T16:02:27.684132+09:00

実行Mac: MacBookPro13-M5-2025.local。成功: 既存Bundle ID照合、旧アプリと設定保全、/Applications と /Users/takano/sw Dropbox/takano masahiro/Dropbox-shared/sw_app-Latest Builds への配置、両配置先の版・build・全内容一致、署名・stapler・Gatekeeper、/Applications版の起動継続と画面表示、配置直後は既存設定キー変更なし。画面確認後、FileSorterのウインドウ位置と設定選択タブのみ変化し、ルール等の既存設定値は保持。新規追加の初期設定は既存値の変更と区別。

| アプリ | 両配置先の版（build） | 起動・画面確認 |
|---|---|---|
| VectorFX | 1.3.0（5） | 1.3.0（5）メイン画面確認 |
| VectorKeys | 1.18.0（31） | 1.18.0（31）、既存0コンポーネントと選択状態保持 |
| VectorMate | 2.20.0（82） | 2.20.0（82）基本UI表示確認。Illustrator操作は未実施 |
| TextLens | 1.1.0（2） | 1.1.0（2）OCRルール画面確認。OCR実行は未実施 |
| FileSorter | 1.1.0（3） | 1.1.0（3）既存ルール・有効状態を保持。ファイル移動操作は未実施 |
| PasteMaestro | 1.1.0（3） | 1.1.0（3）画面表示確認。既存貼り付けアプリ稼働のため競合回避で処理停止表示。既存アプリは保持 |

未実施: 今回の変更機能の全実機テスト、開発Macのインストール版確認、GitHub/note公開と公開ダウンロード検証、Dropboxクラウド同期完了確認。全リリース完了にはしない。

証跡・設定バックアップ: /Users/takano/Git/macos-apps/Shared/ReleasePreparation/NewNotarized-20261101-145407/Deployment-20261101-154749

旧アプリバックアップ:
- /Users/takano/Git/macos-apps/Shared/Backups/Build/20261101-154802-845460/LatestBuilds/VectorKeys.app
- /Users/takano/Git/macos-apps/Shared/Backups/Build/20261101-154802-845460/Applications/VectorKeys.app
- /Users/takano/Git/macos-apps/Shared/Backups/Build/20261101-154808-980872/LatestBuilds/VectorMate.app
- /Users/takano/Git/macos-apps/Shared/Backups/Build/20261101-154808-980872/Applications/VectorMate.app
- /Users/takano/Git/macos-apps/Shared/Backups/Build/20261101-154821-439244/LatestBuilds/FileSorter.app
- /Users/takano/Git/macos-apps/Shared/Backups/Build/20261101-154821-439244/Applications/FileSorter.app

## Safariでnote公開・公開ダウンロード検証 2026-11-01T18:33:43.988102+09:00

実行Mac: MacBookPro13-M5-2025.local。

| アプリ | 版（build） | note公開記事 | 状態 |
|---|---|---|---|
| FileSorter | 1.1.0（3） | https://note.com/swwwitch/n/n10488ee3c9b0 | 成功：公開、タグ、添付、実DL SHA-256一致、DMG署名/公証/整合性、読み取り専用内包アプリの版・build・署名・公証・全内容一致 |
| TextLens | 1.1.0（2） | https://note.com/swwwitch/n/n131d9288928a | 成功：公開、タグ、添付、実DL SHA-256一致、DMG署名/公証/整合性、読み取り専用内包アプリの版・build・署名・公証・全内容一致 |
| PasteMaestro | 1.1.0（3） | https://note.com/swwwitch/n/n1a569bf63bbd | 成功：公開、タグ、添付、実DL SHA-256一致、DMG署名/公証/整合性、読み取り専用内包アプリの版・build・署名・公証・全内容一致 |
| VectorFX | 1.3.0（5） | https://note.com/swwwitch/n/nf6c5f81acae6 | 成功：公開、タグ、添付、実DL SHA-256一致、DMG署名/公証/整合性、読み取り専用内包アプリの版・build・署名・公証・全内容一致 |
| VectorKeys | 1.18.0（31） | https://note.com/swwwitch/n/n0322a57c4588 | 成功：公開、タグ、添付、実DL SHA-256一致、DMG署名/公証/整合性、読み取り専用内包アプリの版・build・署名・公証・全内容一致 |
| VectorMate | 2.20.0（82） | https://note.com/dtp_tranist/n/n8554a434e90a | ブロック中：Safariはswwwitchログイン。dtp_tranist既存記事の編集権限なし。ユーザーへアカウント切り替えを依頼。未公開 |

FileSorterは既存本文・共通見出し画像・6タグ・旧版添付・既存リンク・マガジンを保持して更新。TextLens/PasteMaestro/VectorFX/VectorKeysは新規、共通テンプレート画像、各5タグ、小さなMacアプリ工房に追加。関連記事リンクと確認済み/未確認範囲を明記。VectorMateの既存有料設定・本文・タグ・添付は未変更。

GitHub Release・ソース公開・Projects更新は今回未実施。note公開をGitHub公開済みと混同しない。VectorKeys31は旧30の手動ドラッグ確認を引き継いで成功扱いしない。新機能の全操作確認と実ログイン等は未確認。全体完了にはしない。

根拠・公開HTML保全・検証ログ: /Users/takano/Git/macos-apps/Shared/ReleasePreparation/NewNotarized-20261101-145407/NotePublication。VectorMate追記案: VectorMate-update.html。

SHA-256:
- FileSorter: `ac03cc83ac15581da63b4af6ccb0ff370fb5ad9dc60c5bd2af09c09d089d0d40`
- TextLens: `bad44a953d882df414f5bb3086fdacae282a1fe3bcbd7e0cc5e2069e2f39a417`
- PasteMaestro: `a5d6e4c10302a0ad6489cc832f45bf6239cca26a0b22dc27a9353cd2031b5f59`
- VectorFX: `88341a9abadf35a1467c0c887ded2bf2006a142552304ba30665fae38c4aa577`
- VectorKeys: `160e968f65b1b6d4c5c1d4889af89448cc398dbb887b3d0776d2aab73770c2b9`

## VectorMate 2.21.1（84）配置・Latest DMG 2026-11-01T21:18:10.716059+09:00

公証Mac: MacBookPro13-M5-2025.local。確定SHA dfa27d5eb8700e405265d7aa39d968504174c23f。成功: 自動テスト、Universal、アプリ/DMG Developer ID署名・公証Accepted・stapler・Gatekeeper・DMG整合性・内包内容一致。/Applications版とLatest Builds版は2.21.1（84）で全内容一致、起動・既存設定保持を確認。配布版の正負反転はユーザー確認済み（自動検証と区別）。

Latest DMG: /Users/takano/sw Dropbox/takano masahiro/Dropbox-shared/sw_app-Latest Builds/Notarized DMGs/Latest/VectorMate-2.21.1-build84-notarized.dmg
SHA-256: 109f1b646c196a5bb35ea132abd2f9e55e67b6794e5fb30bdde4225243ebb213
過去版はArchive/VectorMateへ保全。旧アプリ: /Users/takano/Git/macos-apps/Shared/Backups/Build/20261101-211613-569690/LatestBuilds/VectorMate.app, /Users/takano/Git/macos-apps/Shared/Backups/Build/20261101-211613-569690/Applications/VectorMate.app。設定・証跡: /Users/takano/Git/macos-apps/Shared/ReleasePreparation/VectorMate84-20261101-210825。開発Mac現物版は今回未確認。GitHub公開版は今回未更新、Releaseリンクは未確定。note既存記事は別アカウント編集権限待ち。全体完了にしない。

## 最終中間記録 2026-11-01T21:26:40.161560+09:00

実行Mac: MacBookPro13-M5-2025.local。VectorMate 2.21.1（84）、確定ソース `dfa27d5eb8700e405265d7aa39d968504174c23f`。

| 工程 | 状態・根拠 |
|---|---|
| 3 | 成功：確定SHA隔離取得、ローカル変更保全 |
| 4 | 成功：Universal・自動テスト・Developer ID署名・公証Accepted・チケット・Gatekeeper |
| 5 | 成功：DMG署名・公証・整合性・読み取り専用内包照合 |
| 6 | 成功：両配置・起動・既存設定保持・正負反転ユーザー確認。全パレット・単位変更の実機全件確認は未確認 |
| 7 | 成功：Latest1本、旧81 Archive保全、SHA256SUMS更新 |
| 8 | 成功：既存個別repo履歴保持、単独ビルド・テスト、Release公開 |
| 9 | 成功：既存Issue1更新・Projects In Progress。重複作成なし |
| 10 | ブロック中：Safariのnoteアカウント切り替え待ち。既存記事・有料設定等を保持 |
| 11 | GitHub成功：実DL SHA・DMG/アプリ署名公証・内容一致。note未実施 |
| 12 | 途中更新済み：開発Mac現物版は未確認、全体未完了 |

- [GitHub Release](https://github.com/swwwitch/VectorMate/releases/tag/v2.21.1-build84)
- 公開repoコミット: `db91bc86534682cb6ac60683acf58f81569dfa54`。Git tree `214289a00b5c3c3ef02434cb1624c8fa3d612df5` 一致。通常git push403を記録し、書き込み可能なGitHub連携で同期。
- SHA-256: `109f1b646c196a5bb35ea132abd2f9e55e67b6794e5fb30bdde4225243ebb213`
- 公証Macインストール版 / Latest Builds版 / GitHub公開版はいずれも2.21.1（84）。note公開版は2.19.2（81）のまま、更新未実施。開発Mac現物版は今回未確認。
- 旧アプリと設定バックアップ: /Users/takano/Git/macos-apps/Shared/ReleasePreparation/VectorMate84-20261101-210825/Deployment のresults.jsonに記録。公証・署名・公開実DLログも本作業領域に保存。
- VectorKeys Git更新成功：1.21.0（38）、GitHub確定 `880ffcb7e873940c7ffd48d27c0d94abb1e6f2f3`、ローカルHEAD `1785e39e5dc22285eb11b0a5a7371a21e1b69a64`。保全 /Users/takano/Git/macos-apps/migration-backups/git-update-vectorkeys-20261101-211646、競合した更新キューは双方の追記を保持し復元照合。新38のビルド・公証・配置・公開は今回未実施。

## VectorKeys 1.21.0（38）配置・Latest DMG 2026-11-01T22:23:10.576796+09:00

公証Mac: MacBookPro13-M5-2025.local。確定SHA 880ffcb7e873940c7ffd48d27c0d94abb1e6f2f3。成功: 自動テスト、arm64、アプリ/DMG Developer ID署名・公証Accepted・stapler・Gatekeeper・DMG整合性・内包内容一致。/Applications版とLatest Builds版は1.21.0（38）で全内容一致、起動・既存設定保持を確認。配布版の選択・分類順・複製・件数・SW変数候補・値2のIllustrator実行・再起動保持を実機確認し、検証用データとウインドウ位置を元に復元済み。

Latest DMG: /Users/takano/sw Dropbox/takano masahiro/Dropbox-shared/sw_app-Latest Builds/Notarized DMGs/Latest/VectorKeys-1.21.0-build38-notarized.dmg
SHA-256: d59335ce2cfb58bf185ab4da193e2f8af740832c61ab648b6a370428e494bfed
過去版はArchive/VectorKeysへ保全。旧アプリ: /Users/takano/Git/macos-apps/Shared/Backups/Build/20261101-212956-406293/LatestBuilds/VectorKeys.app, /Users/takano/Git/macos-apps/Shared/Backups/Build/20261101-212956-406293/Applications/VectorKeys.app。設定・証跡: /Users/takano/Git/macos-apps/Shared/ReleasePreparation/VectorKeys38-20261101-212736。開発Mac現物版は今回未確認。GitHub公開版は今回未更新、Releaseリンクは未確定。noteはGitHub Release後にGoogle Chromeで投稿予定。全体完了にしない。

## VectorKeys 1.21.0（38）公開照合完了 2026-11-01T22:33:32.171556+09:00

公証Mac: MacBookPro13-M5-2025.local。対象ソース `880ffcb7e873940c7ffd48d27c0d94abb1e6f2f3`。個別repo公開commit `821d851f351abbdd6952586ea4d293a7e79b9bc6`、tree `ba8d586743b3b1b43a76d9836f85c6a6a4c715e0`（既存履歴保持、単独build/test成功）。

| 確認対象 | 版・build | 確認状況 |
|---|---|---|
| 開発Macの現物 | 未確認 | 公証Macの結果から推定しない |
| 公証Mac /Applications | 1.21.0（38） | 署名・公証・起動・選択・分類強調・グループ/カテゴリのドラッグ順・複製・重複除外件数・SW変数候補・値2のIllustrator実行・再起動保持を確認。既存設定保持、QAデータ復元済み。物理ホットキーは今回未確認 |
| Latest Buildsアプリ | 1.21.0（38） | /Applications・公証元と全内容一致、署名・公証検証済み |
| Latest DMG | 1.21.0（38） | 各アプリ1本、旧版はArchive/VectorKeys保全、SHA256SUMS更新済み |
| GitHub公開 | 1.21.0（38） | Release・タグ対象SHA・実DL SHA256・DMG整合性・内包版build・署名公証・全内容一致を確認 |
| note公開 | 1.21.0（38） | Google Chromeで新規公開。旧URL404とnote検索0件を確認。共通見出し画像、説明・更新履歴・5タグ・添付・リンクを確認。実DL SHA256とDMG内包版build・署名公証・内容一致を検証 |

GitHub Release: https://github.com/swwwitch/VectorKeys/releases/tag/v1.21.0-build38
note: https://note.com/dtp_tranist/n/ncecd98ad1043
SHA-256: `d59335ce2cfb58bf185ab4da193e2f8af740832c61ab648b6a370428e494bfed`

工程3〜8・10〜11成功。工程9: 既存項目・Issue検索0件につき単一Projectsドラフトを作成し、根拠・公開リンク・未確認項目を記録、In Progress。工程12: 本一覧と記録を更新。公開工程は完了。物理キー操作と開発Mac現物版は未確認のため、全体QAの完了とは扱わない。

保全: migration-backups/VectorKeys38-release-20261101-212736。旧アプリ: Shared/Backups/Build/20261101-212956-406293/{Applications,LatestBuilds}/VectorKeys.app。設定・QA前後データと証跡: /Users/takano/Git/macos-apps/Shared/ReleasePreparation/VectorKeys38-20261101-212736/Deployment。署名不整合と見えた再検証はsandbox制限が原因であり、制限外のcodesign・Gatekeeper再検証は正常、成果物SHA不変。再ビルド・build増加なし。

## PasteMaestro 1.2.0（4）公証・Latest更新 2026-11-02T05:21:24.446874+09:00

公証Mac MacBookPro13-M5-2025.local、確定ソース 804aec37e86545dfb64967cff06f86b9dcf72c96。成功: 自動テスト、arm64、Developer ID/Runtime/タイムスタンプ、アプリ・DMG公証Accepted/stapler/Gatekeeper、読み取り専用DMG整合性と内包全内容一致。/ApplicationsとLatest Buildsアプリは1.2.0（4）で署名・公証・内容一致、配布版の起動・画面・設定保持を確認。変更機能QA: {"status": "passed", "scope": "compact main window, 3 modes, empty palette controls, settings and relaunch size", "at": "2026-11-02T05:21:23.803966+09:00", "settings_preserved": true, "expected_migration": "MainWindow compact440x560 content; compactMainWindowV1", "unverified": ["actual slot drag reordering", "physical hotkeys", "cross-app paste"], "reason": "existing paste apps running; conflict guard intentionally pauses processing; existing apps retained", "changed_existing_keys": ["NSWindow Frame MainWindow"], "added_keys": ["compactMainWindowV1", "NSWindow Frame RowPalette"]}。

Latest DMG: /Users/takano/sw Dropbox/takano masahiro/Dropbox-shared/sw_app-Latest Builds/Notarized DMGs/Latest/PasteMaestro-1.2.0-build4-notarized.dmg
SHA-256: f3716aeb33099d0ab400d562eee251c6803437f8d1d1183a166ca12f94574d13
旧アプリ保全: /Users/takano/Git/macos-apps/Shared/Backups/Build/20261102-052029-018150/LatestBuilds/PasteMaestro.app, /Users/takano/Git/macos-apps/Shared/Backups/Build/20261102-052029-018150/Applications/PasteMaestro.app。設定保全と根拠: /Users/takano/Git/macos-apps/Shared/ReleasePreparation/NewVersions-20261102-051722/PasteMaestro4/Deployment。
開発Mac現物版・物理ホットキー・他アプリへの実貼り付けは未確認。GitHub公開版は今回未確認、Release/note更新は未実施（対象外）、公開DL再検証も未実施。公開完了と混同しない。

## Git更新・新バージョン確認 最終記録 2026-11-02T05:21:42.169896+09:00

公証Mac MacBookPro13-M5-2025.local。GitHub main 498ac1f3を通常マージ、ローカルHEAD 968eef8de19cdc633db63e9a2d214d149eed85dd。36ファイルとpatch/stashを /Users/takano/Git/macos-apps/migration-backups/git-update-20261102-051535 に保全。元ローカル変更全行と未追跡ファイルのハッシュ照合成功。stash保持、push未実施。全originリモートブランチを版/build比較。

成功: PasteMaestro 1.2.0（4）、確定SHA 804aec37e86545dfb64967cff06f86b9dcf72c96、アプリ/DMG公証Accepted、両配置・内容一致・設定保持・起動・3モード表示・空パレット・設定・再起動コンパクト寸法確認。行並べ替えの自動テスト成功。既存貼り付けアプリが起動中のため実貼り付け/実ドラッグは未確認。既存アプリは終了していない。Latestアプリと公証DMGを更新。
ブロック中: NotMyType1.64.0（107）は配布106の評価しきい値修正を含まない。差分証拠 /Users/takano/Git/macos-apps/Shared/ReleasePreparation/NewVersions-20261102-051722/NotMyType107-regression.patch。ビルド・配布せず106保持。
保留: VectorMate2.22.0（85）は別の開発チャットVectorAssistでログイン起動修正中、重複リリースしない。84保持。
対象外: ShotSorter1.1.0（3）は過去配布済み番号、Latest現物は不在。旧版を新バージョン扱いして復活配置しない。他の比較対象は新番号なし。GitHub Release・note公開は今回未実施。

## NotMyType 1.64.0（107）公証・Latest更新 2026-11-02T06:30:17.173762+09:00

公証Mac MacBookPro13-M5-2025.local、確定ソース 5efcd7b0e0c6fcaeaf31d00eeaed47f6888044c7。成功: 自動テスト、Universal、Developer ID/Runtime/タイムスタンプ、アプリ・DMG公証Accepted/stapler/Gatekeeper、読み取り専用DMG整合性と内包全内容一致。/ApplicationsとLatest Buildsアプリは1.64.0（107）で署名・公証・内容一致、配布版の起動・画面・設定保持を確認。変更機能QA: {"status": "passed", "at": "2026-11-02T06:30:00.917590+09:00", "scope": "installed /Applications107 live rating3/4/5 all retained under >=3; unrated excluded rated card; cleared test rating and restored all/search state", "shared_library_semantically_preserved": true, "original_shared_library_bytes_restored": true, "existing_preferences_changed": [], "relaunch_verified": true, "unverified": ["physical numeric-key input", "Illustrator font application"]}。

Latest DMG: /Users/takano/sw Dropbox/takano masahiro/Dropbox-shared/sw_app-Latest Builds/Notarized DMGs/Latest/NotMyType-1.64.0-build107-notarized.dmg
SHA-256: 7a3b23dbf14d5ab933736f602285f58831605d5b482430f4d2991fe9227086fa
旧アプリ保全: /Users/takano/Git/macos-apps/Shared/Backups/Build/20261102-062740-373816/LatestBuilds/NotMyType.app, /Users/takano/Git/macos-apps/Shared/Backups/Build/20261102-062740-373816/Applications/NotMyType.app。設定保全と根拠: /Users/takano/Git/macos-apps/Shared/ReleasePreparation/NotMyType107-20261102-062524/Deployment。
開発Mac現物版・物理キー操作は未確認。GitHub公開版は今回未確認、Release/note更新は未実施（対象外）、公開DL再検証も未実施。公開完了と混同しない。
