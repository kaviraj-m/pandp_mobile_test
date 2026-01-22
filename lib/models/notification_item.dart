class NotificationItem {
  final String id;
  final String notificationId;
  final String title;
  final String message;
  final String type;
  final DateTime sentAt;
  final bool isRead;
  final DateTime? readAt;

  NotificationItem({
    required this.id,
    required this.notificationId,
    required this.title,
    required this.message,
    required this.type,
    required this.sentAt,
    required this.isRead,
    this.readAt,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    return NotificationItem(
      id: json['id'] ?? '',
      notificationId: json['notificationId'] ?? '',
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      type: json['type'] ?? 'general',
      sentAt: DateTime.parse(json['sentAt'] ?? DateTime.now().toIso8601String()),
      isRead: json['isRead'] ?? false,
      readAt: json['readAt'] != null ? DateTime.parse(json['readAt']) : null,
    );
  }
}
