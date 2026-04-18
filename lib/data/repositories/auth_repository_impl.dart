import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/remote/auth_service.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthService authService;

  AuthRepositoryImpl(this.authService);

  @override
  Future<Either<Failure, UserEntity>> login(String email, String password) async {
    try {
      final token = await authService.login(email, password);
      final userModel = await authService.getMe();
      
      return Right(UserEntity(
        id: userModel.id,
        email: userModel.email,
        fullName: userModel.fullName,
        role: userModel.role,
      ));
    } catch (e) {
      return Left(AuthFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> register(String email, String password, String fullName) async {
    try {
      final userModel = await authService.register(email, password, fullName);
      
      return Right(UserEntity(
        id: userModel.id,
        email: userModel.email,
        fullName: userModel.fullName,
        role: userModel.role,
      ));
    } catch (e) {
      return Left(AuthFailure(e.toString()));
    }
  }

  @override
  Future<void> logout() async {
    await authService.logout();
  }

  @override
  Future<Either<Failure, UserEntity>> getMe() async {
    try {
      final userModel = await authService.getMe();
      return Right(UserEntity(
        id: userModel.id,
        email: userModel.email,
        fullName: userModel.fullName,
        role: userModel.role,
      ));
    } catch (e) {
      return const Left(AuthFailure("No user logged in"));
    }
  }
}
