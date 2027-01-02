# -*- coding: utf-8 -*-
from pathlib import Path
import json
root = Path(__file__).parent
APP = 'DayStrip'
# Japanese, English, Simplified Chinese, Korean. All UI keys share one validated table.
rows = '''
strip.open|DayStripを開く|Open DayStrip|打开 DayStrip|DayStrip 열기
strip.pin|開いたままにする|Keep Open|保持打开|열린 상태로 유지
strip.unpin|開いたままにするのをやめる|Stop Keeping Open|取消保持打开|열린 상태 유지 해제
tab.weather|天気|Weather|天气|날씨
tab.calendar|カレンダー|Calendar|日历|캘린더
sky.clear|晴れ|Clear|晴|맑음
sky.partly|晴れ時々くもり|Partly Cloudy|多云|구름 조금
sky.cloudy|くもり|Cloudy|阴|흐림
sky.fog|霧|Fog|雾|안개
sky.drizzle|小雨|Drizzle|毛毛雨|이슬비
sky.rain|雨|Rain|雨|비
sky.heavyRain|強い雨|Heavy Rain|大雨|강한 비
sky.sleet|みぞれ|Sleet|雨夹雪|진눈깨비
sky.snow|雪|Snow|雪|눈
sky.thunder|雷雨|Thunderstorm|雷雨|뇌우
weather.tokyo|東京|Tokyo|东京|도쿄
weather.here|現在地|Current Location|当前位置|현재 위치
weather.change|場所を変更|Change location|更改地点|위치 변경
weather.failed|天気を取得できませんでした。|Could not load the weather.|无法获取天气。|날씨를 가져올 수 없습니다.
weather.retry|再試行|Try Again|重试|다시 시도
weather.range|最高%@、最低%@|High %@, low %@|最高 %@，最低 %@|최고 %@, 최저 %@
weather.compact|%@（%@）|%@ (%@)|%@（%@）|%@ (%@)
weather.rain|今日の降水確率 %@|Chance of rain today: %@|今日降水概率 %@|오늘 강수 확률 %@
weather.week|今日から7日間の天気|7-day forecast|7 天天气预报|7일간의 날씨
weather.chance|降水確率 %@|Chance of rain: %@|降水概率 %@|강수 확률 %@
weather.hour|%@時|%@:00|%@时|%@시
calendar.today|今日|Today|今天|오늘
calendar.previous|前の月|Previous Month|上个月|이전 달
calendar.next|次の月|Next Month|下个月|다음 달
calendar.count|予定 %d件|Events: %d|%d 个日程|일정 %d개
event.untitled|名称未設定|Untitled|未命名|제목 없음
events.today|今日の予定|Today|今日日程|오늘 일정
events.day|%@の予定|%@|%@的日程|%@ 일정
events.none|予定はありません|No Events|没有日程|일정 없음
events.allDay|終日|All day|全天|종일
events.now|進行中|Now|进行中|진행 중
events.openApp|カレンダーAppを開く|Open Calendar|打开“日历”|캘린더 앱 열기
events.ask|予定を表示するには、\\nカレンダーへのアクセスを許可してください。|Allow access to your calendars to show events.|要显示日程，请允许访问日历。|일정을 표시하려면 캘린더 접근을 허용하세요.
events.allow|アクセスを許可…|Allow Access…|允许访问…|접근 허용…
events.denied|カレンダーへのフルアクセスが許可されていません。システム設定でDayStripをフルアクセスにしてください。|Full access to calendars is off. Give DayStrip full access in System Settings.|未允许完全访问日历。请在系统设置中允许 DayStrip 完全访问。|캘린더 전체 접근이 허용되지 않았습니다. 시스템 설정에서 DayStrip에 전체 접근을 허용하세요.
events.openSettings|システム設定を開く|Open System Settings|打开系统设置|시스템 설정 열기
strip.resize|週の表の高さ|Height of the week view|周视图高度|주간 보기 높이
strip.clock|現在の日付と時刻|Current date and time|当前日期和时间|현재 날짜와 시각
strip.dateTime|%1$@（%2$@）%3$@|%2$@, %1$@  %3$@|%1$@（%2$@）%3$@|%1$@(%2$@) %3$@
strip.width|両側の欄の幅|Width of the lists on either side|两侧栏目的宽度|양쪽 목록의 너비
strip.widthHint|ドラッグで両側の欄の幅を変更、ダブルクリックで元に戻す|Drag to change the width of the lists on either side. Double-click to reset.|拖移可更改两侧栏目的宽度，连按两次可还原。|드래그하여 양쪽 목록의 너비를 변경하고, 이중 클릭하면 원래대로 돌아갑니다.
strip.resizeHint|ドラッグで週の表の高さを変更、ダブルクリックで元に戻す|Drag to change the height of the week view. Double-click to reset.|拖移可更改周视图高度，连按两次可还原。|드래그하여 주간 보기 높이를 변경하고, 이중 클릭하면 원래대로 돌아갑니다.
tasks.title|今日のタスク|Today’s To-Dos|今日待办|오늘 할 일
tasks.add|今日のタスクを追加|Add a to-do for today|添加今日待办|오늘 할 일 추가
tasks.addFailed|追加を確認できませんでした。Thingsをご確認ください。|Could not confirm it was added. Check Things.|无法确认是否已添加，请查看 Things。|추가되었는지 확인할 수 없습니다. Things를 확인하세요.
tasks.close|入力を閉じる|Close|关闭输入|입력 닫기
tasks.schedule|日時を指定|Set Date and Time|指定日期和时间|날짜 및 시간 지정
tasks.unschedule|日時の指定をやめる|Remove Date and Time|取消日期和时间|날짜 및 시간 지정 취소
tasks.time|時刻|Time|时间|시간
tasks.today|今日|Today|今天|오늘
tasks.tomorrow|明日|Tomorrow|明天|내일
tasks.past|過ぎた日時です。これからの日時を指定してください。|That time has passed. Choose a later time.|该时间已过，请选择之后的时间。|이미 지난 시간입니다. 이후의 시간을 지정하세요.
tasks.linkFailed|追加を確認できませんでした。Thingsの設定の「詳細」で、Things URLが有効かご確認ください。|Could not confirm it was added. Check that Things URLs are enabled in the Things settings.|无法确认是否已添加。请在 Things 的设置中检查是否已启用 Things URL。|추가되었는지 확인할 수 없습니다. Things 설정에서 Things URL이 켜져 있는지 확인하세요.
tasks.added|%@に追加しました|Added for %@|已添加：%@|%@에 추가했습니다
tasks.addedBoth|%@に、Thingsとカレンダーへ追加しました|Added to Things and Calendar for %@|已添加到 Things 和日历：%@|%@에 Things와 캘린더에 추가했습니다
tasks.alsoCalendar|カレンダーにも入れる|Also Add to Calendar|同时添加到日历|캘린더에도 추가
tasks.alsoCalendarHelp|「%@」に30分の予定を作ります。タスクを完了すると予定を削除し、予定を削除するとタスクをゴミ箱に入れます。|Creates a 30-minute event in “%@”. Completing the to-do deletes the event, and deleting the event moves the to-do to the Trash.|在“%@”中创建 30 分钟的日程。完成待办事项会删除日程，删除日程会将待办事项移到废纸篓。|'%@'에 30분 일정을 만듭니다. 할 일을 완료하면 일정이 삭제되고, 일정을 삭제하면 할 일이 휴지통으로 이동합니다.
tasks.calendarFailed|Thingsには追加しましたが、カレンダーには入れられませんでした。|Added to Things, but not to the calendar.|已添加到 Things，但未能添加到日历。|Things에는 추가했지만 캘린더에는 추가하지 못했습니다.
things.calendar|タスクと同時に作る予定|Events created with to-dos|与待办事项同时创建的日程|할 일과 함께 만드는 일정
things.calendarHint|「自動」では、「リマインダー」という名前のカレンダーがあればそこに、なければ前回の保存先に入れます。日時を指定してThingsに追加するとき、「カレンダーにも入れる」を選ぶと、ここに30分の予定を作ります。タスクを完了すると予定を削除し、予定を削除するとタスクをThingsのゴミ箱に入れます。連動するのは、同時に作ったものだけです。連動の記録はこのMacだけに保存し、DayStripが起動している間に働きます。|Automatic uses a calendar named “Reminders” if there is one, or the last calendar you used. When you add a to-do to Things with a date and time and choose “Also Add to Calendar”, a 30-minute event is created here. Completing the to-do deletes the event, and deleting the event moves the to-do to the Trash in Things. Only pairs created together are linked. The link is kept on this Mac and works while DayStrip is running.|选择“自动”时，如有名为“提醒事项”的日历则保存到该日历，否则保存到上次使用的日历。指定日期和时间添加到 Things 时，若选择“同时添加到日历”，会在此日历中创建 30 分钟的日程。完成待办事项会删除日程，删除日程会将待办事项移到 Things 的废纸篓。仅同时创建的项目会联动。联动记录仅保存在此 Mac 上，并在 DayStrip 运行期间生效。|'자동'에서는 이름이 '미리 알림'인 캘린더가 있으면 그곳에, 없으면 마지막에 사용한 캘린더에 저장합니다. 날짜와 시간을 지정해 Things에 추가할 때 '캘린더에도 추가'를 선택하면 이 캘린더에 30분 일정을 만듭니다. 할 일을 완료하면 일정이 삭제되고, 일정을 삭제하면 할 일이 Things의 휴지통으로 이동합니다. 함께 만든 항목만 연동됩니다. 연동 기록은 이 Mac에만 저장되며 DayStrip이 실행 중일 때 작동합니다.
target.section|予定の保存先|Where Events Are Saved|日程保存位置|일정 저장 위치
target.travel|移動の予定|Travel|行程|이동 일정
target.travelHint|［移動を追加…］で作る予定の保存先です。「自動」では、「移動・宿泊」か「移動」という名前のカレンダーがあればそこに、なければ元の予定と同じカレンダーに入れます。|Where Add Travel… saves trips. Automatic uses a calendar named “Travel” if there is one, or the calendar of the original event.|“添加行程…”所创建日程的保存位置。选择“自动”时，如有名为“行程”的日历则保存到该日历，否则保存到原日程所在的日历。|'이동 추가…'로 만드는 일정의 저장 위치입니다. '자동'에서는 이름이 '이동'인 캘린더가 있으면 그곳에, 없으면 원래 일정과 같은 캘린더에 저장합니다.
target.auto|自動（%@）|Automatic (%@)|自动（%@）|자동(%@)
target.sameEvent|元の予定と同じ|Same as event|与原日程相同|원래 일정과 같음
target.last|前回の保存先|Last used|上次的保存位置|마지막 저장 위치
seminar.period|期間|Period|期间|기간
seminar.coming|今後|Upcoming|今后|예정
seminar.past|過去|Past|过去|지난 항목
seminar.all|すべて|All|全部|전체
seminar.year|年|Year|年份|연도
seminar.allYears|すべての年|All years|所有年份|모든 연도
seminar.main|本編|Main|正式内容|본편
seminar.mainMinutes|本編（分）|Main part (min)|正式内容（分钟）|본편(분)
seminar.format|形式|Format|形式|형식
seminar.online|オンライン|Online|线上|온라인
seminar.real|リアル|In Person|线下|오프라인
seminar.region|地域|Region|地区|지역
seminar.link|告知URL|Event URL|宣传 URL|안내 URL
seminar.links|URL|URL|URL|URL
seminar.archive|アーカイブURL|Archive URL|存档 URL|아카이브 URL
seminar.followUp|フォローアップURL|Follow-Up URL|后续跟进 URL|팔로업 URL
seminar.openArchive|アーカイブのページを開く|Open archive page|打开存档页面|아카이브 페이지 열기
seminar.openFollowUp|フォローアップのページを開く|Open follow-up page|打开后续跟进页面|팔로업 페이지 열기
seminar.travel|出張旅費対象|Travel Paid|差旅费对象|출장비 대상
seminar.count|旅費カウント|Travel Count|差旅费计数|출장비 횟수
seminar.open|告知ページを開く|Open event page|打开宣传页面|안내 페이지 열기
seminar.badLink|URLとして読み取れません|Not a valid URL|无法识别为 URL|URL로 인식할 수 없습니다
seminar.blank|タイトルと日付のほかは、空欄でもかまいません。時刻は「1300」「13:00」のどちらでも入力できます。開始と終了を入れると本編を、開始と本編を入れると終了を計算します。|Everything except the title and date can be left blank. Enter times as 1300 or 13:00. With a start and end, the main part is calculated. With a start and main part, the end is.|除标题和日期外均可留空。时间可输入 1300 或 13:00。输入开始和结束后会计算正式内容时长，输入开始和正式内容时长后会计算结束时间。|제목과 날짜 외에는 비워 두어도 됩니다. 시간은 1300 또는 13:00으로 입력할 수 있습니다. 시작과 종료를 입력하면 본편을, 시작과 본편을 입력하면 종료를 계산합니다.
seminar.select|左の一覧から選ぶと、ここで編集できます。|Select a talk on the left to edit it here.|在左侧列表中选择后可在此编辑。|왼쪽 목록에서 선택하면 여기에서 편집할 수 있습니다.
seminar.delete|この予定を削除…|Delete This Talk…|删除此安排…|이 예정 삭제…
seminar.deleteAsk|「%@」を削除しますか？|Delete “%@”?|要删除“%@”吗？|'%@'을(를) 삭제할까요?
seminar.deleteNote|削除すると、元に戻せません。|This cannot be undone.|删除后无法恢复。|삭제하면 되돌릴 수 없습니다.
seminar.summary|%1$d件　出張旅費の対象：%2$d件　旅費カウントの合計：%3$d|%1$d talks   Travel paid: %2$d   Travel count: %3$d|%1$d 项　差旅费对象：%2$d 项　差旅费计数合计：%3$d|%1$d개   출장비 대상: %2$d개   출장비 횟수 합계: %3$d
seminar.openList|一覧を開く|Open List|打开列表|목록 열기
seminar.menu|セミナー出演予定を開く|Open Talks|打开讲座出演安排|세미나 출연 예정 열기
seminar.manage|一覧を開いて管理…|Manage Talks…|打开列表进行管理…|목록을 열어 관리…
seminar.manageHint|開始・終了の時刻、本編の時間、形式、地域、告知URL、アーカイブURL、フォローアップURL、出張旅費の対象と数を、1件ずつ記録できます。過ぎたものも残ります。|Record the start and end times, length, format, region, event, archive, and follow-up URLs, and travel expenses for each talk. Past talks are kept.|可逐项记录开始和结束时间、正式内容时长、形式、地区、宣传 URL、存档 URL、后续跟进 URL、差旅费对象及计数。过去的项目也会保留。|시작·종료 시간, 본편 길이, 형식, 지역, 안내 URL, 아카이브 URL, 팔로업 URL, 출장비 대상과 횟수를 항목별로 기록할 수 있습니다. 지난 항목도 남습니다.
goto.title|日付を指定して移動|Go to Date|前往指定日期|날짜로 이동
goto.hint|例：15、1/15、2027/1/15|e.g. 15, 1/15, 2027/1/15|例如：15、1/15、2027/1/15|예: 15, 1/15, 2027/1/15
goto.invalid|日付として読み取れません|Not a valid date|无法识别为日期|날짜로 인식할 수 없습니다
goto.go|移動|Go|前往|이동
keys.title|キーボードショートカット|Keyboard Shortcuts|键盘快捷键|키보드 단축키
keys.next|次の週|Next week|下一周|다음 주
keys.previous|前の週|Previous week|上一周|이전 주
keys.today|今日に戻る|Back to today|返回今天|오늘로 돌아가기
keys.edit|カーソルを重ねた予定を編集|Edit the event under the pointer|编辑指针所在的日程|포인터 아래 일정 편집
keys.delete|カーソルを重ねた予定を削除|Delete the event under the pointer|删除指针所在的日程|포인터 아래 일정 삭제
keys.save|編集中の予定を保存|Save the event being edited|保存正在编辑的日程|편집 중인 일정 저장
keys.undo|予定の移動を取り消す|Undo moving an event|撤销移动日程|일정 이동 취소
keys.reload|予定とタスクを読み直す|Reload events and to-dos|重新读取日程和待办|일정과 할 일 다시 읽기
keys.settings|設定を開く|Open Settings|打开设置|설정 열기
keys.backdrop|背景：ぼかす・黒・そのまま|Background: blur, black, none|背景：模糊、黑色、原样|배경: 흐림, 검정, 그대로
keys.close|閉じる|Close|关闭|닫기
keys.noTarget|予定にカーソルを重ねてから押してください|Point to an event first, then press the key|请先将指针移到日程上再按键|일정에 포인터를 올린 뒤 누르세요
keys.reloaded|予定とタスクを読み直しました|Reloaded events and to-dos|已重新读取日程和待办|일정과 할 일을 다시 읽었습니다
tasks.count|%d件|%d to-dos|%d 项|%d개
tasks.show|Thingsで「今日」を開く|Open Today in Things|在 Things 中打开“今天”|Things에서 '오늘' 열기
tasks.none|今日のタスクはありません|No To-Dos|没有待办事项|할 일 없음
inbox.title|インボックス|Inbox|收件箱|수신함
inbox.add|インボックスに追加|Add to Inbox|添加到收件箱|수신함에 추가
inbox.show|Thingsで「インボックス」を開く|Open Inbox in Things|在 Things 中打开“收件箱”|Things에서 '수신함' 열기
inbox.none|インボックスは空です|Inbox is empty|收件箱为空|수신함이 비어 있음
things.autoLaunch|Thingsが起動していなければ、自動で起動|Start Things automatically if it is not running|Things 未运行时自动启动|Things가 실행 중이 아니면 자동으로 실행
things.autoLaunchHint|DayStripの起動時とパネルを開いたときに、Thingsを手前に出さずに起動します。同期はThingsが行うので、最新のタスクが表示されるまで少し時間がかかることがあります。Thingsを終了しても、次にパネルを開くと起動します。この設定はこのMacだけに保存します。|When DayStrip starts or the panel opens, Things starts in the background. Things does the syncing, so the latest to-dos may take a moment to appear. If you quit Things, it starts again the next time you open the panel. This setting stays on this Mac.|DayStrip 启动时和打开面板时，会在后台启动 Things。同步由 Things 完成，因此最新的待办事项可能需要稍等才会显示。退出 Things 后，下次打开面板时会再次启动。此设置仅保存在这台 Mac 上。|DayStrip을 시작할 때와 패널을 열 때 Things를 백그라운드에서 실행합니다. 동기화는 Things가 하므로 최신 할 일이 표시되기까지 시간이 조금 걸릴 수 있습니다. Things를 종료해도 다음에 패널을 열면 다시 실행됩니다. 이 설정은 이 Mac에만 저장됩니다.
inbox.setting|Thingsの「インボックス」も表示|Also show the Things Inbox|同时显示 Things 的“收件箱”|Things의 '수신함'도 표시
tasks.notRunning|Thingsが起動していません。|Things is not running.|Things 未运行。|Things가 실행 중이 아닙니다.
tasks.launch|Thingsを起動|Start Things|启动 Things|Things 실행
tasks.ask|Thingsの「今日」のタスクを表示できます。次の確認で許可してください。|Show your Today list from Things. Allow access when asked.|可显示 Things“今天”列表中的待办事项。请在随后的提示中允许。|Things의 '오늘' 할 일을 표시할 수 있습니다. 다음 확인 창에서 허용하세요.
tasks.link|Thingsと連携…|Connect to Things…|连接 Things…|Things 연결…
tasks.denied|Thingsの読み取りが許可されていません。システム設定の「オートメーション」でDayStripのThingsをオンにしてください。|Access to Things is off. Turn on Things under DayStrip in Automation in System Settings.|未允许访问 Things。请在系统设置的“自动化”中打开 DayStrip 下的 Things。|Things 접근이 허용되지 않았습니다. 시스템 설정의 '자동화'에서 DayStrip의 Things를 켜세요.
tasks.failed|Thingsのタスクを読み込めませんでした。|Could not load to-dos from Things.|无法读取 Things 中的待办事项。|Things의 할 일을 불러올 수 없습니다.
tasks.due|期限 %@|Deadline: %@|截止日期 %@|마감일 %@
theme.title|パネルの外観|Panel Appearance|面板外观|패널 모양
theme.dark|ダーク|Dark|深色|다크
theme.light|ライト|Light|浅色|라이트
theme.system|システムに合わせる|Match System|跟随系统|시스템에 맞춤
clear.title|閉じているときの表示の背景を透過|Transparent background while closed|关闭时的显示使用透明背景|닫혀 있을 때 표시의 배경을 투명하게
clear.light|macOSの外観がライトのとき|When macOS is in light mode|macOS 为浅色外观时|macOS가 라이트 모드일 때
clear.dark|macOSの外観がダークのとき|When macOS is in dark mode|macOS 为深色外观时|macOS가 다크 모드일 때
clear.hint|オフにすると、背景が黒になります。|When off, the background is black.|关闭后，背景为黑色。|끄면 배경이 검은색이 됩니다.
backdrop.title|パネルを開いているときの、パネル以外の画面|Rest of the screen while the panel is open|面板打开时的其余画面|패널이 열려 있을 때 나머지 화면
backdrop.blur|ぼかす|Blur|模糊|흐리게
backdrop.black|黒を重ねる|Black Overlay|叠加黑色|검은색 겹치기
backdrop.none|そのまま|No Change|保持不变|그대로
backdrop.opacity|不透明度|Opacity|不透明度|불투명도
backdrop.hint|パネルを開いているときは、⌘Bでぼかす、⌘Dで黒を重ねる、⌘Tでそのままに切り替わります。ピンで開いたままにしているときは、いつもそのままです。|While the panel is open, press ⌘B for Blur, ⌘D for Black Overlay or ⌘T for No Change. Nothing changes while the panel is pinned open.|面板打开时，按 ⌘B 模糊，按 ⌘D 叠加黑色，按 ⌘T 保持不变。用图钉保持打开时，其余画面始终不变。|패널이 열려 있을 때 ⌘B는 흐리게, ⌘D는 검은색 겹치기, ⌘T는 그대로로 바꿉니다. 핀으로 열어 둔 상태에서는 항상 그대로 표시합니다.
display.capture|閉じているときの表示を、録画・スクリーンショットに含めない|Leave the closed display out of recordings and screenshots|录屏和截屏时不包含收起时的显示|닫혀 있을 때의 표시를 화면 기록과 스크린샷에 포함하지 않음
display.captureHint|録画・画面共有の間は、画面からも消えます。開いたパネルと、予定のリマインドの全画面表示は写ります。|It also disappears from your screen while recording or sharing. The open panel and full-screen event reminders are still captured.|录屏或共享屏幕期间，屏幕上也不显示。打开的面板和全屏日程提醒会被拍到。|화면을 기록하거나 공유하는 동안에는 화면에서도 사라집니다. 열린 패널과 전체 화면 일정 알림은 찍힙니다.
display.fullHeight|画面の高さいっぱいで開く|Open at full screen height|以屏幕全高打开|화면 높이에 맞춰 열기
display.fullHeightHint|週の表の1時間の幅を広げます。開いている間にドラッグで変えた高さは、次に開くと戻ります。|Makes each hour in the week view taller. If you drag to change the height, it returns to full height next time.|增加周视图中每小时的高度。拖移更改的高度会在下次打开时恢复。|주간 보기의 한 시간 높이를 늘립니다. 드래그로 바꾼 높이는 다음에 열 때 원래대로 돌아갑니다.
display.week|今週の予定を表示|Show this week’s events|显示本周日程|이번 주 일정 표시
week.this|今週の予定|This Week|本周日程|이번 주 일정
week.other|%@〜%@の予定|%@ – %@|%@ – %@的日程|%@ ~ %@ 일정
week.other.hours|終日など|All day +|全天等|종일 등
week.more|ほか%d件|%d more|还有 %d 项|외 %d개
new.title|予定を追加|Add Event|添加日程|일정 추가
new.name|件名|Title|标题|제목
new.start|開始|Start|开始|시작
new.end|終了|End|结束|종료
new.nextDay|翌日|Next day|次日|다음 날
new.allDay|終日|All day|全天|하루 종일
new.calendar|保存先のアカウントとカレンダー|Account and calendar|保存到的账户和日历|저장할 계정과 캘린더
new.cancel|キャンセル|Cancel|取消|취소
new.add|追加|Add|添加|추가
new.failed|予定を追加できませんでした。|The event could not be added.|无法添加日程。|일정을 추가할 수 없습니다.
new.needsTitle|件名を入力してください。|Enter a title.|请输入标题。|제목을 입력하세요.
new.noCalendar|書き込めるカレンダーがありません。|No calendar can be written to.|没有可写入的日历。|쓸 수 있는 캘린더가 없습니다.
new.date|日付|Date|日期|날짜
edit.title|予定を編集|Edit Event|编辑日程|일정 편집
edit.view|予定の内容|Event Details|日程详情|일정 내용
edit.save|保存|Save|保存|저장
edit.close|閉じる|Close|关闭|닫기
edit.openApp|カレンダーAppで開く|Open in Calendar|在“日历”中打开|캘린더 앱에서 열기
edit.until|%@まで|Until %@|至%@|%@까지
edit.calendar|カレンダー：%@|Calendar: %@|日历：%@|캘린더: %@
edit.place|場所：%@|Location: %@|地点：%@|위치: %@
edit.readOnly|このカレンダーには書き込めないので、編集できません。|This calendar is read-only, so the event cannot be edited.|此日历为只读，无法编辑。|읽기 전용 캘린더이므로 편집할 수 없습니다.
edit.invited|ほかの方が主催している予定なので、編集できません。|Someone else organized this event, so it cannot be edited.|此日程由他人组织，无法编辑。|다른 사람이 주최한 일정이므로 편집할 수 없습니다.
edit.recurring|繰り返しの予定です。この回だけを変えます。|This event repeats. Only this occurrence will change.|此日程为重复日程，仅更改本次。|반복 일정입니다. 이번 일정만 변경합니다.
edit.guests|参加者がいる予定です。変更が参加者に通知されることがあります。|This event has guests. They may be notified of changes.|此日程有参与者，更改可能会通知参与者。|참석자가 있는 일정입니다. 변경 내용이 참석자에게 알려질 수 있습니다.
edit.unsaved|入力中の内容があります。保存するか、キャンセルしてください。|You have unsaved changes. Save or cancel them first.|有未保存的内容，请先保存或取消。|저장하지 않은 내용이 있습니다. 저장하거나 취소하세요.
edit.failed|予定を保存できませんでした。|The event could not be saved.|无法保存日程。|일정을 저장할 수 없습니다.
move.done|「%1$@」を%2$@に変更しました|Moved “%1$@” to %2$@|已将“%1$@”改为 %2$@|'%1$@'을(를) %2$@(으)로 변경했습니다
move.undo|取り消す|Undo|撤销|실행 취소
move.undone|「%1$@」を%2$@に戻しました|Moved “%1$@” back to %2$@|已将“%1$@”恢复为 %2$@|'%1$@'을(를) %2$@(으)로 되돌렸습니다
delete.button|削除…|Delete…|删除…|삭제…
delete.ask|この予定を削除しますか？|Delete this event?|要删除此日程吗？|이 일정을 삭제할까요?
delete.askOnce|この回だけを削除しますか？|Delete only this occurrence?|仅删除本次日程吗？|이번 일정만 삭제할까요?
delete.note|削除すると、元に戻せません。|This cannot be undone.|删除后无法恢复。|삭제하면 되돌릴 수 없습니다.
delete.guests|参加者に、中止が通知されることがあります。削除すると、元に戻せません。|Guests may be notified. This cannot be undone.|可能会通知参与者。删除后无法恢复。|참석자에게 취소가 알려질 수 있습니다. 삭제하면 되돌릴 수 없습니다.
delete.back|やめる|Keep|不删除|취소
delete.confirm|削除する|Delete|删除|삭제
delete.done|「%@」を削除しました|Deleted “%@”|已删除“%@”|'%@'을(를) 삭제했습니다
delete.failed|予定を削除できませんでした。|The event could not be deleted.|无法删除日程。|일정을 삭제할 수 없습니다.
reminder.title|予定のリマインド|Event Reminders|日程提醒|일정 알림
reminder.enable|予定の前に、画面全体に表示|Show a full-screen reminder before events|日程开始前全屏提醒|일정 전에 전체 화면으로 표시
reminder.minutes|何分前に表示するか|Minutes before the event|提前几分钟|몇 분 전에 표시할지
reminder.before|分前|minutes before|分钟前|분 전
reminder.try|表示を試す|Try It|试用|표시해 보기
reminder.default|予定ごとに決めていないとき|For events without their own setting|未单独设置的日程|일정마다 정하지 않았을 때
reminder.zero|（なし）|(None)|（无）|(없음)
reminder.hint|表示しているカレンダーの、終日でない予定が対象です。Escか［閉じる］で消えます。録画・画面共有の間も表示し、録画やスクリーンショットにも写ります。|Covers events that aren’t all-day in the calendars you show. Press Esc or click Close to dismiss. Reminders also appear while you record or share your screen, and are captured in recordings and screenshots.|适用于所显示日历中的非全天日程。按 Esc 或点按“关闭”即可关闭。录屏或共享屏幕期间也会显示，并会出现在录屏和截屏中。|표시 중인 캘린더에서 종일이 아닌 일정이 대상입니다. Esc 키나 ‘닫기’로 닫습니다. 화면을 기록하거나 공유하는 동안에도 표시되며, 화면 기록과 스크린샷에도 찍힙니다.
reminder.label|リマインド|Reminder|提醒|알림
reminder.standard|設定どおり（%d分前）|Default (%d min before)|按设置（提前 %d 分钟）|설정대로(%d분 전)
reminder.usual|設定どおり|Default|按设置|설정대로
reminder.none|なし|None|无|없음
reminder.fieldHint|1〜120の数字を入力します。0は「なし」、空欄は設定の分（初めは「なし」）です。|Enter 1–120. Enter 0 for none, or leave blank to use the setting (none unless you change it).|输入 1–120。输入 0 则不提醒，留空则按设置（初始为“无”）。|1~120을 입력하세요. 0은 ‘없음’, 비워 두면 설정값(처음에는 ‘없음’)입니다.
reminder.off|設定の「カレンダー」でオフになっています|Off in Settings > Calendar|已在设置的“日历”中关闭|설정의 ‘캘린더’에서 꺼져 있습니다
reminder.time|リマインドが出る時刻|Reminder time|提醒时间|알림 시간
reminder.series|リマインドは、繰り返しのすべての回に使います。|The reminder applies to every occurrence.|提醒适用于此重复日程的每一次。|알림은 반복되는 모든 일정에 적용됩니다.
reminder.eachHint|0にすると、分を決めた予定だけに表示します。予定ごとに決めるには、「今週の予定」で予定をダブルクリックし、「リマインド」に分を入力します。|With 0, reminders appear only for events that have their own minutes. To set one, double-click the event in This Week and enter the minutes under Reminder.|设为 0 时，仅对已单独设置分钟数的日程提醒。要单独设置，请在“本周日程”中连按该日程，然后在“提醒”中输入分钟数。|0이면 분을 정한 일정에만 표시합니다. 일정마다 정하려면 ‘이번 주 일정’에서 일정을 이중 클릭하고 ‘알림’에 분을 입력하세요.
travel.open|移動を追加…|Add Travel…|添加行程…|이동 추가…
travel.title|移動の予定を追加|Add Travel Time|添加行程|이동 일정 추가
travel.from|出発する駅・場所|From|出发车站或地点|출발 역·장소
travel.to|行き先の駅・場所|To|目的车站或地点|도착 역·장소
travel.section|移動の予定|Travel|行程|이동 일정
travel.color|色|Color|颜色|색상
travel.colorDetail|移動の予定は、カレンダーの色によらず、この色で表示します。カレンダーAppやほかのデバイスでは、カレンダーの色のままです。|Trips use this color instead of the calendar’s color. In the Calendar app and on your other devices, they keep the calendar’s color.|行程以此颜色显示，不使用日历的颜色。在“日历”App 和其他设备上仍为日历的颜色。|이동 일정은 캘린더 색상 대신 이 색상으로 표시합니다. 캘린더 앱과 다른 기기에서는 캘린더 색상 그대로입니다.
travel.home|最寄駅|Home Station|最近的车站|가까운 역
travel.homePrompt|駅名（空欄可）|Station name (can be blank)|车站名（可留空）|역 이름(비워도 됨)
travel.homeDetail|予定の編集欄の［移動を追加…］で、出発する駅（予定のあとは、行き先の駅）に最初から入ります。空欄のときは、前に計算した駅が入ります。このMacだけに保存します。|Filled in as the starting station (or the destination for trips after an event) when you use Add Travel… in an event. If blank, the last station you used is filled in. Saved only on this Mac.|在日程中使用“添加行程…”时，会自动填入出发车站（日程之后的行程则为目的车站）。留空时填入上次使用的车站。仅保存在这台 Mac 上。|일정에서 ‘이동 추가…’를 사용할 때 출발 역(일정 후 이동은 도착 역)에 미리 입력됩니다. 비워 두면 지난번에 계산한 역이 입력됩니다. 이 Mac에만 저장됩니다.
travel.homeHint|最寄駅は、設定の「カレンダー」で登録できます。|You can set your home station in Settings > Calendar.|可在设置的“日历”中登记最近的车站。|가까운 역은 설정의 ‘캘린더’에서 등록할 수 있습니다.
travel.useHome|最寄駅（%@）から|From Home Station (%@)|从最近的车站（%@）出发|가까운 역(%@)에서 출발
travel.before|予定の前|Before Event|日程之前|일정 전
travel.after|予定のあと|After Event|日程之后|일정 후
travel.delay|分後に出発|minutes after it ends|分钟后出发|분 후에 출발
travel.toHome|最寄駅（%@）まで|To Home Station (%@)|到最近的车站（%@）|가까운 역(%@)까지
travel.lead|分前に到着|minutes early|分钟前到达|분 전에 도착
travel.privacy|［計算］を押すと、入力した場所と時刻をAppleの「マップ」に送ります。|Calculate sends the places and time to Apple Maps.|点按“计算”会将地点和时间发送给 Apple 地图。|‘계산’을 누르면 장소와 시간을 Apple 지도에 보냅니다.
travel.busy|計算しています…|Calculating…|正在计算…|계산하는 중…
travel.plan|計算|Calculate|计算|계산
travel.add|予定に追加|Add to Calendar|添加到日历|일정에 추가
travel.added|追加しました|Added|已添加|추가했습니다
travel.saveClose|保存して閉じる|Save and Close|保存并关闭|저장하고 닫기
travel.times|%1$@発 → %2$@着（%3$d分）|Leave %1$@, arrive %2$@ (%3$d min)|%1$@ 出发 → %2$@ 到达（%3$d 分钟）|%1$@ 출발 → %2$@ 도착(%3$d분)
travel.area|%1$@（%2$@）|%1$@ (%2$@)|%1$@（%2$@）|%1$@(%2$@)
travel.calendar|追加先：%@|Calendar: %@|添加到：%@|추가할 캘린더: %@
travel.estimate|時刻は目安です。電車と乗り換えは、乗換案内でご確認ください。|Times are estimates. Check trains and transfers in a route planner.|时间仅供参考。请在换乘查询中确认车次和换乘。|시간은 예상치입니다. 열차와 환승은 환승 안내에서 확인하세요.
travel.route|Yahoo!乗換案内で経路を見る|See Route in Yahoo! Transit|在 Yahoo! 换乘中查看路线|Yahoo! 환승 안내에서 경로 보기
travel.event|移動：%1$@→%2$@|Travel: %1$@ → %2$@|行程：%1$@→%2$@|이동: %1$@→%2$@
travel.past|移動の時刻を過ぎているため、計算できません。|The time for this trip has already passed.|行程时间已过，无法计算。|이동 시간이 지나 계산할 수 없습니다.
travel.notFound|「%@」が見つかりません。駅名か住所を入力してください。|“%@” was not found. Enter a station or address.|找不到“%@”。请输入车站名或地址。|‘%@’을(를) 찾을 수 없습니다. 역 이름이나 주소를 입력하세요.
travel.noRoute|この日時の経路を計算できませんでした。駅名と時刻をご確認ください。|No route could be calculated for this time. Check the stations and time.|无法计算该时间的路线。请确认车站和时间。|이 시간의 경로를 계산할 수 없습니다. 역 이름과 시간을 확인하세요.
travel.offline|「マップ」に接続できませんでした。通信を確認して、もう一度お試しください。|Could not reach Apple Maps. Check your connection and try again.|无法连接 Apple 地图。请检查网络后重试。|Apple 지도에 연결할 수 없습니다. 네트워크를 확인하고 다시 시도하세요.
reminder.in|%d分後に始まります|Starts in %d min|%d 分钟后开始|%d분 후에 시작합니다
reminder.started|始まりました|Started|已开始|시작했습니다
reminder.sample|予定の件名|Event title|日程标题|일정 제목
join.button|参加|Join|加入|참가
join.meeting|オンライン会議に参加|Join Online Meeting|加入线上会议|온라인 회의 참가
tasks.complete|完了にする|Mark as Complete|标记为完成|완료로 표시
tasks.reopen|未完了に戻す|Mark as Incomplete|标记为未完成|미완료로 되돌리기
tasks.completeFailed|完了を確認できませんでした。Thingsをご確認ください。|Could not confirm the change. Check Things.|无法确认更改，请查看 Things。|변경되었는지 확인할 수 없습니다. Things를 확인하세요.
reminders.completeFailed|リマインダーを更新できませんでした。|The reminder could not be updated.|无法更新提醒事项。|미리 알림을 업데이트할 수 없습니다.
edit.missing|予定が見つかりません。ほかの場所で変更・削除された可能性があります。|The event was not found. It may have been changed or deleted elsewhere.|找不到此日程，可能已在其他位置更改或删除。|일정을 찾을 수 없습니다. 다른 곳에서 변경되거나 삭제되었을 수 있습니다.
outfit.title|服装の記録|Outfit Log|着装记录|옷차림 기록
outfit.open|服装の記録を開く|Open Outfit Log|打开着装记录|옷차림 기록 열기
outfit.view|並べ方|Arrange by|排列方式|정렬 방식
outfit.byPerson|人ごと|By Person|按人|사람별
outfit.byDay|日付順|By Date|按日期|날짜순
outfit.search|人・服装・場所で検索|Search people, outfits or places|搜索人物、着装或地点|사람, 옷차림, 장소 검색
outfit.people|会った人|People Met|见到的人|만난 사람
outfit.noPeople|（なし）|(None)|（无）|(없음)
outfit.wear|着ていたもの|Outfit|着装|옷차림
outfit.place|場所・用件|Place or Occasion|地点或事由|장소·용건
outfit.peopleHint|2人以上のときは「、」で区切ります。|Separate names with commas.|多人时请用逗号分隔。|여러 명이면 쉼표로 구분합니다.
outfit.addPerson|%@を追加|Add %@|添加%@|%@ 추가
outfit.privacy|この記録は、お使いの端末と、ご自分のiCloudだけに保存します。|This log is kept only on your devices and in your own iCloud.|此记录仅保存在您的设备和您自己的 iCloud 中。|이 기록은 사용 중인 기기와 본인의 iCloud에만 저장합니다.
outfit.none|［追加］を押して、外出した日の服装と会った人を記録します。|Click Add to record what you wore and who you met.|点按“添加”，记录外出时的着装和见到的人。|'추가'를 눌러 외출한 날의 옷차림과 만난 사람을 기록하세요.
outfit.noMatch|該当する記録はありません|No matches|没有匹配的记录|해당하는 기록이 없습니다
outfit.select|左の一覧から選ぶと、ここで編集できます。|Select an entry on the left to edit it here.|在左侧列表中选择后可在此编辑。|왼쪽 목록에서 선택하면 여기에서 편집할 수 있습니다.
outfit.delete|この記録を削除…|Delete This Entry…|删除此记录…|이 기록 삭제…
outfit.deleteAsk|この記録を削除しますか？|Delete this entry?|要删除此记录吗？|이 기록을 삭제할까요?
outfit.photoOpen|写真を開く|Open Photo|打开照片|사진 열기
sync.done|iCloudと同期済み|Synced with iCloud|已与 iCloud 同步|iCloud와 동기화됨
sync.waiting|iCloudから%d件を受信中|Receiving %d items from iCloud|正在从 iCloud 接收 %d 项|iCloud에서 %d개 항목을 받는 중
sync.failed|iCloudと同期できませんでした|Could not sync with iCloud|无法与 iCloud 同步|iCloud와 동기화할 수 없습니다
phone.today|今日|Today|今天|오늘
phone.outfits|服装|Outfits|着装|옷차림
phone.settings|設定|Settings|设置|설정
phone.todayOutfit|今日の服装|Today’s Outfit|今天的着装|오늘의 옷차림
phone.todayEvents|今日の予定|Today’s Events|今天的日程|오늘 일정
phone.capture|撮影して記録|Take a Photo and Log|拍照记录|촬영하여 기록
phone.addByHand|写真なしで追加|Add Without Photo|不拍照添加|사진 없이 추가
phone.noEvents|今日の予定はありません|No events today|今天没有日程|오늘 일정이 없습니다
phone.allDay|終日|All day|全天|하루 종일
phone.join|会議に参加|Join Meeting|加入会议|회의 참가
phone.calendarAsk|今日の予定を表示できます。予定の追加や変更はしません。|Show today’s events here. Events are never added or changed.|可在此显示今天的日程。不会添加或更改日程。|오늘 일정을 표시할 수 있습니다. 일정을 추가하거나 변경하지 않습니다.
phone.calendarDenied|カレンダーへのフルアクセスが許可されていません。|Full access to calendars is off.|未允许完全访问日历。|캘린더 전체 접근이 허용되지 않았습니다.
phone.allow|カレンダーを許可…|Allow Calendar Access…|允许访问日历…|캘린더 접근 허용…
phone.openSettings|設定アプリを開く|Open Settings|打开“设置”|설정 앱 열기
phone.noWear|服装は未入力|No description|未填写着装|옷차림 미입력
phone.none|カメラのボタンを押して、服装の写真と会った人を記録します。|Tap the camera button to log a photo of your outfit and who you met.|轻点相机按钮，记录着装照片和见到的人。|카메라 버튼을 눌러 옷차림 사진과 만난 사람을 기록하세요.
phone.takePhoto|撮影|Take Photo|拍照|촬영
phone.choosePhoto|写真から選ぶ|Choose Photo|从照片中选择|사진에서 선택
phone.photoFailed|写真を追加できませんでした。|Could not add the photo.|无法添加照片。|사진을 추가할 수 없습니다.
phone.saveFailed|保存できませんでした。iPhoneの空き容量をご確認ください。|Could not save. Check the free space on your iPhone.|无法保存，请检查 iPhone 的可用空间。|저장할 수 없습니다. iPhone의 여유 공간을 확인하세요.
phone.personPrompt|名前|Name|姓名|이름
phone.add|追加|Add|添加|추가
phone.removePerson|%@を外す|Remove %@|移除%@|%@ 제거
phone.lastMet|前に%@さんと会ったとき|When You Last Met %@|上次见%@时|이전에 %@ 님을 만났을 때
phone.wearPrompt|紺のジャケット、白シャツなど|Navy jacket, white shirt, etc.|如藏蓝外套、白衬衫|남색 재킷, 흰 셔츠 등
phone.placePrompt|打ち合わせ、銀座など|Meeting, downtown, etc.|如会议、市中心|회의, 시내 등
phone.done|完了|Done|完成|완료
phone.close|閉じる|Close|关闭|닫기
phone.deletePhoto|写真を削除|Delete Photo|删除照片|사진 삭제
phone.deletePhotoAsk|この写真を削除しますか？|Delete this photo?|要删除此照片吗？|이 사진을 삭제할까요?
phone.deleteNote|同期しているMacからも削除され、元に戻せません。|It is also deleted from your synced Mac. This cannot be undone.|也会从同步的 Mac 中删除，且无法恢复。|동기화된 Mac에서도 삭제되며 되돌릴 수 없습니다.
phone.timer|タイマー|Timer|定时器|타이머
phone.timerOff|なし|Off|关|끔
phone.seconds|%d秒|%d s|%d秒|%d초
phone.guide|枠に頭から足までを合わせます|Fit yourself in the frame, head to toe|将全身从头到脚置于框内|머리부터 발끝까지 틀에 맞추세요
phone.shutter|撮影|Take Photo|拍照|촬영
phone.stopTimer|タイマーを中止|Stop Timer|停止定时器|타이머 중지
phone.flip|前面・背面カメラの切り替え|Switch Camera|切换摄像头|카메라 전환
phone.captureFailed|撮影できませんでした。もう一度お試しください。|Could not take the photo. Try again.|无法拍照，请重试。|촬영할 수 없습니다. 다시 시도하세요.
phone.cameraDenied|カメラの使用が許可されていません。|Camera access is off.|未允许使用相机。|카메라 사용이 허용되지 않았습니다.
phone.cameraUnavailable|カメラを使用できません。|The camera is not available.|相机不可用。|카메라를 사용할 수 없습니다.
phone.shotPreview|撮影した写真|Captured photo|拍摄的照片|촬영한 사진
phone.retake|撮り直す|Retake|重拍|다시 찍기
phone.use|この写真を使う|Use Photo|使用照片|사진 사용
phone.place|場所|Location|地点|위치
phone.cloud|Macとの同期|Sync with Mac|与 Mac 同步|Mac과 동기화
phone.cloudOff|iCloud Driveを使用できません。設定アプリで、iCloud Driveがオンになっているかをご確認ください。|iCloud Drive is not available. Check that it is turned on in Settings.|无法使用 iCloud 云盘。请在“设置”中确认已打开。|iCloud Drive를 사용할 수 없습니다. 설정에서 켜져 있는지 확인하세요.
phone.cloudHint|服装の記録と写真を、ご自分のiCloud Driveの「DayStrip」フォルダーに保存し、Mac版と同期します。|Your outfit log and photos are kept in the DayStrip folder in your own iCloud Drive and synced with the Mac app.|着装记录和照片保存在您自己的 iCloud 云盘的“DayStrip”文件夹中，并与 Mac 版同步。|옷차림 기록과 사진을 본인의 iCloud Drive에 있는 'DayStrip' 폴더에 저장하고 Mac 버전과 동기화합니다.
phone.version|バージョン|Version|版本|버전
outfit.saveFailed|保存できませんでした。ディスクの空き容量をご確認ください。|Could not save. Check the free space on your disk.|无法保存，请检查磁盘可用空间。|저장할 수 없습니다. 디스크 여유 공간을 확인하세요.
weight.title|体重の記録|Weight Log|体重记录|체중 기록
weight.open|体重の記録を開く|Open Weight Log|打开体重记录|체중 기록 열기
weight.receive|eufyの体重計（Smart Scale P2／P2 Pro）から自動で記録|Record automatically from a eufy scale (Smart Scale P2 / P2 Pro)|从 eufy 体重秤（Smart Scale P2／P2 Pro）自动记录|eufy 체중계(Smart Scale P2 / P2 Pro)에서 자동으로 기록
weight.receiveHint|DayStripの起動中に、Bluetoothの届く範囲で測った体重を記録します。Macのスリープ中に測った分は記録できません。eufy Lifeへのログインは不要です。|Records weights measured within Bluetooth range while DayStrip is running. Weights measured while the Mac is asleep are not recorded. No eufy Life sign-in is needed.|DayStrip 运行期间，记录在蓝牙范围内测量的体重。Mac 睡眠时测量的数据无法记录。无需登录 eufy Life。|DayStrip이 실행 중일 때 블루투스 범위 안에서 잰 체중을 기록합니다. Mac이 잠자는 동안 잰 것은 기록할 수 없습니다. eufy Life 로그인은 필요 없습니다.
weight.starting|Bluetoothを準備しています…|Starting Bluetooth…|正在准备蓝牙…|블루투스를 준비하는 중…
weight.listening|待機中です。体重計に乗ってください。|Ready. Step on the scale.|已就绪，请站上体重秤。|대기 중입니다. 체중계에 올라가세요.
weight.heard|体重計から受信（%@）|Received from the scale (%@)|已从体重秤接收（%@）|체중계에서 수신(%@)
weight.off|Bluetoothがオフです。|Bluetooth is off.|蓝牙已关闭。|블루투스가 꺼져 있습니다.
weight.unsupported|このMacではBluetoothを使えません。|Bluetooth is not available on this Mac.|这台 Mac 无法使用蓝牙。|이 Mac에서는 블루투스를 사용할 수 없습니다.
weight.denied|Bluetoothの使用が許可されていません。|Bluetooth access is not allowed.|未允许使用蓝牙。|블루투스 사용이 허용되지 않았습니다.
weight.pending|前の記録と5kgを超えて異なります：%@|More than 5 kg from your last entry: %@|与上次记录相差超过 5 kg：%@|이전 기록과 5kg 넘게 차이 납니다: %@
weight.accept|記録する|Record|记录|기록
weight.discard|記録しない|Don’t Record|不记录|기록 안 함
weight.month|30日|30 Days|30 天|30일
weight.quarter|90日|90 Days|90 天|90일
weight.year|1年|1 Year|1 年|1년
weight.latest|最新：%1$@（%2$@）|Latest: %1$@ (%2$@)|最新：%1$@（%2$@）|최근: %1$@(%2$@)
weight.kg|体重|Weight|体重|체중
weight.none|この期間の記録はありません|No entries in this period|此期间没有记录|이 기간의 기록이 없습니다
weight.delete|選んだ記録を削除…|Delete Selected…|删除所选记录…|선택한 기록 삭제…
weight.deleteAsk|%d件の記録を削除しますか？|Delete %d entries?|要删除 %d 条记录吗？|기록 %d개를 삭제할까요?
weight.metric|グラフの項目|Chart|图表项目|그래프 항목
weight.trend|近似曲線|Trend Curve|趋势曲线|추세선
weight.showAll|すべて表示（%d件）|Show All (%d)|显示全部（%d 条）|모두 표시(%d개)
weight.fat|体脂肪率|Body Fat|体脂率|체지방률
weight.muscle|筋肉量|Muscle|肌肉量|근육량
weight.water|水分|Water|水分|수분
weight.bone|骨量|Bone|骨量|골량
weight.bmr|基礎代謝|BMR|基础代谢|기초대사
weight.visceral|内臓脂肪|Visceral Fat|内脏脂肪|내장지방
weight.age|体内年齢|Body Age|身体年龄|신체 나이
eufy.title|eufy Lifeから体脂肪率なども取り込む|Also import body fat and more from eufy Life|从 eufy Life 导入体脂率等数据|eufy Life에서 체지방률 등도 가져오기
eufy.signIn|ログイン…|Sign In…|登录…|로그인…
eufy.signOut|ログアウト|Sign Out|退出登录|로그아웃
eufy.sync|今すぐ取り込む|Import Now|立即导入|지금 가져오기
eufy.working|取り込んでいます…|Importing…|正在导入…|가져오는 중…
eufy.ready|取り込みました（%@）|Imported (%@)|已导入（%@）|가져왔습니다(%@)
eufy.choose|2人以上の記録があります。どれがご自分の記録ですか？|There are entries for more than one person. Which are yours?|有多人的记录。哪一个是您的？|여러 명의 기록이 있습니다. 본인의 기록은 어느 것인가요?
eufy.rejected|ログインできませんでした。メールアドレスとパスワードをご確認ください。|Could not sign in. Check your email address and password.|无法登录，请检查邮箱地址和密码。|로그인할 수 없습니다. 이메일 주소와 비밀번호를 확인하세요.
eufy.network|接続できませんでした。次にパネルを開いたときに、もう一度試します。|Could not connect. DayStrip will try again the next time you open the panel.|无法连接，下次打开面板时将重试。|연결할 수 없습니다. 다음에 패널을 열 때 다시 시도합니다.
eufy.server|eufy Lifeの返事を読み取れませんでした。仕様が変わった可能性があります。|Could not read the reply from eufy Life. The service may have changed.|无法读取 eufy Life 的响应，服务可能已更改。|eufy Life의 응답을 읽을 수 없습니다. 서비스가 변경되었을 수 있습니다.
eufy.keychain|キーチェーンに保存できませんでした。|Could not save to the keychain.|无法保存到钥匙串。|키체인에 저장할 수 없습니다.
eufy.hint|DayStripの起動時と、パネルかこの画面を開いたときに取り込みます（5分に1回まで）。スマートフォンのeufy Lifeアプリを開いて同期したあとに届きます。過去の記録も入ります。|Imports when DayStrip starts and when you open the panel or this window (at most every 5 minutes). Entries arrive after the eufy Life app on your phone has synced. Past entries are included.|在 DayStrip 启动时以及打开面板或此窗口时导入（最多每 5 分钟一次）。手机上的 eufy Life 应用同步后数据才会到达。也会导入过去的记录。|DayStrip을 시작할 때와 패널이나 이 창을 열 때 가져옵니다(5분에 한 번까지). 스마트폰의 eufy Life 앱을 열어 동기화한 뒤에 도착합니다. 과거 기록도 가져옵니다.
eufy.signInTitle|eufy Lifeにログイン|Sign In to eufy Life|登录 eufy Life|eufy Life 로그인
eufy.signInNote|eufyが公開している方法ではないため、予告なく使えなくなることや、アカウントが制限されることがあります。パスワードはこのMacのキーチェーンだけに保存し、eufy Lifeのサーバーにだけ送ります。|This is not an official eufy feature. It may stop working without notice, and your account could be restricted. Your password is stored only in the keychain on this Mac and sent only to eufy Life.|这不是 eufy 官方提供的方式，可能会在不另行通知的情况下失效，账户也可能受到限制。密码仅保存在这台 Mac 的钥匙串中，并且只发送到 eufy Life 服务器。|eufy가 공식적으로 제공하는 방법이 아니므로 예고 없이 사용할 수 없게 되거나 계정이 제한될 수 있습니다. 비밀번호는 이 Mac의 키체인에만 저장하고 eufy Life 서버에만 보냅니다.
eufy.email|メールアドレス|Email Address|邮箱地址|이메일 주소
eufy.password|パスワード|Password|密码|비밀번호
eufy.signInButton|ログイン|Sign In|登录|로그인
milestones.title|セミナー出演予定（カウントダウン）|Upcoming Talks (Countdown)|讲座出演安排（倒计时）|세미나 출연 예정(카운트다운)
milestones.tab|セミナー出演予定|Talks|讲座出演|세미나 출연
milestones.days|%d日|%dd|%d天|%d일
milestones.left|あと%d日|%d days left|还有 %d 天|%d일 남음
milestones.none|セミナー出演予定はありません|No upcoming talks|没有讲座出演安排|세미나 출연 예정 없음
milestones.add|追加|Add|添加|추가
milestones.edit|セミナー出演予定の一覧を開く|Open the list of talks|打开讲座出演安排列表|세미나 출연 예정 목록 열기
milestones.show|セミナー出演予定を表示|Show upcoming talks|显示讲座出演安排|세미나 출연 예정 표시
milestones.date|日付|Date|日期|날짜
milestones.name|タイトル|Title|标题|제목
milestones.delete|削除|Delete|删除|삭제
milestones.hint|近い順に5件までパネルに表示します。日付を過ぎたものは表示しません。|The next 5 appear in the panel, nearest first. Past ones are hidden.|面板中按日期由近及远最多显示 5 项。已过日期的不显示。|가까운 순서로 5개까지 패널에 표시합니다. 지난 항목은 표시하지 않습니다.
source.reminders|リマインダー|Reminders|提醒事项|미리 알림
source.none|表示しない|Hide|不显示|표시 안 함
reminders.list|追加先のリスト|Add to List|添加到列表|추가할 목록
display.remindersHint|今日が期限のものと、期限を過ぎたものを表示します。パネルから追加したものは、今日が期限になります。○を押すと完了にできます。|Shows reminders due today and overdue ones. Those you add from the panel are due today. Click a circle to complete one.|显示今天到期和已过期的提醒事项。从面板添加的提醒事项以今天为到期日。点按圆圈即可标记为完成。|오늘 마감인 항목과 기한이 지난 항목을 표시합니다. 패널에서 추가한 항목은 오늘이 마감일입니다. 동그라미를 누르면 완료됩니다.
reminders.addFailed|リマインダーに追加できませんでした。追加先のリストをご確認ください。|Could not add it to Reminders. Check the list in Settings.|无法添加到“提醒事项”，请检查目标列表。|미리 알림에 추가할 수 없습니다. 추가할 목록을 확인하세요.
reminders.show|リマインダーを開く|Open Reminders|打开“提醒事项”|미리 알림 열기
reminders.ask|リマインダーの今日のタスクを表示できます。次の確認で許可してください。|Show today’s reminders. Allow access when asked.|可显示今天的提醒事项。请在随后的提示中允许。|오늘의 미리 알림을 표시할 수 있습니다. 다음 확인 창에서 허용하세요.
reminders.link|アクセスを許可…|Allow Access…|允许访问…|접근 허용…
reminders.denied|リマインダーへのアクセスが許可されていません。システム設定の「リマインダー」でDayStripをオンにしてください。|Access to Reminders is off. Turn on DayStrip under Reminders in System Settings.|未允许访问提醒事项。请在系统设置的“提醒事项”中打开 DayStrip。|미리 알림 접근이 허용되지 않았습니다. 시스템 설정의 '미리 알림'에서 DayStrip을 켜세요.
reminders.failed|リマインダーを読み込めませんでした。|Could not load reminders.|无法读取提醒事项。|미리 알림을 불러올 수 없습니다.
display.thingsHint|パネルから「今日」に追加できます。○を押すと完了にできます。|You can add to Today from the panel. Click a circle to complete a to-do.|可从面板添加到“今天”。点按圆圈即可标记为完成。|패널에서 '오늘'에 추가할 수 있습니다. 동그라미를 누르면 완료됩니다.
display.thingsMissing|Thingsがインストールされていません。|Things is not installed.|未安装 Things。|Things가 설치되어 있지 않습니다.
display.hover|カーソルを合わせると開く|Open when the pointer is over it|指针悬停时打开|포인터를 올리면 열기
display.hoverHint|オフにすると、クリックかホットキーで開きます。|When off, click it or use the shortcut to open.|关闭后，点按或使用快捷键打开。|끄면 클릭하거나 단축키로 엽니다.
display.compact|閉じているときの表示|When closed, show|收起时显示|닫혀 있을 때 표시
compact.modeDate|気温と日付|Temperature and date|气温和日期|기온과 날짜
compact.modeRange|気温（最高-最低）と日付|Temperature (high-low) and date|气温（最高-最低）和日期|기온(최고-최저)과 날짜
compact.modeUntil|気温と、次の予定までの時間|Temperature and time until the next event|气温和距下一日程的时间|기온과 다음 일정까지 남은 시간
compact.modeTitle|気温（最高-最低）と、次の予定の時刻・件名|Temperature (high-low) and the next event’s time and title|气温（最高-最低）和下一日程的时间、标题|기온(최고-최저)과 다음 일정의 시간·제목
compact.date|%1$@（%2$@）|%2$@ %1$@|%1$@日（%2$@）|%1$@일(%2$@)
compact.until|次の予定まで%@|Next event in %@|距下一日程%@|다음 일정까지 %@
compact.minutes|%d分|%d min|%d 分钟|%d분
compact.hours|%d時間|%d hr|%d 小时|%d시간
compact.hoursMinutes|%1$d時間%2$d分|%1$d hr %2$d min|%1$d 小时 %2$d 分钟|%1$d시간 %2$d분
display.titleHint|上端の表示をoption＋クリックすると、上の3つを順に切り替えます。今日の残りの予定がないときは、日付を表示します。件名は、画面共有や配信で見えることがあります。|Option-click the menu bar display to cycle through the first three. When nothing is left today, the date is shown. Event titles may be visible while you share your screen.|按住 Option 点按顶部显示，可依次切换前三项。今天没有剩余日程时显示日期。共享屏幕时，他人可能会看到日程标题。|위쪽 표시를 Option-클릭하면 위의 세 가지가 차례로 바뀝니다. 오늘 남은 일정이 없으면 날짜를 표시합니다. 화면을 공유할 때 일정 제목이 보일 수 있습니다.
display.clock|日付を表示している間、標準の時計の日付を隠す|Hide the date in the menu bar clock while the date is shown|显示日期时，隐藏系统时钟的日期|날짜를 표시하는 동안 기본 시계의 날짜 숨기기
display.clockHint|メニューバー右端の時計から、日付と曜日を消します。ほかの表示に切り替えたときと、DayStripを終了したときは、元の設定に戻します。|Removes the date and day of the week from the clock at the right of the menu bar. Your original setting returns when you switch to another display or quit DayStrip.|从菜单栏右端的时钟中隐藏日期和星期。切换到其他显示或退出 DayStrip 时，会恢复原来的设置。|메뉴 막대 오른쪽 끝의 시계에서 날짜와 요일을 숨깁니다. 다른 표시로 바꾸거나 DayStrip을 종료하면 원래 설정으로 돌아갑니다.
place.title|場所|Location|地点|위치
place.current|現在の設定：%@|Showing: %@|当前设置：%@|현재 설정: %@
place.prompt|市区町村名など|City or town|城市或地区|도시 또는 지역
place.set|設定|Set|设定|설정
place.useCurrent|現在地を使う|Use my current location|使用当前位置|현재 위치 사용
place.searching|場所を調べています…|Looking up the location…|正在查找地点…|위치를 찾는 중…
place.notFound|場所が見つかりませんでした。都道府県名を付けてお試しください。|Location not found. Try adding the region or country.|找不到该地点。请尝试加上省份或国家。|위치를 찾을 수 없습니다. 지역이나 국가 이름을 붙여 보세요.
place.failed|場所を調べられませんでした。ネットワーク接続を確認してください。|Could not look up the location. Check your network connection.|无法查找地点。请检查网络连接。|위치를 찾을 수 없습니다. 네트워크 연결을 확인하세요.
place.denied|位置情報の利用が許可されていません。|Location access is off.|未允许使用定位服务。|위치 접근이 허용되지 않았습니다.
place.openSettings|位置情報サービスの設定を開く|Open Location Services Settings|打开定位服务设置|위치 서비스 설정 열기
record.title|天気の記録|Weather History|天气记录|날씨 기록
record.enable|天気を記録する|Record the weather|记录天气|날씨 기록하기
record.hint|日付ごとの天気・気温・場所をこのMacだけに保存し、今週の予定の過ぎた日に表示します。オフにしても、それまでの記録は残ります。オンに戻すと、過去7日以内の分は補います。|Saves the weather, temperatures and location for each day on this Mac only, and shows them on past days in the week view. Turning this off keeps what is already saved. Turning it back on fills in the last 7 days.|仅在这台 Mac 上保存每天的天气、气温和地点，并显示在周视图中已过去的日期上。关闭后，已有记录仍会保留。重新打开后，会补上最近 7 天的记录。|날짜별 날씨, 기온, 장소를 이 Mac에만 저장하고 주간 일정의 지난 날짜에 표시합니다. 꺼도 기존 기록은 남습니다. 다시 켜면 최근 7일분을 채웁니다.
source.title|天気の情報元|Weather Source|天气数据来源|날씨 정보 출처
source.detail|30分ごとに更新します。送信するのは、約1km単位に丸めた緯度・経度だけです。|Updated every 30 minutes. Only the latitude and longitude, rounded to about 1 km, are sent.|每 30 分钟更新一次。仅发送精确到约 1 公里的经纬度。|30분마다 업데이트합니다. 약 1km 단위로 반올림한 위도와 경도만 전송합니다.
access.title|カレンダーへのアクセス|Calendar Access|日历访问权限|캘린더 접근
access.granted|許可済み|Allowed|已允许|허용됨
access.unknown|未確認|Not asked yet|尚未确认|아직 확인하지 않음
access.open|カレンダーのアクセス設定を開く|Open Calendar Access Settings|打开日历访问设置|캘린더 접근 설정 열기
access.detail|予定の表示と、週の予定からの追加・編集・削除に使います。削除する前には、毎回確認します。|Used to show events, and to add, edit and delete them in the week view. You are always asked before an event is deleted.|用于显示日程，以及在周视图中添加、编辑和删除日程。删除前每次都会确认。|일정을 표시하고 주간 보기에서 추가, 편집, 삭제하는 데 사용합니다. 삭제하기 전에는 매번 확인합니다.
calendars.title|表示するカレンダーと色|Calendars and Colors|要显示的日历和颜色|표시할 캘린더와 색상
calendars.none|カレンダーがありません。|No calendars.|没有日历。|캘린더가 없습니다.
calendars.colorOf|%@の色|Color for %@|%@的颜色|%@ 색상
calendars.resetColor|元の色に戻す|Reset Color|恢复原来的颜色|원래 색상으로
calendars.resetColorOf|%@を元の色に戻す|Reset the color for %@|恢复%@原来的颜色|%@ 색상을 원래대로
calendars.colorDetail|右の色をクリックすると、予定の色を選べます。カレンダーAppやほかのデバイスの色は変わりません。|Click the color on the right to choose the color of that calendar’s events. Colors in the Calendar app and on your other devices stay the same.|点按右侧的颜色，可选择该日历日程的颜色。“日历”App 和其他设备上的颜色不变。|오른쪽 색상을 클릭하면 해당 캘린더의 일정 색상을 선택할 수 있습니다. 캘린더 앱과 다른 기기의 색상은 바뀌지 않습니다.
week.settings|週と時間|Week and Hours|周与时间|주와 시간
week.startDay|週の始まり|First day of the week|每周开始日|한 주의 시작
week.startSystem|システム設定（%@）|System setting (%@)|系统设置（%@）|시스템 설정(%@)
week.startHour|1日の開始時刻|Day starts at|一天开始时间|하루 시작 시간
week.endHour|1日の終了時刻|Day ends at|一天结束时间|하루 종료 시간
week.settingsHint|週の始まりは、月のカレンダーと「今週の予定」に使います。「システム設定」は、macOSの「言語と地域」に従います。時刻は「今週の予定」の表に出す範囲で、外の予定は日付の下に出ます。|The first day applies to the month calendar and This Week. “System setting” follows Language & Region in macOS. The times set the range shown in This Week. Events outside it appear under the date.|每周开始日用于月历和“本周日程”。“系统设置”遵循 macOS 的“语言与地区”。时间为“本周日程”中显示的范围，范围以外的日程显示在日期下方。|한 주의 시작은 월 캘린더와 '이번 주 일정'에 적용됩니다. '시스템 설정'은 macOS의 '언어 및 지역'을 따릅니다. 시간은 '이번 주 일정'에 표시할 범위이며, 범위 밖의 일정은 날짜 아래에 표시됩니다.
sync.note|「表示」の設定とセミナー出演予定を書き出し・同期します。|Exports and syncs the Display settings and upcoming talks.|导出并同步“显示”设置和讲座出演安排。|'표시' 설정과 세미나 출연 예정을 내보내고 동기화합니다.
sync.perMac|起動・常駐、ホットキー、天気の場所、予定のリマインド、表示するカレンダーと色、週の始まりと時間帯、欄の幅はMacごとです。|Startup, shortcuts, the weather location, event reminders, the calendars to show and their colors, the week and hours settings, and the list widths stay on each Mac.|启动与后台、快捷键、天气地点、日程提醒、要显示的日历和颜色、周与时间的设置以及栏目宽度按每台 Mac 保存。|시작 및 백그라운드, 단축키, 날씨 위치, 일정 알림, 표시할 캘린더와 색상, 주와 시간 설정, 목록 너비는 Mac마다 따로 저장됩니다.
aboutDetail|天気・カレンダー・今日の予定を画面の上端に表示します。天気：Open-Meteo.com（CC BY 4.0）|Shows the weather, a calendar and today’s events at the top of the screen. Weather data by Open-Meteo.com (CC BY 4.0)|在屏幕顶部显示天气、日历和今日日程。天气：Open-Meteo.com（CC BY 4.0）|화면 위쪽에 날씨, 캘린더, 오늘 일정을 표시합니다. 날씨: Open-Meteo.com(CC BY 4.0)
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
doubleTap.title|修飾キーの2度押しで開閉|Press a modifier key twice to open or close|连按两次修饰键打开或关闭|보조 키를 두 번 눌러 열기/닫기
doubleTap.key|2度押しするキー|Key to press twice|连按的键|두 번 누를 키
doubleTap.hint|選んだキーだけを、すばやく2回押します。文字など、ほかのキーと組み合わせたときは反応しません。予定やタスクの入力中は閉じません。|Press only the selected key, twice quickly. Combinations with other keys do not count. It does not close the panel while you are entering an event or to-do.|快速连按两次所选的键。与其他键组合时不会触发。正在输入日程或待办事项时不会关闭。|선택한 키만 빠르게 두 번 누릅니다. 다른 키와 함께 누르면 동작하지 않습니다. 일정이나 할 일을 입력하는 동안에는 닫히지 않습니다.
appHotkeyHint|どのアプリからでも、押すとパネルを開き、もう一度押すと閉じます。{APP}の起動中に使えます。|Press it in any app to open the panel, and again to close it. Works while {APP} is running.|在任何应用中按下即可打开面板，再按一次关闭。仅在 {APP} 运行时可用。|어느 앱에서든 누르면 패널을 열고, 다시 누르면 닫습니다. {APP}이 실행 중일 때 사용할 수 있습니다.
'''
# Shared menu / settings rows carry {APP}.
rows = rows.replace('{APP}', APP)
table = [[cell.replace('\\n', '\n') for cell in line.split('|')] for line in rows.splitlines() if line]  # \\n in a row is a line break
assert all(len(r) == 5 for r in table), [r[0] for r in table if len(r) != 5]
assert len({r[0] for r in table}) == len(table), 'duplicate key'

