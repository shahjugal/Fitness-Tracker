import 'package:dio/dio.dart';
import 'package:fitness_tracker/app/config/app_config.dart';
import 'package:fitness_tracker/core/logging/app_logger.dart';
import 'package:fitness_tracker/core/network/header_interceptor.dart';
import 'package:fitness_tracker/core/notifications/rest_timer_notification_factory.dart';
import 'package:fitness_tracker/core/notifications/rest_timer_notification_service.dart';
import 'package:fitness_tracker/core/storage/database/app_database.dart';
import 'package:fitness_tracker/core/storage/in_memory_preferences_service.dart';
import 'package:fitness_tracker/core/storage/preferences_service.dart';
import 'package:fitness_tracker/core/storage/preferences_service_impl.dart';
import 'package:fitness_tracker/core/storage/secure_storage_factory.dart';
import 'package:fitness_tracker/core/storage/secure_storage_service.dart';
import 'package:fitness_tracker/features/data_export/data/services/export_share_factory.dart';
import 'package:fitness_tracker/features/data_export/domain/services/export_share_service.dart';
import 'package:injectable/injectable.dart';
import 'package:talker_dio_logger/talker_dio_logger.dart';
import 'package:talker_flutter/talker_flutter.dart';
import 'package:uuid/uuid.dart';

@module
abstract class CoreModule {
  @lazySingleton
  Talker get talker => TalkerFlutter.init();

  @lazySingleton
  AppLogger appLogger(Talker talker) => AppLogger(talker);

  @lazySingleton
  Uuid get uuid => const Uuid();

  @Environment('mock')
  @lazySingleton
  PreferencesService get mockPreferencesService => InMemoryPreferencesService();

  @LazySingleton(env: ['dev', 'staging', 'prod', 'rest'])
  PreferencesService get realPreferencesService => createPreferencesService();

  @lazySingleton
  SecureStorageService get secureStorageService => createSecureStorageService();

  @lazySingleton
  ExportShareService get exportShareService => createExportShareService();

  @lazySingleton
  RestTimerNotificationService get restTimerNotifications =>
      createRestTimerNotificationService();

  @LazySingleton(env: ['dev', 'staging', 'prod', 'rest'])
  AppDatabase get appDatabase => AppDatabase();

  @lazySingleton
  Dio dio(AppConfig config, Talker talker) {
    final dio = Dio(
      BaseOptions(
        baseUrl: config.baseUrl,
        connectTimeout: Duration(milliseconds: config.connectTimeoutMs),
        receiveTimeout: Duration(milliseconds: config.receiveTimeoutMs),
        sendTimeout: Duration(milliseconds: config.connectTimeoutMs),
      ),
    );
    dio.interceptors.add(const HeaderInterceptor());
    if (config.enableTalkerScreen) {
      dio.interceptors.add(
        TalkerDioLogger(
          talker: talker,
        ),
      );
    }
    return dio;
  }
}
