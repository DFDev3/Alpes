import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/auth_service.dart';
import 'providers/language_provider.dart';
import 'pages/map_page.dart';
import 'pages/login_page.dart';
import 'pages/welcome_page.dart';
import 'pages/data_consent_page.dart';
import 'pages/register_page.dart';
import 'pages/profile_page.dart';
import 'pages/track_page.dart';
import 'pages/report_page.dart';
import 'pages/review_page.dart';
import 'pages/reports_list_page.dart';
import 'pages/reviews_list_page.dart';
import 'pages/service_directory.dart';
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
    return ChangeNotifierProvider(
      create: (_) => LanguageProvider(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Hiking App',
        theme: ThemeData(primarySwatch: Colors.green),
        initialRoute: '/welcome',

        routes: {
        '/welcome': (_) => const WelcomePage(),
        '/data': (_) => const DataConsentPage(),
        '/': (_) => const MapPage(),
        '/login': (_) => const LoginPage(),
        '/register': (_) => const RegisterPage(),
        '/contact': (_) => const ContactPage(),

        '/reports_list': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
          return ReportsListPage(
            routeId: args['routeId'] as String,
            routeName: args['routeName'] as String,
          );
        },

        '/reviews_list': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
          return ReviewsListPage(
            routeId: args['routeId'] as String,
            routeName: args['routeName'] as String,
          );
        },

        '/profile': (context) {
          if (!AuthService().isLoggedIn) {
            // Strict redirect to login if not authenticated
            Future.microtask(() {
              if (!context.mounted) return;
              Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
            });
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          final cu = AuthService().currentUser;
          return ProfilePage(
            user: UserProfile(
              id: cu?['user_id']?.toString() ?? 'NA',
              name: cu?['nombre']?.toString() ?? 'User',
              email: cu?['email']?.toString() ?? 'unknown@example.com',
              nationality: 'N/A',
              emergencyContact: null,
            ),
            onBack: () => Navigator.pop(context),
            onLogout: () async {
              await AuthService().clearSession();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
              }
            },
            onUpdateUser: (user) {
              debugPrint('User updated: ${user.name}');
            },
          );
        },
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
              onReportAlert: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ReportPage(ruta: args.ruta),
                  ),
                );
              },
              onLeaveExperience: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ReviewPage(ruta: args.ruta),
                  ),
                );
              },
            ),
          );
        }
        return null; // fall back to default behavior
      },
      ),
    );
  }
}
