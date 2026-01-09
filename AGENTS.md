# 项目基本配置

## 项目概述
这是一个基于艾宾浩斯记忆曲线的中文学习应用，帮助用户学习古诗、散文、日记、小说、传记等优秀课文。

## 重要提示

### 历史文档位置
**编码模型请注意**：项目的历史文档、设计方案、规划等信息均存储在 `.trae/docs/` 目录下。在进行开发任务前，请务必：

1. **读取历史文档**：查看 `.trae/docs/` 目录下的相关文档，了解项目的历史背景和设计决策
2. **参考设计方案**：特别是 `ui_design_prompt.md` 文件，包含了详细的UI设计要求
3. **遵循既定规范**：参考已有的实现方案和代码规范

### .trae/docs/ 目录内容
- `ui_design_prompt.md` - UI设计提示词和设计要求
- 其他历史规划和实现文档

在开始任何新功能开发或重构之前，请先阅读相关文档以确保与项目整体设计保持一致。

## 项目配置

### 基本信息
- 项目名称：learn
- 描述：基于艾宾浩斯记忆曲线的中文学习应用
- 版本：1.0.0+1
- 发布目标：私有项目

### 环境配置
- Flutter SDK版本：^3.10.4

### 依赖管理
- 核心依赖：
  - flutter: sdk: flutter
  - cupertino_icons: ^1.0.8
  - get: ^4.6.6（状态管理）
  - sqflite: ^2.3.0（本地数据库）
  - path_provider: ^2.1.1（文件路径）
  - path: ^1.8.3（路径处理）
- 开发依赖：
  - flutter_test: sdk: flutter
  - flutter_lints: ^6.0.0

### 主题配置
- 主题模式：Material Design
- 主题色：Colors.deepPurple（通过colorScheme.fromSeed配置）

## 项目结构

### 目录结构
```
learn/
├── android/          # Android平台代码
├── ios/              # iOS平台代码
├── linux/            # Linux平台代码
├── macos/            # macOS平台代码
├── windows/          # Windows平台代码
├── web/              # Web平台代码
├── lib/              # Dart源代码
│   ├── common/       # 公共枚举和工具
│   │   ├── enum/     # 枚举定义
│   │   └── utils/    # 工具类
│   ├── controllers/  # 控制器（GetX）
│   ├── database/     # 数据库相关
│   ├── models/       # 数据模型
│   ├── screens/      # 页面组件
│   │   ├── home_screen.dart
│   │   ├── category_screen.dart
│   │   ├── search_screen.dart
│   │   ├── review_screen.dart
│   │   ├── profile_screen.dart
│   │   └── main_screen.dart
│   ├── services/     # 服务层
│   ├── utils/        # 工具函数
│   ├── widgets/      # 可复用组件
│   └── main.dart     # 应用入口文件
├── test/             # 测试代码
│   └── widget_test.dart
├── assets/           # 资源文件
│   └── sample_articles.json
├── .trae/            # 项目文档和配置
│   ├── docs/         # 设计文档和历史记录
│   └── documents/    # 其他文档
├── .dart_tool/       # Dart工具配置
├── .idea/            # IDE配置
├── build/            # 构建输出目录
├── pubspec.yaml      # 项目配置文件
├── pubspec.lock      # 依赖锁定文件
├── analysis_options.yaml # 代码分析配置
├── AGENTS.md         # AI助手配置文件
└── README.md         # 项目说明文档
```

### 主要文件说明

#### pubspec.yaml
项目的核心配置文件，包含项目信息、依赖管理、资源配置等。

#### lib/main.dart
应用的入口文件，定义了应用的基本结构：
- `main()`：应用入口函数
- `MyApp`：根Widget，配置了应用主题和主页
- `MyHomePage`：主页Widget，实现了计数器功能

#### 平台特定代码
- `android/`：Android平台的原生代码和配置
- `ios/`：iOS平台的原生代码和配置
- `linux/`：Linux平台的原生代码和配置
- `macos/`：macOS平台的原生代码和配置
- `windows/`：Windows平台的原生代码和配置
- `web/`：Web平台的资源和配置

## 应用功能

这是一个简单的计数器应用，主要功能包括：
1. 显示当前计数
2. 通过点击浮动按钮增加计数
3. 支持热重载，修改代码后无需重启即可查看效果

## 构建和运行

### 构建命令
```bash
# 构建Android版本
flutter build apk

# 构建iOS版本
flutter build ios

# 构建Web版本
flutter build web

# 构建桌面版本
flutter build windows
flutter build macos
flutter build linux
```

### 运行命令
```bash
# 运行应用
flutter run

# 在特定设备上运行
flutter run -d <device_id>
```

## 代码分析和测试

### 代码分析
```bash
flutter analyze
```

### 运行测试
```bash
flutter test
```

## 开发工具

- IDE：Android Studio / IntelliJ IDEA（通过.idea目录可知）
- Flutter插件：已配置
- Dart插件：已配置

## 版本控制

项目使用Git进行版本控制，包含.gitignore文件，忽略了不必要的文件和目录。

## 总结

这是一个典型的Flutter多平台项目，展示了Flutter框架的基本结构和功能。项目配置简单，依赖较少，适合作为Flutter学习的入门示例。