import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data/data.dart';
import 'domain/domain.dart';
import 'plugins/built_in/built_in_plugins.dart';

/// 服务定位器
final sl = GetIt.instance;

/// 初始化依赖注入
Future<void> initDependencies() async {
  // 外部依赖
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);

  // 数据源
  sl.registerLazySingleton(() => FileLocalDataSource());
  sl.registerLazySingleton(() => CacheDataSource(sl()));
  sl.registerLazySingleton(() => PluginLocalDataSource(sl()));

  // 仓库
  sl.registerLazySingleton<FileRepository>(
    () => FileRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<EditorRepository>(
    () => EditorRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<SettingsRepository>(
    () => SettingsRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<PluginRepository>(
    () => PluginRepositoryImpl(sl())..registerBuiltInPlugins(builtInPlugins),
  );
}
