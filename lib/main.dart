import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'pages/dashboard/main_dashboard.dart';
import 'pages/signup_and_in/signup.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'firebase_options.dart';

void main() async {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    debugPrint("--- APP STARTUP ---");

    try {
      debugPrint("Initializing Environment Variables...");
      try {
        await dotenv.load(fileName: ".env");
        debugPrint("Environment variables loaded successfully.");
      } catch (e) {
        debugPrint("Warning: Could not load .env file. Ensure it exists in assets. Error: $e");
      }
      
      debugPrint("Initializing Firebase...");
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }
      
      runApp(const MyApp());
    } catch (e, stack) {
      debugPrint("CRITICAL ERROR DURING STARTUP: $e");
      debugPrint(stack.toString());
      runApp(MaterialApp(
        home: Scaffold(
          body: Center(child: Text("Startup Failure: $e")),
        ),
      ));
    }
  }, (error, stack) {
    debugPrint("UNCAUGHT ASYNC ERROR: $error");
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Fitness App',
      home: const AuthWrapper(),
      theme: ThemeData(
        fontFamily: "Poppins",
        useMaterial3: true,
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasData && snapshot.data != null) {
          return const MainDashboardPage();
        }
        return const Signup();
      },
    );
  }
}
