import 'package:fitness_tracker/core/auth/domain/auth_user_entity.dart';
import 'package:fitness_tracker/core/utils/typedefs.dart';

/// Provider-agnostic authentication contract.
/// Currently bound to Firebase Auth (`dev`/`staging`/`prod`), Mock (`mock`),
/// and Retrofit REST API (`rest`) — zero vendor imports in domain/UI.
abstract interface class AuthRepository {
  ResultStream<AuthUserEntity?> watchCurrentUser();
  ResultFuture<AuthUserEntity?> getCurrentUser();
  ResultFuture<AuthUserEntity> signInWithEmail({
    required String email,
    required String password,
  });
  ResultFuture<AuthUserEntity> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  });
  ResultFuture<AuthUserEntity> continueAsGuest();
  ResultVoid sendPasswordResetEmail(String email);
  ResultFuture<AuthUserEntity> updateDisplayName(String displayName);
  ResultVoid signOut();
  ResultVoid deleteAccount();
}
