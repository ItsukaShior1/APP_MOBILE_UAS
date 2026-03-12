import 'package:flutter/material.dart';

/// Mengatur tema aplikasi
class AppTheme {
	AppTheme._();

	// Colors
	static const Color primaryColor = Color(0xFF1E88E5);
	static const Color secondaryColor = Color(0xFF26A69A);
	static const Color errorColor = Color(0xFFFF5252);
	static const Color successColor = Color(0xFF43A047);
	static const Color warningColor = Color(0xFFFFB300);
	static const Color backgroundColor = Color(0xFFFFF5F5);
	static const Color cardColor = Colors.white;
	static const Color textPrimaryColor = Color(0xFF212121);
	static const Color textSecondaryColor = Color(0xFF757575);

	// Light Theme
	static final ThemeData lightTheme = ThemeData(
		useMaterial3: true,
		brightness: Brightness.light,
		primaryColor: primaryColor,
		scaffoldBackgroundColor: backgroundColor,
		colorScheme: ColorScheme.fromSeed(
			seedColor: primaryColor,
			brightness: Brightness.light,
		),
		appBarTheme: const AppBarTheme(
			elevation: 0,
			centerTitle: true,
			backgroundColor: primaryColor,
			foregroundColor: Colors.white,
			iconTheme: IconThemeData(color: Colors.white),
		),
				cardTheme: CardThemeData(
					elevation: 2,
					color: cardColor,
					shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
				),
		elevatedButtonTheme: ElevatedButtonThemeData(
			style: ElevatedButton.styleFrom(
				padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
				shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
			),
		),
	);

	// Dark Theme
	static final ThemeData darkTheme = ThemeData(
		useMaterial3: true,
		brightness: Brightness.dark,
		primaryColor: primaryColor,
		colorScheme: ColorScheme.fromSeed(
			seedColor: primaryColor,
			brightness: Brightness.dark,
		),
		appBarTheme: const AppBarTheme(
			elevation: 0,
			centerTitle: true,
			iconTheme: IconThemeData(color: Colors.white),
		),
				cardTheme: CardThemeData(
					elevation: 2,
					shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
				),
	);
}
