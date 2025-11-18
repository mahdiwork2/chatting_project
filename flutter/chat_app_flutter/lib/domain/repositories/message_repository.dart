import '../entities/message.dart';

abstract class MessageRepository {
  Future<List<Message>> getMessagesBetweenUsers(int userFromId, int userToId);
  Future<void> sendMessage(Message message);
  Future<void> sendAllMessage(int userIdFrom, String content);
}
