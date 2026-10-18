import 'dart:async';
import 'dart:convert';

import 'package:smart_emission_tracker/features/admin/home_admin/presentation/dashboard_colors.dart';
import 'package:smart_emission_tracker/features/auth/data/models/user_model.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../../domain/entities/activity_log_entity.dart';
import '../../domain/usecases/get_my_activity_log_usecase.dart';

/// Isi "Riwayat Aktivitas" di Pengaturan (Admin & User) - dibuka dari
/// ListTile di _AccountSecurityCard milik admin_settings_widget.dart /
/// settings_widget.dart, MENGGANTIKAN daftar kartu Pengaturan di tempat yang
/// sama (bukan dialog/route terpisah), supaya shell di sekelilingnya
/// (sidebar admin, kartu status mini, AdminPageHeader "Pengaturan") tetap
/// terlihat sama seperti saat di menu Pengaturan biasa - [onBack]
/// mengembalikan state pemanggil ke daftar kartu semula.
class ActivityHistoryView extends StatefulWidget {
  final VoidCallback onBack;

  const ActivityHistoryView({super.key, required this.onBack});

  @override
  State<ActivityHistoryView> createState() => _ActivityHistoryViewState();
}

class _ActivityHistoryViewState extends State<ActivityHistoryView> {
  static const double _wideBreakpoint = 980;

  bool _isLoading = true;
  bool _hasError = false;
  ActivityLogPageEntity _page = ActivityLogPageEntity.empty();
  ActivityLogEntryEntity? _selected;
  String? _accountEmail;

  String? _type;
  String? _device;
  int? _days = 7;
  final _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _loadAccountEmail();
    _load(1);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadAccountEmail() async {
    final raw = await CommonUtils.readFromSecureStorage(
      key: CommonConstants.userData,
    );
    if (raw.isEmpty || !mounted) return;
    try {
      final model =
          UserModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      if (mounted) setState(() => _accountEmail = model.email);
    } catch (_) {
      // Field "Akun" di panel detail cukup disembunyikan kalau gagal - bukan
      // kegagalan fatal untuk layar ini.
    }
  }

  Future<void> _load(int page) async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    final query = _searchController.text.trim();
    final result = await sl<GetMyActivityLogUseCase>().call(
      page: page,
      type: _type,
      device: _device,
      days: _days,
      q: query.isEmpty ? null : query,
    );
    if (!mounted) return;
    result.fold(
      (_) => setState(() {
        _isLoading = false;
        _hasError = true;
      }),
      (loaded) => setState(() {
        _isLoading = false;
        _page = loaded;
        _selected = loaded.items.isNotEmpty ? loaded.items.first : null;
      }),
    );
  }

  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () => _load(1));
  }

  void _showDetailSheet(ActivityLogEntryEntity entry, AppLocalizations l10n) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: DashboardColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        maxChildSize: 0.9,
        builder: (context, controller) => SingleChildScrollView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child: _DetailPanel(
            l10n: l10n,
            entry: entry,
            accountEmail: _accountEmail,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Breadcrumb(onBack: widget.onBack, l10n: l10n),
        const SizedBox(height: 14),
        _TitleBlock(l10n: l10n),
        const SizedBox(height: 18),
        _FilterBar(
          l10n: l10n,
          searchController: _searchController,
          onSearchChanged: _onSearchChanged,
          onSearchSubmitted: (_) => _load(1),
          type: _type,
          onTypeChanged: (value) {
            setState(() => _type = value);
            _load(1);
          },
          device: _device,
          onDeviceChanged: (value) {
            setState(() => _device = value);
            _load(1);
          },
          days: _days,
          onDaysChanged: (value) {
            setState(() => _days = value);
            _load(1);
          },
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= _wideBreakpoint;

            final table = _TableSection(
              l10n: l10n,
              isLoading: _isLoading,
              hasError: _hasError,
              page: _page,
              selectedId: _selected?.id,
              onRetry: () => _load(_page.currentPage),
              onRowTap: (entry) {
                setState(() => _selected = entry);
                if (!wide) _showDetailSheet(entry, l10n);
              },
              onPageChanged: _load,
            );

            if (!wide) return table;

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: table),
                const SizedBox(width: 16),
                SizedBox(
                  width: 320,
                  child: _DetailPanel(
                    l10n: l10n,
                    entry: _selected,
                    accountEmail: _accountEmail,
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _Breadcrumb extends StatelessWidget {
  final VoidCallback onBack;
  final AppLocalizations l10n;

  const _Breadcrumb({required this.onBack, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final muted = DashboardColors.textSecondary;
    final active = DashboardColors.textPrimary;

    Widget crumb(String text, {VoidCallback? onTap, bool isLast = false}) {
      final child = Text(
        text,
        style: TextStyle(
          fontSize: 13,
          color: isLast ? active : muted,
          fontWeight: isLast ? FontWeight.w700 : FontWeight.w500,
        ),
      );
      if (onTap == null) return child;
      return InkWell(borderRadius: BorderRadius.circular(4), onTap: onTap, child: child);
    }

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        crumb(l10n.navBeranda, onTap: onBack),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Icon(Icons.chevron_right, size: 16, color: muted),
        ),
        crumb(l10n.navPengaturan, onTap: onBack),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Icon(Icons.chevron_right, size: 16, color: muted),
        ),
        crumb(l10n.activityHistoryTitle, isLast: true),
      ],
    );
  }
}

