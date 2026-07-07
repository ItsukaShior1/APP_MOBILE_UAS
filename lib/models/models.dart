enum UserRole {
  user,
  helpdesk,
  admin,
}

enum TicketStatus {
  open,
  assigned,
  inProgress,
  closed,
}

extension TicketStatusX on TicketStatus {
  String get value {
    switch (this) {
      case TicketStatus.open:
        return 'open';
      case TicketStatus.assigned:
        return 'assigned';
      case TicketStatus.inProgress:
        return 'in_progress';
      case TicketStatus.closed:
        return 'closed';
    }
  }

  static TicketStatus fromString(String value) {
    switch (value) {
      case 'assigned':
        return TicketStatus.assigned;
      case 'in_progress':
      case 'inProgress':
        return TicketStatus.inProgress;
      case 'closed':
        return TicketStatus.closed;
      case 'open':
      default:
        return TicketStatus.open;
    }
  }
}

// TicketPriority dihapus dari model — projek hanya butuh status.
// Field priority di DB tetap medium (default) untuk kompatibilitas lama.
enum TicketPriority { medium }

extension TicketPriorityX on TicketPriority {
  String get value => 'medium';

  static TicketPriority fromString(String value) => TicketPriority.medium;
}

class User {
  final String id;
  final String name;
  final String email;
  final String username;
  final String role;
  final String? phoneNumber;
  final String? department;
  final String? avatarUrl;
  final DateTime createdAt;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.username,
    this.role = 'user',
    this.phoneNumber,
    this.department,
    this.avatarUrl,
    required this.createdAt,
  });

  UserRole get userRole {
    switch (role) {
      case 'admin':
        return UserRole.admin;
      case 'helpdesk':
        return UserRole.helpdesk;
      default:
        return UserRole.user;
    }
  }

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? username,
    String? role,
    String? phoneNumber,
    String? department,
    String? avatarUrl,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      username: username ?? this.username,
      role: role ?? this.role,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      department: department ?? this.department,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Versi khusus agar bisa set null pada avatar_url.
  User copyWithClearAvatar() {
    return User(
      id: id,
      name: name,
      email: email,
      username: username,
      role: role,
      phoneNumber: phoneNumber,
      department: department,
      avatarUrl: null,
      createdAt: createdAt,
    );
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id']?.toString() ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      username: map['username'] ?? '',
      role: map['role'] ?? 'user',
      phoneNumber: map['phone_number'],
      department: map['department'],
      avatarUrl: map['avatar_url'],
      createdAt: DateTime.tryParse(map['created_at'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'username': username,
      'role': role,
      'phone_number': phoneNumber,
      'department': department,
      'avatar_url': avatarUrl,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class Ticket {
  final String id;
  final String title;
  final String description;
  final TicketStatus status;
  final TicketPriority priority;
  final String createdById;
  final String? assignedTo;
  final List<String>? attachments;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final List<TicketHistory> history;

  Ticket({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    required this.createdById,
    this.assignedTo,
    this.attachments,
    required this.createdAt,
    this.updatedAt,
    this.history = const [],
  });

  Ticket copyWith({
    String? id,
    String? title,
    String? description,
    TicketStatus? status,
    TicketPriority? priority,
    String? createdById,
    String? assignedTo,
    List<String>? attachments,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<TicketHistory>? history,
  }) {
    return Ticket(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      createdById: createdById ?? this.createdById,
      assignedTo: assignedTo ?? this.assignedTo,
      attachments: attachments ?? this.attachments,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      history: history ?? this.history,
    );
  }

  factory Ticket.fromMap(Map<String, dynamic> map, {List<TicketHistory> history = const []}) {
    return Ticket(
      id: map['id']?.toString() ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      status: TicketStatusX.fromString(map['status'] ?? 'open'),
      priority: TicketPriority.medium,
      createdById: map['created_by']?.toString() ?? '',
      assignedTo: map['assigned_to']?.toString(),
      attachments: map['attachments'] != null
          ? List<String>.from(map['attachments'])
          : null,
      createdAt: DateTime.tryParse(map['created_at'] ?? '') ?? DateTime.now(),
      updatedAt: map['updated_at'] != null
          ? DateTime.tryParse(map['updated_at'])
          : null,
      history: history,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'status': status.value,
      'priority': priority.value,
      'created_by': createdById,
      'assigned_to': assignedTo,
      'attachments': attachments,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}

class TicketHistory {
  final String id;
  final String ticketId;
  final String status;
  final String? note;
  final String? actorId;
  final String? actorName;
  final DateTime createdAt;

  TicketHistory({
    required this.id,
    required this.ticketId,
    required this.status,
    this.note,
    this.actorId,
    this.actorName,
    required this.createdAt,
  });

  factory TicketHistory.fromMap(Map<String, dynamic> map) {
    return TicketHistory(
      id: map['id']?.toString() ?? '',
      ticketId: map['ticket_id']?.toString() ?? '',
      status: map['status'] ?? '',
      note: map['note'],
      actorId: map['actor_id']?.toString(),
      actorName: map['actor_name'],
      createdAt: DateTime.tryParse(map['created_at'] ?? '') ?? DateTime.now(),
    );
  }
}

class TicketComment {
  final String id;
  final String ticketId;
  final String userId;
  final String userName;
  final String content;
  final DateTime createdAt;

  TicketComment({
    required this.id,
    required this.ticketId,
    required this.userId,
    required this.userName,
    required this.content,
    required this.createdAt,
  });

  factory TicketComment.fromMap(Map<String, dynamic> map) {
    return TicketComment(
      id: map['id']?.toString() ?? '',
      ticketId: map['ticket_id']?.toString() ?? '',
      userId: map['user_id']?.toString() ?? '',
      userName: map['user_name'] ?? '',
      content: map['content'] ?? '',
      createdAt: DateTime.tryParse(map['created_at'] ?? '') ?? DateTime.now(),
    );
  }
}