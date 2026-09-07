import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_event.dart';
import '../../../../../imports.dart';
import '../../domain/models/admin_user_response_model.dart';
import '../bloc/home_admin_bloc.dart';
import '../bloc/home_admin_state.dart';
import 'users/user_colors.dart';
import 'users/user_summary_card_widget.dart';
import 'users/user_list_item_widget.dart';

class UsersWidget extends StatefulWidget {
  const UsersWidget({super.key});

  @override
  State<UsersWidget> createState() => _UsersWidgetState();
}

class _UsersWidgetState extends State<UsersWidget> {
  final _searchQuery = TextEditingController();

  String selectedFilter = 'Semua Status';
  String selectedRoleFilter = 'Semua Role';
  String selectedSort = 'Tidak Diurutkan';

  /// Halaman aktif (dimulai dari 0) untuk pagination daftar user di bawah
  /// kartu ringkasan - direset ke 0 setiap kali filter/pencarian/urutan
  /// berubah, supaya tidak "terdampar" di halaman yang jadi kosong.
  int _currentPage = 0;
  static const int _pageSize = 10;

  /// Role akun yang sedang login, dibaca dari secure storage supaya tetap
  /// benar walau sesi dipulihkan lewat splash (bukan login baru).
  String? _viewerRole;

  bool get _isSuperAdminViewer => _viewerRole == 'superadmin';

  static const List<String> _sortOptions = [
    'Tidak Diurutkan',
    'Pengguna Terbaru',
    'Login Terbaru',
    'Login Terlama',
    'CO₂',
    'CH₄',
    'N₂O',
    'Jumlah Kendaraan',
    'Eco Score',
    'Jarak Tempuh',
    'Jumlah Perjalanan',
  ];

  @override
  void initState() {
    context.read<HomeAdminBloc>().add(
          const HomeAdminEvent.getUsers(),
        );
    _loadViewerRole();
    super.initState();
  }

  Future<void> _loadViewerRole() async {
    final role = await CommonUtils.readFromSecureStorage(
      key: CommonConstants.role,
    );
    if (mounted) {
      setState(() => _viewerRole = role);
    }
  }

