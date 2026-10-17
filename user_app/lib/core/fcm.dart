/// Firebase Cloud Messaging hook.
/// After adding firebase_core + firebase_messaging, call [syncToken] after login.
class FcmBridge {
  static Future<String?> syncToken() async {
    // final token = await FirebaseMessaging.instance.getToken();
    // send token with POST /auth/login { fcmToken }
    return null;
  }
}
