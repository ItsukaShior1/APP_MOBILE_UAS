import 'package:flutter/material.dart';
import 'utils/app_theme.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/reset_password_screen.dart';
import 'screens/user_dashboard_screen.dart';
import 'screens/admin_dashboard_screen.dart';
import 'screens/user_tickets_screen.dart';
import 'screens/admin_tickets_screen.dart';
import 'screens/create_ticket_screen.dart';
import 'screens/ticket_detail_screen.dart';
import 'screens/admin_ticket_detail_screen.dart';
import 'screens/profile_screen.dart';
import 'models/models.dart';

// Global theme notifier
final themeNotifier = ValueNotifier<ThemeMode>(ThemeMode.light);

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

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
          home: const SplashScreen(),
          routes: {
            '/login': (context) => const LoginScreen(),
            '/register': (context) => const RegisterScreen(),
            '/reset-password': (context) => const ResetPasswordScreen(),
            '/user-dashboard': (context) {
              final user = ModalRoute.of(context)?.settings.arguments as User?;
              return UserDashboardScreen(user: user ?? User(
                id: '',
                name: '',
                email: '',
                username: '',
                password: '',
                role: UserRole.user,
                createdAt: DateTime.now(),
              ));
            },
            '/admin-dashboard': (context) {
              final user = ModalRoute.of(context)?.settings.arguments as User?;
              return AdminDashboardScreen(user: user ?? User(
                id: '',
                name: '',
                email: '',
                username: '',
                password: '',
                role: UserRole.admin,
                createdAt: DateTime.now(),
              ));
            },
            '/user-tickets': (context) {
              final user = ModalRoute.of(context)?.settings.arguments as User?;
              return UserTicketsScreen(user: user ?? User(
                id: '',
                name: '',
                email: '',
                username: '',
                password: '',
                role: UserRole.user,
                createdAt: DateTime.now(),
              ));
            },
            '/admin-tickets': (context) {
              final user = ModalRoute.of(context)?.settings.arguments as User?;
              return AdminTicketsScreen(user: user ?? User(
                id: '',
                name: '',
                email: '',
                username: '',
                password: '',
                role: UserRole.admin,
                createdAt: DateTime.now(),
              ));
            },
            '/create-ticket': (context) {
              final user = ModalRoute.of(context)?.settings.arguments as User?;
              return CreateTicketScreen(user: user ?? User(
                id: '',
                name: '',
                email: '',
                username: '',
                password: '',
                role: UserRole.user,
                createdAt: DateTime.now(),
              ));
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
              return ProfileScreen(user: user ?? User(
                id: '',
                name: '',
                email: '',
                username: '',
                password: '',
                role: UserRole.user,
                createdAt: DateTime.now(),
              ));
            },
          },
        );
      },
    );
  }
}
