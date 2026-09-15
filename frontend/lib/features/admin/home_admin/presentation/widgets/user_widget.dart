import 'dart:async';

import 'package:smart_emission_tracker/core/widgets/mini_stat_card.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_event.dart';
import '../../../../../imports.dart';
import '../../domain/models/admin_user_response_model.dart';
import '../bloc/home_admin_bloc.dart';
import '../bloc/home_admin_state.dart';
import 'header/admin_page_header.dart';
import 'users/user_colors.dart';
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
  static const int _pageSize = 5;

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

  /// Nilai identifier dropdown (status/role/urutan) tetap Bahasa Indonesia -
  /// dipakai sebagai state internal & dibandingkan langsung di _applySort -
  /// hanya LABEL yang ditampilkan yang diterjemahkan lewat fungsi ini.
  String _statusLabel(AppLocalizations l10n, String value) => switch (value) {
        'Semua Status' => l10n.adminStatusAll,
        'Aktif' => l10n.adminStatusActive,
        'Nonaktif' => l10n.adminStatusInactive,
        _ => value,
      };

  String _roleLabel(AppLocalizations l10n, String value) => switch (value) {
        'Semua Role' => l10n.adminRoleAll,
        'Admin' => l10n.adminRoleAdmin,
        'User' => l10n.adminRoleUser,
        _ => value,
      };

  String _sortLabel(AppLocalizations l10n, String value) => switch (value) {
        'Tidak Diurutkan' => l10n.adminSortNone,
        'Pengguna Terbaru' => l10n.adminSortNewestUser,
        'Login Terbaru' => l10n.adminSortLatestLogin,
        'Login Terlama' => l10n.adminSortOldestLogin,
        'Jumlah Kendaraan' => l10n.adminSortVehicleCount,
        'Eco Score' => l10n.adminSortEcoScore,
        'Jarak Tempuh' => l10n.adminSortDistance,
        'Jumlah Perjalanan' => l10n.adminSortTripCount,
        _ => value,
      };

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

  Timer? _searchDebounce;

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchQuery.dispose();
    super.dispose();
  }

  /// Dipanggil setiap keystroke di kolom pencarian - hasil langsung
  /// otomatis tampil sambil mengetik (debounce 400ms supaya tidak
  /// mengirim request ke server di SETIAP huruf), tanpa perlu menekan
  /// Enter atau tombol kaca pembesar lagi.
  void _onSearchChanged(String _) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), _submitSearch);
  }

  void _submitSearch() {
    _searchDebounce?.cancel();
    setState(() => _currentPage = 0);
    context.read<HomeAdminBloc>().add(
          HomeAdminEvent.searchUsers(query: _searchQuery.text),
        );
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
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: UserColors.background,
      body: SafeArea(
        child: Padding(
          // Sama persis dengan padding luar Dashboard/Kendaraan/Laporan AI
          // dan sisi User - sebelumnya cuma horizontal 20, beda sendiri.
          padding: const EdgeInsets.fromLTRB(28, 22, 28, 28),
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
                    // --- Header Section ---
                    AdminPageHeader(
                      title: l10n.adminUsersTitle,
                      subtitle: _isSuperAdminViewer
                          ? l10n.adminUsersSubtitleSuperadmin
                          : l10n.adminUsersSubtitle,
                    ),
                    const SizedBox(height: 24),

                    // --- Summary Cards Section --- (di atas pencarian,
                    // pakai MiniStatCard yang sama dengan Dashboard supaya
                    // ukuran/margin/font-nya benar-benar identik. Baris tren
                    // dipakai ulang dari data Dashboard (summaryTrends,
                    // sudah diambil sekali oleh HomeAdminBloc yang sama) -
                    // "User Aktif"/"User Nonaktif" sengaja TANPA tren karena
                    // tidak ada angka pembanding periode sebelumnya yang
                    // benar-benar ada untuk keduanya, supaya tidak
                    // mengarang.
                    Builder(builder: (context) {
                      final trends = state.dashboardData?.summaryTrends;
                      final totalUsers = state.usersData?.data.length ?? 0;
                      final activeCount = state.usersData?.data
                              .where((u) => u.isActive)
                              .length ??
                          0;
                      final inactiveCount = totalUsers - activeCount;
                      // "User Aktif"/"User Nonaktif" tidak punya tren
                      // periode sebelumnya yang benar-benar dihitung, jadi
                      // baris di bawah nilainya diisi persentase dari total
                      // (data asli, bukan karangan) supaya kartunya tetap
                      // setinggi kartu lain di baris yang sama.
                      final activePct =
                          totalUsers > 0 ? activeCount / totalUsers * 100 : 0.0;
                      final inactivePct = totalUsers > 0
                          ? inactiveCount / totalUsers * 100
                          : 0.0;
                      return MiniStatCardGrid(cards: [
                        MiniStatCard(
                          icon: Icons.person,
                          iconColor: UserColors.bluePrimary,
                          label: l10n.adminTotalUsers,
                          value: '$totalUsers',
                          trendChangeValue: trends?['total_user']?.change,
                          trendFormatChange: (c) =>
                              '${c > 0 ? '+' : ''}${c.toInt()}',
                          // trend.label mentah dari API Bahasa Indonesia
                          // tetap, tidak ikut locale - pakai terjemahan
                          // lokal langsung (lihat summary_widget.dart).
                          trendLabel: l10n.adminTrendThisWeek,
                        ),
                        MiniStatCard(
                          icon: Icons.check_circle_outline,
                          iconColor: UserColors.activeGreen,
                          label: l10n.adminActiveUsers,
                          value: '$activeCount',
                          trendChangeValue: activePct,
                          trendFormatChange: (c) => '${c.toStringAsFixed(0)}%',
                          trendLabel: l10n.adminPctOfTotalUsers,
                        ),
                        MiniStatCard(
                          icon: Icons.do_not_disturb_alt,
                          iconColor: UserColors.inactiveRed,
                          label: l10n.adminInactiveUsers,
                          value: '$inactiveCount',
                          trendChangeValue: inactivePct,
                          trendFormatChange: (c) => '${c.toStringAsFixed(0)}%',
                          trendLabel: l10n.adminPctOfTotalUsers,
                        ),
                        MiniStatCard(
                          icon: Icons.alt_route_rounded,
                          iconColor: UserColors.n2oPurple,
                          label: l10n.overviewTripsLabel,
                          value:
                              '${(state.usersData?.data ?? []).fold<int>(0, (sum, u) => sum + u.stats.tripCount)}',
                          unit: l10n.overviewTripsUnit,
                          trendChangeValue: trends?['total_trips']?.change,
                          trendFormatChange: (c) =>
                              '${c > 0 ? '+' : c < 0 ? '-' : ''}${c.abs().toInt()}',
                          trendLabel: l10n.adminTrendThisWeek,
                        ),
                      ]);
                    }),
                    const SizedBox(height: 24),

                    // --- Search & Filter Section ---
                    // Satu ikon kaca pembesar saja (sebelumnya dobel: satu
                    // dekoratif di dalam field, satu lagi tombol persegi
                    // terpisah di sampingnya) - sekarang ikonnya SEKALIGUS
                    // jadi tombolnya sendiri (bisa ditekan), field juga bisa
                    // langsung dicari dengan Enter.
                    Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: UserColors.cardBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Row(
                        children: [
                          InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: _submitSearch,
                            child: const Icon(Icons.search,
                                color: UserColors.bluePrimary),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: _searchQuery,
                              onChanged: _onSearchChanged,
                              onSubmitted: (_) => _submitSearch(),
                              decoration: InputDecoration(
                                hintText: l10n.adminUsersSearchHint,
                                hintStyle: TextStyle(
                                    color: UserColors.textSecondary,
                                    fontSize: 14),
                                border: InputBorder.none,
                                isDense: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          Text(
                            l10n.adminFilterStatusLabel,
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
                                    child: Text(_statusLabel(l10n, value),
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
                              l10n.adminFilterRoleLabel,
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
                                      child: Text(_roleLabel(l10n, value),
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
                            l10n.adminFilterSortLabel,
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
                                    child: Text(_sortLabel(l10n, value),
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
                            _buildPager(
                                context: context,
                                currentPage: page,
                                totalPages: totalPages),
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
  Widget _buildPager({
    required BuildContext context,
    required int currentPage,
    required int totalPages,
  }) {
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
            AppLocalizations.of(context)!
                .adminPageOf(currentPage + 1, totalPages),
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
