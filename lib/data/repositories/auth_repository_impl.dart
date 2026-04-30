import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;

  AuthRepositoryImpl({required this.firebaseAuth, required this.firestore});

  @override
  Future<Either<Failure, UserEntity>> login(String email, String password) async {
    try {
      final userCredential = await firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      return await getMe();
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
      if (user != null) {
        // إنشاء مستند المستخدم في Firestore
        await firestore.collection('users').doc(user.uid).set({
          'fullName': fullName,
          'email': email,
          'role': 'user', // الدور الافتراضي
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      
      return await getMe();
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
    try {
      final user = firebaseAuth.currentUser;
      if (user == null) return const Left(AuthFailure("No user logged in"));

      final doc = await firestore.collection('users').doc(user.uid).get();
      if (!doc.exists) return const Left(AuthFailure("User data not found"));

      final data = doc.data()!;
      return Right(UserEntity(
        id: user.uid,
        email: user.email ?? "",
        fullName: data['fullName'] ?? "",
        role: data['role'] ?? "user",
      ));
    } catch (e) {
      return Left(AuthFailure(e.toString()));
    }
  }
}
