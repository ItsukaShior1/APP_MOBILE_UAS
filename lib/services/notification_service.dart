import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import '../models/notification_model.dart';

class NotificationService {
  final supabase.SupabaseClient _client = supabase.Supabase.instance.client;

  // Hitung jumlah notif belum dibaca untuk badge
  Future<int> unreadCount(String userId) async {
    try {
      final res = await _client
          .from('notifications')
          .select('id')
          .eq('user_id', userId)
          .isFilter('read_at', null);
      return (res as List).length;
    } catch (_) {
      return 0;
    }
  }

  Future<List<AppNotification>> listForUser(String userId,
      {int limit = 100}) async {
    try {
      final res = await _client
          .from('notifications')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .limit(limit);
      return (res as List)
          .map((m) => AppNotification.fromMap(m))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> markRead(String id) async {
    try {
      await _client
          .from('notifications')
          .update({'read_at': DateTime.now().toIso8601String()})
          .eq('id', id);
    } catch (_) {}
  }

  Future<void> markAllRead(String userId) async {
    try {
      await _client
          .from('notifications')
          .update({'read_at': DateTime.now().toIso8601String()})
          .eq('user_id', userId)
          .isFilter('read_at', null);
    } catch (_) {}
  }

  // Insert internal dipanggil oleh ticket service
  Future<void> insert({
    required String userId,
    String? ticketId,
    String? actorId,
    required String title,
    required String body,
    required String kind,
  }) async {
    try {
      await _client.from('notifications').insert({
        'user_id': userId,
        'ticket_id': ticketId,
        'actor_id': actorId,
        'title': title,
        'body': body,
        'kind': kind,
      });
    } catch (_) {
      // swallow; notif bukan kritikal
    }
  }
}
