import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../models/models.dart';
import '../widgets/custom_widgets.dart';
import '../widgets/notification_bell.dart';
import '../utils/app_utils.dart';
import 'edit_profile_screen.dart';

/// Tab Profile — dipakai oleh user/admin/helpdesk home screens.
/// Stateful: refresh data setelah EditProfileScreen pop.
class ProfileTabScreen extends StatefulWidget {
  final User user;
  final GlobalKey<NotificationBellState> bellKey;

  const ProfileTabScreen({
    super.key,
    required this.user,
    required this.bellKey,
  });

  @override
  State<ProfileTabScreen> createState() => _ProfileTabScreenState();
}

class _ProfileTabScreenState extends State<ProfileTabScreen> {
  late User _user;

  @override
  void initState() {
    super.initState();
    _user = widget.user;
  }

  Future<void> _openEdit() async {
    final updated = await Navigator.of(context).push<User>(
      MaterialPageRoute(builder: (_) => EditProfileScreen(user: _user)),
    );
    if (updated != null && mounted) {
      setState(() => _user = updated);
    }
  }

  Widget _buildAvatar() {
    final url = _user.avatarUrl;
    if (url != null && url.isNotEmpty) {
      return ClipOval(
        child: Image.network(
          url,
          width: 80,
          height: 80,
          fit: BoxFit.cover,
          errorBuilder: (c, e, s) => _avatarPlaceholder(),
        ),
      );
    }
    return _avatarPlaceholder();
  }

  Widget _avatarPlaceholder() {
    final initial = _user.name.isNotEmpty ? _user.name[0].toUpperCase() : 'U';
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: kPrimaryLightColor,
        borderRadius: BorderRadius.circular(40),
      ),
      child: Center(
        child: Text(
          initial,
          style: const TextStyle(
            color: kPrimaryColor,
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _tile(IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon, color: kPrimaryColor),
      title: Text(label),
      subtitle: Text(value),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        elevation: 0,
        actions: [
          const ThemeToggleButton(),
          NotificationBell(key: widget.bellKey, userId: _user.id),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(kDefaultPadding),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(kDefaultPadding),
                child: Column(
                  children: [
                    _buildAvatar(),
                    const SizedBox(height: 16),
                    Text(_user.name,
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(_user.email,
                        style: Theme.of(context).textTheme.bodyMedium),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: kPrimaryColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        AppUtils.getRoleLabel(_user.userRole),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton.icon(
                      onPressed: _openEdit,
                      icon: const Icon(Icons.edit, size: 18),
                      label: const Text('Edit Profil'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: kDefaultPadding),
            Card(
              child: Column(
                children: [
                  _tile(Icons.badge, 'Username', _user.username),
                  const Divider(height: 1),
                  _tile(Icons.phone, 'Telepon', _user.phoneNumber ?? '-'),
                  const Divider(height: 1),
                  _tile(Icons.business, 'Departemen', _user.department ?? '-'),
                  const Divider(height: 1),
                  _tile(Icons.calendar_today, 'Terdaftar',
                      AppUtils.formatDate(_user.createdAt)),
                ],
              ),
            ),
            const SizedBox(height: kDefaultPadding),
            SizedBox(
              width: double.infinity,
              child: CustomButton(
                text: 'Logout',
                isOutlined: true,
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Logout'),
                      content: const Text('Yakin ingin keluar?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('Batal'),
                        ),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Logout'),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true && context.mounted) {
                    Navigator.of(context).pushReplacementNamed('/login');
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}