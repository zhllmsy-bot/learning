import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/device_service.dart';
import '../services/remote_control_service.dart';

class BluetoothRemoteScreen extends StatefulWidget {
  const BluetoothRemoteScreen({super.key});

  @override
  State<BluetoothRemoteScreen> createState() => _BluetoothRemoteScreenState();
}

class _BluetoothRemoteScreenState extends State<BluetoothRemoteScreen> {
  final DeviceService _deviceService = DeviceService();
  final RemoteControlService _remoteControlService = RemoteControlService();
  bool isSearching = false;
  bool isConnected = false;
  String? connectedDeviceName;
  String? connectedDeviceIP;
  List<Map<String, String>> discoveredDevices = [];

  Future<void> _startSearch() async {
    setState(() {
      isSearching = true;
      discoveredDevices.clear();
    });

    try {
      final wifiName = await _deviceService.getWifiName();
      print('当前WiFi: $wifiName');

      final devices = await _deviceService.scanNetworkDevices(
        timeout: const Duration(seconds: 10),
        onDeviceFound: (ip) {
          setState(() {
            discoveredDevices.add({
              'ip': ip,
              'name': '设备 ${discoveredDevices.length + 1}',
            });
          });
        },
      );

      setState(() {
        isSearching = false;
      });

      if (devices.isEmpty) {
        Get.snackbar('搜索完成', '未发现可连接的设备');
      } else {
        Get.snackbar('搜索完成', '发现 ${devices.length} 个设备');
      }
    } catch (e) {
      setState(() {
        isSearching = false;
      });
      Get.snackbar('搜索失败', '无法搜索设备: $e');
    }
  }

  void _connectToDevice(String deviceName, String deviceIP) {
    setState(() {
      isConnected = true;
      connectedDeviceName = deviceName;
      connectedDeviceIP = deviceIP;
      discoveredDevices.clear();
    });
    _remoteControlService.setDevice(deviceIP);
    Get.snackbar('连接成功', '已连接到 $deviceName ($deviceIP)');
  }

  void _disconnect() {
    setState(() {
      isConnected = false;
      connectedDeviceName = null;
      connectedDeviceIP = null;
    });
    _remoteControlService.disconnect();
    Get.snackbar('已断开', '设备连接已断开');
  }

