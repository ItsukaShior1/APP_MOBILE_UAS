import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import '../models/models.dart';
import 'notification_service.dart';

class SupabaseTicketService {
  final supabase.SupabaseClient _client = supabase.Supabase.instance.client;
  final NotificationService _notif = NotificationService();

  // Get all tickets (admin)
  Future<List<Ticket>> getAllTickets() async {
    try {
      final response = await _client
          .from('tickets')
          .select('*, ticket_history(*)')
          .order('created_at', ascending: false);

      return (response as List).map((map) {
        final history = (map['ticket_history'] as List? ?? [])
            .map((h) => TicketHistory.fromMap(h))
            .toList();
        return Ticket.fromMap(map, history: history);
      }).toList();
    } catch (e) {
      return [];
    }
  }

  // Get tickets by user ID (reporter)
  Future<List<Ticket>> getTicketsByUserId(String userId) async {
    try {
      final response = await _client
          .from('tickets')
          .select('*, ticket_history(*)')
          .eq('created_by', userId)
          .order('created_at', ascending: false);

      return (response as List).map((map) {
        final history = (map['ticket_history'] as List? ?? [])
            .map((h) => TicketHistory.fromMap(h))
            .toList();
        return Ticket.fromMap(map, history: history);
      }).toList();
    } catch (e) {
      return [];
    }
  }

  // Get tickets assigned to helpdesk
  Future<List<Ticket>> getAssignedTickets(String helpdeskId) async {
    try {
      final response = await _client
          .from('tickets')
          .select('*, ticket_history(*)')
          .eq('assigned_to', helpdeskId)
          .order('created_at', ascending: false);

      return (response as List).map((map) {
        final history = (map['ticket_history'] as List? ?? [])
            .map((h) => TicketHistory.fromMap(h))
            .toList();
        return Ticket.fromMap(map, history: history);
      }).toList();
    } catch (e) {
      return [];
    }
  }

  // Get ticket by ID
  Future<Ticket?> getTicketById(String id) async {
    try {
      final response = await _client
          .from('tickets')
          .select('*, ticket_history(*)')
          .eq('id', id)
          .single();

      final history = (response['ticket_history'] as List? ?? [])
          .map((h) => TicketHistory.fromMap(h))
          .toList();
      return Ticket.fromMap(response, history: history);
    } catch (e) {
      return null;
    }
  }

  // Get comments for a ticket
  Future<List<TicketComment>> getComments(String ticketId) async {
    try {
      final response = await _client
          .from('ticket_comments')
          .select()
          .eq('ticket_id', ticketId)
          .order('created_at', ascending: true);

      return (response as List)
          .map((map) => TicketComment.fromMap(map))
          .toList();
    } catch (e) {
      return [];
    }
  }

  // Upload attachment (Uint8List) to storage bucket, returns public URL
  Future<String?> uploadAttachmentBytes({
    required Uint8List bytes,
    required String fileName,
    String mimeType = 'image/png',
  }) async {
    try {
      final uniqueName =
          '${DateTime.now().millisecondsSinceEpoch}_$fileName';
      await _client.storage
          .from('ticket-attachments')
          .uploadBinary(
            uniqueName,
            bytes,
            fileOptions: supabase.FileOptions(
              contentType: mimeType,
              upsert: false,
            ),
          );
      return _client.storage
          .from('ticket-attachments')
          .getPublicUrl(uniqueName);
    } catch (e) {
      // ignore upload error, skip this file
      return null;
    }
  }

