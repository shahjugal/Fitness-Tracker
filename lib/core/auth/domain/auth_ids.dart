import 'package:freezed_annotation/freezed_annotation.dart';

extension type const UserId(String value);

extension type const ServiceId(String value);

extension type const SessionEpoch(int value) {
  SessionEpoch next() => SessionEpoch(value + 1);
}

@immutable
final class CredentialKey {
  const CredentialKey({
    required this.userId,
    required this.serviceId,
  });

  final UserId userId;
  final ServiceId serviceId;

  String get namespace => 'cred.${userId.value}.${serviceId.value}';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CredentialKey &&
          other.userId == userId &&
          other.serviceId == serviceId;

  @override
  int get hashCode => Object.hash(userId, serviceId);
}
