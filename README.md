# Lock In

An iPhone app that locks the apps you choose. Push-ups open them: 1 push-up is 1 minute.

**Status:** design and plan only. The name Lock In and look 3 (Rings) are chosen. No app code until the owner approves the price and plan.

- Plan: https://claude.ai/artifact/QWDzRwBjZuKirHqJwxifyh
- All 23 steps: https://claude.ai/artifact/Vw1dHN1JLCNPbceAUU7gFR

## Rules
- Rings are always ten or so separate pieces (one per push-up). Never draw nested solid rings: Apple forbids copying its Activity rings.
- Locking apps is always free. Only extra exercises are paid (App Store rule 4.10 forbids charging for Screen Time tools).
- No server, account, tracking, ads or outside packages. Camera frames are never saved or sent.
- iOS 26.5 or later, because the lock screen button opens the app with `ShieldActionResponse.openParentalControlsApp`.
- Mac builds run by hand only, on GitHub's free minutes, which all the owner's apps share.

## Prove first, on a real iPhone
1. The lock screen button (`ShieldActionDelegate`), reported dead by one developer on iOS 27.2.1.
2. A usage-based timer (`DeviceActivityEvent` threshold). Schedules can't be shorter than 15 minutes. Fall back to clock time if it is unreliable.
3. Push-up counting with Vision body pose (elbow angle), with a no-camera tap mode.

Family Controls distribution access must be requested for the app and for each extension: Device Activity Monitor, Shield Action, Shield Configuration.

## Design files
`design/screens` has the images and `design/source` the scripts that draw them (their paths point at a temporary folder). The athletes are posed from the MakeHuman CC0 body.
`gen3.py` draws the chosen look. The photo in the camera screens is for mockups only, CC BY 2.0: Christopher Jimenez (flickr.com/photos/goawayreadsomebooks/8557862627), cropped and darkened. `cam2.jpg`, used by an earlier look, is by Jonas Nordström (flickr.com/photos/windyjonas/14611286328), CC BY 2.0. Never ship them in the app.
