# App Store pages in other languages (drafts, not submitted)

The app, the paid screen and these pages are translated, and switched off: `project.yml` leaves the translations out of the Release build.
They go live in two steps, if the English page is getting downloads:

1. The first update after 4 weeks of English results: Spanish (Mexico), Portuguese (Brazil), Japanese, German.
2. The next update: French, Spanish (Spain), Italian, Korean, Chinese (Traditional), Arabic.

**To switch them on:** delete the `EXCLUDED_SOURCE_FILE_NAMES` line in `project.yml` and change the language check in `.github/workflows/check.yml`. For step 1, make the release from a branch where `python3 tools/words.py --only es-MX,pt-BR,ja,de` has taken the other languages out. Keep all of them on `main`. Add the pages below in App Store Connect and submit it all as one update.

**Before that**
- A second check translated everything back to English on Dec 24, 2026, and its findings were fixed. Repeat it for any text changed since.
- A fluent reader checks each language. Payment and health text comes first: the paid screen, "Buying", "Your health", and the description.
- Look at the search words again. On Dec 24, 2026 they were picked from what each country's App Store suggests while typing. How many ratings the competing apps have has not been checked yet.
- Write in the real local price. $4.99 becomes a different number in each country, so the drafts say PRICE.
- Take the pictures from the app running in that language.

The brand "Palms Down" stays the same everywhere, and stays the name under the icon. The words before it are that country's own search words. Check that each exact name is free before submitting.

Captions are set in bold, with the key word larger or underlined.

## Spanish (Mexico)

- **Name (30 max):** Bloquear Apps: Palms Down
- **Subtitle (30 max):** Gana tiempo con lagartijas
- **Keywords (100 max):** pantalla,aplicaciones,bloqueador,bloqueo,límite,flexiones,ejercicio,casa,sentadillas,contador
- **Searches to aim for:** bloquear apps, bloqueo de aplicaciones, tiempo en pantalla, contador de lagartijas
- **Plan name (30 max):** Todos los ejercicios
- **Plan description (45 max):** 5 ejercicios más y un programa nuevo al mes

**Description**

Pasa menos tiempo en el teléfono. Elige las apps que se comen tu día y Palms Down las mantiene bloqueadas hasta que decidas ganarte unos minutos.

Al tocar una app bloqueada, ves una pausa en vez de más contenido. Cuando usas los minutos que ganaste, el bloqueo regresa solo. El tiempo solo corre mientras usas una app bloqueada.

Ganas minutos con lagartijas: 1 lagartija es 1 minuto. Apoya el teléfono en la pared, ponte en posición y la cámara cuenta por ti. Haz 10 y tus apps se abren por 10 minutos.

GRATIS
- Bloquea apps sueltas o grupos completos
- Bloquea todo el día o solo con horario, por ejemplo de 9 a 5 entre semana
- Elige cuánto dura cada desbloqueo: 5, 10, 15 o 20 minutos
- Un pase de 5 minutos al día
- Lagartijas, también de rodillas
- Tu semana de un vistazo, y tu historial en un archivo cuando quieras
- Sin cuenta y sin anuncios

TODOS LOS EJERCICIOS, PRICE AL MES
- Sentadillas, desplantes, saltos de tijera, abdominales y plancha, para cuando tus brazos ya no puedan
- Un programa de 4 semanas que elige el ejercicio de cada día, y uno nuevo cada mes con una actualización de la app
Se renueva automáticamente cada mes hasta que canceles en la Configuración del iPhone. Si lo dejas, las lagartijas siguen abriendo tus apps.

PRIVADO
El conteo se hace en tu iPhone. Las imágenes nunca se guardan ni se envían, y nunca sabemos qué apps bloqueas.

Necesita iOS 26.5 o posterior. La app está en español; las páginas de ayuda, privacidad y términos están en inglés.

Privacidad: https://jobcatcherapp.com/privacy/palms-down
Términos: https://jobcatcherapp.com/terms

**Picture captions**
1. Primero lagartijas, luego tus apps
2. 1 lagartija es 1 minuto
3. ¿No contó? Te dice por qué
4. Bloquear apps es gratis
5. ¿Brazos cansados? Usa las piernas (Con la suscripción mensual)

## Portuguese (Brazil)

