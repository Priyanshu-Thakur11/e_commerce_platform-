const functions = require('firebase-functions');
const admin = require('firebase-admin');
admin.initializeApp();

// When a new message is created under chats/{chatId}/messages/{msgId}
exports.onNewChatMessage = functions.firestore
  .document('chats/{chatId}/messages/{msgId}')
  .onCreate(async (snap, context) => {
    const message = snap.data();
    const chatId = context.params.chatId;

    // Load chat doc to know participants
    const chatSnap = await admin.firestore().doc(`chats/${chatId}`).get();
    if (!chatSnap.exists) return null;

    const chat = chatSnap.data();
    const participants = chat.participants || [];

    // Determine recipients (all participants except sender)
    const recipients = participants.filter(p => p !== message.senderId);

    // Fetch FCM tokens for recipients from users collection (assumes token saved on user doc)
    const tokens = [];
    for (const uid of recipients) {
      const userSnap = await admin.firestore().doc(`users/${uid}`).get();
      if (!userSnap.exists) continue;
      const user = userSnap.data();
      if (user && user.fcmToken) tokens.push(user.fcmToken);
    }

    if (tokens.length === 0) return null;

    const payload = {
      notification: {
        title: chat.productId ? 'Message about product' : 'New Message',
        body: message.message ? message.message : (message.type === 'image' ? 'Image' : 'New message'),
      },
      data: {
        chatId: chatId,
      },
    };

    // Send to all tokens (for simplicity)
    try {
      await admin.messaging().sendToDevice(tokens, payload);
    } catch (err) {
      console.error('FCM send error', err);
    }

    return null;
  });