class _TitleBlock extends StatelessWidget {
  final AppLocalizations l10n;

  const _TitleBlock({required this.l10n});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: kPrimaryColor.withAlpha(25),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.history_rounded, color: kPrimaryColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.activityHistoryTitle,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: DashboardColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.activityHistorySubtitle,
                style: TextStyle(fontSize: 13, color: DashboardColors.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FilterBar extends StatelessWidget {
  final AppLocalizations l10n;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onSearchSubmitted;
  final String? type;
  final ValueChanged<String?> onTypeChanged;
  final String? device;
  final ValueChanged<String?> onDeviceChanged;
  final int? days;
  final ValueChanged<int?> onDaysChanged;

  const _FilterBar({
    required this.l10n,
    required this.searchController,
    required this.onSearchChanged,
    required this.onSearchSubmitted,
    required this.type,
    required this.onTypeChanged,
    required this.device,
    required this.onDeviceChanged,
    required this.days,
    required this.onDaysChanged,
  });

  static const _devices = ['Chrome', 'Firefox', 'Safari', 'Edge', 'Android', 'iPhone'];

  String _typeLabel(String? value) {
    if (value == null) return l10n.activityHistoryFilterAllTypes;
    return activityTypeLabel(l10n, value);
  }

  String _daysLabel(int? value) {
    return switch (value) {
      7 => l10n.activityHistoryFilterRange7,
      30 => l10n.activityHistoryFilterRange30,
      90 => l10n.activityHistoryFilterRange90,
      _ => l10n.activityHistoryFilterRangeAll,
    };
  }

  @override
  Widget build(BuildContext context) {
    final border = DashboardColors.border;
    final cardBg = DashboardColors.cardBackground;
    final textColor = DashboardColors.textPrimary;
    final mutedColor = DashboardColors.textSecondary;

    final searchField = Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          Icon(Icons.search, size: 20, color: mutedColor),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: searchController,
              onChanged: onSearchChanged,
              onSubmitted: onSearchSubmitted,
              style: TextStyle(fontSize: 13.5, color: textColor),
              decoration: InputDecoration(
                hintText: l10n.activityHistorySearchHint,
                hintStyle: TextStyle(fontSize: 13.5, color: mutedColor),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
        ],
      ),
    );

    Widget dropdown<T>({
      required T value,
      required List<T> values,
      required String Function(T) labelOf,
      required ValueChanged<T?> onChanged,
    }) {
      return Container(
        height: 46,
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
            items: values
                .map((v) => DropdownMenuItem<T>(value: v, child: Text(labelOf(v))))
                .toList(),
            onChanged: onChanged,
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final filters = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            dropdown<String?>(
              value: type,
              values: [null, ...ActivityLogType.all],
              labelOf: _typeLabel,
              onChanged: onTypeChanged,
            ),
            const SizedBox(width: 10),
            dropdown<String?>(
              value: device,
              values: [null, ..._devices],
              labelOf: (v) => v ?? l10n.activityHistoryFilterAllDevices,
              onChanged: onDeviceChanged,
            ),
            const SizedBox(width: 10),
            dropdown<int?>(
              value: days,
              values: const [7, 30, 90, null],
              labelOf: _daysLabel,
              onChanged: onDaysChanged,
            ),
          ],
        );

        if (constraints.maxWidth >= 760) {
          return Row(
            children: [
              Expanded(child: searchField),
              const SizedBox(width: 10),
              filters,
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            searchField,
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: filters,
            ),
          ],
        );
      },
    );
  }
}

