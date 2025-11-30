import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  static Future<bool> requestStorage() async {
    final status = await Permission.manageExternalStorage.request();
    return status.isGranted;
  }
}
