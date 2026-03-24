import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuth firebaseAuth;

  AuthRepositoryImpl(this.firebaseAuth);

  @override
  Future<Either<Failure, UserEntity>> login(String email, String password) async {
    try {
      final userCredential = await firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      final user = userCredential.user;
      return Right(UserEntity(
        id: user!.uid,
        email: user.email!,
        fullName: user.displayName ?? "User",
        role: "user", // أضيفت لحل خطأ الـ Constructor
      ));
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(e.message ?? "Login failed"));
    } catch (e) {
      return Left(AuthFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> register(String email, String password, String fullName) async {
    try {
      final userCredential = await firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      final user = userCredential.user;
      await user?.updateDisplayName(fullName);
      
      return Right(UserEntity(
        id: user!.uid,
        email: user.email!,
        fullName: fullName,
        role: "user", // أضيفت لحل خطأ الـ Constructor
      ));
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(e.message ?? "Registration failed"));
    } catch (e) {
      return Left(AuthFailure(e.toString()));
    }
  }

  @override
  Future<void> logout() async {
    await firebaseAuth.signOut();
  }

  @override
  Future<Either<Failure, UserEntity>> getMe() async {
    final user = firebaseAuth.currentUser;
    if (user != null) {
      return Right(UserEntity(
        id: user.uid,
        email: user.email!,
        fullName: user.displayName ?? "User",
        role: "user", // أضيفت لحل خطأ الـ Constructor
      ));
    } else {
      return Left(AuthFailure("No user logged in"));
    }
  }
}