  Future<void> _sendCommand(String command) async {
    debugPrint('发送命令: $command');
    final success = await _remoteControlService.sendCommand(command);
    if (success) {
      Get.snackbar('命令已发送', command);
    } else {
      Get.snackbar('发送失败', '命令发送失败: $command');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('蓝牙遥控器'),
        centerTitle: true,
      ),
      body: isConnected ? _buildRemoteControl() : _buildDeviceList(),
    );
  }

  Widget _buildDeviceList() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            elevation: 4.0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.0),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  Icon(
                    Icons.bluetooth_searching,
                    size: 64.0,
                    color: isSearching ? Colors.deepPurple : Colors.grey[400],
                  ),
                  const SizedBox(height: 16.0),
                  Text(
                    isSearching ? '正在搜索设备...' : '点击开始搜索设备',
                    style: const TextStyle(
                      fontSize: 18.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8.0),
                  Text(
                    '将自动搜索当前WiFi网络下的可连接设备',
                    style: TextStyle(
                      fontSize: 14.0,
                      color: Colors.grey[600],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20.0),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isSearching ? null : _startSearch,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16.0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                      ),
                      child: isSearching
                          ? const SizedBox(
                              height: 20.0,
                              width: 20.0,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.0,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text(
                              '开始搜索',
                              style: TextStyle(
                                fontSize: 16.0,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24.0),
          const Text(
            '发现设备',
            style: TextStyle(
              fontSize: 20.0,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12.0),
          Expanded(
            child: discoveredDevices.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.devices_other_outlined,
                          size: 64.0,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16.0),
                        Text(
                          '暂无设备',
                          style: TextStyle(
                            fontSize: 16.0,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: discoveredDevices.length,
                    itemBuilder: (context, index) {
                      final device = discoveredDevices[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12.0),
                        child: ListTile(
                          leading: const Icon(Icons.tv),
                          title: Text(device['name'] ?? '未知设备'),
                          subtitle: Text(device['ip'] ?? ''),
                          trailing: ElevatedButton(
                            onPressed: () => _connectToDevice(
                              device['name'] ?? '未知设备',
                              device['ip'] ?? '',
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.deepPurple,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('连接'),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildRemoteControl() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16.0),
          color: Colors.deepPurple,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.tv, color: Colors.white),
                  const SizedBox(width: 8.0),
                  Text(
                    connectedDeviceName ?? '未知设备',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              ElevatedButton(
                onPressed: _disconnect,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                child: const Text('断开连接'),
              ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildDirectionButton(Icons.arrow_upward, 'up'),
                  ],
                ),
                const SizedBox(height: 16.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildDirectionButton(Icons.arrow_back, 'left'),
                    const SizedBox(width: 24.0),
                    _buildDirectionButton(Icons.circle_outlined, 'ok'),
                    const SizedBox(width: 24.0),
                    _buildDirectionButton(Icons.arrow_forward, 'right'),
                  ],
                ),
                const SizedBox(height: 16.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildDirectionButton(Icons.arrow_downward, 'down'),
                  ],
                ),
                const SizedBox(height: 48.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildVolumeButton(Icons.remove, 'volume_down'),
                    const SizedBox(width: 32.0),
                    _buildVolumeButton(Icons.add, 'volume_up'),
                  ],
                ),
                const SizedBox(height: 32.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildFunctionButton(Icons.home, 'home'),
                    const SizedBox(width: 16.0),
                    _buildFunctionButton(Icons.arrow_back, 'back'),
                    const SizedBox(width: 16.0),
                    _buildFunctionButton(Icons.menu, 'menu'),
                  ],
                ),
                const SizedBox(height: 32.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildFunctionButton(Icons.fast_rewind, 'rewind'),
                    const SizedBox(width: 16.0),
                    _buildFunctionButton(Icons.play_arrow, 'play_pause'),
                    const SizedBox(width: 16.0),
                    _buildFunctionButton(Icons.fast_forward, 'forward'),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDirectionButton(IconData icon, String label) {
    return GestureDetector(
      onTapDown: (_) async {
        await _remoteControlService.sendDirectionCommand(label);
        Get.snackbar('命令已发送', label);
      },
      child: Container(
        width: 70.0,
        height: 70.0,
        decoration: BoxDecoration(
          color: Colors.deepPurple.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(
            color: Colors.deepPurple,
            width: 2.0,
          ),
        ),
        child: Icon(
          icon,
          size: 36.0,
          color: Colors.deepPurple,
        ),
      ),
    );
  }

  Widget _buildVolumeButton(IconData icon, String label) {
    return GestureDetector(
      onTapDown: (_) async {
        await _remoteControlService.sendVolumeCommand(label);
        Get.snackbar('命令已发送', label);
      },
      child: Container(
        width: 80.0,
        height: 60.0,
        decoration: BoxDecoration(
          color: Colors.blue.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(
            color: Colors.blue,
            width: 2.0,
          ),
        ),
        child: Icon(
          icon,
          size: 32.0,
          color: Colors.blue,
        ),
      ),
    );
  }

  Widget _buildFunctionButton(IconData icon, String label) {
    return GestureDetector(
      onTapDown: (_) async {
        await _remoteControlService.sendCommand(label);
        Get.snackbar('命令已发送', label);
      },
      child: Container(
        width: 70.0,
        height: 70.0,
        decoration: BoxDecoration(
          color: Colors.orange.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(
            color: Colors.orange,
            width: 2.0,
          ),
        ),
        child: Icon(
          icon,
          size: 32.0,
          color: Colors.orange,
        ),
      ),
    );
  }
}
