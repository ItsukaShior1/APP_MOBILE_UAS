import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../models/models.dart';
import '../services/auth_service.dart';
import '../widgets/custom_widgets.dart';
import '../utils/app_utils.dart';
import '../main.dart';

class ProfileScreen extends StatefulWidget {
  final User user;

  const ProfileScreen({
    Key? key,
    required this.user,
  }) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isLoading = false;

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Anda yakin ingin logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() {
      _isLoading = true;
    });

    try {
      await AuthService.logout();
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          '/login',
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        AppUtils.showSnackBar(
          context,
          'Terjadi kesalahan',
          isError: true,
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(kDefaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Profile Avatar
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: kPrimaryColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.person,
                size: 60,
                color: Colors.white.withOpacity(0.8),
              ),
            ),
            const SizedBox(height: 16),

            // Name
            Text(
              widget.user.name,
              style: Theme.of(context).textTheme.displaySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),

            // Role
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: kPrimaryLightColor,
                borderRadius: BorderRadius.circular(kSmallBorderRadius),
              ),
              child: Text(
                AppUtils.getRoleLabel(widget.user.role),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: kPrimaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Profile Info Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(kDefaultPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInfoRow(
                      context,
                      'Email',
                      widget.user.email,
                      Icons.email,
                    ),
                    Divider(
                      height: 24,
                      color: Theme.of(context).brightness == Brightness.light
                          ? kBorderColor
                          : kDarkBorderColor,
                    ),
                    _buildInfoRow(
                      context,
                      'Username',
                      widget.user.username,
                      Icons.person_outline,
                    ),
                    Divider(
                      height: 24,
                      color: Theme.of(context).brightness == Brightness.light
                          ? kBorderColor
                          : kDarkBorderColor,
                    ),
                    _buildInfoRow(
                      context,
                      'Nomor Telepon',
                      widget.user.phoneNumber ?? '-',
                      Icons.phone,
                    ),
                    Divider(
                      height: 24,
                      color: Theme.of(context).brightness == Brightness.light
                          ? kBorderColor
                          : kDarkBorderColor,
                    ),
                    _buildInfoRow(
                      context,
                      'Departemen',
                      widget.user.department ?? '-',
                      Icons.business,
                    ),
                    Divider(
                      height: 24,
                      color: Theme.of(context).brightness == Brightness.light
                          ? kBorderColor
                          : kDarkBorderColor,
                    ),
                    _buildInfoRow(
                      context,
                      'Member Sejak',
                      AppUtils.formatDate(widget.user.createdAt),
                      Icons.calendar_today,
                    ),
                  ],
                ),
              ),
            ),
            // Theme Settings
            const SizedBox(height: 32),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(kDefaultPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Tema',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        ValueListenableBuilder<ThemeMode>(
                          valueListenable: themeNotifier,
                          builder: (context, themeMode, _) {
                            final isDarkMode = themeMode == ThemeMode.dark;
                            return Switch(
                              value: isDarkMode,
                              onChanged: (_) {
                                themeNotifier.value = isDarkMode
                                    ? ThemeMode.light
                                    : ThemeMode.dark;
                              },
                              activeColor: kPrimaryColor,
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ValueListenableBuilder<ThemeMode>(
                      valueListenable: themeNotifier,
                      builder: (context, themeMode, _) {
                        final isDarkMode = themeMode == ThemeMode.dark;
                        return Text(
                          isDarkMode ? 'Mode Gelap' : 'Mode Terang',
                          style: Theme.of(context).textTheme.bodySmall,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            if (widget.user.role == UserRole.user) ...[
              SizedBox(
                width: double.infinity,
                child: CustomButton(
                  text: 'Ganti Password',
                  onPressed: () {
                    // Navigate to reset password screen
                    Navigator.of(context).pushNamed('/reset-password');
                  },
                ),
              ),
              const SizedBox(height: kDefaultPadding),
            ],

            SizedBox(
              width: double.infinity,
              child: CustomButton(
                text: 'Logout',
                onPressed: _handleLogout,
                isLoading: _isLoading,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: kPrimaryColor,
          size: 20,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall,
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
