import 'dart:io';
import 'dart:convert';
import 'package:canteen/utils/logging/logger.dart';
import 'package:http/http.dart' as http;

class CloudinaryService {
  static const String _cloudName = 'dprtzspq6';
  static const String _uploadPreset = 'canteen_profile';
  static const String _baseUrl = 'https://api.cloudinary.com/v1_1/$_cloudName/image/upload';

  /// Upload foto profil user (pembeli/penjual)
  static Future<String?> uploadProfileImage(
      File imageFile, {
        required String userId,
        required String username,
        required String userType,
      }) async {
    return _upload(
      imageFile,
      folder: 'profile_images/$userType',
      publicId: '${userType}_${username}_$userId',
      context: 'role=$userType|username=$username|user_id=$userId',
    );
  }

  /// Upload foto menu penjual
  static Future<String?> uploadMenuImage(
      File imageFile, {
        required String menuId,
        required String penjualId,
      }) async {
    return _upload(
      imageFile,
      folder: 'menu_images',
      publicId: 'menu_${penjualId}_$menuId',
    );
  }

  static Future<String?> _upload(
      File imageFile, {
        required String folder,
        required String publicId,
        String? context,
      }) async {
    try {
      final request = http.MultipartRequest('POST', Uri.parse(_baseUrl))
        ..fields['upload_preset'] = _uploadPreset
        ..fields['folder'] = folder
        ..fields['public_id'] = publicId
        ..files.add(await http.MultipartFile.fromPath('file', imageFile.path));

      if (context != null) request.fields['context'] = context;

      final response = await request.send();
      final body = await response.stream.bytesToString();
      final json = jsonDecode(body);

      if (response.statusCode == 200) return json['secure_url'] as String;

      LoggerHelper.error(
        'Cloudinary upload failed (${response.statusCode})',
        json['error']?['message'],
      );
      return null;
    } catch (e) {
      LoggerHelper.error('Cloudinary upload exception', e);
      return null;
    }
  }
}
