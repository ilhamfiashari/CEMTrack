import 'dart:io' show Platform;

/// Uses `dart:io` [Platform] so desktop widget/golden tests keep exercising
/// the desktop animation pipeline.
bool get mobileDevice => Platform.isAndroid || Platform.isIOS;

/// Installed apps move too. Reduced motion is read from MediaQuery, and the
/// frame budget stops the scene on a phone that cannot keep up.
bool get preferStaticScene => false;

/// The Android and iOS apps start with sprites only: no GPU programs over the
/// whole screen, so forms and page changes stay instant.
bool get preferLightweightScene => mobileDevice;
