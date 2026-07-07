class AppNotification {
  final String id;
  final String userId;
  final String? ticketId;
  final String? actorId;
  final String title;
  final String body;
  final String kind;
  final DateTime? readAt;
  final DateTime createdAt;

  AppNotification({
    required this.id,
    required this.userId,
    this.ticketId,
    this.actorId,
    required this.title,
    required this.body,
    required this.kind,
    this.readAt,
    required this.createdAt,
  });

  bool get isRead => readAt != null;

  factory AppNotification.fromMap(Map<String, dynamic> map) {
    return AppNotification(
      id: map['id']?.toString() ?? '',
      userId: map['user_id']?.toString() ?? '',
      ticketId: map['ticket_id']?.toString(),
      actorId: map['actor_id']?.toString(),
      title: map['title'] ?? '',
      body: map['body'] ?? '',
      kind: map['kind'] ?? '',
      readAt: map['read_at'] != null ? DateTime.tryParse(map['read_at']) : null,
      createdAt:
          DateTime.tryParse(map['created_at'] ?? '') ?? DateTime.now(),
    );
  }

  AppNotification copyWith({DateTime? readAt}) {
    return AppNotification(
      id: id,
      userId: userId,
      ticketId: ticketId,
      actorId: actorId,
      title: title,
      body: body,
      kind: kind,
      readAt: readAt ?? this.readAt,
      createdAt: createdAt,
    );
  }
}
