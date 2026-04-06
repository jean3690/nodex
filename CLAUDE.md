# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Nodex - 全平台专业文本编辑器，支持 Markdown、LaTeX、纯文本格式。

## Architecture

采用 Clean Architecture 分层架构：

```
lib/
├── core/                     # 核心层：常量、主题、工具类
├── domain/                   # 领域层：实体、仓库接口、插件系统
│   ├── entities/            # FileItem, EditorState, AppSettings, FileType
│   ├── repositories/        # 仓库接口定义
│   └── plugins/             # 插件抽象接口
├── data/                     # 数据层：数据源、仓库实现
├── presentation/             # 表现层：BLoC、页面、路由
│   ├── blocs/               # EditorBloc, FileManagerBloc, SettingsBloc, PluginBloc
│   └── pages/               # HomePage, EditorPage, SettingsPage
├── plugins/                  # 内置插件实现
│   └── built_in/            # WordCount, PythonSyntax, MonokaiTheme
└── injection_container.dart  # get_it 依赖注入配置
```

### Key Patterns

- **状态管理**: flutter_bloc - 每个功能模块一个 BLoC
- **依赖注入**: get_it 服务定位器，在 `injection_container.dart` 配置
- **插件系统**: 基于 `Plugin` 抽象类，支持 ThemePlugin、SyntaxPlugin、ToolbarPlugin 扩展
- **文件类型**: `FileType` 枚举定义支持的所有文件类型
- **撤销/重做**: `EditAction` 实现命令模式，支持文本编辑的撤销重做

### EditorBloc

核心编辑器状态管理，负责：
- 文件加载/保存/缓存
- 撤销/重做栈管理
- 文本编辑操作（剪切、复制、粘贴、缩进、大小写转换等）
- 自动保存和自动缓存

## Commands

```bash
# 获取依赖
fvm flutter pub get

# 运行应用
fvm flutter run

# 分析代码
fvm flutter analyze

# 运行测试
fvm flutter test

# 构建发布版
fvm flutter build apk        # Android
fvm flutter build ios        # iOS
fvm flutter build web        # Web

# 生成 Hive 适配器（如需要）
fvm flutter packages pub run build_runner build
```

## Mobile Design Guidelines

- 高频操作按钮位于屏幕底部 1/3 舒适触控区
- 触控热区 ≥ 44×44dp (AppConstants.minTouchTargetSize)
- 工具栏跟随键盘移动
- 支持左手/右手模式切换 (HandMode enum)
