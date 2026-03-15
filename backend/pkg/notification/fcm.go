package notification

import (
	"log"
)

// Message represents a push notification payload.
type Message struct {
	UserID string
	Title  string
	Body   string
	Data   map[string]string
}

// SendPush sends a push notification to a user's devices.
// Currently a stub -- requires Firebase Admin SDK credentials to actually send.
//
// TODO: When Firebase Admin SDK is configured:
//  1. Look up user's FCM tokens from fcm_tokens table
//  2. Build messaging.Message with token, notification, and data payload
//  3. Send via messaging.Send(ctx, message)
//  4. Handle token expiration (delete stale tokens from DB)
func SendPush(userID, title, body string, data map[string]string) {
	log.Printf("PUSH STUB: user=%s title=%s body=%s data=%v", userID, title, body, data)
}

// SendPushMulti sends a push notification to multiple users.
// Currently a stub.
func SendPushMulti(userIDs []string, title, body string, data map[string]string) {
	for _, uid := range userIDs {
		SendPush(uid, title, body, data)
	}
}
