/// Kebijakan keamanan yang bisa diubah superadmin (tab "Kebijakan
/// Keamanan"). `sessionIdleTimeoutMinutes` null berarti ikut nilai default
/// server (config `sanctum.idle_timeout`) - lihat
/// AppServiceProvider::enforceTokenIdleTimeout() di backend.
class SecurityPolicyEntity {
  final int minPasswordLength;
  final int maxLoginAttempts;
  final int loginLockoutMinutes;
  final int? sessionIdleTimeoutMinutes;
  final bool require2faForAdmin;
  final DateTime? updatedAt;

  const SecurityPolicyEntity({
    required this.minPasswordLength,
    required this.maxLoginAttempts,
    required this.loginLockoutMinutes,
    this.sessionIdleTimeoutMinutes,
    required this.require2faForAdmin,
    this.updatedAt,
  });

  /// Default bawaan server (SecurityPolicy::current() di backend) - dipakai
  /// sebelum data sungguhan termuat, supaya form tidak kosong total.
  factory SecurityPolicyEntity.defaults() => const SecurityPolicyEntity(
        minPasswordLength: 8,
        maxLoginAttempts: 10,
        loginLockoutMinutes: 15,
        sessionIdleTimeoutMinutes: null,
        require2faForAdmin: false,
      );

  SecurityPolicyEntity copyWith({
    int? minPasswordLength,
    int? maxLoginAttempts,
    int? loginLockoutMinutes,
    int? sessionIdleTimeoutMinutes,
    bool clearSessionIdleTimeoutMinutes = false,
    bool? require2faForAdmin,
  }) {
    return SecurityPolicyEntity(
      minPasswordLength: minPasswordLength ?? this.minPasswordLength,
      maxLoginAttempts: maxLoginAttempts ?? this.maxLoginAttempts,
      loginLockoutMinutes: loginLockoutMinutes ?? this.loginLockoutMinutes,
      sessionIdleTimeoutMinutes: clearSessionIdleTimeoutMinutes
          ? null
          : (sessionIdleTimeoutMinutes ?? this.sessionIdleTimeoutMinutes),
      require2faForAdmin: require2faForAdmin ?? this.require2faForAdmin,
      updatedAt: updatedAt,
    );
  }
}
