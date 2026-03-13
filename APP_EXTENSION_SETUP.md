# App Extension Setup - Share Extension

## Overview
A Share Extension has been successfully configured for the Movie App to handle shared content (images, videos, files) from other iOS apps.

## What Was Implemented

### 1. **iOS ShareExtension Target**
- **Location**: `ios/ShareExtension/`
- **Files Created**:
  - `ShareViewController.swift` - Main Share Extension controller
  - `Info.plist` - Extension configuration
  - `Base.lproj/MainInterface.storyboard` - UI layout
  - `ShareExtension.entitlements` - App groups permissions (already existed)

### 2. **Xcode Project Configuration**
- **Updated**: `ios/Runner.xcodeproj/project.pbxproj`
- **Changes Made**:
  - Added ShareExtension as embedded app extension target
  - Configured build phases and dependencies
  - Set bundle identifier: `com.ronniecutamora.movvieApp.ShareExtension`
  - Configured code signing and entitlements
  - Aligned deployment target (iOS 13.0) with main app

### 3. **Entitlements**
- **Main App**: `ios/Runner/Runner.entitlements`
  - App Groups: `group.com.ronniecutamora.movie_app`

- **Share Extension**: `ios/ShareExtension/ShareExtension.entitlements`
  - App Groups: `group.com.ronniecutamora.movie_app`

### 4. **Dart/Flutter Integration**
- **New Utility**: `lib/utils/app_groups.util.dart`
  - Reads shared files from app groups container
  - Manages shared metadata
  - Provides APIs to access shared content

## How It Works

### Flow:
1. User shares image/video/file from another app
2. iOS shows Share Extension (appears as "Share" in the menu)
3. ShareViewController handles the content and saves to app groups container
4. Files saved with metadata tracking
5. Main Flutter app can read shared content via `AppGroupsUtil`

### Supported Content Types:
- Images (.jpg, .png, etc.)
- Videos (.mp4, .mov, etc.)
- Files (any file type)
- URLs

## Usage in Flutter

```dart
import 'package:movie_app/utils/app_groups.util.dart';

// Get list of shared files
final sharedFiles = await AppGroupsUtil.getSharedFiles();

// Get path to a specific shared file
final filePath = await AppGroupsUtil.getSharedFilePath('filename');

// Clear shared files after processing
await AppGroupsUtil.clearSharedFiles();
```

## Testing

1. Open any app with shareable content (Photos, Files, etc.)
2. Tap Share button
3. Look for "Share" action from your app
4. Tap it to share content
5. Content will be saved to app groups container
6. Your app can then access and process the shared files

## Next Steps

1. **Implement Data Handling** (optional):
   - Create a provider/service to handle shared files when app launches
   - Auto-detect and import shared movies/images

2. **Update Movie Service** (optional):
   - Add method to import shared media files
   - Store in database via MovieRepository

3. **Add UI** (optional):
   - Show notification/UI when shared content is detected
   - Allow user to review and confirm import

4. **Testing**:
   - Build and run on physical device (simulator may have limitations)
   - Test sharing from Photos app, Files app, etc.

## Build & Deploy

```bash
# Build iOS with share extension
flutter build ios --release

# Or for development
flutter run ios
```

## Troubleshooting

### Extension not appearing in share menu:
- Ensure entitlements are correctly set up
- Check deployment target compatibility
- Rebuild and reinstall the app

### Files not being saved:
- Verify app groups container path permissions
- Check ShareExtension entitlements
- Review Debug/Release differences in build settings

### Communication issues between app and extension:
- Both targets must have identical app group IDs
- Both targets must have entitlements configured
- Check file system permissions in Info.plist

## References
- [Flutter App Extensions Guide](https://docs.flutter.dev/platform-integration/ios/app-extensions)
- [iOS App Extensions Documentation](https://developer.apple.com/app-extensions/)
