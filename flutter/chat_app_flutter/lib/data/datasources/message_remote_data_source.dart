import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../domain/entities/message.dart';

class MessageRemoteDataSource {
  final String baseUrl;

  MessageRemoteDataSource({required this.baseUrl});

  Future<List<Message>> getMessagesBetweenUsers(
    int userFromId,
    int userToId,
  ) async {
    final url = Uri.parse('$baseUrl/api/messages/$userFromId/$userToId');
    final response = await http.get(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      return data.map((e) => Message.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load messages');
    }
  }

  Future<void> sendMessage(Message message) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/messages/send'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'UserFromId': message.userFromId,
        'UserToId': message.userToId,
        'content': message.content,
      }),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to load messages');
    }
  }

  Future<void> sendBrodcastMessage(int userIdFrom, String content) async {
    final url = Uri.parse('$baseUrl/api/messages/sendAll');

    final body = jsonEncode({
      'UserFromId': userIdFrom,
      'Content': content, // Match your DTO property name
    });

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: body, // ✅ Must be a JSON string
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to send broadcast: ${response.body}');
    }
  }
}
