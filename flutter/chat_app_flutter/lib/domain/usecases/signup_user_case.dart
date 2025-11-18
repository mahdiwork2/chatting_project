// Path: lib/domain/use_cases/signup_use_case.dart

import '../repositories/user_repository.dart';

class SignUpUseCase {
  final UserRepository repository;

  SignUpUseCase(this.repository);
}
