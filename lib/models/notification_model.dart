class NotificationModel {
  final String id;
  final String title;
  final String body;
  final String type; // 'order' or 'offer'
  final String dateText;
  bool isRead;

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.dateText,
    this.isRead = false,
  });
}