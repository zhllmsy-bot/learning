import 'dart:async';
import 'dart:io';
import 'package:network_info_plus/network_info_plus.dart';

class DeviceService {
  final NetworkInfo _networkInfo = NetworkInfo();

  Future<String?> getWifiIP() async {
    try {
      return await _networkInfo.getWifiIP();
    } catch (e) {
      print('获取WiFi IP失败: $e');
      return null;
    }
  }

  Future<String?> getWifiName() async {
    try {
      return await _networkInfo.getWifiName();
    } catch (e) {
      print('获取WiFi名称失败: $e');
      return null;
    }
  }

  Future<String?> getWifiBSSID() async {
    try {
      return await _networkInfo.getWifiBSSID();
    } catch (e) {
      print('获取WiFi BSSID失败: $e');
      return null;
    }
  }

  Future<List<String>> scanNetworkDevices({
    Duration timeout = const Duration(seconds: 5),
    Function(String)? onDeviceFound,
  }) async {
    final List<String> devices = [];
    final String? wifiIP = await getWifiIP();

    if (wifiIP == null) {
      print('无法获取WiFi IP地址');
      return devices;
    }

    print('开始扫描网络设备，当前IP: $wifiIP');

    final List<String> ipList = _generateIPRange(wifiIP);
    final completer = Completer<List<String>>();
    int foundCount = 0;

    for (final ip in ipList) {
      _pingDevice(ip).then((isAlive) {
        if (isAlive) {
          devices.add(ip);
          foundCount++;
          onDeviceFound?.call(ip);
          print('发现设备: $ip');
        }
      });

      if (foundCount >= 20) {
        break;
      }
    }

    Timer(timeout, () {
      if (!completer.isCompleted) {
        completer.complete(devices);
      }
    });

    return completer.future;
  }

  List<String> _generateIPRange(String currentIP) {
    final parts = currentIP.split('.');
    if (parts.length != 4) return [];

    final baseIP = '${parts[0]}.${parts[1]}.${parts[2]}';
    final List<String> ipList = [];

    for (int i = 1; i <= 254; i++) {
      ipList.add('$baseIP.$i');
    }

    return ipList;
  }

  Future<bool> _pingDevice(String ip) async {
    try {
      final result = await Process.run('ping', ['-c', '1', '-W', '1', ip]);
      return result.exitCode == 0;
    } catch (e) {
      return false;
    }
  }

  Future<Map<String, String>> getDeviceInfo(String ip) async {
    try {
      final result = await Process.run('arp', ['-n', ip]);
      if (result.exitCode == 0) {
        final output = result.stdout.toString();
        final lines = output.split('\n');
        for (final line in lines) {
          if (line.contains(ip)) {
            final parts = line.split(RegExp(r'\s+'));
            if (parts.length >= 3) {
              return {
                'ip': ip,
                'mac': parts[1],
                'type': parts[2],
              };
            }
          }
        }
      }
    } catch (e) {
      print('获取设备信息失败: $e');
    }
    return {'ip': ip, 'mac': '未知', 'type': '未知'};
  }
}
