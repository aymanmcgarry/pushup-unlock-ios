# Ask Apple for app-locking access

Do this as soon as the Apple developer account exists. Only the account holder can send it. Apple gives no deadline.

1. In the developer account, register these four IDs, each with the Family Controls and App Groups capabilities (group `group.app.lockinpushups`):
   - `app.lockinpushups.ios` (the app)
   - `app.lockinpushups.ios.monitor` (locks the apps again when the minutes are used)
   - `app.lockinpushups.ios.shieldaction` (answers the buttons on the lock)
   - `app.lockinpushups.ios.shieldface` (gives the lock its look)
2. Send the request once for each ID: https://developer.apple.com/contact/request/family-controls-distribution

Suggested answer to "how will you use it":

> Lock In is a self-control app for adults managing their own iPhone. The person picks apps with FamilyActivityPicker, using individual authorization. ManagedSettings shields those apps until the person does a set of push-ups, which the app counts on the device with Vision. DeviceActivity then measures the minutes earned and puts the shields back. Locking is free. The app has no account, server, analytics or ads, and no Screen Time data leaves the device.

Development builds on a registered iPhone work without waiting for this.
