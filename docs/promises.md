# What Palms Down promises, and the test that proves it

Every claim in the plan, the App Store page, the paid screen and the settings. A new claim needs a line here. "Phone N" is a line in `iphone-test.md`: locks and the camera can't run in a simulator.

| Promise | Proof |
|---|---|
| 1 push-up is 1 minute, and other moves earn the same time | `testEachMoveEarnsTheSameTime`, `testASetOpensTheAppsAndIsRemembered` |
| The camera counts for you | `testTenPushUpsCountTen`, `testCountsWhatAppleSawFromEveryAngle`, the Counter workflow, Phone 3 |
| It doesn't count half push-ups, waving or one lifted hand | `testHalfPushUpsDoNotCount`, `testBendingTheArmsWhileStandingDoesNotCount`, `testLiftingOneHandCountsNothing` |
| Knee push-ups count | Phone 13 |
| Losing sight of you keeps your count | `testLosingSightKeepsTheCount` |
| Apps stay locked until you do a set | `testASetOpensTheAppsAndIsRemembered`, Phone 1 |
| The lock's button goes straight to the camera | `testTheLocksButtonGoesStraightToCounting`, Phone 2 |
| Time only runs down while you use a locked app | `testMinutesRunDownAndLock`, Phone 4 |
| The lock returns by itself | `testMinutesUsedWhileAwayAreSeenOnReturn`, Phone 4 |
| Another set adds to what is left | `testAnotherSetAddsToWhatIsLeft`, Phone 6 |
| Minutes stay right after a restart and over midnight | `testClosingTheAppKeepsMinutesSettingsAndHistory`, `testMinutesCarryOverMidnightAndTheSkipComesBack`, Phone 9 |
| If the phone's timer fails, minutes are kept and apps stay locked | `testMinutesAreKeptWhenTheTimerWontStart`, `testTimerThatFiresTooEarlyIsRestartedNotBelieved` |
| One 5-minute skip a day | `testOneSkipADay`, Phone 5 |
| Sets of 5, 10, 15 or 20 | `testTheLockNeverSells` goes through each |
| Lock single apps or whole groups | Phone 1 and 7. Apple allows 50 single apps, and the app says so |
| Changing apps or pausing costs one set | `testPausingCostsASetAndEarnsNothing` |
| Count aloud, over music | Phone 10 |
| Works without the camera, by touch | `testRefusedCameraFallsBackToTouchAndPushUps`, `testTouchingTooFastCountsOnce` |
| Works when Screen Time is refused, and recovers | `testScreenTimeRefusedStillCounts`, `testAccessTakenAwayAndGivenBack`, Phone 8 |
| Your week at a glance | `testWeekEndsToday`, `testTheWeekSurvivesAnotherCalendarAndClockChanges` |
| $4.99 a month, no trial, and the price comes from Apple | `testPriceLoadsPurchaseOpensMovesAndRefundTakesThemBack` |
| It renews until you cancel, and a cancelled plan stays open until the paid month ends | `testRenewingKeepsTheMovesOpen`, `testCancelledStaysOpenUntilThePaidMonthEnds` |
| A failed card is explained, and nothing closes during Apple's grace period | `testFailedCardClosesTheMovesAndSaysWhy`, `testFailedCardKeepsTheMovesOpenInApplesGracePeriod` |
| When the plan ends, push-ups still open the apps and progress stays | `testWhenThePlanEndsPushUpsStillOpenTheApps` |
| An ended plan can be started again | `testEndedPlanCanBeStartedAgain` |
| A new 4-week program every month, six ready | `testSixMonthsAreReadyAndEachIsFourFullWeeks`, `testANewOneOpensOnTheFirstOfTheMonth` |
| The program chooses the move and waits when you miss a day | `testFollowingAProgramChoosesTheMoveAndEverySetCounts`, `testOneSessionADayAndMissedDaysWait` |
| Paying opens five moves at once and chooses the one you tapped | `testFirstOpenToOpenAppsToPaidMove` |
| Ask to Buy, interrupted, cancelled and failed payments are safe | The other tests in `PurchaseTests` |
| Restore works, and says kindly when there is nothing | `testRestoreFindsAnOldPurchaseAndSaysWhenThereIsNone` |
| Paid people stay paid without internet | `testStoreOutOfReachKeepsPaidPeoplePaid` |
| A refund keeps your data and puts you back on push-ups | `testRefundPutsPeopleBackOnPushUps` |
| The lock never sells anything | `testTheLockNeverSells` |
| No account, ads, tracking or server | `testWebPagesAreOurOwn`, and the customer build prints every web address inside it |
| Pictures are never saved or sent | Reading the code: only `PoseCamera` sees them, and it keeps joints, not pictures |

## Free and paid
Free forever: locks, push-ups, sets, skip, week. There is no counted limit. Everyone can look at every program. The paid screen opens from tapping one of the five other moves or "Start this program". It also opens by itself once ever, on a visit after the first earned minutes were used (`testPriceShowsItselfOnceAfterTheFirstMinutesAreUsed`). It never stands between a set and the opened apps.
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