class _TableSection extends StatelessWidget {
  final AppLocalizations l10n;
  final bool isLoading;
  final bool hasError;
  final ActivityLogPageEntity page;
  final int? selectedId;
  final VoidCallback onRetry;
  final ValueChanged<ActivityLogEntryEntity> onRowTap;
  final ValueChanged<int> onPageChanged;

  const _TableSection({
    required this.l10n,
    required this.isLoading,
    required this.hasError,
    required this.page,
    required this.selectedId,
    required this.onRetry,
    required this.onRowTap,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: DashboardColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DashboardColors.border),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (hasError)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.activityHistoryLoadError,
                      style: TextStyle(color: DashboardColors.textSecondary)),
                  const SizedBox(height: 8),
                  TextButton(onPressed: onRetry, child: Text(l10n.activityHistoryRetry)),
                ],
              ),
            )
          else if (page.items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(l10n.activityHistoryEmpty,
                    style: TextStyle(color: DashboardColors.textSecondary)),
              ),
            )
          else ...[
            LayoutBuilder(
              builder: (context, constraints) {
                final table = _buildTable(context);
                if (constraints.maxWidth >= 640) return table;
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(width: 640, child: table),
                );
              },
            ),
            const SizedBox(height: 14),
            _Footer(l10n: l10n, page: page, onPageChanged: onPageChanged),
          ],
        ],
      ),
    );
  }

  Widget _buildTable(BuildContext context) {
    final border = DashboardColors.border;
    final textColor = DashboardColors.textPrimary;
    final mutedColor = DashboardColors.textSecondary;

    Widget headerCell(String text) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          child: Text(text,
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: mutedColor)),
        );

    return Table(
      columnWidths: const {
        0: FlexColumnWidth(1.3),
        1: FlexColumnWidth(1.6),
        2: FlexColumnWidth(2.2),
        3: FlexColumnWidth(1.3),
        4: FlexColumnWidth(1.6),
        5: FixedColumnWidth(36),
      },
      children: [
        TableRow(
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: border))),
          children: [
            headerCell(l10n.activityHistoryColumnTime),
            headerCell(l10n.activityHistoryColumnActivity),
            headerCell(l10n.activityHistoryColumnDetail),
            headerCell(l10n.activityHistoryColumnDevice),
            headerCell(l10n.activityHistoryColumnLocation),
            const SizedBox.shrink(),
          ],
        ),
        for (final entry in page.items)
          TableRow(
            decoration: BoxDecoration(
              color: entry.id == selectedId
                  ? kPrimaryColor.withAlpha(ThemeCubit.isDarkActive ? 25 : 14)
                  : null,
              border: Border(bottom: BorderSide(color: border)),
            ),
            children: [
              _tappableCell(
                entry,
                Text(
                  entry.createdAt != null
                      ? DateFormat('d MMM yyyy\nHH:mm').format(entry.createdAt!.toLocal())
                      : '-',
                  style: TextStyle(fontSize: 12.5, color: mutedColor),
                ),
              ),
              _tappableCell(entry, _ActivityBadge(entry: entry)),
              _tappableCell(
                entry,
                Text(
                  entry.description,
                  softWrap: true,
                  style: TextStyle(fontSize: 13, color: textColor),
                ),
              ),
              _tappableCell(
                entry,
                Text(entry.deviceLabel,
                    style: TextStyle(fontSize: 13, color: textColor)),
              ),
              _tappableCell(
                entry,
                Text(
                  entry.ipAddress != null
                      ? '${entry.location ?? l10n.activityHistoryUnknownLocation}\n${entry.ipAddress}'
                      : (entry.location ?? '-'),
                  style: TextStyle(fontSize: 12.5, color: mutedColor),
                ),
              ),
              _tappableCell(
                entry,
                Icon(Icons.more_horiz, size: 18, color: mutedColor),
              ),
            ],
          ),
      ],
    );
  }

  Widget _tappableCell(ActivityLogEntryEntity entry, Widget child) {
    return TableRowInkWell(
      onTap: () => onRowTap(entry),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        child: child,
      ),
    );
  }
}

