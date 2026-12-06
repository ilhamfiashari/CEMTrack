import 'dart:io' show Platform;

/// Native mobile devices (Android/iOS) render a crisp static photographic
/// backdrop with zero continuous ticker overhead so route transitions and
/// form interactions stay instant even on older or low-RAM phones.
///
/// Uses `dart:io` [Platform] so desktop widget/golden tests keep exercising
/// the desktop animation pipeline unless a compact viewport or reduced-motion
/// flag is requested.
bool get preferStaticScene => Platform.isAndroid || Platform.isIOS;

bool get preferLightweightScene => preferStaticScene;
