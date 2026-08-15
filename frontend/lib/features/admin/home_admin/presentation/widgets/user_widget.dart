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

  /// Role akun yang sedang login, dibaca dari secure storage supaya tetap
  /// benar walau sesi dipulihkan lewat splash (bukan login baru).
  String? _viewerRole;

  bool get _isSuperAdminViewer => _viewerRole == 'superadmin';

  static const List<String> _sortOptions = [
    'Tidak Diurutkan',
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
  /// tersedia di setiap [UserData.stats], tanpa perlu request ulang ke server.
  List<UserData> _applySort(List<UserData> users) {
    if (selectedSort == 'Tidak Diurutkan') return users;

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
                    const Text(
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
                      style: const TextStyle(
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
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.search,
                                    color: UserColors.textSecondary),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextField(
                                    controller: _searchQuery,
                                    decoration: const InputDecoration(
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
                              color: Colors.white,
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
                            style: styleTextBlack(weight: FontWeight.bold),
                          ),
                          Container(
                            height: 48,
                            margin: const EdgeInsets.only(left: 16),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: selectedFilter,
                                isExpanded: false,
                                icon: const Icon(Icons.keyboard_arrow_down,
                                    color: UserColors.textSecondary),
                                items: ['Semua Status', 'Aktif', 'Nonaktif']
                                    .map((String value) {
                                  return DropdownMenuItem<String>(
                                    value: value,
                                    child: Text(value,
                                        style: const TextStyle(
                                            fontSize: 13,
                                            color: UserColors.textPrimary)),
                                  );
                                }).toList(),
                                onChanged: (newValue) {
                                  if (newValue != null) {
                                    setState(() {
                                      selectedFilter = newValue;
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
                              style: styleTextBlack(weight: FontWeight.bold),
                            ),
                            Container(
                              height: 48,
                              margin: const EdgeInsets.only(left: 16),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: selectedRoleFilter,
                                  isExpanded: false,
                                  icon: const Icon(Icons.keyboard_arrow_down,
                                      color: UserColors.textSecondary),
                                  items: ['Semua Role', 'Admin', 'User']
                                      .map((String value) {
                                    return DropdownMenuItem<String>(
                                      value: value,
                                      child: Text(value,
                                          style: const TextStyle(
                                              fontSize: 13,
                                              color: UserColors.textPrimary)),
                                    );
                                  }).toList(),
                                  onChanged: (newValue) {
                                    if (newValue != null) {
                                      setState(() {
                                        selectedRoleFilter = newValue;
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
                            style: styleTextBlack(weight: FontWeight.bold),
                          ),
                          Container(
                            height: 48,
                            margin: const EdgeInsets.only(left: 16),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: selectedSort,
                                isExpanded: false,
                                icon: const Icon(Icons.keyboard_arrow_down,
                                    color: UserColors.textSecondary),
                                items: _sortOptions.map((String value) {
                                  return DropdownMenuItem<String>(
                                    value: value,
                                    child: Text(value,
                                        style: const TextStyle(
                                            fontSize: 13,
                                            color: UserColors.textPrimary)),
                                  );
                                }).toList(),
                                onChanged: (newValue) {
                                  if (newValue != null) {
                                    setState(() {
                                      selectedSort = newValue;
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
                    ListView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: filteredUsers.length,
                      itemBuilder: (context, index) {
                        return UserListItemWidget(
                          user: filteredUsers[index],
                          isSuperAdminViewer: _isSuperAdminViewer,
                          onStatusChanged: () {
                            _searchQuery.clear();
                          },
                        );
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