  // Create new ticket (status auto set to 'open')
  // attachments: list of (bytes, fileName, mimeType) tuples
  Future<Map<String, dynamic>> createTicket({
    required String title,
    required String description,
    required String createdById,
    required String createdByName,
    List<Map<String, dynamic>>? attachments,
  }) async {
    try {
      final List<String> attachmentUrls = [];

      // Upload attachments if any
      if (attachments != null && attachments.isNotEmpty) {
        for (final att in attachments) {
          final bytes = att['bytes'] as Uint8List?;
          final fname = (att['name'] as String?) ?? 'image.png';
          final mime = (att['mime'] as String?) ?? 'image/png';
          if (bytes == null) continue;
          final url = await uploadAttachmentBytes(
            bytes: bytes,
            fileName: fname,
            mimeType: mime,
          );
          if (url != null) attachmentUrls.add(url);
        }
      }

      // Insert ticket
      final response = await _client
          .from('tickets')
          .insert({
            'title': title,
            'description': description,
            'priority': 'medium',
            'status': TicketStatus.open.value,
            'created_by': createdById,
            'attachments': attachmentUrls.isNotEmpty ? attachmentUrls : null,
          })
          .select()
          .single();

      // Insert initial history
      await _client.from('ticket_history').insert({
        'ticket_id': response['id'],
        'status': TicketStatus.open.value,
        'note': 'Tiket dibuat oleh $createdByName',
        'actor_id': createdById,
        'actor_name': createdByName,
      });

      // Notif ke semua admin: tiket baru
      try {
        final admins = await _client
            .from('profiles')
            .select('id')
            .eq('role', 'admin');
        for (final a in (admins as List)) {
          await _notif.insert(
            userId: a['id'].toString(),
            ticketId: response['id'],
            actorId: createdById,
            title: 'Tiket baru',
            body: '$createdByName membuat tiket: $title',
            kind: 'ticket_created',
          );
        }
      } catch (_) {}

      final ticket = Ticket.fromMap(response);
      return {
        'success': true,
        'message': 'Ticket berhasil dibuat',
        'ticket': ticket,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Gagal membuat ticket: $e',
        'ticket': null,
      };
    }
  }

