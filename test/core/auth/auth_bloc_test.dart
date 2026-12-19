import 'package:bloc_test/bloc_test.dart';
import 'package:fitness_tracker/core/auth/data/credential_vault_impl.dart';
import 'package:fitness_tracker/core/auth/data/local_auth_repository.dart';
import 'package:fitness_tracker/core/auth/data/local_cloud_sync_repository.dart';
import 'package:fitness_tracker/core/auth/domain/auth_ids.dart';
import 'package:fitness_tracker/core/auth/domain/auth_usecases.dart';
import 'package:fitness_tracker/core/auth/domain/auth_user_entity.dart';
import 'package:fitness_tracker/core/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talker_flutter/talker_flutter.dart';

void main() {
  late InMemoryCredentialVault vault;
  late LocalAuthRepository authRepo;
  late LocalCloudSyncRepository syncRepo;
  late Talker talker;

  AuthBloc createBloc() => AuthBloc(
        WatchAuthUserUseCase(authRepo),
        SignInUseCase(authRepo),
        SignUpUseCase(authRepo),
        ContinueAsGuestUseCase(authRepo),
        SendPasswordResetUseCase(authRepo),
        UpdateDisplayNameUseCase(authRepo),
        SyncNowUseCase(syncRepo),
        SignOutUseCase(authRepo),
        DeleteAccountUseCase(authRepo),
        talker,
      );

  setUp(() {
    vault = InMemoryCredentialVault();
    authRepo = LocalAuthRepository(vault);
    syncRepo = LocalCloudSyncRepository();
    talker = Talker();
  });

  blocTest<AuthBloc, AuthState>(
    'sign up writes token to vault, syncs, and sign out bumps SessionEpoch & clears vault',
    build: createBloc,
    act: (bloc) async {
      bloc.add(
        const AuthEvent.signUpRequested(
          email: 'athlete@example.com',
          password: 'password123',
          displayName: 'Alex',
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final user = bloc.state.user;
      expect(user, isNotNull);
      if (user == null) return;
      final token = await vault.read(
        CredentialKey(
          userId: user.id,
          serviceId: const ServiceId('primary_auth'),
        ),
      );
      expect(token?.accessToken, isNotEmpty);

      bloc.add(const AuthEvent.syncNowRequested());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.lastSyncedAt, isNotNull);

      talker.info('sensitive-session-breadcrumb');
      final epochBefore = bloc.state.sessionEpoch.value;
      bloc.add(const AuthEvent.signOutRequested());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.sessionEpoch.value, greaterThan(epochBefore));
      expect(talker.history, isEmpty);
      expect(
        await vault.read(
          CredentialKey(
            userId: user.id,
            serviceId: const ServiceId('primary_auth'),
          ),
        ),
        isNull,
      );
    },
    verify: (bloc) {
      expect(bloc.state.status, AuthStatus.signedOut);
      expect(bloc.state.user, isNull);
    },
  );

  blocTest<AuthBloc, AuthState>(
    'continue as guest, update display name, and delete account cleanly',
    build: createBloc,
    act: (bloc) async {
      bloc.add(const AuthEvent.continueAsGuestRequested());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.user?.provider, AuthProviderKind.guest);

      bloc.add(const AuthEvent.displayNameUpdated('Jordan'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.user?.displayName, 'Jordan');

      bloc.add(const AuthEvent.deleteAccountRequested());
      await Future<void>.delayed(const Duration(milliseconds: 20));
    },
    verify: (bloc) {
      expect(bloc.state.status, AuthStatus.signedOut);
      expect(bloc.state.user, isNull);
    },
  );
}
