import 'package:chat_app_flutter/domain/entities/UIUser.dart';

import '../entities/user.dart';

abstract class UserRepository {
  Future<User> login(String username, String password);
  Future<List<UIUser>> getAllUser();
}
