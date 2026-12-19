import 'package:fitness_tracker/core/auth/domain/auth_ids.dart';
import 'package:fitness_tracker/core/auth/domain/auth_repository.dart';
import 'package:fitness_tracker/core/auth/domain/auth_user_entity.dart';
import 'package:fitness_tracker/core/auth/domain/cloud_sync_repository.dart';
import 'package:fitness_tracker/core/usecases/usecase.dart';
import 'package:fitness_tracker/core/utils/typedefs.dart';
import 'package:injectable/injectable.dart';

@injectable
class WatchAuthUserUseCase
    implements StreamUseCase<AuthUserEntity?, NoParams> {
  const WatchAuthUserUseCase(this._repository);
  final AuthRepository _repository;

  @override
  ResultStream<AuthUserEntity?> call(NoParams params) =>
      _repository.watchCurrentUser();
}

@injectable
class SignInUseCase
    implements UseCase<AuthUserEntity, ({String email, String password})> {
  const SignInUseCase(this._repository);
  final AuthRepository _repository;

  @override
  ResultFuture<AuthUserEntity> call(
    ({String email, String password}) params,
  ) =>
      _repository.signInWithEmail(
        email: params.email,
        password: params.password,
      );
}

@injectable
class SignUpUseCase
    implements
        UseCase<
            AuthUserEntity,
            ({String email, String password, String displayName})> {
  const SignUpUseCase(this._repository);
  final AuthRepository _repository;

  @override
  ResultFuture<AuthUserEntity> call(
    ({String email, String password, String displayName}) params,
  ) =>
      _repository.signUpWithEmail(
        email: params.email,
        password: params.password,
        displayName: params.displayName,
      );
}

@injectable
class ContinueAsGuestUseCase implements NoParamsUseCase<AuthUserEntity> {
  const ContinueAsGuestUseCase(this._repository);
  final AuthRepository _repository;

  @override
  ResultFuture<AuthUserEntity> call() => _repository.continueAsGuest();
}

@injectable
class SendPasswordResetUseCase implements UseCase<void, String> {
  const SendPasswordResetUseCase(this._repository);
  final AuthRepository _repository;

  @override
  ResultVoid call(String params) => _repository.sendPasswordResetEmail(params);
}

@injectable
class UpdateDisplayNameUseCase implements UseCase<AuthUserEntity, String> {
  const UpdateDisplayNameUseCase(this._repository);
  final AuthRepository _repository;

  @override
  ResultFuture<AuthUserEntity> call(String params) =>
      _repository.updateDisplayName(params);
}

@injectable
class SignOutUseCase implements NoParamsUseCase<void> {
  const SignOutUseCase(this._repository);
  final AuthRepository _repository;

  @override
  ResultVoid call() => _repository.signOut();
}

@injectable
class DeleteAccountUseCase implements NoParamsUseCase<void> {
  const DeleteAccountUseCase(this._repository);
  final AuthRepository _repository;

  @override
  ResultVoid call() => _repository.deleteAccount();
}

@injectable
class SyncNowUseCase implements UseCase<SyncSummary, UserId> {
  const SyncNowUseCase(this._syncRepository);
  final CloudSyncRepository _syncRepository;

  @override
  ResultFuture<SyncSummary> call(UserId params) =>
      _syncRepository.syncNow(params);
}
