import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:Gp_Routing/api/firebase_api.dart';
import 'package:Gp_Routing/firebase_options.dart';
import 'package:Gp_Routing/screens/dashboard.screen.dart';
import 'package:Gp_Routing/screens/login.screen.dart';
import 'package:Gp_Routing/screens/onbaording.screen.dart';
import 'package:Gp_Routing/screens/profile.screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // await Firebase.initializeApp();
  // await FirebaseApi().initNotifications();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  Future<String> checkInitialStatus() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    bool hasToken = prefs.containsKey('token');
    bool onboardingCompleted = prefs.getBool('onboardingCompleted') ?? false;

    if (!onboardingCompleted) {
      return 'onboarding';
    } else if (hasToken) {
      return 'dashboard';
    } else {
      return 'login';
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Routine App',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
      ),
      home: FutureBuilder(
        future: checkInitialStatus(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else {
            if (snapshot.data == 'onboarding') {
              return OnboardingPage();
            } else if (snapshot.data == 'dashboard') {
              return Dashboard();
            } else {
              return LoginPage();
            }
          }
        },
      ),
      routes: {
        '/login': (context) => LoginPage(),
        '/dashboard': (context) => Dashboard(),
        '/profile': (context) =>
            ProfilePage(), // Ajoutez la route vers EditProfilePage
      },
    );
  }
}
