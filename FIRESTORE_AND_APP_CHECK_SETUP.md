Goal

Provide precise, copy/paste Firestore rules and step-by-step instructions to fix the permission-denied errors you saw during signup/login, plus guidance to enable App Check (or add a debug token) so your dev device won't get placeholder tokens.

Summary of the immediate problem

- Your app can successfully create Firebase Authentication accounts, but writing a user document to `users/{uid}` is rejected with Firestore "permission-denied".
- Firestore rules are blocking writes (or App Check enforcement / missing App Check API is blocking writes).
- The quick fix is to update Firestore rules to allow authenticated users to write their own user doc and to either configure App Check properly or temporarily disable App Check enforcement while developing.

Recommended Firestore rules (safe, minimal)

These rules allow authenticated users to create / read / update / delete only their own document in the `users` collection. They are commonly used during development; review and harden before shipping.

rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    // Allow authenticated users to read/write their own user profile
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }

    // Allow read-only public access to products collection (example)
    match /products/{productId} {
      allow read: if true;
      // write rules for products should be restricted to server/admins only
    }

    // Add other collections rules here.
  }
}

How to apply these rules (Firebase Console)

1. Open the Firebase Console for your project.
2. Navigate to Firestore Database → Rules.
3. Replace the existing rules with the code above.
4. Click Publish.

How to apply rules with Firebase CLI (optional)

1. Install firebase-tools and login:

   ```bash
   npm install -g firebase-tools
   firebase login
   firebase init firestore
   ```

2. Put the rules in `firestore.rules` (the CLI creates that file). Example file content is the same as above.

3. Deploy rules:

   ```bash
   firebase deploy --only firestore:rules
   ```

App Check — enabling & debug tokens (dev)

Your logs showed:

- "Firebase App Check API has not been used in project ..." (API not enabled) and
- "Too many attempts" when forcing token refreshes.

Option A — Quick developer fix: register a debug token

1. When running the app in debug mode the SDK prints a debug secret in the device logs. Example log line from your run:

   "Enter this debug secret into the allow list in the Firebase Console for your project: 83dd1434-5d01-42b1-ba76-a701d71db20e"

2. Copy that token. In Firebase Console:
   - Open App Check → Choose your app (Android or iOS).
   - Click "Add debug token" and paste the token.
   - Save.

3. Restart your app on the same device. The App Check debug provider will now return a valid token for that device.

Option B — Enable App Check API + production providers (recommended for production)

1. Open Google Cloud Console (the link from the logs):

   https://console.developers.google.com/apis/api/firebaseappcheck.googleapis.com/overview?project=<PROJECT_ID>

2. Click "Enable" for the Firebase App Check API.

3. In Firebase Console → App Check configure the provider for Android (Play Integrity / SafetyNet), iOS (DeviceCheck / App Attest) and register your app.

4. Wait a few minutes for the API to propagate.

If you enable enforcement prematurely you may block clients until all devices are registered; for development prefer debug tokens.

Temporary dev option (if you want to avoid server-side changes)

If you can't update Firestore rules or App Check right now and want the app to be fully usable locally, I can apply a tiny dev-only change that:

- Skips writing the user profile and skipping FCM token saves when the app is running in debug mode. This keeps accounts created by Firebase Auth functional locally while you fix server config.

I already made a partial change: Firestore write failures during signup are recorded but not fatal. If you want me to *completely skip* those writes in debug builds, reply: "Please skip server writes in dev" and I'll make that patch.

Checklist to resolve the issue now

1. Apply Firestore rules shown above in Firebase Console (or via Firebase CLI).
2. Register the debug token printed in the logs to the App Check debug allowlist OR enable/complete App Check setup in Google Cloud Console and Firebase Console.
3. Re-run the app (flutter clean; flutter run) and confirm signup/login works and Firestore writes succeed.

What I can do next for you (pick one)

A) Walk you step-by-step through applying these Firestore rules in the Firebase Console (I will give the exact clicks and expected UI text).  
B) Add a temporary dev-only toggle that completely disables user-doc writes and FCM token writes (so no server config required while developing).  
C) Provide a short script/commands to enable App Check API in Google Cloud and register your app providers (note: you still must configure Play Integrity / DeviceCheck per platform).  

Tell me which option you want or confirm "Apply rules + register debug token" and I'll guide you through the Console steps interactively.