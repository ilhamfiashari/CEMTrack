import 'dart:async';

import 'package:smart_emission_tracker/core/widgets/mini_stat_card.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_event.dart';
import '../../../../../imports.dart';
import '../../domain/models/admin_user_response_model.dart';
import '../bloc/home_admin_bloc.dart';
import '../bloc/home_admin_state.dart';
import 'header/admin_page_header.dart';
import 'users/admin_list_panel.dart';
import 'users/recent_user_activity_panel.dart';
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
    context.read<HomeAdminBloc>().add(const HomeAdminEvent.getUsers());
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
      backgroundColor: AppPalette.of(context).ground,
      body: SafeArea(
        child: Padding(
          // Sama persis dengan padding luar Dashboard/Kendaraan/Laporan AI
          // dan sisi User - sebelumnya cuma horizontal 20, beda sendiri.
          padding: EdgeInsets.zero,
          child: BlocConsumer<HomeAdminBloc, HomeAdminState>(
            listener: (context, state) {},
            builder: (context, state) {
              final filteredUsers = _applySort(
                (state.usersData?.data ?? [])
                    .where(
                      (user) => switch (selectedFilter) {
                        'Aktif' => user.isActive,
                        'Nonaktif' => !user.isActive,
                        _ => true,
                      },
                    )
                    .where(
                      (user) => switch (selectedRoleFilter) {
                        'Admin' => user.role == 'admin',
                        'User' => user.role == 'user',
                        _ => true,
                      },
                    )
                    .toList(),
              );

              return ListView(
                padding: AppPanel.pagePadding(context),
                children: [
                  // --- Header Section ---
                  AdminPageHeader(
                    showPeriod: true,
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
                  Builder(
                    builder: (context) {
                      final trends = state.dashboardData?.summaryTrends;
                      final totalUsers = state.usersData?.data.length ?? 0;
                      final activeCount =
                          state.usersData?.data
                              .where((u) => u.isActive)
                              .length ??
                          0;
                      final inactiveCount = totalUsers - activeCount;
                      // "User Aktif"/"User Nonaktif" tidak punya tren
                      // periode sebelumnya yang benar-benar dihitung, jadi
                      // baris di bawah nilainya diisi persentase dari total
                      // (data asli, bukan karangan) supaya kartunya tetap
                      // setinggi kartu lain di baris yang sama.
                      final activePct = totalUsers > 0
                          ? activeCount / totalUsers * 100
                          : 0.0;
                      final inactivePct = totalUsers > 0
                          ? inactiveCount / totalUsers * 100
                          : 0.0;
                      return MiniStatCardGrid(
                        cards: [
                          MiniStatCard(
                            icon: AppDuotone.usersThree,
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
                            icon: AppDuotone.userCheck,
                            label: l10n.adminActiveUsers,
                            value: '$activeCount',
                            subtitle:
                                '${activePct.toStringAsFixed(0)}% ${l10n.adminPctOfTotalUsers}',
                          ),
                          MiniStatCard(
                            icon: AppDuotone.userMinus,
                            label: l10n.adminInactiveUsers,
                            value: '$inactiveCount',
                            subtitle:
                                '${inactivePct.toStringAsFixed(0)}% ${l10n.adminPctOfTotalUsers}',
                          ),
                          MiniStatCard(
                            icon: AppDuotone.path,
                            label: l10n.overviewTripsLabel,
                            value:
                                '${(state.usersData?.data ?? []).fold<int>(0, (sum, u) => sum + u.stats.tripCount)}',
                            unit: l10n.overviewTripsUnit,
                            trendChangeValue: trends?['total_trips']?.change,
                            trendFormatChange: (c) =>
                                '${c > 0
                                    ? '+'
                                    : c < 0
                                    ? '-'
                                    : ''}${c.abs().toInt()}',
                            trendLabel: l10n.adminTrendThisWeek,
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  _buildSearchAndTable(l10n, filteredUsers, state),
                  const SizedBox(height: 16),
                  const RecentUserActivityPanel(),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSearchAndTable(
    AppLocalizations l10n,
    List<UserData> filteredUsers,
    HomeAdminState state,
  ) {
    // Filter baru bisa mengecilkan jumlah halaman di bawah halaman yang
    // sedang dibuka, jadi dibatasi di setiap build.
    final totalPages = (filteredUsers.length / _pageSize).ceil().clamp(
      1,
      1 << 30,
    );
    final page = _currentPage.clamp(0, totalPages - 1);
    final users = filteredUsers.skip(page * _pageSize).take(_pageSize).toList();

    void refilter(VoidCallback change) => setState(() {
      change();
      _currentPage = 0;
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdminListToolbar(
          controller: _searchQuery,
          hint: l10n.adminUsersSearchHint,
          onChanged: _onSearchChanged,
          onSubmit: _submitSearch,
          filters: [
            AppSelect<String>(
              options: {
                for (final v in const ['Semua Status', 'Aktif', 'Nonaktif'])
                  v: _statusLabel(l10n, v),
              },
              selected: selectedFilter,
              onChanged: (v) => refilter(() => selectedFilter = v),
            ),
            if (_isSuperAdminViewer)
              AppSelect<String>(
                options: {
                  for (final v in const ['Semua Role', 'Admin', 'User'])
                    v: _roleLabel(l10n, v),
                },
                selected: selectedRoleFilter,
                onChanged: (v) => refilter(() => selectedRoleFilter = v),
              ),
            AppSelect<String>(
              options: {for (final v in _sortOptions) v: _sortLabel(l10n, v)},
              selected: selectedSort,
              onChanged: (v) => refilter(() => selectedSort = v),
            ),
          ],
        ),
        const SizedBox(height: 14),
        AdminListPanel(
          nameHeader: l10n.securityAccessColumnName,
          metricHeaders: [
            l10n.adminMetricCo2,
            l10n.adminMetricCh4,
            l10n.adminMetricN2o,
            l10n.adminMetricDistanceKm,
            l10n.adminMetricEcoScore,
            l10n.adminMetricVehicleCount,
            l10n.adminMetricTripCount,
          ],
          statusHeader: l10n.securityAccessColumnStatus,
          itemCount: users.length,
          loading: state.isLoadingUser,
          emptyText: l10n.adminUsersEmpty,
          page: page,
          totalPages: totalPages,
          onPageChanged: (value) => setState(() => _currentPage = value),
          rowBuilder: (context, index, wide) => UserListItemWidget(
            key: ValueKey(users[index].id),
            user: users[index],
            wide: wide,
            isSuperAdminViewer: _isSuperAdminViewer,
            onStatusChanged: _searchQuery.clear,
          ),
        ),
      ],
    );
  }
}
