class Message {
  final int? id;
  final int userId;
  final String content;
  final bool isFromUser;
  final DateTime timestamp;

  Message({
    this.id,
    required this.userId,
    required this.content,
    required this.isFromUser,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'content': content,
      'isFromUser': isFromUser ? 1 : 0,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory Message.fromMap(Map<String, dynamic> map) {
    return Message(
      id: map['id'],
      userId: map['userId'],
      content: map['content'],
      isFromUser: map['isFromUser'] == 1,
      timestamp: DateTime.parse(map['timestamp']),
    );
  }
}