- **Name (30 max):** Bloqueio de Apps: Palms Down
- **Subtitle (30 max):** Flexões que dão tempo de tela
- **Keywords (100 max):** bloquear,aplicativos,bloqueador,limite,uso,celular,exercício,treino,casa,contador,foco,agachamento
- **Searches to aim for:** bloqueio de app, bloquear aplicativos, tempo de tela, contador de flexões
- **Plan name (30 max):** Todos os exercícios
- **Plan description (45 max):** Mais 5 exercícios e um programa novo por mês

**Description**

Passe menos tempo no celular. Escolha os apps que tomam o seu dia, e o Palms Down os mantém bloqueados até você decidir ganhar alguns minutos.

Ao tocar em um app bloqueado, você vê uma pausa em vez de mais conteúdo. Quando os minutos que você ganhou acabam, o bloqueio volta sozinho. O tempo só diminui enquanto você usa um app bloqueado.

Você ganha minutos com flexões: 1 flexão vale 1 minuto. Apoie o celular na parede, fique em posição e a câmera conta por você. Faça 10 e seus apps abrem por 10 minutos.

GRÁTIS
- Bloqueie apps avulsos ou grupos inteiros
- Bloqueie o dia todo ou só em horários definidos, como das 9h às 17h nos dias úteis
- Escolha quanto dura cada desbloqueio: 5, 10, 15 ou 20 minutos
- Um passe de 5 minutos por dia
- Flexões, inclusive de joelhos
- Sua semana em um só lugar, e seu histórico em um arquivo quando quiser
- Sem conta e sem anúncios

TODOS OS EXERCÍCIOS, PRICE POR MÊS
- Agachamentos, afundos, polichinelos, abdominais e prancha, para quando os braços não aguentarem mais
- Um programa de 4 semanas que escolhe o exercício de cada dia, e um novo por mês com uma atualização do app
Renova automaticamente todo mês até você cancelar nos Ajustes do iPhone. Se você parar, as flexões continuam abrindo seus apps.

PRIVADO
A contagem acontece no seu iPhone. As imagens nunca são salvas nem enviadas, e nunca sabemos quais apps você bloqueia.

Requer iOS 26.5 ou posterior. O app está em português; as páginas de ajuda, privacidade e termos estão em inglês.

Privacidade: https://jobcatcherapp.com/privacy/palms-down
Termos: https://jobcatcherapp.com/terms

**Picture captions**
1. Primeiro flexões, depois seus apps
2. 1 flexão vale 1 minuto
3. Não contou? Ele diz por quê
4. Bloquear apps é grátis
5. Braços cansados? Use as pernas (Com a assinatura mensal)

## Japanese

- **Name (30 max):** アプリ制限・腕立て伏せ: Palms Down
- **Subtitle (30 max):** 運動してスクリーンタイムを獲得
- **Keywords (100 max):** スマホロック,アプリロック,スマホ断ち,使用時間,デジタルデトックス,カウンター,筋トレ,宅トレ,自重トレーニング,スクワット,プランク,腹筋,習慣化,集中,sns
- **Searches to aim for:** アプリ制限, 腕立て伏せカウンター, スクリーンタイム, スマホロック
- **Plan name (30 max):** 全種目プラン
- **Plan description (45 max):** さらに5種目と、毎月新しい4週間プログラム

**Description**

スマホを見る時間を減らしましょう。つい開いてしまうアプリを選ぶと、自分で時間を獲得するまでPalms Downがロックしておきます。

ロックしたアプリをタップすると、いつもの画面の代わりにひと呼吸置く画面が出ます。獲得した時間を使い切ると、自動でまたロックされます。時間が減るのは、ロック対象のアプリを使っている間だけです。

時間は腕立て伏せで獲得します。1回で1分。iPhoneを壁に立てかけて始めれば、カメラが回数を数えます。10回でアプリを10分間使えます。

無料
・アプリ単位でもグループ単位でもロック
・一日中ロックすることも、平日の9時から17時など、決めた時間帯だけロックすることも可能
・1回のロック解除で使える時間は5分、10分、15分、20分から選択
・1日1回、5分間のパス
・腕立て伏せ（膝つきも可）
・1週間の記録をひと目で確認、履歴はいつでも書き出し可能
・アカウント不要、広告なし

