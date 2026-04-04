import 'package:flutter/material.dart';
import '../pages/pages.dart';
import '../../../domain/domain.dart';

/// 应用路由配置
class AppRouter {
  static const String home = '/';
  static const String editor = '/editor';
  static const String settings = '/settings';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute(
          builder: (_) => const HomePage(),
          settings: settings,
        );

      case editor:
        final args = settings.arguments as EditorPageArgs?;
        return MaterialPageRoute(
          builder: (_) => EditorPage(args: args),
          settings: settings,
        );

      case AppRouter.settings:
        return MaterialPageRoute(
          builder: (_) => const SettingsPage(),
          settings: settings,
        );

      default:
        return MaterialPageRoute(
          builder: (_) => const NotFoundPage(),
          settings: settings,
        );
    }
  }

  /// 导航到首页
  static void goToHome(BuildContext context) {
    Navigator.of(context).pushNamedAndRemoveUntil(home, (route) => false);
  }

  /// 导航到编辑器
  static void goToEditor(
    BuildContext context, {
    String? filePath,
    FileType? fileType,
  }) {
    Navigator.of(context).pushNamed(
      editor,
      arguments: EditorPageArgs(
        filePath: filePath,
        fileType: fileType,
      ),
    );
  }

  /// 导航到设置
  static void goToSettings(BuildContext context) {
    Navigator.of(context).pushNamed(AppRouter.settings);
  }
}

/// 编辑器页面参数
class EditorPageArgs {
  final String? filePath;
  final FileType? fileType;

  const EditorPageArgs({
    this.filePath,
    this.fileType,
  });
}

/// 404 页面
class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('页面未找到')),
      body: const Center(
        child: Text('404 - 页面不存在'),
      ),
    );
  }
}
