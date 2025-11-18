class Message {
  final int id;
  final int userFromId;
  final int userToId;
  final String content;
  final DateTime dateSent;

  Message({
    required this.id,
    required this.userFromId,
    required this.userToId,
    required this.content,
    required this.dateSent,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] ?? 0,
      userFromId: json['userFromId'],
      userToId: json['userToId'],
      content: json['content'],
      dateSent: DateTime.parse(json['dateSent']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'userFromId': userFromId,
    'userToId': userToId,
    'content': content,
    'dateSent': dateSent.toIso8601String(),
  };
}
