import 'package:chat_app_flutter/data/datasources/remote_data_source.dart';
import 'package:chat_app_flutter/domain/entities/UIUser.dart';

import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';

class UserRepositoryImpl implements UserRepository {
  final UserRemoteDataSource remoteDataSource;

  UserRepositoryImpl({required this.remoteDataSource});

  @override
  Future<User> login(String username, String password) async {
    return await remoteDataSource.login(username, password);
  }

  @override
  Future<List<UIUser>> getAllUser() async {
    try {
      final users = await remoteDataSource.getAllUser();
      return users;
    } catch (e) {
      throw Exception('Failed to fetch users: $e');
    }
  }
}
