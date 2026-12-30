# What Palms Down promises, and the test that proves it

Every claim in the plan, the App Store page, the paid screen and the settings. A new claim needs a line here. "Phone N" is a line in `iphone-test.md`: locks and the camera can't run in a simulator.

| Promise | Proof |
|---|---|
| 1 push-up is 1 minute, and other moves earn the same time | `testEachMoveEarnsTheSameTime`, `testASetOpensTheAppsAndIsRemembered` |
| The camera counts for you | `testTenPushUpsCountTen`, `testCountsWhatAppleSawFromEveryAngle`, the Counter workflow, Phone 3 |
| It doesn't count half push-ups, waving or one lifted hand | `testHalfPushUpsDoNotCount`, `testBendingTheArmsWhileStandingDoesNotCount`, `testLiftingOneHandCountsNothing` |
| When a push-up doesn't count, the app says why, on the screen and out loud. Good ones are never called misses | `testAMissSaysWhy`, `testGoodPushUpsAreNeverCalledMisses`, `testCountsWhatAppleSawFromEveryAngle`, `testAPushUpThatDoesntCountSaysWhy`, Phone 19 |
| Knee push-ups count | Phone 13 |
| Losing sight of you keeps your count | `testLosingSightKeepsTheCount` |
| Apps stay locked until you do a set | `testASetOpensTheAppsAndIsRemembered`, Phone 1 |
| The lock's button goes straight to the camera | `testTheLocksButtonGoesStraightToCounting`, Phone 2 |
| Time only runs down while you use a locked app | `testMinutesRunDownAndLock`, `testMinutesAreExplainedInOneWay`, Phone 4 |
| The lock returns by itself | `testMinutesUsedWhileAwayAreSeenOnReturn`, Phone 4 |
| Another set adds to what is left | `testAnotherSetAddsToWhatIsLeft`, Phone 6 |
| Minutes stay right after a restart and over midnight | `testClosingTheAppKeepsMinutesSettingsAndHistory`, `testMinutesCarryOverMidnightAndTheSkipComesBack`, Phone 9 |
| If the phone's timer fails, minutes are kept and apps stay locked | `testMinutesAreKeptWhenTheTimerWontStart`, `testTimerThatFiresTooEarlyIsRestartedNotBelieved` |
| One 5-minute skip a day | `testOneSkipADay`, Phone 5 |
| Sets of 5, 10, 15 or 20 | `testTheLockNeverSells` goes through each |
| Lock single apps or whole groups | Phone 1 and 7. Apple allows 50 single apps, and the app says so |
| Lock around the clock or at set times, on chosen days, also over midnight and when the clocks change | `LockHoursTests` with each night of the week written out, `testLockHoursCostASetAndAreSaved`, Phone 20 to 22 |
| Minutes earned outside the lock hours wait | `testMinutesEarnedOutsideTheHoursWait`, Phone 21 |
| Changing apps, changing the hours or pausing costs one set. Going back to "Always" is free | `testPausingCostsASetAndEarnsNothing`, `testNewHoursCostASetAndAlwaysIsFree` |
| Count aloud, over music, without holding up the counting | `testSpeakingNeverHoldsUpTheScreen`, Phone 10 |
| Works without the camera, by touch | `testRefusedCameraFallsBackToTouchAndPushUps`, `testTouchingTooFastCountsOnce`, `testThePlanOpensWithoutTheCamera` |
| Our own words explain the camera, Screen Time and notifications before Apple asks | `testOurWordsComeBeforeEveryQuestionFromApple`, `testAWarningIsExplainedBeforeAppleAsks` |
| Works when Screen Time is refused, and recovers | `testScreenTimeRefusedStillCounts`, `testAccessTakenAwayAndGivenBack`, Phone 8 |
| A set left halfway, by a call or a closed app, goes on from there for 10 minutes | `testASetLeftHalfwayGoesOnFromThere`, `testASetGoesOnWhereItWasLeft`, Phone 17 |
| Taking Screen Time access away loses nothing, and the timer starts again | `testAccessTakenAwayKeepsMinutesAndStartsTheTimerAgain`, Phone 18 |
| Counting follows the clock on a slow or warm phone | `testPlankFollowsTheClockOnASlowPhone`, `testCountsWhatAppleSawFromEveryAngle` at 8 pictures a second, Phone 15 and 16 |
| Your history can be exported and deleted, free, also after the plan ends | `testHistoryAsATable`, `testHistoryCanBeDeletedAndMinutesStay`, `testDeletingTheHistoryCanBeCancelled` |
| An update opens everything an older version saved | `testVersion1OpensWithNothingLost`, `testAMissingOrUnknownPieceNeverErasesTheRest`, `testTheShapeOfSavedDataHasNotChanged` |
| Days in a row, and today never breaks it before it is over | `testDaysInARow` |
| Your week at a glance | `testWeekEndsToday`, `testTheWeekHasTheRightNamesOverTheNewYear`, `testTheBestDayHasItsOwnName`, `testTheWeekNamesTheRightBestDay`, `testTheWeekSurvivesAnotherCalendarAndClockChanges` |
| $4.99 a month, no trial, and the price comes from Apple | `testPriceLoadsPurchaseOpensMovesAndRefundTakesThemBack` |
| It renews until you cancel, and a cancelled plan stays open until the paid month ends | `testRenewingKeepsTheMovesOpen`, `testCancelledStaysOpenUntilThePaidMonthEnds`, `testAPlanThatRunsOutWhileTheAppIsOpenCloses` |
| Settings always opens a page to change or cancel the plan | `PlanPageTests` |
| A failed card is explained, and nothing closes during Apple's grace period | `testFailedCardClosesTheMovesAndSaysWhy`, `testFailedCardKeepsTheMovesOpenInApplesGracePeriod` |
| When the plan ends, push-ups still open the apps and progress stays | `testWhenThePlanEndsPushUpsStillOpenTheApps`, `testAPaidMoveGoesBackToPushUpsWhenThePlanHasEnded` |
| An ended plan can be started again | `testEndedPlanCanBeStartedAgain` |
| A 4-week program from day one, and a new one with an update each month | `testEachProgramIsFourFullWeeksAndNew`, and `tools/programs.py` fails when fewer than two are waiting |
| The program chooses the move and waits when you miss a day | `testFollowingAProgramChoosesTheMoveAndEverySetCounts`, `testOneSessionADayAndMissedDaysWait` |
| Paying opens five moves at once and chooses the one you tapped | `testFirstOpenToOpenAppsToPaidMove` |
| Ask to Buy, interrupted, cancelled and failed payments are safe. A refused one never opens the moves, also on iOS 27 | `testAskToBuyRefusedChangesNothing`. The other tests in `PurchaseTests` |
| Restore works, and says kindly when there is nothing | `testRestoreFindsAnOldPurchaseAndSaysWhenThereIsNone` |
| Paid people stay paid without internet | `testStoreOutOfReachKeepsPaidPeoplePaid` |
| A refund keeps your data and puts you back on push-ups | `testRefundPutsPeopleBackOnPushUps` |
| The lock never sells anything | `testTheLockNeverSells` |
| No account, ads, tracking or server | `testWebPagesAreOurOwn`, and the customer build prints every web address inside it |
| Pictures are never saved or sent | Reading the code: only `PoseCamera` sees them, and it keeps joints, not pictures |

