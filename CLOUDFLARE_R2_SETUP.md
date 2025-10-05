# Cloudflare R2 Setup Guide for brokerApp

## 🌟 Why Cloudflare R2?
- **Zero egress fees** - No charges for downloading your data
- **Cost-effective** - Much cheaper than Firebase Storage
- **Global CDN** - Fast delivery worldwide
- **S3-compatible** - Easy integration
- **No vendor lock-in** - Standard S3 API

## 🚀 Step-by-Step Setup

### 1. Create Cloudflare Account
1. Go to [Cloudflare Dashboard](https://dash.cloudflare.com/)
2. Sign up or log in
3. Complete account setup

### 2. Create R2 Bucket
1. In Cloudflare Dashboard, go to **R2 Object Storage**
2. Click **"Create bucket"**
3. **Bucket name**: `brokerapp-storage` (or any name you prefer)
4. **Location**: Choose closest to your users
5. Click **"Create bucket"**

### 3. Get API Credentials
1. Go to **R2 Object Storage** → **Manage R2 API tokens**
2. Click **"Create API token"**
3. **Token name**: `brokerapp-r2-token`
4. **Permissions**: 
   - R2:Object:Read
   - R2:Object:Write
   - R2:Object:Delete
5. **Account ID**: Copy this value
6. Click **"Create API token"**
7. **Copy the token** (you won't see it again!)

### 4. Configure Your App

Update `lib/services/cloudflare_storage_service.dart`:

```dart
class SimpleR2StorageService {
  static const String _accountId = 'YOUR_CLOUDFLARE_ACCOUNT_ID'; // From step 3
  static const String _apiToken = 'YOUR_API_TOKEN'; // From step 3
  static const String _bucketName = 'brokerapp-storage'; // Your bucket name
}
```

### 5. Test the Setup

Run your app and try uploading an image:
```bash
flutter run
```

## 🔧 Configuration Values Needed

You'll need these values from your Cloudflare account:

1. **Account ID**: Found in Cloudflare Dashboard → Right sidebar
2. **API Token**: Created in step 3 above
3. **Bucket Name**: The name you chose in step 2

## 📁 File Structure in R2

Your files will be organized like this:
```
brokerapp-storage/
├── properties/
│   └── broker123/
│       ├── image1.jpg
│       └── image2.jpg
├── profiles/
│   └── broker123/
│       └── avatar.jpg
└── documents/
    └── broker123/
        └── contract.pdf
```

## 💰 Cost Comparison

**Firebase Storage:**
- Storage: $0.026/GB/month
- Downloads: $0.12/GB
- Operations: $0.05 per 10,000 operations

**Cloudflare R2:**
- Storage: $0.015/GB/month (42% cheaper!)
- Downloads: $0 (FREE!)
- Operations: $4.50 per 1M operations

## 🛡️ Security Best Practices

1. **Environment Variables**: Store credentials securely
2. **CORS Settings**: Configure in Cloudflare Dashboard
3. **Access Policies**: Set up proper permissions
4. **Signed URLs**: Use for temporary access

## 🔄 Migration from Firebase Storage

Your app is already configured to use Cloudflare R2! Just:
1. Follow the setup steps above
2. Update the configuration values
3. Test image uploads
4. Enjoy the cost savings!

## 🆘 Troubleshooting

**Upload fails?**
- Check API token permissions
- Verify bucket name
- Ensure account ID is correct

**Images not loading?**
- Check CORS settings in Cloudflare
- Verify file URLs are correct
- Test with a simple file first

## 📞 Support

- [Cloudflare R2 Documentation](https://developers.cloudflare.com/r2/)
- [Cloudflare Community](https://community.cloudflare.com/)
- [R2 API Reference](https://developers.cloudflare.com/r2/api/)
