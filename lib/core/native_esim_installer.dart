import 'package:flutter/services.dart';

class NativeEsimInstaller {
  static const _channel = MethodChannel('com.zoodesimnew/esim');

  static Future<bool> canInstallDirectly() async {
    try {
      return await _channel.invokeMethod<bool>('canInstallDirectly') == true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> install(String activationCode) async {
    await _channel.invokeMethod<void>('install', {
      'activationCode': activationCode,
    });
  }
}