## Layout
The end of every page is above its buttons, on the screen and under nothing else, also with the largest text: `testTheEndOfEveryPageIsAboveTheButtons`, `testTheEndOfEveryPageWithTheLargestText`. A new page needs `scrollingContent()`, or the test fails.

## Free and paid
Free forever: locks, lock hours, push-ups, sets, skip, week. There is no counted limit. Everyone can look at every program. The paid screen opens from tapping one of the five other moves or "Start this program" (`testEveryPaidMoveAndProgramAsksForThePlan`, `testAProgramThatWasBegunOrFinishedAsksForThePlanToo`). It also opens by itself once ever, on a visit after the first earned minutes were used (`testPriceShowsItselfOnceAfterTheFirstMinutesAreUsed`). It never stands between a set and the opened apps.
Paid, $4.99 a month: the five other moves and all the programs. Locking and anything from Screen Time is never sold (App Store rule 4.10).

## Why each setup step is there
| Step | What would break without it |
|---|---|
| Welcome | Nobody would know what they are about to allow |
| Lean the phone on a wall | The camera can't see a push-up from a hand or a desk |
| Camera permission, then 3 push-ups | People could lock their apps and then find out the counter can't see them. "Test it later" skips this |
| "It counted all three" | It leads into Screen Time permission, so that Apple's question doesn't come from nowhere |
| Screen Time permission and Apple's list | Nothing could be locked |
| How many push-ups | 10 is chosen already, so it is one tap |

Leaving after choosing apps goes on from there (`testLeavingSetupHalfwayGoesOnFromThere`).

## Why someone comes back next week
The apps they chose are still locked, so every time they reach for one, the lock brings them back to do a set.

A new person earns their first minutes within 2 minutes of opening the app: 3 test push-ups, two permissions, choosing apps, and one set. `testFirstOpenToOpenAppsToPaidMove` times it in the simulator without Apple's own screens. Phone 14 is the real check.

## When something gets in the way
| What happens | What the app does |
|---|---|
| No internet | Everything works except buying. Paid people stay paid |
| Phone call or Siri during a set | The count is kept, and the camera and the voice come back |
| App closed during a set | The count is kept for 10 minutes |
| App closed after a set | The minutes were saved before the screen changed |
| Screen Time access taken away | "Your locks are off", with a button to turn them back on. Apps and minutes are kept |
| Camera access taken away | Push-ups are counted by touch |
| Phone's timer won't start | Apps stay locked, minutes are kept, and a button tries again |
| Phone storage full | iOS may refuse to save. What was saved before stays, but the newest set can be lost. Not tested |
| Saved data can't be read | It is put aside, not written over, and the rest still works |
| Plan ends | Back to push-ups. History, export and program progress stay |

## Foundations, fixed before the first release
- Oldest iOS: 26.5, because that is the first version where the lock's button can open the app.
- Data: only on the phone, in the app group shared by the app and its three add-ons. No server.
- Saved data carries version 1 (`SavedData.swift`). Every update must pass `SavedDataTests`, which keeps samples of what each version saved.
