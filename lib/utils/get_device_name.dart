import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';

Future<String> getDeviceName() async {
  DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();

  try {
    if (Platform.isAndroid) {
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      // Contoh: "Samsung SM-G991B" atau "Xiaomi Redmi Note 10"
      return '${androidInfo.manufacturer} ${androidInfo.model}';
    } else if (Platform.isIOS) {
      IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
      // Contoh: "iPhone 13 Pro"
      return iosInfo.name;
    }
  } catch (e) {
    return "Unknown Device";
  }

  return "Unknown Device";
}
