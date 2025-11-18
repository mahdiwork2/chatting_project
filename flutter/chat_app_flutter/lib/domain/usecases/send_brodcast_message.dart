import 'package:chat_app_flutter/domain/repositories/message_repository.dart';

class SendBrodcastMessage {
  MessageRepository messageRepository;
  SendBrodcastMessage(this.messageRepository);

  Future<void> sendAll(int userIdFrom, String content) {
    return messageRepository.sendAllMessage(userIdFrom, content);
  }
}
