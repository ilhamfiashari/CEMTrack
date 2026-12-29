import 'dart:async';
import 'dart:convert';

import 'package:smart_emission_tracker/features/auth/data/models/user_model.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../../domain/entities/activity_log_entity.dart';
import '../../domain/usecases/get_my_activity_log_usecase.dart';

/// "Riwayat Aktivitas" di Pengaturan, untuk pengguna dan admin.
///
/// Menggantikan daftar pengaturan di tempat yang sama, jadi sidebar dan judul
/// halamannya tetap; [onBack] mengembalikan daftar itu.
class ActivityHistoryView extends StatefulWidget {
  const ActivityHistoryView({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<ActivityHistoryView> createState() => _ActivityHistoryViewState();
}

class _ActivityHistoryViewState extends State<ActivityHistoryView> {
  static const _devices = [
    'Chrome',
    'Firefox',
    'Safari',
    'Edge',
    'Android',
    'iPhone',
  ];

  bool _isLoading = true;
  bool _hasError = false;
  ActivityLogPageEntity _page = ActivityLogPageEntity.empty();
  ActivityLogEntryEntity? _selected;
  String? _accountEmail;

  String? _type;
  String? _device;
  int? _days = 7;
  final _search = TextEditingController();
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
    _search.dispose();
    super.dispose();
  }

  Future<void> _loadAccountEmail() async {
    final raw = await CommonUtils.readFromSecureStorage(
      key: CommonConstants.userData,
    );
    if (raw.isEmpty || !mounted) return;
    try {
      final model = UserModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      if (mounted) setState(() => _accountEmail = model.email);
    } catch (_) {
      // Tanpa email, baris "Akun" di detail tidak ditampilkan.
    }
  }

  Future<void> _load(int page) async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    final query = _search.text.trim();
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

  void _filter(VoidCallback change) {
    setState(change);
    _load(1);
  }

  void _open(ActivityLogEntryEntity entry, {required bool wide}) {
    setState(() => _selected = entry);
    if (wide) return;
    showDialog<void>(
      context: context,
      builder: (context) => AppDialog(
        title: AppLocalizations.of(context)!.activityHistoryDetailTitle,
        child: _EntryDetail(entry: entry, accountEmail: _accountEmail),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 980;
        final list = AppPanel(
          title: l10n.activityHistoryTitle,
          subtitle: l10n.activityHistorySubtitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _filters(l10n, constraints.maxWidth),
              const SizedBox(height: 16),
              AppListBody(
                isLoading: _isLoading && _page.items.isEmpty,
                hasError: _hasError,
                isEmpty: _page.items.isEmpty,
                onRetry: () => _load(_page.currentPage),
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 150),
                  opacity: _isLoading ? .45 : 1,
                  child: constraints.maxWidth >= 700
                      ? _table(l10n, p, wide: wide)
                      : _rows(l10n, p),
                ),
              ),
              if (_page.lastPage > 1 && !_hasError)
                AppPager(
                  page: _page.currentPage,
                  lastPage: _page.lastPage,
                  onChanged: _load,
                ),
            ],
          ),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: widget.onBack,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.only(right: 10),
                ),
                icon: const Icon(AppIcons.arrowLeft, size: 18),
                label: Text(l10n.navPengaturan),
              ),
            ),
            const SizedBox(height: 10),
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: list),
                  const SizedBox(width: 18),
                  SizedBox(
                    width: 340,
                    child: AppPanel(
                      title: l10n.activityHistoryDetailTitle,
                      child: _selected == null
                          ? Text(
                              l10n.activityHistorySelectRowHint,
                              style: TextStyle(color: p.inkSoft, height: 1.5),
                            )
                          : _EntryDetail(
                              entry: _selected!,
                              accountEmail: _accountEmail,
                            ),
                    ),
                  ),
                ],
              )
            else
              list,
          ],
        );
      },
    );
  }

  Widget _filters(AppLocalizations l10n, double width) => Wrap(
    spacing: 10,
    runSpacing: 10,
    children: [
      SizedBox(
        width: width >= 700 ? 260 : double.infinity,
        child: AppSearchField(
          controller: _search,
          hint: l10n.activityHistorySearchHint,
          onChanged: (_) {
            _debounce?.cancel();
            _debounce = Timer(
              const Duration(milliseconds: 400),
              () => _load(1),
            );
          },
          onSubmitted: (_) {
            _debounce?.cancel();
            _load(1);
          },
        ),
      ),
      AppSelect<String?>(
        options: {
          null: l10n.activityHistoryFilterAllTypes,
          for (final type in ActivityLogType.all)
            type: activityTypeLabel(l10n, type),
        },
        selected: _type,
        onChanged: (value) => _filter(() => _type = value),
      ),
      AppSelect<String?>(
        options: {
          null: l10n.activityHistoryFilterAllDevices,
          for (final device in _devices) device: device,
        },
        selected: _device,
        onChanged: (value) => _filter(() => _device = value),
      ),
      AppSelect<int?>(
        options: {
          7: l10n.activityHistoryFilterRange7,
          30: l10n.activityHistoryFilterRange30,
          90: l10n.activityHistoryFilterRange90,
          null: l10n.activityHistoryFilterRangeAll,
        },
        selected: _days,
        onChanged: (value) => _filter(() => _days = value),
      ),
    ],
  );

  Widget _table(AppLocalizations l10n, AppPalette p, {required bool wide}) =>
      AppTable(
        selectable: wide,
        columns: [
          AppColumn(l10n.activityHistoryColumnTime, width: 124),
          AppColumn(l10n.activityHistoryColumnActivity, flex: 3),
          AppColumn(l10n.activityHistoryColumnDevice),
          AppColumn(l10n.activityHistoryColumnLocation),
        ],
        rows: [
          for (final entry in _page.items)
            AppTableRow(
              [
                _formatTime(entry, 'd MMM yyyy, HH:mm'),
                _EntryTitle(entry: entry),
                entry.deviceLabel,
                [
                  entry.location ?? l10n.activityHistoryUnknownLocation,
                  ?entry.ipAddress,
                ].join('\n'),
              ],
              selected: wide && entry.id == _selected?.id,
              onTap: () => _open(entry, wide: wide),
            ),
        ],
      );

  Widget _rows(AppLocalizations l10n, AppPalette p) => Column(
    children: [
      for (final (i, entry) in _page.items.indexed) ...[
        if (i > 0) const Divider(),
        InkWell(
          onTap: () => _open(entry, wide: false),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 11),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _EntryTitle(entry: entry),
                      const SizedBox(height: 2),
                      Text(
                        '${_formatTime(entry, 'd MMM, HH:mm')} · ${entry.deviceLabel}',
                        style: TextStyle(color: p.inkFaint, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Icon(AppIcons.caretRight, size: 20, color: p.inkFaint),
              ],
            ),
          ),
        ),
      ],
    ],
  );
}

