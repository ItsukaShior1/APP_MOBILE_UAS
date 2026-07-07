import 'dart:async';
import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import '../screens/notifications_screen.dart';

/// Bell icon di AppBar + badge unread count.
/// Cara pakai:
///   final bellKey = GlobalKey<NotificationBellState>();
///   ...actions: [NotificationBell(key: bellKey, userId: ...)]
///   // Setelah ada event dari screen lain:
///   bellKey.currentState?.reload();
class NotificationBell extends StatefulWidget {
  final String userId;
  const NotificationBell({super.key, required this.userId});

  @override
  State<NotificationBell> createState() => NotificationBellState();
}

class NotificationBellState extends State<NotificationBell> {
  final _service = NotificationService();
  int _unread = 0;
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    _refresh();
    _poll = Timer.periodic(const Duration(seconds: 30), (_) => _refresh());
  }

  @override
  void didUpdateWidget(covariant NotificationBell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userId != widget.userId) _refresh();
  }

  Future<void> _refresh() async {
    if (!mounted) return;
    final n = await _service.unreadCount(widget.userId);
    if (mounted && n != _unread) {
      setState(() => _unread = n);
    }
  }

  /// Bisa dipanggil dari luar (via GlobalKey) untuk memaksa refresh.
  Future<void> reload() => _refresh();

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          tooltip: 'Notifikasi',
          icon: const Icon(Icons.notifications_none),
          onPressed: () async {
            await Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) =>
                    NotificationsScreen(userId: widget.userId),
              ),
            );
            await reload();
          },
        ),
        if (_unread > 0)
          Positioned(
            right: 6,
            top: 6,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white, width: 1),
              ),
              constraints:
                  const BoxConstraints(minWidth: 16, minHeight: 16),
              child: Text(
                _unread > 99 ? '99+' : '$_unread',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }
}
