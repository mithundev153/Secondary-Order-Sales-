import 'package:secondary_sales/features/auth/domain/repositories/auth_repository.dart';

class LogoutUseCase {
  LogoutUseCase(this.repository);

  final AuthRepository repository;

  Future<void> call() => repository.logout();
}
