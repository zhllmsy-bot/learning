import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:learn/services/im_service.dart';
import 'screens/main_screen.dart';
import 'screens/tools_list_screen.dart';
import 'screens/bluetooth_remote_screen.dart';
import 'utils/data_import_service.dart';
import 'services/analytics_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    debugPrint('开始初始化应用...');

    // 初始化埋点服务
    await AnalyticsService().initialize(isDebug: true);
    debugPrint('埋点服务初始化完成');

    // 生成示例数据
    await DataImportService.generateSampleData();
    debugPrint('示例数据生成完成');

    debugPrint('应用初始化完成，准备启动...');

    // 初始化IM服务

    debugPrint('IM服务开始初始化');
    await IMService().initSDK();
    debugPrint('IM服务初始化完成');

    // 放在登录IM后
  } catch (e, stack) {
    debugPrint('应用初始化失败 : $e');
    debugPrint('堆栈信息: $stack');
    // 即使初始化失败，也要启动应用，避免白屏
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: '学习助手',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MainScreen(),
      debugShowCheckedModeBanner: false,
      getPages: [
        GetPage(name: '/tools', page: () => const ToolsListScreen()),
        GetPage(
            name: '/bluetooth-remote',
            page: () => const BluetoothRemoteScreen()),
      ],
    );
  }
}
