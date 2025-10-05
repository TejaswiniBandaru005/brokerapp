import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:crypto/crypto.dart';

/// Cloudflare R2 Storage Service
/// Uses the Cloudflare API for direct file uploads
class CloudflareR2StorageService {
  // Cloudflare R2 Configuration
  static const String _accountId = '2deb95d53af02ed08d53ec7f8d0bdd29';
  static const String _apiToken = 'uAf_2FA47n456EhLvxdR5zMrOx7ya5YsDl1aSpxB';
  static const String _bucketName = 'brokerapp-r2-token';

  /// Upload a file to Cloudflare R2
  static Future<String?> uploadFile({
    required File file,
    required String fileName,
    String? folder,
  }) async {
    try {
      final fileBytes = await file.readAsBytes();
      final key = folder != null ? '$folder/$fileName' : fileName;
      
      final response = await http.put(
        Uri.parse('https://api.cloudflare.com/client/v4/accounts/$_accountId/r2/buckets/$_bucketName/objects/$key'),
        headers: {
          'Authorization': 'Bearer $_apiToken',
          'Content-Type': 'application/octet-stream',
        },
        body: fileBytes,
      );

      if (response.statusCode == 200) {
        // Return the public URL
        return 'https://$_bucketName.$_accountId.r2.cloudflarestorage.com/$key';
      } else {
        print('Upload failed: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      print('Error uploading file: $e');
      return null;
    }
  }

  /// Upload image with automatic resizing
  static Future<String?> uploadImage({
    required File imageFile,
    required String fileName,
    String? folder,
    int? maxWidth,
    int? maxHeight,
    int quality = 85,
  }) async {
    try {
      // You can add image processing here if needed
      // For now, we'll upload the original image
      return await uploadFile(
        file: imageFile,
        fileName: fileName,
        folder: folder ?? 'images',
      );
    } catch (e) {
      print('Error uploading image: $e');
      return null;
    }
  }

  /// Delete a file from Cloudflare R2
  static Future<bool> deleteFile(String fileUrl) async {
    try {
      // Extract key from URL
      final uri = Uri.parse(fileUrl);
      final key = uri.path.substring(1); // Remove leading slash
      
      final response = await http.delete(
        Uri.parse('https://api.cloudflare.com/client/v4/accounts/$_accountId/r2/buckets/$_bucketName/objects/$key'),
        headers: {
          'Authorization': 'Bearer $_apiToken',
        },
      );
      
      return response.statusCode == 200;
    } catch (e) {
      print('Error deleting file: $e');
      return false;
    }
  }
}
