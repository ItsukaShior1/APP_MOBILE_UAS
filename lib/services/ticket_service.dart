import 'dart:io';
import 'dart:convert';
import '../models/models.dart';

class TicketService {
  // Dummy tickets data
  static final List<Ticket> _allTickets = [
    Ticket(
      id: 'TKT001',
      title: 'Printer tidak bisa dihubungkan',
      description:
          'Printer ruangan 101 tidak bisa terhubung ke jaringan. Silakan periksa kabel dan driver.',
      status: TicketStatus.resolved,
      priority: TicketPriority.medium,
      createdById: 'user001',
      assignedTo: 'helpdesk001',
      createdAt: DateTime(2026, 4, 15),
      updatedAt: DateTime(2026, 4, 16),
      comments: [
        Comment(
          id: 'cmt001',
          userId: 'helpdesk001',
          userName: 'John Helpdesk',
          content:
              'Telah dicheck, printer sudah terhubung dengan benar. Silakan restart printer.',
          createdAt: DateTime(2026, 4, 16),
        ),
      ],
    ),
    Ticket(
      id: 'TKT002',
      title: 'Password email tidak bisa di-reset',
      description:
          'Saya tidak bisa menerima email untuk reset password. Tolong bantu.',
      status: TicketStatus.inProgress,
      priority: TicketPriority.high,
      createdById: 'user002',
      assignedTo: 'helpdesk002',
      createdAt: DateTime(2026, 4, 18),
      comments: [
        Comment(
          id: 'cmt002',
          userId: 'helpdesk002',
          userName: 'Sarah Support',
          content:
              'Email reset password sudah dikirim ke email backup Anda. Silakan cek spam folder.',
          createdAt: DateTime(2026, 4, 18),
        ),
        Comment(
          id: 'cmt003',
          userId: 'user002',
          userName: 'Siti Nurhaliza',
          content: 'Oke, sudah terima email. Terima kasih!',
          createdAt: DateTime(2026, 4, 19),
        ),
      ],
    ),
    Ticket(
      id: 'TKT003',
      title: 'Akses file server tidak bisa',
      description:
          'Tidak bisa akses file share di server. Error "Access Denied". Sudah coba berkali-kali.',
      status: TicketStatus.open,
      priority: TicketPriority.critical,
      createdById: 'user003',
      assignedTo: null,
      createdAt: DateTime(2026, 4, 20),
      comments: [],
    ),
    Ticket(
      id: 'TKT004',
      title: 'VPN connection unstable',
      description:
          'VPN sering disconnect saat saya bekerja dari rumah. Koneksi sangat lambat.',
      status: TicketStatus.inProgress,
      priority: TicketPriority.high,
      createdById: 'user001',
      assignedTo: 'helpdesk001',
      createdAt: DateTime(2026, 4, 17),
      updatedAt: DateTime(2026, 4, 18),
      comments: [
        Comment(
          id: 'cmt004',
          userId: 'helpdesk001',
          userName: 'John Helpdesk',
          content: 'Silakan update VPN client ke versi terbaru.',
          createdAt: DateTime(2026, 4, 17),
        ),
      ],
    ),
    Ticket(
      id: 'TKT005',
      title: 'Install software Microsoft Office',
      description:
          'Perlu install Microsoft Office 2024 di laptop saya. Sudah request ke IT belum diproses.',
      status: TicketStatus.open,
      priority: TicketPriority.low,
      createdById: 'user002',
      assignedTo: null,
      createdAt: DateTime(2026, 4, 14),
      comments: [],
    ),
    Ticket(
      id: 'TKT006',
      title: 'Monitor flickering',
      description: 'Monitor di desk saya sering berkedip. Bisa diperbaiki?',
      status: TicketStatus.closed,
      priority: TicketPriority.low,
      createdById: 'user003',
      assignedTo: 'helpdesk002',
      createdAt: DateTime(2026, 4, 10),
      updatedAt: DateTime(2026, 4, 12),
      comments: [
        Comment(
          id: 'cmt005',
          userId: 'helpdesk002',
          userName: 'Sarah Support',
          content:
              'Monitor sudah diganti dengan yang baru. Seharusnya sudah tidak ada masalah lagi.',
          createdAt: DateTime(2026, 4, 12),
        ),
      ],
    ),
  ];

