// Cloudflare R2 Configuration
// Replace these values with your actual Cloudflare credentials

class CloudflareConfig {
  // Get these from your Cloudflare Dashboard
  static const String accountId = 'YOUR_CLOUDFLARE_ACCOUNT_ID';
  static const String apiToken = 'YOUR_API_TOKEN';
  static const String bucketName = 'brokerapp-storage';
  
  // Optional: Custom domain for your R2 bucket
  static const String? customDomain = null; // e.g., 'cdn.yourdomain.com'
  
  // R2 endpoint (usually doesn't need to change)
  static const String endpoint = 'https://api.cloudflare.com/client/v4';
  
  // Default expiration for signed URLs (1 hour)
  static const Duration defaultUrlExpiration = Duration(hours: 1);
}

// Environment-specific configurations
class CloudflareConfigProd extends CloudflareConfig {
  static const String accountId = 'YOUR_PROD_ACCOUNT_ID';
  static const String apiToken = 'YOUR_PROD_API_TOKEN';
  static const String bucketName = 'brokerapp-storage-prod';
}

class CloudflareConfigDev extends CloudflareConfig {
  static const String accountId = 'YOUR_DEV_ACCOUNT_ID';
  static const String apiToken = 'YOUR_DEV_API_TOKEN';
  static const String bucketName = 'brokerapp-storage-dev';
}

// Usage example:
// import 'package:flutter/foundation.dart';
// 
// class CloudflareStorageService {
//   static CloudflareConfig get config => kDebugMode 
//     ? CloudflareConfigDev() 
//     : CloudflareConfigProd();
// }


