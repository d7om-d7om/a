# SubscriptionMVP (SwiftUI)

This is a local‑only SwiftUI MVP for a subscription manager app.

## How to run
1. Create a new iOS App project in Xcode (App template, SwiftUI).
2. Replace the generated Swift files with the contents of this folder, or add these files to the new project.
3. Ensure the deployment target is iOS 17+.
4. Build and run on an iPhone simulator or device.

## Notes
- Local data is saved to `subscriptions.json` in the app Documents directory.
- Renewal reminders use local notifications; the app will request permission at runtime.
