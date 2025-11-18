import 'package:chat_app_flutter/domain/repositories/message_repository.dart';

import '../entities/message.dart';

class GetMessagesBetweenUsersUseCase {
  final MessageRepository messageRepository;

  GetMessagesBetweenUsersUseCase(this.messageRepository);

  Future<List<Message>> execute(int userFromId, int userToId) {
    return messageRepository.getMessagesBetweenUsers(userFromId, userToId);
  }
}