class _ActivityBadge extends StatelessWidget {
  final ActivityLogEntryEntity entry;

  const _ActivityBadge({required this.entry});

  @override
  Widget build(BuildContext context) {
    final meta = ActivityTypeMeta.of(entry.type);
    final l10n = AppLocalizations.of(context)!;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(color: meta.color.withAlpha(30), shape: BoxShape.circle),
          child: Icon(meta.icon, size: 14, color: meta.color),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            activityTypeLabel(l10n, entry.type),
            softWrap: true,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  final AppLocalizations l10n;
  final ActivityLogPageEntity page;
  final ValueChanged<int> onPageChanged;

  const _Footer({required this.l10n, required this.page, required this.onPageChanged});

  @override
  Widget build(BuildContext context) {
    final from = page.total == 0 ? 0 : ((page.currentPage - 1) * page.perPage) + 1;
    final to = page.total == 0
        ? 0
        : (page.currentPage * page.perPage).clamp(0, page.total);
    final mutedColor = DashboardColors.textSecondary;

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: 8,
      children: [
        Text(
          l10n.activityHistoryShowingRange(from, to, page.total),
          style: TextStyle(fontSize: 12.5, color: mutedColor),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: page.currentPage > 1 ? () => onPageChanged(page.currentPage - 1) : null,
              icon: const Icon(Icons.chevron_left),
            ),
            Text(
              l10n.adminPageOfShort(page.currentPage, page.lastPage),
              style: TextStyle(fontSize: 12, color: mutedColor),
            ),
            IconButton(
              onPressed: page.currentPage < page.lastPage
                  ? () => onPageChanged(page.currentPage + 1)
                  : null,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      ],
    );
  }
}

class _DetailPanel extends StatelessWidget {
  final AppLocalizations l10n;
  final ActivityLogEntryEntity? entry;
  final String? accountEmail;

  const _DetailPanel({required this.l10n, required this.entry, required this.accountEmail});

