import '../../domain/entities/message.dart';
import '../../domain/repositories/message_repository.dart';
import '../datasources/message_remote_data_source.dart';

class MessageRepositoryImpl implements MessageRepository {
  final MessageRemoteDataSource remoteDataSource;

  MessageRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<Message>> getMessagesBetweenUsers(int userFromId, int userToId) {
    return remoteDataSource.getMessagesBetweenUsers(userFromId, userToId);
  }

  @override
  Future<void> sendMessage(Message message) {
    return remoteDataSource.sendMessage(message);
  }

  @override
  Future<void> sendAllMessage(int userIdFrom, String content) {
    return remoteDataSource.sendBrodcastMessage(userIdFrom, content);
  }
}
