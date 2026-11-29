import 'package:permission_handler/permission_handler.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';

class PermissionService {

  /// Minta izin kamera
  static Future<bool> requestCamera() async {
    final status = await Permission.camera.request();
    if (status.isPermanentlyDenied) {
      _showSettingsDialog('Kamera');
      return false;
    }
    return status.isGranted;
  }

  /// Minta izin galeri/foto
  static Future<bool> requestPhotos() async {
    Permission permission;

    // Android 13+ pakai READ_MEDIA_IMAGES
    // Android 12 ke bawah pakai READ_EXTERNAL_STORAGE
    if (GetPlatform.isAndroid) {
      permission = Permission.photos;
    } else {
      permission = Permission.photos;
    }

    final status = await permission.request();
    if (status.isPermanentlyDenied) {
      _showSettingsDialog('Galeri');
      return false;
    }
    return status.isGranted;
  }

  /// Minta izin notifikasi
  static Future<bool> requestNotification() async {
    final status = await Permission.notification.request();
    if (status.isPermanentlyDenied) {
      _showSettingsDialog('Notifikasi');
      return false;
    }
    return status.isGranted;
  }

  /// Minta semua izin sekaligus saat pertama buka app
  static Future<void> requestAllPermissions() async {
    await [
      Permission.camera,
      Permission.photos,
      Permission.notification,
    ].request();
  }

  /// Dialog arahkan ke Settings jika izin ditolak permanen
  static void _showSettingsDialog(String permissionName) {
    Get.dialog(
      AlertDialog(
        title: Text('Izin $permissionName Diperlukan'),
        content: Text(
          'Izin $permissionName ditolak. Buka pengaturan untuk mengaktifkannya.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              openAppSettings(); // buka Settings HP
            },
            child: const Text('Buka Pengaturan'),
          ),
        ],
      ),
    );
  }
}