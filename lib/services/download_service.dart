import 'dart:typed_data';

class DownloadService {
  static Future<bool> saveImageToDownloads(Uint8List bytes, String fileName) async {
    throw UnsupportedError('DownloadService is no longer used. Use getTemporaryDirectory and Share.shareXFiles instead.');
  }
}