String _formatTime(ActivityLogEntryEntity entry, String pattern) =>
    entry.createdAt == null
    ? '-'
    : DateFormat(pattern).format(entry.createdAt!.toLocal());

/// Jenis aktivitas dan keterangannya; yang gagal ditandai.
class _EntryTitle extends StatelessWidget {
  const _EntryTitle({required this.entry});

  final ActivityLogEntryEntity entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            text: activityTypeLabel(l10n, entry.type),
            children: [
              if (!entry.isSuccess)
                TextSpan(
                  text: '  ${l10n.activityHistoryStatusFailed}',
                  style: TextStyle(color: p.danger, fontSize: 12.5),
                ),
            ],
          ),
          style: TextStyle(
            color: p.ink,
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          entry.description,
          style: TextStyle(color: p.inkSoft, fontSize: 13, height: 1.4),
        ),
      ],
    );
  }
}

class _EntryDetail extends StatelessWidget {
  const _EntryDetail({required this.entry, required this.accountEmail});

  final ActivityLogEntryEntity entry;
  final String? accountEmail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _EntryTitle(entry: entry),
        const SizedBox(height: 10),
        AppDetailList(
          items: {
            l10n.activityHistoryDetailTime: _formatTime(
              entry,
              'd MMM yyyy, HH:mm',
            ),
            l10n.activityHistoryDetailAccount: ?accountEmail,
            l10n.activityHistoryDetailDevice: entry.deviceLabel,
            l10n.activityHistoryDetailIp: entry.ipAddress ?? '-',
            l10n.activityHistoryDetailLocation:
                entry.location ?? l10n.activityHistoryUnknownLocation,
            l10n.activityHistoryDetailStatus: entry.isSuccess
                ? l10n.activityHistoryStatusSuccess
                : l10n.activityHistoryStatusFailed,
            l10n.activityHistoryDetailMethod: ?entry.loginMethod,
          },
        ),
        if (entry.userAgent != null) ...[
          const Divider(),
          const SizedBox(height: 11),
          Text(
            l10n.activityHistoryDetailUserAgent,
            style: TextStyle(color: p.inkSoft, fontSize: 13.5),
          ),
          const SizedBox(height: 4),
          SelectableText(
            entry.userAgent!,
            style: TextStyle(color: p.inkFaint, fontSize: 12.5, height: 1.45),
          ),
        ],
      ],
    );
  }
}

/// Label Indonesia/Inggris (lewat [l10n]) untuk satu jenis aktivitas -
/// satu-satunya pemetaan jenis ke label.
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
    ActivityLogType.fakeGps => l10n.activityTypeFakeGps,
    ActivityLogType.uploadSettingsChange =>
      l10n.activityTypeUploadSettingsChange,
    _ => type,
  };
}