全種目プラン　月額PRICE
・腕が疲れた日のための、スクワット、ランジ、ジャンピングジャック、腹筋、プランク
・その日の種目を選んでくれる4週間プログラム。毎月のアップデートで新しいプログラムを追加
iPhoneの「設定」で解約するまで毎月自動更新されます。解約後も、腕立て伏せでアプリを開けます。

プライバシー
回数はiPhone上で数えます。映像を保存・送信することはなく、どのアプリをロックしたかを当社が知ることもありません。

iOS 26.5以降が必要です。アプリは日本語に対応しています。ヘルプ、プライバシー、利用規約のページは英語です。

プライバシー：https://jobcatcherapp.com/privacy/palms-down
利用規約：https://jobcatcherapp.com/terms

**Picture captions**
1. 腕立て伏せのあとに、アプリ
2. 腕立て伏せ1回で1分
3. 数えないときは理由がわかる
4. アプリのロックは無料
5. 腕が疲れたら、脚で (月額プランで使えます)

## German (Germany, Austria, Switzerland)

- **Name (30 max):** Apps sperren: Palms Down
- **Subtitle (30 max):** Liegestütze für Bildschirmzeit
- **Keywords (100 max):** app,blocker,sperre,blockieren,handyzeit,limit,zähler,workout,zuhause,kniebeugen,plank,fokus,detox
- **Searches to aim for:** apps sperren, liegestütze bildschirmzeit, app sperre, liegestütze zähler
- **Plan name (30 max):** Alle Übungen
- **Plan description (45 max):** 5 Übungen mehr, jeden Monat ein Programm

**Description**

Weniger Zeit am Handy. Wähle die Apps, die deinen Tag auffressen, und Palms Down hält sie gesperrt, bis du dir ein paar Minuten verdienst.

Tippst du auf eine gesperrte App, siehst du eine Pause statt neuer Inhalte. Sind deine verdienten Minuten verbraucht, kommt die Sperre von selbst zurück. Die Zeit läuft nur, während du eine gesperrte App benutzt.

Minuten verdienst du mit Liegestützen: 1 Liegestütz ist 1 Minute. Lehne dein iPhone an eine Wand, geh in Position, und die Kamera zählt für dich. Nach 10 Liegestützen sind deine Apps 10 Minuten offen.

KOSTENLOS
- Einzelne Apps oder ganze Gruppen sperren
- Den ganzen Tag sperren oder nur zu festen Zeiten, etwa werktags von 9 bis 17 Uhr
- Wähle, wie lange die Apps offen bleiben: 5, 10, 15 oder 20 Minuten
- Ein Joker für 5 Minuten pro Tag
- Liegestütze, auch auf den Knien
- Deine Woche auf einen Blick und dein Verlauf als Datei, wann immer du willst
- Kein Konto, keine Werbung

ALLE ÜBUNGEN, PRICE IM MONAT
- Kniebeugen, Ausfallschritte, Hampelmänner, Sit-ups und Plank für Tage, an denen die Arme nicht mehr können
- Ein 4-Wochen-Programm, das die Übung für jeden Tag aussucht. Jeden Monat bringt ein App-Update ein neues
Verlängert sich automatisch jeden Monat, bis du in den iPhone-Einstellungen kündigst. Danach öffnen Liegestütze weiterhin deine Apps.

PRIVAT
Gezählt wird auf deinem iPhone. Bilder werden nie gespeichert oder gesendet, und wir wissen nie, welche Apps du sperrst.

Benötigt iOS 26.5 oder neuer. Die App ist auf Deutsch; die Seiten zu Hilfe, Datenschutz und Nutzungsbedingungen sind auf Englisch.

Datenschutz: https://jobcatcherapp.com/privacy/palms-down
Nutzungsbedingungen: https://jobcatcherapp.com/terms

**Picture captions**
1. Erst Liegestütze, dann deine Apps
2. 1 Liegestütz ist 1 Minute
3. Nicht gezählt? Sie sagt, warum
4. Apps sperren ist kostenlos
5. Arme müde? Nimm die Beine (Mit dem Monatsabo)

## French (France and Canada)

- **Name (30 max):** Bloquer Apps : Palms Down
- **Subtitle (30 max):** Pompes pour du temps d’écran
- **Keywords (100 max):** app,bloqueur,application,compteur,limite,téléphone,sport,maison,squat,gainage,abdos,exercice,détox
- **Searches to aim for:** bloquer app, bloqueur application, temps d’écran, compteur de pompes
- **Plan name (30 max):** Tous les exercices
- **Plan description (45 max):** 5 exercices de plus, 1 programme par mois

