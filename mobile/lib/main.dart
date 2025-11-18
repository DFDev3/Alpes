import 'package:flutter/material.dart';
import 'services/auth_service.dart';
import 'pages/home_page.dart';
import 'pages/login_page.dart';
import 'pages/welcome_page.dart';
import 'pages/data_consent_page.dart';
import 'pages/register_page.dart';
import 'pages/profile_page.dart';
import 'pages/track_page.dart';
import 'models/ruta.dart';

// ---------------------------------------------------
// App
// ---------------------------------------------------

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AuthService().loadSession();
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
      initialRoute: '/',

      routes: {
        '/welcome': (_) => const WelcomePage(),
        '/data': (_) => const DataConsentPage(),
        '/': (_) => const HomePage(),
        '/login': (_) => const LoginPage(),
        '/register': (_) => const RegisterPage(),

        '/profile': (context) => ProfilePage(
          user: UserProfile(
            id: '1',
            name: 'John Doe',
            email: 'john@example.com',
            nationality: 'Colombia',
            emergencyContact: '+57 300 123 4567',
          ),
          onBack: () => Navigator.pop(context),
          onLogout: () async {
            await AuthService().clearSession();
            if (context.mounted) {
              // Navigate to login and clear back stack
              Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
            }
          },
          onUpdateUser: (user) {
            debugPrint('User updated: ${user.name}');
          },
        ),
      },
      onGenerateRoute: (settings) {
        final name = settings.name ?? '';
        final uri = Uri.tryParse(name);
        if (uri != null && uri.pathSegments.length == 2 && uri.pathSegments[0] == 'rutas') {
          final rutaId = uri.pathSegments[1];
          final args = settings.arguments as MapScreenArguments?;
          if (args == null) {
            return MaterialPageRoute(
              settings: settings,
              builder: (context) => Scaffold(
                appBar: AppBar(title: const Text('Route')),
                body: Center(
                  child: Text('Missing arguments for ruta $rutaId'),
                ),
              ),
            );
          }
          return MaterialPageRoute(
            settings: settings,
            builder: (context) => TrackPage(
              language: args.language,
              ruta: args.ruta,
              onBack: () => Navigator.pop(context),
              onReportAlert: () {
                ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text('Alert reported')));
              },
              onLeaveExperience: () {
                ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text('Experience saved')));
              },
            ),
          );
        }
        return null; // fall back to default behavior
      },
    );
  }
}
