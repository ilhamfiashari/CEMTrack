/// Metadata masa berlaku OTP yang berasal dari server.
///
/// [serverTime] dikirim bersama [expiresAt] agar aplikasi dapat memulai
/// countdown dari selisih waktu server, bukan dari jam perangkat pengguna.
class OtpRequestResult {
  const OtpRequestResult({
    required this.expiresAt,
    required this.serverTime,
    required this.remainingRequests,
    required this.requestLimit,
  });

  final DateTime expiresAt;
  final DateTime serverTime;
  final int remainingRequests;
  final int requestLimit;

  factory OtpRequestResult.fromJson(Map<String, dynamic> json) {
    final serverTime =
        DateTime.tryParse(json['server_time']?.toString() ?? '')?.toLocal() ??
            DateTime.now();
    final expiresAt =
        DateTime.tryParse(json['otp_expires_at']?.toString() ?? '')
                ?.toLocal() ??
            serverTime.add(const Duration(minutes: 15));

    return OtpRequestResult(
      expiresAt: expiresAt,
      serverTime: serverTime,
      remainingRequests: (json['remaining_requests'] as num?)?.toInt() ?? 0,
      requestLimit: (json['request_limit'] as num?)?.toInt() ?? 3,
    );
  }
}
