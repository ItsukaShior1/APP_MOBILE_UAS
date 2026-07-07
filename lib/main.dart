import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import 'package:app_links/app_links.dart';
import 'utils/app_theme.dart';
import 'config/supabase_config.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/reset_password_screen.dart';
import 'screens/set_new_password_screen.dart';
import 'screens/user_home_screen.dart';
import 'screens/admin_home_screen.dart';
import 'screens/helpdesk_home_screen.dart';
import 'screens/create_ticket_screen.dart';
import 'screens/ticket_detail_screen.dart';
import 'screens/admin_ticket_detail_screen.dart';
import 'screens/profile_screen.dart';
import 'models/models.dart';

// Global theme notifier
final themeNotifier = ValueNotifier<ThemeMode>(ThemeMode.light);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase
  try {
    await supabase.Supabase.initialize(
      url: SupabaseConfig.supabaseUrl,
      publishableKey: SupabaseConfig.supabaseAnonKey,
    );
    debugPrint('Supabase initialized: ${SupabaseConfig.supabaseUrl}');
  } catch (e, st) {
    debugPrint('Supabase init FAILED: $e');
    debugPrintStack(stackTrace: st);
    runApp(_SupabaseErrorApp(message: '$e'));
    return;
  }

  runApp(const MyApp());
}

class _SupabaseErrorApp extends StatelessWidget {
  const _SupabaseErrorApp({required this.message});
  final String message;
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.red.shade50,
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 64),
                const SizedBox(height: 16),
                const Text('Supabase Gagal Connect',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Text(message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _navKey = GlobalKey<NavigatorState>();
  final _appLinks = AppLinks();
  bool _handledInitial = false;

  @override
  void initState() {
    super.initState();
    _setupDeepLinks();
  }

  Future<void> _setupDeepLinks() async {
    // 1. Dengarkan link saat app sudah berjalan (warm/hot).
    _appLinks.uriLinkStream.listen((uri) {
      _handleDeepLink(uri);
    });
    // 2. Handle link yg membawa user dari cold start.
    try {
      final initial = await _appLinks.getInitialLink();
      if (initial != null && !_handledInitial) {
        _handledInitial = true;
        // Tunggu sebentar sampai navigator siap.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _handleDeepLink(initial);
        });
      }
    } catch (_) {
      // getInitialLink bisa lempar error di beberapa platform; abaikan.
    }
  }

  void _handleDeepLink(Uri uri) {
    // Format: io.supabase.flutterapptest://reset-callback#access_token=...&refresh_token=...&...
    if (uri.scheme != 'io.supabase.flutterapptest') return;
    debugPrint('Deep link masuk: $uri');
    final fragment = uri.fragment;
    if (fragment.isEmpty) return;

    final params = Uri.splitQueryString(fragment);
    final accessToken = params['access_token'];
    final refreshToken = params['refresh_token'];
    if (accessToken == null || refreshToken == null) return;

    // Set session manual dari token yg dikirim deep link.
    supabase.Supabase.instance.client.auth
        .setSession(refreshToken, accessToken: accessToken)
        .then((_) {
      // Beri SDK sedikit waktu lalu navigasi.
      Future.delayed(const Duration(milliseconds: 400), () {
        final nav = _navKey.currentState;
        if (nav == null) return;
        nav.pushNamedAndRemoveUntil('/login', (_) => false);
        nav.pushNamed('/set-new-password');
      });
    }).catchError((e) {
      debugPrint('setSession gagal: $e');
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, themeMode, child) {
        return MaterialApp(
          title: 'E-Ticketing Helpdesk',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeMode,
          debugShowCheckedModeBanner: false,
          navigatorKey: _navKey,
          home: const SplashScreen(),
          routes: {
            '/login': (context) => const LoginScreen(),
            '/register': (context) => const RegisterScreen(),
            '/reset-password': (context) => const ResetPasswordScreen(),
            '/set-new-password': (context) => const SetNewPasswordScreen(),
            '/user-home': (context) {
              final user = ModalRoute.of(context)?.settings.arguments as User?;
              return UserHomeScreen(user: user ?? _emptyUser(UserRole.user));
            },
            '/admin-home': (context) {
              final user = ModalRoute.of(context)?.settings.arguments as User?;
              return AdminHomeScreen(user: user ?? _emptyUser(UserRole.admin));
            },
            '/helpdesk-home': (context) {
              final user = ModalRoute.of(context)?.settings.arguments as User?;
              return HelpdeskHomeScreen(user: user ?? _emptyUser(UserRole.helpdesk));
            },
            '/create-ticket': (context) {
              final user = ModalRoute.of(context)?.settings.arguments as User?;
              return CreateTicketScreen(user: user ?? _emptyUser(UserRole.user));
            },
            '/ticket-detail': (context) {
              final args = ModalRoute.of(context)?.settings.arguments as Map?;
              if (args == null || args['ticket'] == null || args['user'] == null) {
                return const Scaffold(
                  body: Center(child: Text('Error: Data not found')),
                );
              }
              return TicketDetailScreen(
                ticket: args['ticket'] as Ticket,
                user: args['user'] as User,
              );
            },
            '/admin-ticket-detail': (context) {
              final args = ModalRoute.of(context)?.settings.arguments as Map?;
              if (args == null || args['ticket'] == null || args['user'] == null) {
                return const Scaffold(
                  body: Center(child: Text('Error: Data not found')),
                );
              }
              return AdminTicketDetailScreen(
                ticket: args['ticket'] as Ticket,
                user: args['user'] as User,
              );
            },
            '/profile': (context) {
              final user = ModalRoute.of(context)?.settings.arguments as User?;
              return ProfileScreen(user: user ?? _emptyUser(UserRole.user));
            },
          },
        );
      },
    );
  }

  User _emptyUser(UserRole role) {
    String roleStr = 'user';
    if (role == UserRole.admin) roleStr = 'admin';
    if (role == UserRole.helpdesk) roleStr = 'helpdesk';
    return User(
      id: '',
      name: '',
      email: '',
      username: '',
      role: roleStr,
      createdAt: DateTime.now(),
    );
  }
}