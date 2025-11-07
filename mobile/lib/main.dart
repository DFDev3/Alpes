import 'package:flutter/material.dart';
import 'pages/home_page.dart';
import 'pages/login_page.dart';
import 'pages/welcome_page.dart';
import 'pages/data_consent_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Hiking App',
      theme: ThemeData(primarySwatch: Colors.green),

      // Only use routes and initialRoute:
      initialRoute: '/welcome',
      routes: {
        '/': (_) => const HomePage(),
        '/data': (_) => const DataConsentPage(),
        '/login': (_) => const LoginPage(),
        '/welcome': (_) => const WelcomePage(),
      },
    );
  }
}
