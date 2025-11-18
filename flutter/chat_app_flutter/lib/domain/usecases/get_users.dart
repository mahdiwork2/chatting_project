import 'package:chat_app_flutter/domain/entities/UIUser.dart';
import 'package:chat_app_flutter/domain/repositories/user_repository.dart';

class GetUsersUserCase {
  final UserRepository repository;
  GetUsersUserCase(this.repository);
  Future<List<UIUser>> getAllUsers() {
    return repository.getAllUser();
  }
}
