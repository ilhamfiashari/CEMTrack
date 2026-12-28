import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/admin_user_response_model.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/usecases/get_admin_users_usecase.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Tab "Pengguna Sistem" - memakai ULANG data layer Manajemen User
/// (GetAdminUsersUseCase/UserData sudah punya role, status, last_login_at)
/// alih-alih endpoint baru, hanya tampilannya yang dibuat ringkas/berbeda
/// (kolom Nama/Email/Peran/Status/Terakhir Login) sesuai fokus keamanan
/// halaman ini. Backend tidak benar-benar memaginasi endpoint ini (lihat
/// AdminController::users()), jadi pencarian/filter dilakukan di sisi
/// klien terhadap daftar yang sudah dimuat - sama seperti UsersWidget.
class UserListTab extends StatefulWidget {
  const UserListTab({super.key});

  @override
  State<UserListTab> createState() => _UserListTabState();
}

class _UserListTabState extends State<UserListTab> {
  static const _pageSize = 10;

  bool _isLoading = true;
  bool _hasError = false;
  List<UserData> _users = const [];
  String _query = '';
  // null = "semua" - dipisah dari label tampilan (yang ikut locale) supaya
  // perbandingannya tidak pernah bergantung pada bahasa aktif. Sebelumnya
  // nilai awal field ini & cabang switch di bawah memakai STRING HASIL
  // TERJEMAHAN secara literal (mis. 'Admin'/'Aktif') - cocok secara
  // kebetulan di Bahasa Indonesia, tapi begitu locale diganti ke Inggris,
  // item dropdown (dibangun dari l10n) tidak lagi sama dengan nilai field
  // ini, dan DropdownButton melempar assertion "exactly one item with
  // value: ...".
  String? _roleFilter;
  // Status di sini berarti SEDANG LOGIN (UserData.isOnline, dari
  // AdminController::onlineUserIds() di backend) - BUKAN isActive (akun
  // diaktifkan/dinonaktifkan admin). "Aktif" di tabel ini jadi benar-benar
  // berarti pengguna sedang online; begitu dia logout (token dicabut),
  // baris ini otomatis pindah ke "Tidak Aktif" meski akunnya tetap
  // diaktifkan.
  bool? _statusFilter;
  int _currentPage = 1;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    final result = await sl<GetAdminUsersUseCase>().call();
    if (!mounted) return;
    result.fold(
      (_) => setState(() {
        _isLoading = false;
        _hasError = true;
      }),
      (response) => setState(() {
        _isLoading = false;
        _users = response.data;
      }),
    );
  }

  List<UserData> get _filtered {
    return _users.where((user) {
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        if (!user.name.toLowerCase().contains(q) &&
            !user.email.toLowerCase().contains(q)) {
          return false;
        }
      }
      if (_roleFilter != null && user.role != _roleFilter) return false;
      if (_statusFilter != null && user.isOnline != _statusFilter) {
        return false;
      }
      return true;
    }).toList();
  }

  int get _lastPage => (_filtered.length / _pageSize).ceil().clamp(1, 1 << 30);

  List<UserData> get _pageItems {
    final filtered = _filtered;
    final start = (_currentPage - 1) * _pageSize;
    if (start >= filtered.length) return const [];
    return filtered.skip(start).take(_pageSize).toList();
  }

  void _resetToFirstPage() => _currentPage = 1;

  String _roleLabel(AppLocalizations l10n, String role) => switch (role) {
    'admin' => l10n.adminRoleAdmin,
    'superadmin' => l10n.adminRoleSuperadmin,
    _ => l10n.adminRoleUser,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    final search = AppSearchField(
      controller: _searchController,
      hint: l10n.adminUsersSearchHint,
      onChanged: (value) => setState(() {
        _query = value;
        _resetToFirstPage();
      }),
    );
    final filters = Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        AppSelect<String?>(
          options: {
            null: l10n.adminRoleAll,
            'user': l10n.adminRoleUser,
            'admin': l10n.adminRoleAdmin,
            'superadmin': l10n.adminRoleSuperadmin,
          },
          selected: _roleFilter,
          onChanged: (value) => setState(() {
            _roleFilter = value;
            _resetToFirstPage();
          }),
        ),
        AppSelect<bool?>(
          options: {
            null: l10n.adminStatusAll,
            true: l10n.adminStatusActive,
            false: l10n.adminStatusInactive,
          },
          selected: _statusFilter,
          onChanged: (value) => setState(() {
            _statusFilter = value;
            _resetToFirstPage();
          }),
        ),
      ],
    );

    return AppPanel(
      icon: AppDuotone.usersThree,
      title: l10n.securityAccessUserListTitle,
      subtitle: l10n.securityAccessUserListSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) => constraints.maxWidth >= 640
                ? Row(
                    children: [
                      Expanded(child: search),
                      const SizedBox(width: 10),
                      filters,
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [search, const SizedBox(height: 10), filters],
                  ),
          ),
          const SizedBox(height: 18),
          AppListBody(
            isLoading: _isLoading,
            hasError: _hasError,
            isEmpty: _filtered.isEmpty,
            onRetry: _load,
            child: AppTable(
              columns: [
                AppColumn(l10n.securityAccessColumnName, flex: 9),
                AppColumn(l10n.securityAccessColumnEmail, flex: 11),
                AppColumn(l10n.securityAccessColumnRole, flex: 6),
                AppColumn(l10n.securityAccessColumnStatus, width: 92),
                AppColumn(l10n.securityAccessColumnLastLogin, flex: 8),
              ],
              rows: [
                for (final user in _pageItems)
                  AppTableRow([
                    user.name,
                    user.email,
                    _roleLabel(l10n, user.role),
                    AppStatus(
                      label: user.isOnline
                          ? l10n.adminStatusActive
                          : l10n.adminStatusInactive,
                      color: user.isOnline ? p.accent : p.lineStrong,
                    ),
                    user.lastLoginAt != null
                        ? DateFormat(
                            'd MMM yyyy, HH:mm',
                          ).format(user.lastLoginAt!.toLocal())
                        : '-',
                  ]),
              ],
            ),
          ),
          if (!_isLoading && !_hasError && _lastPage > 1)
            AppPager(
              page: _currentPage,
              lastPage: _lastPage,
              onChanged: (page) => setState(() => _currentPage = page),
            ),
        ],
      ),
    );
  }
}
