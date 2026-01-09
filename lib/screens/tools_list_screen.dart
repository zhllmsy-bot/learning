import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ToolsListScreen extends StatelessWidget {
  const ToolsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('工具'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildToolCard(
            icon: Icons.bluetooth,
            title: '蓝牙遥控器',
            description: '连接电视设备，使用手机作为遥控器',
            onTap: () {
              Get.toNamed('/bluetooth-remote');
            },
          ),
          const SizedBox(height: 16.0),
          _buildToolCard(
            icon: Icons.settings_remote,
            title: '红外遥控器',
            description: '使用红外功能控制家电设备',
            onTap: () {
              Get.snackbar('提示', '功能开发中...');
            },
          ),
          const SizedBox(height: 16.0),
          _buildToolCard(
            icon: Icons.wifi,
            title: 'WiFi设备管理',
            description: '管理局域网内的智能设备',
            onTap: () {
              Get.snackbar('提示', '功能开发中...');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildToolCard({
    required IconData icon,
    required String title,
    required String description,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4.0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.0),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12.0),
                decoration: BoxDecoration(
                  color: Colors.deepPurple.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12.0),
                ),
                child: Icon(
                  icon,
                  size: 32.0,
                  color: Colors.deepPurple,
                ),
              ),
              const SizedBox(width: 16.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4.0),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 14.0,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
