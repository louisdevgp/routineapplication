import 'package:firebase_messaging/firebase_messaging.dart';

class FirebaseApi {
  // Create instance of the firebase_messaging
  final _firebaseMessaging = FirebaseMessaging.instance;

  // Function to initialize notifications

  Future<void> initNotifications() async {
    // request permissions from user
    await _firebaseMessaging.requestPermission();

    // fetch the FCM token
    final fcmToken = await _firebaseMessaging.getToken();

    // print te FCM

    print('Token is ${fcmToken.toString()}');
  }

  //
}
