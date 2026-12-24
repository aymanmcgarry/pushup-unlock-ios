# Palms Down

An iPhone app that locks the apps you choose. Push-ups open them: 1 push-up is 1 minute.

**Status:** approved (look 3 Rings, logo C, $4.99 a month since Dec 24, replacing the earlier one-time price) and built. Tested in the iPhone simulator, not yet on a real iPhone.

- Plan: https://claude.ai/artifact/QWDzRwBjZuKirHqJwxifyh
- All 28 steps: https://claude.ai/artifact/Vw1dHN1JLCNPbceAUU7gFR

- Next steps: [ask Apple for app-locking access](docs/apple-request.md), [first test on a real iPhone](docs/iphone-test.md), [App Store page draft](docs/store-listing.md)

## Rules
- Rings are always ten or so separate pieces (one per push-up). Never draw nested solid rings: Apple forbids copying its Activity rings.
- Locking apps is always free. Only extra exercises and the monthly programs are paid (App Store rule 4.10 forbids charging for Screen Time tools).
- No server, account, tracking, ads or outside packages. Camera frames are never saved or sent.
- iOS 26.5 or later, because the lock screen button opens the app with `ShieldActionResponse.openParentalControlsApp`.
- Mac builds run by hand only. They need `macos-26` or `xcode-27`, because the lock's button needs the iOS 26.5 SDK, which `macos-15` lacks.

## How the code is laid out
- `Core/` the rules: counting, minutes, the lock's words, history. Test on any computer: `docker run --rm -v $PWD:/w -w /w swift:6.1-noble swift test`
- Every sentence is translated into nine languages, which stay out of the first version: words go through `String(localized:)` or a SwiftUI text, and end up in `Shared/Localizable.xcstrings`. `python3 tools/words.py` fails when one is missing. Write whole sentences, never pieces glued together.
- `App/` the screens, camera and purchase. `Shared/` what the app and its add-ons both use.
- `Extensions/` `Monitor` locks the apps when the minutes are used and when the lock hours start, `ShieldAction` answers the lock's buttons, `ShieldFace` gives the lock its look.
- `project.yml` makes the Xcode project (`xcodegen generate`).
- Mac checks: Actions > Check > Run workflow, by hand only. It builds the customer version, looks for test leftovers, then runs the tests on six simulated devices, listed in the workflow. Logs and pictures land on `check-results-macos-26` and `check-results-xcode-27`.
- `next/` programs waiting for a monthly update (`docs/programs.md`). `tools/words.py` checks the nine translations, `tools/programs.py` the waiting programs.
- `docs/promises.md` lists everything the app promises and the test that proves it.
- `Counter` (same place) plays drawn push-ups in `tools/bodies` through Apple's body finder. Its log lands on `counter-results`; copy its `seen-poses.json` into `tools/` when the finder or the drawings change.
- Debug builds take `-pretend` (stand-in camera and Screen Time) and `-pretend -demo 13` (opens one of the 27 designed screens).
- Apple allows 50 apps picked one by one. Whole categories don't count toward that.

## Prove first, on a real iPhone
1. The lock screen button (`ShieldActionDelegate`), reported dead by one developer on iOS 27.2.1.
2. A usage-based timer (`DeviceActivityEvent` threshold). Schedules can't be shorter than 15 minutes. Fall back to clock time if it is unreliable.
3. Push-up counting with Vision body pose (elbow angle), with a no-camera tap mode.

Family Controls distribution access must be requested for the app and for each extension: Device Activity Monitor, Shield Action, Shield Configuration.

## Design files
`design/screens` has the images and `design/source` the scripts that draw them (their paths point at a temporary folder). The athletes are posed from the MakeHuman CC0 body.
`gen3.py` draws the chosen look. The photo in the camera screens is for mockups only, CC BY 2.0: Christopher Jimenez (flickr.com/photos/goawayreadsomebooks/8557862627), cropped and darkened. `cam2.jpg`, used by an earlier look, is by Jonas Nordström (flickr.com/photos/windyjonas/14611286328), CC BY 2.0. Never ship them in the app.