  @override
  Widget build(BuildContext context) {
    final entry = this.entry;
    final textColor = DashboardColors.textPrimary;
    final mutedColor = DashboardColors.textSecondary;

    if (entry == null) {
      return Container(
        decoration: BoxDecoration(
          color: DashboardColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: DashboardColors.border),
        ),
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Text(
            l10n.activityHistorySelectRowHint,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: mutedColor),
          ),
        ),
      );
    }

    final meta = ActivityTypeMeta.of(entry.type);

    Widget field(String label, String value) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 90,
                child: Text(label, style: TextStyle(fontSize: 12.5, color: mutedColor)),
              ),
              Expanded(
                child: Text(value,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textColor)),
              ),
            ],
          ),
        );

    return Container(
      decoration: BoxDecoration(
        color: DashboardColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DashboardColors.border),
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: meta.color.withAlpha(30), shape: BoxShape.circle),
                child: Icon(meta.icon, color: meta.color),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(activityTypeLabel(l10n, entry.type),
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: textColor)),
                    Text(l10n.activityHistoryDetailTitle,
                        style: TextStyle(fontSize: 12, color: mutedColor)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          field(
            l10n.activityHistoryDetailTime,
            entry.createdAt != null
                ? DateFormat('d MMM yyyy, HH:mm').format(entry.createdAt!.toLocal())
                : '-',
          ),
          if (accountEmail != null) field(l10n.activityHistoryDetailAccount, accountEmail!),
          field(l10n.activityHistoryDetailDevice, entry.deviceLabel),
          field(l10n.activityHistoryDetailIp, entry.ipAddress ?? '-'),
          field(l10n.activityHistoryDetailLocation,
              entry.location ?? l10n.activityHistoryUnknownLocation),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 90,
                child: Text(l10n.activityHistoryDetailStatus,
                    style: TextStyle(fontSize: 12.5, color: mutedColor)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: (entry.isSuccess ? colorSuccess : colorDanger).withAlpha(30),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  entry.isSuccess ? l10n.activityHistoryStatusSuccess : l10n.activityHistoryStatusFailed,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: entry.isSuccess ? colorSuccess : colorDanger,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Divider(color: DashboardColors.border),
          const SizedBox(height: 10),
          Text(l10n.activityHistoryDetailExtra,
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: textColor)),
          const SizedBox(height: 10),
          if (entry.loginMethod != null) ...[
            field(l10n.activityHistoryDetailMethod, entry.loginMethod!),
          ],
          if (entry.userAgent != null) ...[
            Text(l10n.activityHistoryDetailUserAgent,
                style: TextStyle(fontSize: 12.5, color: mutedColor)),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: ThemeCubit.isDarkActive ? Colors.white10 : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                entry.userAgent!,
                style: TextStyle(fontSize: 11, color: mutedColor, height: 1.4),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Label Indonesia/Inggris (lewat [l10n]) untuk satu jenis aktivitas -
/// dipakai baris tabel, badge, panel detail, DAN opsi filter "Semua
/// Aktivitas" supaya satu-satunya sumber pemetaan jenis->label tidak
/// terduplikasi di beberapa widget.
String activityTypeLabel(AppLocalizations l10n, String type) {
  return switch (type) {
    ActivityLogType.login => l10n.activityTypeLogin,
    ActivityLogType.logout => l10n.activityTypeLogout,
    ActivityLogType.register => l10n.activityTypeRegister,
    ActivityLogType.passwordChange => l10n.activityTypePasswordChange,
    ActivityLogType.mfaChange => l10n.activityTypeMfaChange,
    ActivityLogType.profileUpdate => l10n.activityTypeProfileUpdate,
    ActivityLogType.vehicleCreate => l10n.activityTypeVehicleCreate,
    ActivityLogType.vehicleUpdate => l10n.activityTypeVehicleUpdate,
    ActivityLogType.vehicleDelete => l10n.activityTypeVehicleDelete,
    ActivityLogType.userUpdate => l10n.activityTypeUserUpdate,
    ActivityLogType.userDelete => l10n.activityTypeUserDelete,
    ActivityLogType.settingsChange => l10n.activityTypeSettingsChange,
    ActivityLogType.exportReport => l10n.activityTypeExportReport,
    ActivityLogType.cacheClear => l10n.activityTypeCacheClear,
    ActivityLogType.uploadSettingsChange => l10n.activityTypeUploadSettingsChange,
    _ => type,
  };
}
