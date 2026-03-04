This folder contains example Cloud Functions (Node.js) to send FCM notifications when a new chat message is created.

NOTES:
- These functions are samples and won't run from this repository directly. Deploy them with Firebase CLI in your Firebase project.
- Make sure you enable Cloud Functions and set up proper service account credentials.

1) Install dependencies

```bash
cd functions
npm install firebase-admin firebase-functions
```

2) Deploy

```bash
firebase deploy --only functions
```

3) Example trigger: on new message, send notification to the other participant

See `index.js` for the example implementation.