# Help text lives in help_text.py (markup rendered by Shared/AppStandards/HelpDocument.swift).
from help_text import HELP
# Shown by macOS when it asks for access to calendars and location.
USAGE = {
    'CalendarsFullAccess': ['予定の表示・追加・編集・削除に使います。', 'DayStrip shows your events, and adds, edits or deletes them when you ask.', 'DayStrip 用于显示、添加、编辑和删除日程。', '일정을 표시, 추가, 편집, 삭제하는 데 사용합니다.'],
    'Location': ['現在地の天気を表示するために使います。', 'DayStrip shows the weather where you are.', 'DayStrip 用于显示当前位置的天气。', '현재 위치의 날씨를 표시하는 데 사용합니다.'],
}
USAGE['AppleEvents'] = ['Thingsの「今日」のタスクの表示・追加・完了に使います。', 'DayStrip shows your Today list from Things, adds to-dos to it and marks them complete.', 'DayStrip 用于显示 Things 的“今天”列表、添加待办事项并标记完成。', "Things의 '오늘' 할 일을 표시, 추가, 완료하는 데 사용합니다."]
USAGE['RemindersFullAccess'] = ['リマインダーの今日のタスクの表示・追加・完了に使います。', 'DayStrip shows your reminders for today, adds new ones and marks them complete.', 'DayStrip 用于显示今天的提醒事项、添加新事项并标记完成。', '오늘의 미리 알림을 표시, 추가, 완료하는 데 사용합니다.']
USAGE['BluetoothAlways'] = ['体重計で測った体重を受け取るために使います。', 'DayStrip receives the weight you measure on your scale.', 'DayStrip 用于接收体重秤测量的体重。', '체중계로 잰 체중을 받는 데 사용합니다.']
USAGE['Camera'] = ['服装の写真を撮るために使います。', 'DayStrip takes photos of your outfits.', 'DayStrip 用于拍摄着装照片。', '옷차림 사진을 찍는 데 사용합니다.']
USAGE['FileProviderDomain'] = ['iPhone版と、服装の記録を同期するために使います。', 'DayStrip syncs your outfit log with the iPhone app.', 'DayStrip 用于与 iPhone 版同步着装记录。', 'iPhone 버전과 옷차림 기록을 동기화하는 데 사용합니다.']
USAGE['LocationWhenInUse'] = USAGE['Location']
# Only touch files that change, so a build and a test can run at the same time.
def write(path, text):
    if not path.exists() or path.read_text() != text: path.write_text(text)
for i, lang in enumerate(['ja', 'en', 'zh-Hans', 'ko']):
    p = root / 'Resources' / f'{lang}.lproj'
    p.mkdir(parents=True, exist_ok=True)
    write(p / 'Localizable.strings', '\n'.join(f'{json.dumps(r[0], ensure_ascii=False)} = {json.dumps(r[i + 1], ensure_ascii=False)};' for r in table) + '\n')
    usage = ''.join(f'"NS{k}UsageDescription" = {json.dumps(v[i], ensure_ascii=False)};\n' for k, v in USAGE.items())
    write(p / 'InfoPlist.strings', f'"CFBundleDisplayName" = "{APP}";\n' + usage)
    write(p / 'Help.txt', HELP[lang])
print('resources written')