**Description**

Passe moins de temps sur ton téléphone. Choisis les apps qui dévorent tes journées, et Palms Down les garde bloquées jusqu’à ce que tu décides de gagner quelques minutes.

Quand tu touches une app bloquée, tu vois une pause au lieu de nouveaux contenus. Une fois tes minutes utilisées, le blocage revient tout seul. Le temps ne s’écoule que pendant que tu utilises une app bloquée.

Tu gagnes des minutes avec des pompes : 1 pompe vaut 1 minute. Appuie ton téléphone contre un mur, mets-toi en position, et la caméra compte pour toi. Fais-en 10 et tes apps s’ouvrent pendant 10 minutes.

GRATUIT
- Bloque des apps une par une ou par groupes entiers
- Blocage toute la journée ou à heures fixes, par exemple de 9 h à 17 h en semaine
- Choisis la durée de chaque ouverture : 5, 10, 15 ou 20 minutes
- Un joker de 5 minutes par jour
- Les pompes, y compris sur les genoux
- Ta semaine en un coup d’œil, et ton historique dans un fichier quand tu veux
- Sans compte et sans pub

TOUS LES EXERCICES, PRICE PAR MOIS
- Squats, fentes, jumping jacks, abdos et gainage, pour les jours où tes bras n’en peuvent plus
- Un programme de 4 semaines qui choisit l’exercice de chaque jour, et un nouveau chaque mois avec une mise à jour de l’app
Se renouvelle automatiquement chaque mois jusqu’à l’annulation dans les Réglages de l’iPhone. Si tu arrêtes, les pompes ouvrent toujours tes apps.

PRIVÉ
Le comptage se fait sur ton iPhone. Les images ne sont jamais enregistrées ni envoyées, et nous ne savons jamais quelles apps tu bloques.

Nécessite iOS 26.5 ou une version ultérieure. L’app est en français ; les pages d’aide, de confidentialité et de conditions sont en anglais.

Confidentialité : https://jobcatcherapp.com/privacy/palms-down
Conditions : https://jobcatcherapp.com/terms

**Picture captions**
1. D’abord des pompes, puis tes apps
2. 1 pompe vaut 1 minute
3. Pas comptée ? Elle dit pourquoi
4. Bloquer des apps est gratuit
5. Bras fatigués ? Utilise tes jambes (Avec l’abonnement mensuel)

Canada needs its own French page in App Store Connect. The text can be the same.

## Spanish (Spain)

- **Name (30 max):** Bloquear Apps: Palms Down
- **Subtitle (30 max):** Flexiones por tiempo de uso
- **Keywords (100 max):** aplicaciones,bloqueador,bloqueo,pantalla,contador,límite,móvil,ejercicio,casa,sentadillas,plancha
- **Searches to aim for:** bloquear apps, tiempo de uso, bloqueador de aplicaciones, contador de flexiones
- **Plan name (30 max):** Todos los ejercicios
- **Plan description (45 max):** 5 ejercicios más y un programa nuevo al mes

**Description**

Pasa menos tiempo con el móvil. Elige las apps que se comen tu día y Palms Down las mantiene bloqueadas hasta que decidas ganarte unos minutos.

Al tocar una app bloqueada, ves una pausa en vez de más contenido. Cuando gastas los minutos que has ganado, el bloqueo vuelve solo. El tiempo solo corre mientras usas una app bloqueada.

Ganas minutos con flexiones: 1 flexión es 1 minuto. Apoya el móvil en la pared, ponte en posición y la cámara cuenta por ti. Haz 10 y tus apps se abren durante 10 minutos.

GRATIS
- Bloquea apps sueltas o grupos completos
- Bloquea todo el día o solo con horario, por ejemplo de 9 a 17 h entre semana
- Elige cuánto dura cada desbloqueo: 5, 10, 15 o 20 minutos
- Un pase de 5 minutos al día
- Flexiones, también de rodillas
- Tu semana de un vistazo, y tu historial en un archivo cuando quieras
- Sin cuenta y sin anuncios

