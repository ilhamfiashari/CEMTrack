import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/admin_user_response_model.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/usecases/get_admin_users_usecase.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/dashboard_colors.dart';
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
    final border = DashboardColors.border;
    final cardBg = DashboardColors.cardBackground;
    final textColor = DashboardColors.textPrimary;
    final mutedColor = DashboardColors.textSecondary;

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.securityAccessUserListTitle,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: textColor)),
          const SizedBox(height: 4),
          Text(l10n.securityAccessUserListSubtitle,
              style: TextStyle(fontSize: 12.5, color: mutedColor)),
          const SizedBox(height: 14),
          LayoutBuilder(builder: (context, constraints) {
            final searchField = Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: border),
              ),
              child: Row(children: [
                Icon(Icons.search, size: 20, color: mutedColor),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() {
                      _query = v;
                      _resetToFirstPage();
                    }),
                    style: TextStyle(fontSize: 13.5, color: textColor),
                    decoration: InputDecoration(
                      hintText: l10n.adminUsersSearchHint,
                      hintStyle: TextStyle(fontSize: 13.5, color: mutedColor),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  ),
                ),
              ]),
            );

            Widget dropdown<T>(
              T value,
              List<(T, String)> options,
              ValueChanged<T> onChanged,
            ) {
              return Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: border),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<T>(
                    value: value,
                    icon: Icon(Icons.keyboard_arrow_down, color: mutedColor),
                    style: TextStyle(fontSize: 13, color: textColor),
                    dropdownColor: cardBg,
                    items: options
                        .map((o) => DropdownMenuItem(
                            value: o.$1, child: Text(o.$2)))
                        .toList(),
                    onChanged: (v) => v != null ? onChanged(v) : null,
                  ),
                ),
              );
            }

            final filters = Row(mainAxisSize: MainAxisSize.min, children: [
              dropdown<String?>(
                _roleFilter,
                [
                  (null, l10n.adminRoleAll),
                  ('admin', l10n.adminRoleAdmin),
                  ('user', l10n.adminRoleUser),
                  ('superadmin', l10n.adminRoleSuperadmin),
                ],
                (v) => setState(() {
                  _roleFilter = v;
                  _resetToFirstPage();
                }),
              ),
              const SizedBox(width: 10),
              dropdown<bool?>(
                _statusFilter,
                [
                  (null, l10n.adminStatusAll),
                  (true, l10n.adminStatusActive),
                  (false, l10n.adminStatusInactive),
                ],
                (v) => setState(() {
                  _statusFilter = v;
                  _resetToFirstPage();
                }),
              ),
            ]);

            if (constraints.maxWidth >= 640) {
              return Row(children: [
                Expanded(child: searchField),
                const SizedBox(width: 10),
                filters,
              ]);
            }
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              searchField,
              const SizedBox(height: 10),
              SingleChildScrollView(scrollDirection: Axis.horizontal, child: filters),
            ]);
          }),
          const SizedBox(height: 14),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 30),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_hasError)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l10n.activityHistoryLoadError,
                    style: TextStyle(color: mutedColor)),
                TextButton(onPressed: _load, child: Text(l10n.activityHistoryRetry)),
              ]),
            )
          else if (_filtered.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 30),
              child: Center(
                child: Text(l10n.activityHistoryEmpty,
                    style: TextStyle(color: mutedColor)),
              ),
            )
          else ...[
            LayoutBuilder(builder: (context, constraints) {
              final table = _buildTable(context, l10n);
              if (constraints.maxWidth >= 600) return table;
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(width: 600, child: table),
              );
            }),
            if (_lastPage > 1) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: _currentPage > 1
                        ? () => setState(() => _currentPage--)
                        : null,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Text(l10n.adminPageOfShort(_currentPage, _lastPage),
                      style: TextStyle(fontSize: 12, color: mutedColor)),
                  IconButton(
                    onPressed: _currentPage < _lastPage
                        ? () => setState(() => _currentPage++)
                        : null,
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildTable(BuildContext context, AppLocalizations l10n) {
    final border = DashboardColors.border;
    final textColor = DashboardColors.textPrimary;
    final mutedColor = DashboardColors.textSecondary;

    Widget headerCell(String text) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          child: Text(text,
              style: TextStyle(
                  fontSize: 12.5, fontWeight: FontWeight.w700, color: mutedColor)),
        );
    Widget cell(Widget child) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          child: child,
        );

    return Table(
      columnWidths: const {
        0: FlexColumnWidth(1.8),
        1: FlexColumnWidth(2.2),
        2: FlexColumnWidth(1.2),
        3: FlexColumnWidth(1.1),
        4: FlexColumnWidth(1.6),
      },
      children: [
        TableRow(
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: border))),
          children: [
            headerCell(l10n.securityAccessColumnName),
            headerCell(l10n.securityAccessColumnEmail),
            headerCell(l10n.securityAccessColumnRole),
            headerCell(l10n.securityAccessColumnStatus),
            headerCell(l10n.securityAccessColumnLastLogin),
          ],
        ),
        for (final user in _pageItems)
          TableRow(
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: border))),
            children: [
              cell(Text(user.name,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textColor))),
              cell(Text(user.email,
                  style: TextStyle(fontSize: 12.5, color: mutedColor))),
              cell(_RolePill(label: _roleLabel(l10n, user.role), role: user.role)),
              cell(_StatusPill(
                active: user.isOnline,
                activeLabel: l10n.adminStatusActive,
                inactiveLabel: l10n.adminStatusInactive,
              )),
              cell(Text(
                user.lastLoginAt != null
                    ? DateFormat('d MMM yyyy, HH:mm').format(user.lastLoginAt!.toLocal())
                    : '-',
                style: TextStyle(fontSize: 12.5, color: mutedColor),
              )),
            ],
          ),
      ],
    );
  }
}

class _RolePill extends StatelessWidget {
  final String label;
  final String role;

  const _RolePill({required this.label, required this.role});

  @override
  Widget build(BuildContext context) {
    final color = switch (role) {
      'superadmin' => colorWarning,
      'admin' => kSecondaryColor,
      _ => colorInfo,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color)),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final bool active;
  final String activeLabel;
  final String inactiveLabel;

  const _StatusPill({
    required this.active,
    required this.activeLabel,
    required this.inactiveLabel,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? colorSuccess : colorDanger;
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Icon(Icons.circle, size: 8, color: color),
      ),
      const SizedBox(width: 6),
      Flexible(
        child: Text(active ? activeLabel : inactiveLabel,
            softWrap: true,
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: color)),
      ),
    ]);
  }
}