  /// Mengurutkan daftar user di sisi klien berdasarkan metrik yang sudah
  /// tersedia di setiap [UserData.stats] (atau created_at/last_login_at),
  /// tanpa perlu request ulang ke server - datanya sudah lengkap sekali
  /// ambil dari getUsers()/searchUsers().
  List<UserData> _applySort(List<UserData> users) {
    switch (selectedSort) {
      case 'Tidak Diurutkan':
        return users;

      case 'Pengguna Terbaru':
        // Akun tanpa created_at (seharusnya tidak terjadi di data nyata)
        // ditaruh paling belakang, bukan ikut disamakan sebagai "0" yang
        // salah kaprah dianggap paling baru.
        return [...users]..sort((a, b) {
            if (a.createdAt == null && b.createdAt == null) return 0;
            if (a.createdAt == null) return 1;
            if (b.createdAt == null) return -1;
            return b.createdAt!.compareTo(a.createdAt!);
          });

      case 'Login Terbaru':
        // Belum pernah login (last_login_at null) ditaruh PALING BELAKANG -
        // tidak relevan ditampilkan sebagai "baru login".
        return [...users]..sort((a, b) {
            if (a.lastLoginAt == null && b.lastLoginAt == null) return 0;
            if (a.lastLoginAt == null) return 1;
            if (b.lastLoginAt == null) return -1;
            return b.lastLoginAt!.compareTo(a.lastLoginAt!);
          });

      case 'Login Terlama':
        // Kebalikan dari "Login Terbaru": yang PALING LAMA tidak aktif
        // duluan. Belum pernah login sama sekali ditaruh PALING DEPAN -
        // itu kasus paling "basi" dari semuanya, lebih layak diperhatikan
        // admin dibanding user yang masih login kemarin.
        return [...users]..sort((a, b) {
            if (a.lastLoginAt == null && b.lastLoginAt == null) return 0;
            if (a.lastLoginAt == null) return -1;
            if (b.lastLoginAt == null) return 1;
            return a.lastLoginAt!.compareTo(b.lastLoginAt!);
          });

      default:
        double sortKey(UserData u) {
          switch (selectedSort) {
            case 'CO₂':
              return u.stats.co2Kg;
            case 'CH₄':
              return u.stats.ch4Kg;
            case 'N₂O':
              return u.stats.n2oKg;
            case 'Jumlah Kendaraan':
              return u.stats.vehicleCount.toDouble();
            case 'Eco Score':
              return u.stats.ecoScorePct;
            case 'Jarak Tempuh':
              return u.stats.distanceKm;
            case 'Jumlah Perjalanan':
              return u.stats.tripCount.toDouble();
            default:
              return 0;
          }
        }

        return [...users]..sort((a, b) => sortKey(b).compareTo(sortKey(a)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UserColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: BlocConsumer<HomeAdminBloc, HomeAdminState>(
            listener: (context, state) {},
            builder: (context, state) {
              final filteredUsers = _applySort(
                (state.usersData?.data ?? [])
                    .where((user) => switch (selectedFilter) {
                          'Aktif' => user.isActive,
                          'Nonaktif' => !user.isActive,
                          _ => true,
                        })
                    .where((user) => switch (selectedRoleFilter) {
                          'Admin' => user.role == 'admin',
                          'User' => user.role == 'user',
                          _ => true,
                        })
                    .toList(),
              );

              return Skeletonizer(
                enabled: state.isLoadingUser,
                child: ListView(
                  children: [
                    const SizedBox(height: 24),
                    // --- Header Section ---
                    Text(
                      'Manajemen User',
                      style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: UserColors.textPrimary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _isSuperAdminViewer
                          ? 'Kelola semua akun admin & user aplikasi'
                          : 'Kelola semua pengguna aplikasi',
                      style: TextStyle(
                          fontSize: 14, color: UserColors.textSecondary),
                    ),
                    const SizedBox(height: 24),

                    // --- Search & Filter Section ---
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 48,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: UserColors.cardBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.search,
                                    color: UserColors.textSecondary),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextField(
                                    controller: _searchQuery,
                                    decoration: InputDecoration(
                                      hintText: 'Cari user...',
                                      hintStyle: TextStyle(
                                          color: UserColors.textSecondary,
                                          fontSize: 14),
                                      border: InputBorder.none,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        InkWell(
                          onTap: () {
                            setState(() => _currentPage = 0);
                            context.read<HomeAdminBloc>().add(
                                  HomeAdminEvent.searchUsers(
                                    query: _searchQuery.text,
                                  ),
                                );
                          },
                          child: Container(
                            height: 48,
                            width: 48,
                            decoration: BoxDecoration(
                              color: UserColors.cardBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: const Center(
                              child: Icon(Icons.search,
                                  color: UserColors.bluePrimary),
                            ),
                          ),
                        )
                      ],
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          Text(
                            'Status ',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: UserColors.textPrimary),
                          ),
                          Container(
                            height: 48,
                            margin: const EdgeInsets.only(left: 16),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: UserColors.cardBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: selectedFilter,
                                isExpanded: false,
                                icon: Icon(Icons.keyboard_arrow_down,
                                    color: UserColors.textSecondary),
                                items: ['Semua Status', 'Aktif', 'Nonaktif']
                                    .map((String value) {
                                  return DropdownMenuItem<String>(
                                    value: value,
                                    child: Text(value,
                                        style: TextStyle(
                                            fontSize: 13,
                                            color: UserColors.textPrimary)),
                                  );
                                }).toList(),
                                onChanged: (newValue) {
                                  if (newValue != null) {
                                    setState(() {
                                      selectedFilter = newValue;
                                      _currentPage = 0;
                                    });
                                  }
                                },
                              ),
                            ),
                          ),
                          if (_isSuperAdminViewer) ...[
                            const SizedBox(width: 16),
                            Text(
                              'Role ',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: UserColors.textPrimary),
                            ),
                            Container(
                              height: 48,
                              margin: const EdgeInsets.only(left: 16),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                color: UserColors.cardBg,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: selectedRoleFilter,
                                  isExpanded: false,
                                  icon: Icon(Icons.keyboard_arrow_down,
                                      color: UserColors.textSecondary),
                                  items: ['Semua Role', 'Admin', 'User']
                                      .map((String value) {
                                    return DropdownMenuItem<String>(
                                      value: value,
                                      child: Text(value,
                                          style: TextStyle(
                                              fontSize: 13,
                                              color: UserColors.textPrimary)),
                                    );
                                  }).toList(),
                                  onChanged: (newValue) {
                                    if (newValue != null) {
                                      setState(() {
                                        selectedRoleFilter = newValue;
                                        _currentPage = 0;
                                      });
                                    }
                                  },
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(width: 16),
                          Text(
                            'Urutkan ',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: UserColors.textPrimary),
                          ),
                          Container(
                            height: 48,
                            margin: const EdgeInsets.only(left: 16),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: UserColors.cardBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: selectedSort,
                                isExpanded: false,
                                icon: Icon(Icons.keyboard_arrow_down,
                                    color: UserColors.textSecondary),
                                items: _sortOptions.map((String value) {
                                  return DropdownMenuItem<String>(
                                    value: value,
                                    child: Text(value,
                                        style: TextStyle(
                                            fontSize: 13,
                                            color: UserColors.textPrimary)),
                                  );
                                }).toList(),
                                onChanged: (newValue) {
                                  if (newValue != null) {
                                    setState(() {
                                      selectedSort = newValue;
                                      _currentPage = 0;
                                    });
                                  }
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // --- Summary Cards Section ---
                    Row(
                      children: [
                        Expanded(
                          child: UserSummaryCardWidget(
                            value:
                                (state.usersData?.data.length ?? 2).toString(),
                            title: 'Total User',
                            mainColor: UserColors.bluePrimary,
                            icon: Icons.person,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: UserSummaryCardWidget(
                            value: (state.usersData?.data
                                        .where(
                                          (element) => element.isActive,
                                        )
                                        .length ??
                                    2)
                                .toString(),
                            title: 'User Aktif',
                            mainColor: UserColors.activeGreen,
                            icon: Icons.check_circle_outline,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: UserSummaryCardWidget(
                            value: (state.usersData?.data
                                        .where(
                                          (element) => !element.isActive,
                                        )
                                        .length ??
                                    2)
                                .toString(),
                            title: 'User Nonaktif',
                            mainColor: UserColors.inactiveRed,
                            icon: Icons.do_not_disturb_alt,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Builder(builder: (context) {
                      // totalPages minimal 1 supaya "Halaman 1 dari 1" tetap
                      // masuk akal saat filteredUsers kosong, alih-alih
                      // "Halaman 1 dari 0".
                      final totalPages = filteredUsers.isEmpty
                          ? 1
                          : (filteredUsers.length / _pageSize).ceil();
                      // Filter/pencarian baru bisa mengecilkan totalPages di
                      // bawah _currentPage yang sudah kepencet sebelumnya
                      // (mis. dari halaman 3 lalu difilter jadi cuma 1
                      // halaman) - clamp SETIAP build, bukan cuma di
                      // titik-titik perubahan filter yang sudah ditangani,
                      // supaya tidak pernah nampilkan halaman kosong.
                      final page = _currentPage.clamp(0, totalPages - 1);
                      final pagedUsers = filteredUsers
                          .skip(page * _pageSize)
                          .take(_pageSize)
                          .toList();

                      return Column(
                        children: [
                          ListView.builder(
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            itemCount: pagedUsers.length,
                            itemBuilder: (context, index) {
                              return UserListItemWidget(
                                user: pagedUsers[index],
                                isSuperAdminViewer: _isSuperAdminViewer,
                                onStatusChanged: () {
                                  _searchQuery.clear();
                                },
                              );
                            },
                          ),
                          if (filteredUsers.length > _pageSize) ...[
                            const SizedBox(height: 16),
                            _buildPager(currentPage: page, totalPages: totalPages),
                          ],
                        ],
                      );
                    }),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// Kendali halaman sederhana (prev/next + "Halaman X dari Y") - dipasang
  /// di bawah daftar user hanya kalau jumlahnya melebihi [_pageSize], supaya
  /// tidak ada satu pun pun yang perlu scroll panjang untuk mencari user.
  Widget _buildPager({required int currentPage, required int totalPages}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            onPressed: currentPage > 0
                ? () => setState(() => _currentPage = currentPage - 1)
                : null,
            icon: const Icon(Icons.chevron_left),
            color: UserColors.textPrimary,
            disabledColor: UserColors.textSecondary.withAlpha(80),
          ),
          const SizedBox(width: 8),
          Text(
            'Halaman ${currentPage + 1} dari $totalPages',
            style: TextStyle(fontSize: 13, color: UserColors.textPrimary),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: currentPage < totalPages - 1
                ? () => setState(() => _currentPage = currentPage + 1)
                : null,
            icon: const Icon(Icons.chevron_right),
            color: UserColors.textPrimary,
            disabledColor: UserColors.textSecondary.withAlpha(80),
          ),
        ],
      ),
    );
  }
}