TODOS LOS EJERCICIOS, PRICE AL MES
- Sentadillas, zancadas, saltos de tijera, abdominales y plancha, para cuando tus brazos ya no puedan más
- Un programa de 4 semanas que elige el ejercicio de cada día, y uno nuevo cada mes con una actualización de la app
Se renueva automáticamente cada mes hasta que canceles en los Ajustes del iPhone. Si lo dejas, las flexiones siguen abriendo tus apps.

PRIVADO
El recuento se hace en tu iPhone. Las imágenes nunca se guardan ni se envían, y nunca sabemos qué apps bloqueas.

Necesita iOS 26.5 o posterior. La app está en español; las páginas de ayuda, privacidad y términos están en inglés.

Privacidad: https://jobcatcherapp.com/privacy/palms-down
Términos: https://jobcatcherapp.com/terms

**Picture captions**
1. Primero flexiones, luego tus apps
2. 1 flexión es 1 minuto
3. ¿No ha contado? Te dice por qué
4. Bloquear apps es gratis
5. ¿Brazos cansados? Usa las piernas (Con la suscripción mensual)

## Italian

- **Name (30 max):** Blocco App: Palms Down
- **Subtitle (30 max):** Flessioni per sbloccare le app
- **Keywords (100 max):** blocca,tempo,utilizzo,schermo,contatore,telefono,limite,allenamento,casa,squat,plank,addominali
- **Searches to aim for:** blocco app, blocca app, tempo di utilizzo, contatore flessioni
- **Plan name (30 max):** Tutti gli esercizi
- **Plan description (45 max):** 5 esercizi in più, ogni mese un programma

**Description**

Passa meno tempo al telefono. Scegli le app che ti rubano le giornate e Palms Down le tiene bloccate finché non decidi di guadagnarti qualche minuto.

Quando tocchi un’app bloccata, vedi una pausa invece di altri contenuti. Finiti i minuti guadagnati, il blocco torna da solo. Il tempo scorre solo mentre usi un’app bloccata.

I minuti si guadagnano con le flessioni: 1 flessione vale 1 minuto. Appoggia il telefono a una parete, mettiti in posizione e la fotocamera conta per te. Fanne 10 e le tue app restano aperte per 10 minuti.

GRATIS
- Blocca singole app o interi gruppi
- Blocca tutto il giorno o solo a orari fissi, per esempio dalle 9 alle 17 nei giorni feriali
- Scegli quanto dura ogni sblocco: 5, 10, 15 o 20 minuti
- Un pass da 5 minuti al giorno
- Flessioni, anche sulle ginocchia
- La tua settimana a colpo d’occhio, e la cronologia in un file quando vuoi
- Senza account e senza pubblicità

TUTTI GLI ESERCIZI, PRICE AL MESE
- Squat, affondi, jumping jack, addominali e plank, per i giorni in cui le braccia non ce la fanno più
- Un programma di 4 settimane che sceglie l’esercizio di ogni giorno, e uno nuovo ogni mese con un aggiornamento dell’app
Si rinnova automaticamente ogni mese finché non annulli nelle Impostazioni dell’iPhone. Se smetti, le flessioni aprono ancora le tue app.

PRIVATO
Il conteggio avviene sul tuo iPhone. Le immagini non vengono mai salvate né inviate, e non sappiamo mai quali app blocchi.

Richiede iOS 26.5 o successivo. L’app è in italiano; le pagine di aiuto, privacy e termini sono in inglese.

Privacy: https://jobcatcherapp.com/privacy/palms-down
Termini: https://jobcatcherapp.com/terms

**Picture captions**
1. Prima le flessioni, poi le tue app
2. 1 flessione vale 1 minuto
3. Non contata? Ti dice perché
4. Bloccare le app è gratis
5. Braccia stanche? Usa le gambe (Con l’abbonamento mensile)

## Korean

- **Name (30 max):** 앱 잠금·푸쉬업: Palms Down
- **Subtitle (30 max):** 운동으로 얻는 스크린 타임
- **Keywords (100 max):** 앱차단,스크린타임,푸시업,팔굽혀펴기,카운터,사용시간,제한,핸드폰,스마트폰,폰잠금,홈트,스쿼트,플랭크,집중,디지털디톡스,습관
- **Searches to aim for:** 앱 잠금, 앱 차단, 푸쉬업 카운터, 스크린타임 제한
- **Plan name (30 max):** 모든 운동
- **Plan description (45 max):** 운동 5가지 추가, 매달 새 4주 프로그램

**Description**

