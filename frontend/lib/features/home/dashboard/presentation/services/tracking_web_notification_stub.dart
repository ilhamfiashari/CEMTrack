// Implementasi no-op untuk platform selain web (Android/iOS/desktop) -
// platform tersebut punya jalur notifikasinya sendiri lewat
// TrackingForegroundService, jadi fungsi-fungsi ini sengaja tidak
// melakukan apa pun di sana.

Future<void> requestWebNotificationPermission() async {}

void showOrUpdateWebTrackingNotification({
  required double distance,
  required double co2,
  required double ch4,
  required double n2o,
}) {}

void closeWebTrackingNotification() {}
