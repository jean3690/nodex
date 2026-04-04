import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/core.dart';
import 'domain/domain.dart';
import 'presentation/presentation.dart';
import 'injection_container.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 初始化依赖注入
  await initDependencies();

  // 设置状态栏样式
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  runApp(const NodexApp());
}

class NodexApp extends StatelessWidget {
  const NodexApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<FileRepository>(
          create: (_) => sl<FileRepository>(),
        ),
        RepositoryProvider<EditorRepository>(
          create: (_) => sl<EditorRepository>(),
        ),
        RepositoryProvider<SettingsRepository>(
          create: (_) => sl<SettingsRepository>(),
        ),
      ],
      child: BlocProvider(
        create: (context) => SettingsBloc(
          context.read<SettingsRepository>(),
        )..add(LoadSettings()),
        child: const AppView(),
      ),
    );
  }
}

class AppView extends StatelessWidget {
  const AppView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme(),
          darkTheme: AppTheme.darkTheme(),
          themeMode: state.settings.themeMode,
          initialRoute: AppRouter.home,
          onGenerateRoute: AppRouter.generateRoute,
        );
      },
    );
  }
}