휴대폰 보는 시간을 줄여 보세요. 하루를 잡아먹는 앱을 고르면, 직접 시간을 얻기 전까지 Palms Down이 잠가 둡니다.

잠긴 앱을 누르면 콘텐츠 대신 잠시 멈추는 화면이 나옵니다. 얻은 시간을 다 쓰면 저절로 다시 잠깁니다. 시간은 잠근 앱을 쓰는 동안에만 줄어듭니다.

시간은 푸쉬업으로 얻습니다. 1회가 1분입니다. 휴대폰을 벽에 기대 두고 자세를 잡으면 카메라가 횟수를 셉니다. 10회를 하면 앱이 10분 동안 열립니다.

무료
- 앱 하나씩 또는 그룹 전체 잠금
- 하루 종일 잠그거나, 평일 9시부터 5시까지처럼 정한 시간에만 잠그기
- 한 번에 열리는 시간 선택: 5분, 10분, 15분, 20분
- 하루 한 번 5분 패스
- 푸쉬업(무릎 대고 하기 포함)
- 한눈에 보는 일주일, 언제든 파일로 내보내는 기록
- 계정 없음, 광고 없음

모든 운동, 월 PRICE
- 팔이 지친 날을 위한 스쿼트, 런지, 점핑잭, 윗몸일으키기, 플랭크
- 매일 할 운동을 골라 주는 4주 프로그램. 매달 앱 업데이트로 새 프로그램 추가
iPhone 설정에서 취소할 때까지 매월 자동으로 갱신됩니다. 그만두어도 푸쉬업으로 앱을 열 수 있습니다.

개인정보
횟수는 iPhone에서 셉니다. 영상을 저장하거나 전송하지 않으며, 어떤 앱을 잠갔는지 저희는 알 수 없습니다.

iOS 26.5 이상이 필요합니다. 앱은 한국어로 제공되며, 도움말, 개인정보, 약관 페이지는 영어입니다.

개인정보 처리방침: https://jobcatcherapp.com/privacy/palms-down
이용 약관: https://jobcatcherapp.com/terms

**Picture captions**
1. 푸쉬업 먼저, 앱은 그다음
2. 푸쉬업 1회 = 1분
3. 안 세었나요? 이유를 알려줘요
4. 앱 잠금은 무료
5. 팔이 지쳤다면 다리로 (월 구독 포함)

## Chinese (Traditional)

- **Name (30 max):** 鎖定 App・伏地挺身: Palms Down
- **Subtitle (30 max):** 運動換取螢幕使用時間
- **Keywords (100 max):** 應用程式鎖,封鎖,戒手機,專注,計數器,深蹲,棒式,居家運動,健身,限制,徒手,習慣,數位排毒
- **Searches to aim for:** 螢幕使用時間, 伏地挺身計數器, 應用程式鎖, 戒手機
- **Plan name (30 max):** 全部動作
- **Plan description (45 max):** 多 5 種動作，每月新增一份 4 週課表

**Description**

少花一點時間在手機上。選出最占用你時間的 App，Palms Down 會把它們鎖住，直到你決定賺幾分鐘。

點一下鎖定的 App，你會看到一個暫停畫面，而不是更多內容。賺到的分鐘用完後，會自動重新鎖定。只有在使用已鎖定的 App 時，時間才會減少。

用伏地挺身賺分鐘：1 下換 1 分鐘。把手機靠在牆上，擺好姿勢，相機就會替你計數。做 10 下，你的 App 就能使用 10 分鐘。

免費
- 逐一鎖定 App，或鎖定整個群組
- 整天鎖定，或只在指定時段鎖定，例如平日 9 點到 17 點
- 選擇每次可使用的時間：5、10、15 或 20 分鐘
- 每天一次 5 分鐘通行證
- 伏地挺身，跪姿也算
- 一眼看完這一週，也能隨時把紀錄輸出成檔案
- 不需帳號，沒有廣告

全部動作，每月 PRICE
- 深蹲、弓箭步、開合跳、仰臥起坐和棒式，手臂沒力的日子也能練
- 一份替你安排每天動作的 4 週課表，每個月的 App 更新再加入一份新課表
每月自動續訂，直到你在 iPhone 的「設定」中取消。停止訂閱後，伏地挺身仍然可以打開你的 App。

隱私
計數都在你的 iPhone 上完成。影像絕不儲存或傳送，我們也不會知道你鎖定了哪些 App。

