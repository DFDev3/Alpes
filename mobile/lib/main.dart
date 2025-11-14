import 'package:flutter/material.dart';
import 'pages/home_page.dart';
import 'pages/login_page.dart';
import 'pages/welcome_page.dart';
import 'pages/data_consent_page.dart';
import 'pages/register_page.dart';
import 'pages/profile_page.dart';
import 'pages/track_page.dart';
import 'models/trail.dart';

// ---------------------------------------------------
// App
// ---------------------------------------------------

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
      initialRoute: '/welcome',

      routes: {
        '/welcome': (_) => const WelcomePage(),
        '/data': (_) => const DataConsentPage(),
        '/': (_) => const HomePage(),
        '/login': (_) => const LoginPage(),
        '/register': (_) => const RegisterPage(),

        '/track': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as MapScreenArguments;

          return TrackPage(
            language: args.language,
            trail: args.trail,
            onBack: () => Navigator.pop(context),
            onReportAlert: () {
              ScaffoldMessenger.of(context)
                  .showSnackBar(const SnackBar(content: Text("Alert reported")));
            },
            onLeaveExperience: () {
              ScaffoldMessenger.of(context)
                  .showSnackBar(const SnackBar(content: Text("Experience saved")));
            },
          );
        },

        '/profile': (context) => ProfilePage(
          user: UserProfile(
            id: '1',
            name: 'John Doe',
            email: 'john@example.com',
            nationality: 'Colombia',
            emergencyContact: '+57 300 123 4567',
          ),
          onBack: () => Navigator.pop(context),
          onLogout: () {
            Navigator.popUntil(context, ModalRoute.withName('/'));
          },
          onUpdateUser: (user) {
            debugPrint('User updated: ${user.name}');
          },
        ),
      },
    );
  }
}
