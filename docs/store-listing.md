# App Store page (draft, not submitted)

- **Name (30 max):** Push-Up Unlock: Palms Down
- **Subtitle (30 max):** Workout to earn screen time
- **Name under the icon:** Palms Down
- **What sets it apart, for Apple's spam check:** when a push-up doesn't count, the app says why ("Go lower", "Push all the way up"). None of the 10 closest apps we compared on Dec 24, 2026 states this. The first and third pictures, the description and the reviewer notes show it. Also: minutes only run while a locked app is used, and locking is free. Never write "the only app that"
- **Category:** Productivity. Second: Health & Fitness
- **Keywords (100 max):** pushup,block,apps,blocker,exercise,limit,focus,scroll,habit,fitness,phone,lock,squat,plank,counter
- **Searches to aim for:** earn screen time, workout to unlock apps, push ups to unlock apps. Checked again Dec 25, 2026 in the US store: "earn screen time" (7 of the first 10 apps have under 1,000 ratings) and "workout to unlock apps" (5 of 10) both pass, and the store suggests both. "push ups to unlock apps" (3 of 10) is crowded there, but open in the UK (6), Australia (9) and Canada (9). Fields stay as they are. An app called "PushUp Unlock:App Blocker" is new in the store: look at the name once more just before submitting
- **Subscription:** All Moves, $4.99 a month, no trial. ID `app.palmsdown.allmoves.monthly`. Turn on the billing grace period (16 days) in App Store Connect
- **Plan name (30 max):** All Moves
- **Plan description (45 max):** 5 more moves and a new program every month
- **Terms:** https://jobcatcherapp.com/terms
- **Privacy label:** Data Not Collected
- **Privacy page:** https://jobcatcherapp.com/privacy/palms-down
- **Help page:** https://jobcatcherapp.com/support/palms-down
- **Contact:** inquiries@jobcatcherapp.com

**Description**

Spend less time on your phone. Pick the apps that eat your day, and Palms Down keeps them locked until you choose to earn some minutes.

Tap a locked app and you get a pause instead of a feed. When the minutes you earned are used up, the lock comes back by itself. Time only runs down while you use a locked app.

You earn minutes with push-ups: 1 push-up is 1 minute. Lean your phone on a wall, get down, and the camera counts for you. Do 10 and your apps open for 10 minutes.

A push-up didn't count? Palms Down tells you why, on the screen and out loud: "Go lower" or "Push all the way up". You fix the next one and keep going.

FREE
- Lock single apps or whole groups
- Lock all day, or only at set times, such as 9 to 5 on weekdays
- Set how long each unlock lasts: 5, 10, 15 or 20 minutes
- One 5-minute skip a day
- Push-ups, knee push-ups included
- Your week at a glance, your days in a row, and your history as a file whenever you want it
- No account and no ads

ALL MOVES, $4.99 A MONTH
- Squats, lunges, jumping jacks, sit-ups and plank, for days when your arms are done
- A 4-week program that picks the move for each day, and a new one with an app update every month
Renews automatically every month until you cancel in iPhone Settings. If you stop, push-ups still open your apps.

PRIVATE
Counting happens on your iPhone. Pictures are never saved or sent, and we never know which apps you lock.

Needs iOS 26.5 or later.

Privacy: https://jobcatcherapp.com/privacy/palms-down
Terms: https://jobcatcherapp.com/terms

**Before submitting:** the owner's go-ahead, Apple's Family Controls approval, a passed `iphone-test.md`, a trademark check on the name, at least two programs waiting in `next/` (see `programs.md`), and a reviewer packet (recording on a real iPhone, test steps, services used, proof of rights).
The page leads with screen time, push-ups second. Pictures use Apple's own iPhone frames, screen time pictures first. The release build is made with Xcode Cloud, and the signing key never goes in this public repository.
If the usage timer fails its test, remove "Time only runs down while you use a locked app."

**Notes for the reviewer**

Locking apps, lock hours, push-ups, the daily skip and the history are free with no limit. The All Moves plan adds five exercises the camera can count, and a 4-week program that picks the move for each day. Nothing from Screen Time is sold.
The plan also shows itself once, when the app is opened after the first earned minutes were used. The X closes it, and nothing is held back.
To see it any time: Moves, then Squats opens the plan. Moves, then 4-week programs shows the programs in this version. Each monthly update of the app adds one. Nothing is downloaded, hidden or opened by date.
The recording shows the plan appearing by itself after the first earned minutes.

**Countries and languages**

- Launch: separate US, UK, Australia and Canada pages, each with its own search words. Drafts: `store-listing-uk-au-ca.md`.
- Ten more languages are translated but left out of version 1. Four go live in the first update after 4 weeks of English results, if the English page gets downloads, and six in the next. Drafts: `store-listing-languages.md`. A language goes live only when the page, the pictures, the paid screen and the app are all in it.
- Captions, in bold with the key word larger or underlined: 1 Push-ups first, then your apps. 2 One push-up is one minute. 3 Didn't count? It says why. 4 Locking apps is free. 5 Arms tired? Use your legs (All Moves).
- Apple's picture order: the first one shows a locked app and the push-ups that open it, with "Go lower" on the counting screen.
- Send Apple a feature nomination at least 3 weeks before launch.

**Reviewer packet**

- The notes, questions with answers, recording script, privacy and age answers are kept outside this repository. Store pictures: `design/store/make.js`.
- Run `tools/check_ipa.sh` on the exact file sent to Apple. All four programs must carry the Family Controls permission, and nothing else may link Screen Time.
- Answers to Apple's spam questions are drafted outside this repository. Check them against the final version first.
- `testers.md`, kept in the project files and not here, answers "What beta testing did you conduct?" with our own testing. Never claim outside testers we didn't have.
- In App Store Connect the plan needs all its details, a picture of the paid screen, and its box ticked on this version's page.
- Submit the exact build that passed on a real iPhone and iPad. After "Add for Review", press "Submit for Review" and check that it says "Waiting for Review".
- The five other moves and the programs are marked as paid in the description and with a lock in the app.
- Check on an iPad too, even though this is an iPhone app.
