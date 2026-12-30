# First test on a real iPhone

Needs iOS 26.5 or later. These can't be tested in a simulator, so nothing here is proven yet.

| # | Do this | It should |
|---|---|---|
| 1 | Set up, lock one app, open it | Show the Palms Down lock with the right words, colors and icon |
| 2 | Tap "Do 10 push-ups" on the lock | Open Palms Down straight on the camera |
| 3 | Do 10 push-ups facing the phone, 3 steps away | Count 10, then open the apps |
| 4 | Use the app for 10 minutes, with a break of 10 minutes with the phone off | Lock after 10 minutes of use, not 10 minutes on the clock |
| 5 | Tap "Skip once today" | Take the lock away for 5 minutes, then offer only "Close" that day |
| 6 | Do a second set with 5 minutes left | Show 15 minutes |
| 7 | Lock a whole group, such as Games | Lock every game, and never lock Palms Down itself |
| 8 | Turn off Screen Time access in Settings | Explain it on return, without crashing |
| 9 | Restart the phone while locked, and while open | Keep the lock, and keep the right minutes |
| 10 | Each paid move, 20 times, with music playing | Count 19 to 21, read aloud over the music |
| 11 | Install it on an iPad and go through 1 to 5 | Work the same, with nothing cut off |
| 12 | Say no to the camera, then to notifications | Offer counting by touch, and keep working without the 1-minute warning |
| 13 | Do 10 push-ups on your knees | Count all 10 |
| 14 | Fresh install, a stopwatch, and someone who has never seen it: from the first tap to earned minutes | Take under 2 minutes |
| 15 | Low Power Mode on: 10 push-ups, a 40-second plank against a stopwatch, and 5 minutes of a locked app | Count 10, end within 2 seconds of the stopwatch, and lock after 5 minutes |
| 16 | Count sets for 15 minutes until the phone is warm, then do 15 again | Work the same. Write down the iPhone model. If no old iPhone was tried, say so in `testers.md` |
| 17 | After 6 of 10 push-ups: take a phone call, then another time close the app | Go on from 6 on return |
| 18 | Earn 10 minutes, turn off Screen Time access, open a locked app, turn access back on, open Palms Down | Say "Your locks are off", then keep the minutes and lock again when they are used |
| 19 | Do 5 shallow push-ups, then 5 where you never straighten your arms, then 10 good ones | Say "Go lower", then "Push all the way up", count none of those, then count all 10 with no advice |
| 20 | Settings, Lock hours, Set times: start in 5 minutes, end 10 minutes later. Close Palms Down and wait with the phone locked | Lock and open by itself within a minute or two of each time. Write down how late it was |
| 21 | Outside the hours, earn 10 minutes. Use a locked app for 5 minutes, then wait for the hours to start | Keep 10 minutes until the hours start, then count down and lock |
| 22 | Hours from 10 PM to 7 AM: look at 9:59 PM, 10:01 PM, the next morning, and after a restart during the night | Follow the clock each time. Change the time zone by hand once and open Palms Down: the locks follow the new clock |
| 23 | TestFlight, a child's account with Ask to Buy: ask for the plan and have a parent refuse. Ask again and have the parent approve, with Palms Down open | Keep the moves closed after the no, also after closing and reopening the app. Open them after the yes |
| 24 | TestFlight: buy the plan, cancel it, wait until it ends, buy it again, on iOS 27 | Close the moves at the end, and open them again right after the second purchase |
| 25 | TestFlight, with the plan bought: Settings, Manage subscription, five times, on iOS 27 | Bring Apple's page each time. If it doesn't come, a second press opens it in the browser |

Goal: 95 of 100 real push-ups counted, and no more than 2 false ones. `testers.md` in the project files says who tried it.
If 4 fails, change to clock time and change the words "Time only runs down while you use a locked app."