  // Get all tickets
  static Future<List<Ticket>> getAllTickets() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _allTickets;
  }

  // Get tickets by user ID
  static Future<List<Ticket>> getTicketsByUserId(String userId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _allTickets.where((t) => t.createdById == userId).toList();
  }

  // Get tickets assigned to helpdesk
  static Future<List<Ticket>> getAssignedTickets(String helpdeskId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _allTickets.where((t) => t.assignedTo == helpdeskId).toList();
  }

  // Get ticket by ID
  static Future<Ticket?> getTicketById(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return _allTickets.firstWhere((t) => t.id == id);
    } catch (e) {
      return null;
    }
  }

  // Create new ticket
  static Future<Map<String, dynamic>> createTicket({
    required String title,
    required String description,
    required TicketPriority priority,
    required String createdById,
    List<File>? attachments,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));

    try {
      final newTicketId =
          'TKT${String.fromCharCode(48 + _allTickets.length + 1).padLeft(3, '0')}';

      // Convert File attachments to base64 strings with metadata
      List<String> attachmentPaths = [];
      if (attachments != null && attachments.isNotEmpty) {
        for (var file in attachments) {
          try {
            final bytes = await file.readAsBytes();
            final base64String = base64Encode(bytes);
            final fileName = file.path.split('/').last;
            // Store as "filename:base64data" format
            attachmentPaths.add('$fileName:$base64String');
          } catch (e) {
            // Skip failed attachments
          }
        }
      }

      final newTicket = Ticket(
        id: newTicketId,
        title: title,
        description: description,
        status: TicketStatus.open,
        priority: priority,
        createdById: createdById,
        attachments: attachmentPaths.isNotEmpty ? attachmentPaths : null,
        createdAt: DateTime.now(),
        comments: [],
      );

      _allTickets.add(newTicket);

      return {
        'success': true,
        'message': 'Ticket berhasil dibuat',
        'ticket': newTicket,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Gagal membuat ticket',
        'ticket': null,
      };
    }
  }

  // Update ticket status
  static Future<Map<String, dynamic>> updateTicketStatus({
    required String ticketId,
    required TicketStatus newStatus,
    String? autoAssignTo,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));

    try {
      final ticketIndex = _allTickets.indexWhere((t) => t.id == ticketId);

      if (ticketIndex == -1) {
        return {'success': false, 'message': 'Ticket tidak ditemukan'};
      }

      final currentTicket = _allTickets[ticketIndex];
      _allTickets[ticketIndex] = currentTicket.copyWith(
        status: newStatus,
        assignedTo: currentTicket.assignedTo ?? autoAssignTo,
        updatedAt: DateTime.now(),
      );

      return {
        'success': true,
        'message': 'Status ticket berhasil diupdate',
        'ticket': _allTickets[ticketIndex],
      };
    } catch (e) {
      return {'success': false, 'message': 'Gagal mengupdate ticket'};
    }
  }

  // Update ticket priority
  static Future<Map<String, dynamic>> updateTicketPriority({
    required String ticketId,
    required TicketPriority newPriority,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));

    try {
      final ticketIndex = _allTickets.indexWhere((t) => t.id == ticketId);

      if (ticketIndex == -1) {
        return {'success': false, 'message': 'Ticket tidak ditemukan'};
      }

      _allTickets[ticketIndex] = _allTickets[ticketIndex].copyWith(
        priority: newPriority,
        updatedAt: DateTime.now(),
      );

      return {
        'success': true,
        'message': 'Prioritas ticket berhasil diupdate',
        'ticket': _allTickets[ticketIndex],
      };
    } catch (e) {
      return {'success': false, 'message': 'Gagal mengupdate ticket'};
    }
  }

  // Assign ticket
  static Future<Map<String, dynamic>> assignTicket({
    required String ticketId,
    required String helpdeskId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));

    try {
      final ticketIndex = _allTickets.indexWhere((t) => t.id == ticketId);

      if (ticketIndex == -1) {
        return {'success': false, 'message': 'Ticket tidak ditemukan'};
      }

      _allTickets[ticketIndex] = _allTickets[ticketIndex].copyWith(
        assignedTo: helpdeskId,
        updatedAt: DateTime.now(),
      );

      return {
        'success': true,
        'message': 'Ticket berhasil di-assign',
        'ticket': _allTickets[ticketIndex],
      };
    } catch (e) {
      return {'success': false, 'message': 'Gagal assign ticket'};
    }
  }

  // Add comment to ticket
  static Future<Map<String, dynamic>> addComment({
    required String ticketId,
    required String userId,
    required String userName,
    required String content,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));

    try {
      final ticketIndex = _allTickets.indexWhere((t) => t.id == ticketId);

      if (ticketIndex == -1) {
        return {'success': false, 'message': 'Ticket tidak ditemukan'};
      }

      final newComment = Comment(
        id: 'cmt${DateTime.now().millisecondsSinceEpoch}',
        userId: userId,
        userName: userName,
        content: content,
        createdAt: DateTime.now(),
      );

      final updatedComments = [
        ..._allTickets[ticketIndex].comments,
        newComment,
      ];
      _allTickets[ticketIndex] = _allTickets[ticketIndex].copyWith(
        comments: updatedComments,
        updatedAt: DateTime.now(),
      );

      return {
        'success': true,
        'message': 'Comment berhasil ditambahkan',
        'comment': newComment,
      };
    } catch (e) {
      return {'success': false, 'message': 'Gagal menambahkan comment'};
    }
  }

  // Get ticket statistics
  static Future<Map<String, dynamic>> getTicketStats() async {
    await Future.delayed(const Duration(milliseconds: 300));

    return {
      'total': _allTickets.length,
      'open': _allTickets.where((t) => t.status == TicketStatus.open).length,
      'inProgress': _allTickets
          .where((t) => t.status == TicketStatus.inProgress)
          .length,
      'resolved': _allTickets
          .where((t) => t.status == TicketStatus.resolved)
          .length,
      'closed': _allTickets
          .where((t) => t.status == TicketStatus.closed)
          .length,
    };
  }
}
