# Nodex - 专业文本编辑器

一款全平台通用的专业文本编辑器，支持 Markdown、LaTeX、纯文本格式。

## 项目结构

```
lib/
├── core/                     # 核心层
│   ├── constants/           # 常量定义
│   ├── theme/               # 主题系统 (深色/浅色模式)
│   └── utils/               # 工具类
├── domain/                   # 领域层
│   ├── entities/            # 实体 (FileItem, EditorState, EditAction, AppSettings)
│   └── repositories/        # 仓库接口
├── data/                     # 数据层
│   ├── datasources/         # 数据源 (本地文件、缓存)
│   └── repositories/        # 仓库实现
├── presentation/             # 表现层
│   ├── blocs/               # BLoC 状态管理
│   ├── pages/               # 页面 (首页/编辑器/设置)
│   └── router/              # 路由配置
├── injection_container.dart  # 依赖注入
└── main.dart                # 应用入口
```

## 核心功能

### P0 已实现
- [x] 项目基础架构 (Clean Architecture + BLoC)
- [x] 主题系统 (深色/浅色模式)
- [x] 文件管理页基础 UI
- [x] 编辑器页基础 UI
- [x] 设置页基础 UI
- [x] 路由系统

### P0 待完善
- [ ] Markdown 完整渲染
- [ ] LaTeX 公式渲染
- [ ] 编码检测与转换
- [ ] 撤销/重做完善
- [ ] 自动保存机制
- [ ] 文件系统操作实现
- [ ] 移动端触控优化

## 技术栈

- **框架**: Flutter 3.6+
- **状态管理**: flutter_bloc
- **依赖注入**: get_it
- **本地存储**: shared_preferences, hive
- **Markdown**: flutter_markdown
- **LaTeX**: flutter_math_fork
- **编码转换**: charset_converter

## 常用命令

```bash
# 获取依赖
fvm flutter pub get

# 运行应用
fvm flutter run

# 分析代码
fvm flutter analyze

# 构建发布版
fvm flutter build apk    # Android
fvm flutter build ios    # iOS
fvm flutter build web    # Web
```

## 移动端设计规范

- 高频操作按钮位于屏幕底部 1/3 舒适触控区
- 触控热区 ≥ 44×44dp
- 工具栏跟随键盘移动
- 支持左手/右手模式切换
