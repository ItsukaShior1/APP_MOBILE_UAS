enum UserRole {
  user,
  helpdesk,
  admin,
}

enum TicketStatus {
  open,
  inProgress,
  resolved,
  closed,
  reopen,
}

enum TicketPriority {
  low,
  medium,
  high,
  critical,
}

class User {
  final String id;
  final String name;
  final String email;
  final String username;
  final String password;
  final UserRole role;
  final String? phoneNumber;
  final String? department;
  final DateTime createdAt;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.username,
    required this.password,
    required this.role,
    this.phoneNumber,
    this.department,
    required this.createdAt,
  });

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? username,
    String? password,
    UserRole? role,
    String? phoneNumber,
    String? department,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      username: username ?? this.username,
      password: password ?? this.password,
      role: role ?? this.role,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      department: department ?? this.department,
      createdAt: createdAt ?? this.createdAt,
    );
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
  final List<Comment> comments;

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
    this.comments = const [],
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
    List<Comment>? comments,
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
      comments: comments ?? this.comments,
    );
  }
}

class Comment {
  final String id;
  final String userId;
  final String userName;
  final String content;
  final DateTime createdAt;

  Comment({
    required this.id,
    required this.userId,
    required this.userName,
    required this.content,
    required this.createdAt,
  });

  Comment copyWith({
    String? id,
    String? userId,
    String? userName,
    String? content,
    DateTime? createdAt,
  }) {
    return Comment(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
