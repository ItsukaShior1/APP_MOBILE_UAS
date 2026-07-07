import 'package:flutter/material.dart';
import '../models/notification_model.dart';
import '../models/models.dart';
import '../services/notification_service.dart';
import '../services/supabase_auth_service.dart';
import '../services/supabase_ticket_service.dart';
import '../screens/ticket_detail_screen.dart';
import '../screens/admin_ticket_detail_screen.dart';
import '../widgets/custom_widgets.dart';
import '../utils/app_utils.dart';

class NotificationsScreen extends StatefulWidget {
  final String userId;
  const NotificationsScreen({super.key, required this.userId});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _service = NotificationService();
  final _ticketService = SupabaseTicketService();
  final _authService = SupabaseAuthService();
  List<AppNotification> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _openTicket(AppNotification n) async {
    if (n.ticketId == null) return;
    if (!_items.isEmpty && !n.isRead) {
      await _service.markRead(n.id);
    }

    final ticket = await _ticketService.getTicketById(n.ticketId!);
    if (!mounted || ticket == null) return;
    final me = await _authService.getProfile(widget.userId);
    if (!mounted || me == null) return;

    // refresh list (read state changed)
    await _load();

    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) {
        if (me.userRole == UserRole.admin ||
            me.userRole == UserRole.helpdesk) {
          return AdminTicketDetailScreen(ticket: ticket, user: me);
        }
        return TicketDetailScreen(ticket: ticket, user: me);
      },
    ));
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final list = await _service.listForUser(widget.userId);
    if (!mounted) return;
    setState(() {
      _items = list;
      _loading = false;
    });
  }

  Future<void> _markAll() async {
    await _service.markAllRead(widget.userId);
    await _load();
  }

IconData _iconFor(String kind) {
    switch (kind) {
      case 'ticket_created':
        return Icons.confirmation_number_outlined;
      case 'ticket_assigned':
        return Icons.assignment_ind_outlined;
      case 'ticket_in_progress':
        return Icons.build_outlined;
      case 'ticket_closed':
        return Icons.check_circle_outline;
      case 'comment_added':
        return Icons.chat_bubble_outline;
      default:
        return Icons.notifications_none;
    }
  }

  Color _colorFor(String kind) {
    switch (kind) {
      case 'ticket_created':
        return Colors.blue;
      case 'ticket_assigned':
        return Colors.deepPurple;
      case 'ticket_in_progress':
        return Colors.orange;
      case 'ticket_closed':
        return Colors.green;
      case 'comment_added':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final unread = _items.where((n) => !n.isRead).length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifikasi'),
        actions: [
          if (unread > 0)
            TextButton.icon(
              icon: const Icon(Icons.done_all, color: Colors.white),
              label: const Text(
                'Tandai semua',
                style: TextStyle(color: Colors.white),
              ),
              onPressed: _markAll,
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
            ? const LoadingWidget()
            : _items.isEmpty
                ? ListView(
                    children: const [
                      SizedBox(height: 120),
                      Icon(Icons.notifications_off,
                          size: 64, color: Colors.grey),
                      SizedBox(height: 12),
                      Center(child: Text('Belum ada notifikasi')),
                    ],
                  )
                : ListView.separated(
                    itemCount: _items.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, i) {
                      final n = _items[i];
                      final color = _colorFor(n.kind);
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              color.withValues(alpha: 0.12),
                          child: Icon(_iconFor(n.kind), color: color),
                        ),
                        title: Text(
                          n.title,
                          style: TextStyle(
                            fontWeight: n.isRead
                                ? FontWeight.normal
                                : FontWeight.bold,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 2),
                            Text(n.body),
                            const SizedBox(height: 4),
                            Text(
                              AppUtils.formatDateTime(n.createdAt),
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall,
                            ),
                          ],
                        ),
                        trailing: n.isRead
                            ? null
                            : Container(
                                width: 10,
                                height: 10,
                                decoration: const BoxDecoration(
                                  color: Colors.blue,
                                  shape: BoxShape.circle,
                                ),
                              ),
                        onTap: () => _openTicket(n),
                      );
                    },
                  ),
      ),
    );
  }
}
