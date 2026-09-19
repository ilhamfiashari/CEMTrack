class LoginLogEntity {
  final int id;
  final String? ipAddress;
  final String? location;
  final String? userAgent;
  final String loggedInAtLabel;

  const LoginLogEntity({
    required this.id,
    this.ipAddress,
    this.location,
    this.userAgent,
    required this.loggedInAtLabel,
  });
}

class LoginLogPageEntity {
  final String userName;
  final String userEmail;
  final List<LoginLogEntity> items;
  final int currentPage;
  final int lastPage;
  final int total;

  const LoginLogPageEntity({
    required this.userName,
    required this.userEmail,
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  factory LoginLogPageEntity.empty() => const LoginLogPageEntity(
        userName: '',
        userEmail: '',
        items: [],
        currentPage: 1,
        lastPage: 1,
        total: 0,
      );
}
