import 'package:fitness_tracker/app/config/app_config.dart';
import 'package:fitness_tracker/app/di/injection.config.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

final GetIt getIt = GetIt.instance;

@InjectableInit()
Future<void> configureDependencies({
  required AppConfig config,
}) async {
  getIt
    ..registerSingleton<AppConfig>(config)
    ..init(environment: config.flavor.name);
}
