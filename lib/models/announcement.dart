class Announcement {
  const Announcement({
    required this.title,
    required this.body,
    required this.timestamp,
  });

  final String title;
  final String body;
  final DateTime timestamp;

  static Announcement? fromValue(Object? value) {
    if (value is! Map) return null;
    final title = value['title'];
    final body = value['body'];
    final timestamp = value['timestamp'];
    if (title is! String || body is! String || timestamp is! int) return null;

    return Announcement(
      title: title,
      body: body,
      timestamp: DateTime.fromMillisecondsSinceEpoch(timestamp),
    );
  }
}