  // Assign ticket to helpdesk (admin action)
  // Status auto changes: open -> assigned
  Future<Map<String, dynamic>> assignTicket({
    required String ticketId,
    required String helpdeskId,
    required String helpdeskName,
    required String actorId,
    required String actorName,
  }) async {
    try {
      await _client.from('tickets').update({
        'assigned_to': helpdeskId,
        'status': TicketStatus.assigned.value,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', ticketId);

      await _client.from('ticket_history').insert({
        'ticket_id': ticketId,
        'status': TicketStatus.assigned.value,
        'note': 'Ditugaskan ke helpdesk: $helpdeskName',
        'actor_id': actorId,
        'actor_name': actorName,
      });

      // Notif ke helpdesk yang ditugaskan & pembuat tiket
      try {
        final t = await _client
            .from('tickets')
            .select('title, created_by')
            .eq('id', ticketId)
            .single();

        await _notif.insert(
          userId: helpdeskId,
          ticketId: ticketId,
          actorId: actorId,
          title: 'Tiket ditugaskan',
          body: 'Anda ditugaskan menangani "${t['title']}"',
          kind: 'ticket_assigned',
        );

        if (t['created_by'] != null &&
            t['created_by'].toString() != helpdeskId) {
          await _notif.insert(
            userId: t['created_by'].toString(),
            ticketId: ticketId,
            actorId: actorId,
            title: 'Tiket ditugaskan',
            body: 'Tiket Anda ditangani oleh $helpdeskName',
            kind: 'ticket_assigned',
          );
        }
      } catch (_) {}

      final ticket = await getTicketById(ticketId);
      return {
        'success': true,
        'message': 'Tiket berhasil ditugaskan ke $helpdeskName',
        'ticket': ticket,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Gagal assign ticket: $e',
        'ticket': null,
      };
    }
  }

  // Helpdesk starts working on ticket
  // Status auto changes: assigned -> in_progress
  Future<Map<String, dynamic>> startWorking({
    required String ticketId,
    required String actorId,
    required String actorName,
  }) async {
    try {
      await _client.from('tickets').update({
        'status': TicketStatus.inProgress.value,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', ticketId);

      await _client.from('ticket_history').insert({
        'ticket_id': ticketId,
        'status': TicketStatus.inProgress.value,
        'note': 'Pengerjaan dimulai oleh $actorName',
        'actor_id': actorId,
        'actor_name': actorName,
      });

      // Notif ke pembuat tiket
      try {
        final t = await _client
            .from('tickets')
            .select('title, created_by')
            .eq('id', ticketId)
            .single();
        if (t['created_by'] != null &&
            t['created_by'].toString() != actorId) {
          await _notif.insert(
            userId: t['created_by'].toString(),
            ticketId: ticketId,
            actorId: actorId,
            title: 'Tiket sedang dikerjakan',
            body: '"${t['title']}" mulai dikerjakan oleh $actorName',
            kind: 'ticket_in_progress',
          );
        }
      } catch (_) {}

      final ticket = await getTicketById(ticketId);
      return {
        'success': true,
        'message': 'Pengerjaan dimulai',
        'ticket': ticket,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Gagal memulai pengerjaan: $e',
        'ticket': null,
      };
    }
  }

  // Helpdesk finishes work
  // Status auto changes: in_progress -> closed
  Future<Map<String, dynamic>> finishTicket({
    required String ticketId,
    required String actorId,
    required String actorName,
    String? note,
  }) async {
    try {
      await _client.from('tickets').update({
        'status': TicketStatus.closed.value,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', ticketId);

      await _client.from('ticket_history').insert({
        'ticket_id': ticketId,
        'status': TicketStatus.closed.value,
        'note': note ?? 'Tiket diselesaikan oleh $actorName',
        'actor_id': actorId,
        'actor_name': actorName,
      });

      // Notif ke pembuat tiket
      try {
        final t = await _client
            .from('tickets')
            .select('title, created_by')
            .eq('id', ticketId)
            .single();
        if (t['created_by'] != null &&
            t['created_by'].toString() != actorId) {
          await _notif.insert(
            userId: t['created_by'].toString(),
            ticketId: ticketId,
            actorId: actorId,
            title: 'Tiket selesai',
            body: '"${t['title']}" ditandai selesai oleh $actorName',
            kind: 'ticket_closed',
          );
        }
      } catch (_) {}

      final ticket = await getTicketById(ticketId);
      return {
        'success': true,
        'message': 'Tiket berhasil diselesaikan',
        'ticket': ticket,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Gagal menyelesaikan tiket: $e',
        'ticket': null,
      };
    }
  }

  // Add comment
  Future<Map<String, dynamic>> addComment({
    required String ticketId,
    required String userId,
    required String userName,
    required String content,
  }) async {
    try {
      final response = await _client
          .from('ticket_comments')
          .insert({
            'ticket_id': ticketId,
            'user_id': userId,
            'user_name': userName,
            'content': content,
          })
          .select()
          .single();

      final comment = TicketComment.fromMap(response);
      return {
        'success': true,
        'message': 'Komentar berhasil ditambahkan',
        'comment': comment,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Gagal menambahkan komentar: $e',
        'comment': null,
      };
    }
  }

  // Trigger notifikasi setelah addComment - dipanggil dari screen
  Future<void> notifyCommentAdded({
    required String ticketId,
    required String commentUserId,
    required String commentUserName,
  }) async {
    try {
      final t = await _client
          .from('tickets')
          .select('title, created_by, assigned_to')
          .eq('id', ticketId)
          .single();
      final title = (t['title'] ?? 'Tiket').toString();
      final targets = <String>{
        if (t['created_by'] != null) t['created_by'].toString(),
        if (t['assigned_to'] != null) t['assigned_to'].toString(),
      }..removeWhere((id) => id == commentUserId || id.isEmpty);

      for (final uid in targets) {
        await _notif.insert(
          userId: uid,
          ticketId: ticketId,
          actorId: commentUserId,
          title: 'Komentar baru',
          body: '$commentUserName mengomentari "$title"',
          kind: 'comment_added',
        );
      }
    } catch (_) {}
  }

  // Get ticket statistics
  Future<Map<String, dynamic>> getTicketStats({String? userId, String? helpdeskId}) async {
    try {
      var query = _client.from('tickets').select('status');

      if (userId != null) {
        query = query.eq('created_by', userId);
      }
      if (helpdeskId != null) {
        query = query.eq('assigned_to', helpdeskId);
      }

      final response = await query;
      final tickets = response as List;

      return {
        'total': tickets.length,
        'open': tickets.where((t) => t['status'] == 'open').length,
        'assigned': tickets.where((t) => t['status'] == 'assigned').length,
        'inProgress': tickets.where((t) => t['status'] == 'in_progress').length,
        'closed': tickets.where((t) => t['status'] == 'closed').length,
      };
    } catch (e) {
      return {
        'total': 0,
        'open': 0,
        'assigned': 0,
        'inProgress': 0,
        'closed': 0,
      };
    }
  }
}
