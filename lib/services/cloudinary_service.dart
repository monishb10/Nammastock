import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class CloudinaryService {
  CloudinaryService({http.Client? client}) : _client = client ?? http.Client();

  static const String _cloudName = 'kzeaxaez';
  static const String _uploadPreset = 'namma_stock';
  static const String _baseUrl = 'https://api.cloudinary.com/v1_1/$_cloudName/image/upload';

  final http.Client _client;

  Future<String> uploadImage({required File file}) async {
    final request = http.MultipartRequest('POST', Uri.parse(_baseUrl))
      ..fields['upload_preset'] = _uploadPreset
      ..files.add(await http.MultipartFile.fromPath('file', file.path));

    final streamedResponse = await _client.send(request);
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final data = response.bodyBytes.isNotEmpty ? response.body : '{}';
      final decoded = data.isEmpty ? <String, dynamic>{} : jsonDecode(data) as Map<String, dynamic>;
      final secureUrl = decoded['secure_url'] as String?;
      if (secureUrl == null || secureUrl.isEmpty) {
        throw CloudinaryUploadException('Cloudinary upload did not return a secure URL.');
      }
      return secureUrl;
    }

    throw CloudinaryUploadException(
      'Cloudinary upload failed with status ${response.statusCode}: ${response.body}',
    );
  }

}

class CloudinaryUploadException implements Exception {
  CloudinaryUploadException(this.message);

  final String message;

  @override
  String toString() => 'CloudinaryUploadException: $message';
}
