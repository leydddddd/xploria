# Xploria - Visual Programming Editor

A Flutter mobile application that provides a visual programming interface using Blockly/Scratch-style blocks, with the ability to convert blocks to Python code and upload to a remote server.

## Features

- **Visual Programming Editor**: Create programs using drag-and-drop blocks
- **Python Code Generation**: Automatically convert blocks to Python code
- **Remote Upload**: Upload generated Python files to a remote server via REST API
- **Cross-Platform**: Works on both Android and iOS devices
- **WebView Integration**: Embedded web-based editor for seamless experience

## Architecture

The application follows this pipeline:

```
Visual Programming (Blockly) → Code Conversion (Blocks to Python) → Python Files → Upload to Server
```

### Components

1. **Flutter App**: The mobile application framework
2. **WebView**: Embeds the visual programming editor
3. **JavaScript Bridge**: Communication between Flutter and the web editor
4. **Upload Service**: Handles HTTP requests to upload Python files

## Project Structure

```
xplorias/
├── lib/
│   ├── main.dart                 # App entry point
│   ├── config.dart               # App configuration
│   ├── pxt_editor_screen.dart    # WebView editor screen
│   └── upload_service.dart       # Upload functionality
├── android/                      # Android platform configuration
├── ios/                          # iOS platform configuration
└── pubspec.yaml                  # Flutter dependencies
```

## Setup Instructions

### Prerequisites

- Flutter SDK (3.10.4 or higher)
- Dart SDK (3.10.4 or higher)
- Android Studio (for Android development)
- Xcode (for iOS development, macOS only)
- Node.js 18+ and npm 8+ (for building PXT webapp)

### Installation

1. **Clone the repository**:

   ```bash
   cd XPLORIA/xplorias
   ```

2. **Install Flutter dependencies**:

   ```bash
   flutter pub get
   ```

3. **Configure API endpoint or local simulation folder**:
   Edit `lib/config.dart` and update `apiBaseUrl` with your server URL, or use a local folder path for VirtualBox-based Raspberry OS simulation.

   For remote upload:

   ```dart
   static const String apiBaseUrl = 'https://your-api-server.com/upload';
   ```

   For local simulation using a shared folder mounted into VirtualBox:

   ```dart
   static const String apiBaseUrl = 'file:///C:/Users/Shared/RaspberryUploads';
   ```

   Alternatively, leave `apiBaseUrl` unchanged and set `raspberryOsSharedDirectory` to a local path:

   ```dart
   static const String raspberryOsSharedDirectory = 'C:/Users/Shared/RaspberryUploads';
   ```

4. **Run the app**:

   ```bash
   # For Android
   flutter run

   # For iOS (macOS only)
   flutter run -d ios

   # For web
   flutter run -d chrome
   ```

## Building the PXT Web Application

The PXT (Microsoft MakeCode) web application needs to be built and embedded into the Flutter app.

### Building from Source

1. **Navigate to the PXT directory**:

   ```bash
   cd ../PXT
   ```

2. **Install Node.js dependencies**:

   ```bash
   npm install
   ```

3. **Build the web application**:

   ```bash
   npm run build
   ```

4. **Copy built files to Flutter assets**:
   After building, copy the built web files to the Flutter project's assets directory.

### Using the Current Implementation

The current implementation uses a simplified Blockly editor loaded from a CDN. To use the full PXT editor:

1. Build the PXT webapp as described above
2. Update `lib/pxt_editor_screen.dart` to load the built HTML file instead of the placeholder
3. Place the built files in the Flutter assets directory and update `pubspec.yaml`

## Configuration

### API Endpoint

Configure your upload server endpoint in `lib/config.dart`:

```dart
static const String apiBaseUrl = 'https://api.example.com/upload';
```

### API Request Format

The app sends POST requests with the following JSON body:

```json
{
  "code": "# Your Python code here",
  "language": "python",
  "filename": "program_1234567890.py",
  "timestamp": "2024-01-01T00:00:00.000Z",
  "metadata": {}
}
```

### Expected API Response

The server should respond with a JSON object:

```json
{
  "message": "Upload successful",
  "id": "file_id_12345"
}
```

## Platform-Specific Configuration

### Android

- **Internet Permission**: Already configured in `android/app/src/main/AndroidManifest.xml`
- **Min SDK**: Android 5.0 (API 21) or higher
- **Target SDK**: Android 14 (API 34)

### iOS

- **Network Security**: Configured in `ios/Runner/Info.plist` to allow arbitrary loads
- **Min iOS**: iOS 12.0 or higher
- **Xcode**: 14.0 or higher required

## Development

### Running Tests

```bash
flutter test
```

### Building for Release

**Android APK**:

```bash
flutter build apk --release
```

**Android App Bundle**:

```bash
flutter build appbundle --release
```

**iOS**:

```bash
flutter build ios --release
```

## Troubleshooting

### WebView Not Loading

- Ensure internet permission is granted (Android)
- Check that `NSAppTransportSecurity` is configured (iOS)
- Verify the HTML content is correctly loaded

### Upload Failing

- Check the API endpoint URL in `lib/config.dart`
- Ensure the server is accessible from the device
- Verify the server accepts POST requests with JSON content

### Code Generation Not Working

- Ensure JavaScript is enabled in WebView
- Check browser console for errors (enable WebView debugging)
- Verify Blockly library is loaded correctly

## Dependencies

- `webview_flutter`: ^4.10.0 - WebView widget
- `webview_flutter_android`: ^3.16.8 - Android WebView implementation
- `webview_flutter_wkwebview`: ^3.15.0 - iOS WebView implementation
- `http`: ^1.2.2 - HTTP client for uploads
- `path_provider`: ^2.1.4 - File system access
- `file_picker`: ^8.1.2 - File selection

## Future Enhancements

- [ ] Offline mode support
- [ ] Local file save/load
- [ ] Project sharing
- [ ] Multiple language support
- [ ] Custom block definitions
- [ ] Code editor with syntax highlighting
- [ ] Simulation/preview of generated code

## License

This project is licensed under the MIT License.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## Support

For issues and questions, please open an issue on the project repository.
