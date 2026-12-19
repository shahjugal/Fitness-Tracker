import 'package:fitness_tracker/app/theme/tokens/theme_context_x.dart';
import 'package:fitness_tracker/core/auth/domain/auth_user_entity.dart';
import 'package:fitness_tracker/core/auth/presentation/bloc/auth_bloc.dart';
import 'package:fitness_tracker/core/constants/test_keys.dart';
import 'package:fitness_tracker/core/widgets/app_loading_indicator.dart';
import 'package:fitness_tracker/core/widgets/semantic_box.dart';
import 'package:fitness_tracker/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  bool _isSignUp = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  String _providerLabel(BuildContext context, AuthProviderKind kind) {
    final l10n = context.l10n;
    return switch (kind) {
      AuthProviderKind.guest => l10n.providerLocalGuest,
      AuthProviderKind.firebase => l10n.providerFirebase,
      AuthProviderKind.restApi => l10n.providerRestApi,
      AuthProviderKind.mock => l10n.providerMock,
    };
  }

  void _submit() {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final name = _nameController.text.trim();
    final bloc = context.read<AuthBloc>();
    if (_isSignUp) {
      bloc.add(
        AuthEvent.signUpRequested(
          email: email,
          password: password,
          displayName: name,
        ),
      );
    } else {
      bloc.add(AuthEvent.signInRequested(email: email, password: password));
    }
  }

  Future<void> _editName(String currentName) async {
    final controller = TextEditingController(text: currentName);
    final l10n = context.l10n;
    final updated = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.displayNameLabel),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(labelText: l10n.displayNameLabel),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    controller.dispose();
    if (updated != null && updated.isNotEmpty && mounted) {
      context.read<AuthBloc>().add(AuthEvent.displayNameUpdated(updated));
    }
  }

  Future<void> _confirmDelete() async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteAccount),
        content: Text(l10n.deleteAccountConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: context.colorScheme.error,
              foregroundColor: context.colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if ((confirmed ?? false) && mounted) {
      context.read<AuthBloc>().add(const AuthEvent.deleteAccountRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.accountTitle)),
      body: BlocConsumer<AuthBloc, AuthState>(
        listenWhen: (prev, curr) =>
            prev.failure != curr.failure || prev.message != curr.message,
        listener: (context, state) {
          final failure = state.failure;
          if (failure != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(failure.message)),
            );
            context.read<AuthBloc>().add(const AuthEvent.feedbackCleared());
          } else if (state.message case final code?) {
            final text = switch (code) {
              'password_reset_sent' => l10n.passwordResetSent,
              'sync_success' => l10n.syncSuccess,
              _ => code,
            };
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(text)),
            );
            context.read<AuthBloc>().add(const AuthEvent.feedbackCleared());
          }
        },
        builder: (context, state) {
          if (state.status == AuthStatus.initial ||
              state.status == AuthStatus.loading) {
            return const AppLoadingIndicator();
          }

          final isBusy = state.status == AuthStatus.busy;
          final user = state.user;

          if (user != null) {
            final syncedText = state.lastSyncedAt == null
                ? 'Not synced yet'
                : DateFormat('MMM d, HH:mm')
                    .format((state.lastSyncedAt ?? DateTime.now()).toLocal());
            return ListView(
              padding: EdgeInsets.all(spacing.md),
              children: [
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(spacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 26,
                              child: Text(
                                user.displayName.isEmpty
                                    ? '?'
                                    : user.displayName[0].toUpperCase(),
                                style: context.textTheme.titleLarge,
                              ),
                            ),
                            SizedBox(width: spacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user.displayName,
                                    style:
                                        context.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (user.email case final email?)
                                    Text(
                                      email,
                                      style:
                                          context.textTheme.bodySmall?.copyWith(
                                        color: context.colors.textMuted,
                                      ),
                                    ),
                                  SizedBox(height: spacing.xs),
                                  Chip(
                                    visualDensity: VisualDensity.compact,
                                    label: Text(
                                      _providerLabel(context, user.provider),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: l10n.edit,
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () => _editName(user.displayName),
                            ),
                          ],
                        ),
                        SizedBox(height: spacing.md),
                        Text(
                          'Last sync: $syncedText',
                          style: context.textTheme.bodySmall?.copyWith(
                            color: context.colors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: spacing.md),
                SemanticBox(
                  identifier: TestKeys.accountSyncNowId,
                  label: l10n.syncNow,
                  button: true,
                  child: FilledButton.icon(
                    key: TestKeys.accountSyncNow,
                    onPressed: isBusy
                        ? null
                        : () => context
                            .read<AuthBloc>()
                            .add(const AuthEvent.syncNowRequested()),
                    icon: const Icon(Icons.sync_rounded),
                    label: Text(l10n.syncNow),
                  ),
                ),
                SizedBox(height: spacing.sm),
                SemanticBox(
                  identifier: TestKeys.accountSignOutId,
                  label: l10n.signOut,
                  button: true,
                  child: OutlinedButton.icon(
                    key: TestKeys.accountSignOut,
                    onPressed: isBusy
                        ? null
                        : () => context
                            .read<AuthBloc>()
                            .add(const AuthEvent.signOutRequested()),
                    icon: const Icon(Icons.logout_rounded),
                    label: Text(l10n.signOut),
                  ),
                ),
                SizedBox(height: spacing.lg),
                SemanticBox(
                  identifier: TestKeys.accountDeleteId,
                  label: l10n.deleteAccount,
                  button: true,
                  child: TextButton.icon(
                    key: TestKeys.accountDelete,
                    style: TextButton.styleFrom(
                      foregroundColor: context.colorScheme.error,
                    ),
                    onPressed: isBusy ? null : _confirmDelete,
                    icon: const Icon(Icons.delete_forever_outlined),
                    label: Text(l10n.deleteAccount),
                  ),
                ),
              ],
            );
          }

          return ListView(
            padding: EdgeInsets.all(spacing.md),
            children: [
              Text(
                l10n.accountSubtitleSignedOut,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.colors.textMuted,
                ),
              ),
              SizedBox(height: spacing.md),
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(value: false, label: Text(l10n.signIn)),
                  ButtonSegment(value: true, label: Text(l10n.signUp)),
                ],
                selected: {_isSignUp},
                onSelectionChanged: (s) => setState(() => _isSignUp = s.first),
              ),
              SizedBox(height: spacing.md),
              if (_isSignUp) ...[
                SemanticBox(
                  identifier: TestKeys.accountNameFieldId,
                  child: TextField(
                    key: TestKeys.accountNameField,
                    controller: _nameController,
                    decoration: InputDecoration(labelText: l10n.displayNameLabel),
                  ),
                ),
                SizedBox(height: spacing.sm + 4),
              ],
              SemanticBox(
                identifier: TestKeys.accountEmailFieldId,
                child: TextField(
                  key: TestKeys.accountEmailField,
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(labelText: l10n.emailLabel),
                ),
              ),
              SizedBox(height: spacing.sm + 4),
              SemanticBox(
                identifier: TestKeys.accountPasswordFieldId,
                child: TextField(
                  key: TestKeys.accountPasswordField,
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(labelText: l10n.passwordLabel),
                ),
              ),
              SizedBox(height: spacing.md),
              SemanticBox(
                identifier: TestKeys.accountSubmitId,
                button: true,
                child: FilledButton(
                  key: TestKeys.accountSubmit,
                  onPressed: isBusy ? null : _submit,
                  child: Text(_isSignUp ? l10n.signUp : l10n.signIn),
                ),
              ),
              if (!_isSignUp)
                TextButton(
                  onPressed: isBusy
                      ? null
                      : () => context.read<AuthBloc>().add(
                            AuthEvent.passwordResetRequested(
                              _emailController.text.trim(),
                            ),
                          ),
                  child: Text(l10n.forgotPassword),
                ),
              SizedBox(height: spacing.sm),
              SemanticBox(
                identifier: TestKeys.accountGuestId,
                button: true,
                child: OutlinedButton.icon(
                  key: TestKeys.accountGuest,
                  onPressed: isBusy
                      ? null
                      : () => context.read<AuthBloc>().add(
                            const AuthEvent.continueAsGuestRequested(),
                          ),
                  icon: const Icon(Icons.person_outline_rounded),
                  label: Text(l10n.continueAsGuest),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