需要 iOS 26.5 或以上版本。App 提供繁體中文；說明、隱私權和條款頁面為英文。

隱私權：https://jobcatcherapp.com/privacy/palms-down
條款：https://jobcatcherapp.com/terms

**Picture captions**
1. 先做伏地挺身，再開 App
2. 1 下伏地挺身換 1 分鐘
3. 沒計入？會告訴你原因
4. 鎖定 App免費
5. 手臂痠了？換腿來 (需訂閱每月方案)

## Arabic

App Store Connect code ar-SA. Apple shows this page in 16 Arab stores and in the US store too.

- **Name (30 max):** قفل التطبيقات: Palms Down
- **Subtitle (30 max):** تمارين ضغط لكسب وقت الشاشة
- **Keywords (100 max):** تطبيقات,البرامج,للايفون,الجوال,منزلية,رياضة,عداد,سكوات,بلانك,البطن,عضلات,تركيز,حظر,لياقة,عادات,وقت
- **Searches to aim for:** قفل التطبيقات, قفل التطبيقات للايفون, قفل البرامج, تمارين منزلية. All four were suggested by the Saudi or UAE store on Dec 24, 2026. Never aim for ضغط alone: it brings up file compression and blood pressure
- **Plan name (30 max):** كل التمارين
- **Plan description (45 max):** خمسة تمارين أخرى وبرنامج جديد كل شهر

**Description**

وقت أقل على الهاتف. يمكن اختيار التطبيقات التي تلتهم الوقت، ويبقيها Palms Down مقفلة إلى أن تُكسب بعض الدقائق.

عند النقر على تطبيق مقفل، تظهر وقفة قصيرة بدلًا من المحتوى. وعندما تُستهلك الدقائق المكتسبة، يعود القفل تلقائيًا. لا ينقص الوقت إلا أثناء استخدام تطبيق مقفل.

تُكسب الدقائق بتمارين الضغط: كل تكرار يساوي دقيقة واحدة. يُسند الهاتف إلى الحائط، وتتولى الكاميرا العد. عشرة تكرارات تفتح التطبيقات لمدة عشر دقائق.

لم يُحتسب التكرار؟ يوضح Palms Down السبب على الشاشة وبالصوت: «إلى الأسفل أكثر» أو «إلى الأعلى بالكامل».

مجانًا
- قفل تطبيقات محددة أو فئات كاملة
- القفل طوال اليوم أو في أوقات محددة فقط، مثل من التاسعة إلى الخامسة في أيام العمل
- مدة كل فتح: 5 أو 10 أو 15 أو 20 دقيقة
- تخطٍّ واحد لمدة 5 دقائق كل يوم
- تمارين الضغط، بما فيها الضغط مع إسناد الركبتين إلى الأرض
- نظرة سريعة على الأسبوع، وسجل يمكن تصديره كملف في أي وقت
- بدون حساب وبدون إعلانات

كل التمارين، PRICE شهريًا
- تمارين القرفصاء والاندفاع وجامبينج جاك وتمارين البطن والبلانك، للأيام التي تتعب فيها الذراعان
- برنامج من أربعة أسابيع يختار تمرين كل يوم، وبرنامج جديد كل شهر مع تحديث للتطبيق
يتجدد الاشتراك تلقائيًا كل شهر حتى إلغائه في إعدادات iPhone. وبعد الإلغاء تظل تمارين الضغط تفتح التطبيقات.

الخصوصية
يتم العد على iPhone نفسه. لا تُحفظ الصور ولا تُرسل أبدًا، ولا نعرف أبدًا أي التطبيقات تم قفلها.

يتطلب iOS 26.5 أو أحدث. التطبيق متوفر بالعربية، أما صفحات المساعدة والخصوصية والشروط فهي بالإنجليزية.

الخصوصية: https://jobcatcherapp.com/privacy/palms-down
الشروط: https://jobcatcherapp.com/terms

**Picture captions**
1. الضغط أولًا، ثم التطبيقات
2. تكرار واحد يساوي دقيقة واحدة
3. لم يُحتسب؟ يظهر السبب
4. قفل التطبيقات مجاني
5. الذراعان متعبتان؟ حان دور الساقين (مع الاشتراك الشهري)

**What's new, for the update that brings it:** التطبيق متوفر الآن باللغة العربية.
