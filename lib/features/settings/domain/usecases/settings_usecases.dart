import 'package:fitness_tracker/core/usecases/usecase.dart';
import 'package:fitness_tracker/core/utils/typedefs.dart';
import 'package:fitness_tracker/features/settings/domain/entities/user_preferences_entity.dart';
import 'package:fitness_tracker/features/settings/domain/repositories/settings_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class LoadPreferencesUseCase implements NoParamsUseCase<UserPreferencesEntity> {
  const LoadPreferencesUseCase(this._repository);
  final SettingsRepository _repository;

  @override
  ResultFuture<UserPreferencesEntity> call() => _repository.loadPreferences();
}

@injectable
class SavePreferencesUseCase implements UseCase<void, UserPreferencesEntity> {
  const SavePreferencesUseCase(this._repository);
  final SettingsRepository _repository;

  @override
  ResultVoid call(UserPreferencesEntity params) =>
      _repository.savePreferences(params);
}
