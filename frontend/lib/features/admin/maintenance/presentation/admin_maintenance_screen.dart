import 'dart:async';

import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/header/admin_sub_page.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../data/admin_maintenance_entity.dart';

/// Panel kontrol mode maintenance (Pengaturan > Data Aplikasi).
///
/// Aksinya LANGSUNG berlaku di server: selama aktif, pengguna biasa ditolak
/// (503) di semua endpoint dan tidak bisa login, serta unduhan APK ditutup;
/// admin tetap bisa masuk. Mengubah dibatasi superadmin (backend menolak
/// admin biasa dengan 403) - di sini kontrolnya juga dimatikan untuk admin.
class AdminMaintenanceScreen extends StatefulWidget {
  const AdminMaintenanceScreen({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  State<AdminMaintenanceScreen> createState() => _AdminMaintenanceScreenState();
}

class _AdminMaintenanceScreenState extends State<AdminMaintenanceScreen> {
  static const _quickMinutes = [30, 60, 120, 240, 720, 1440];

  bool _isLoading = true;
  bool _hasError = false;
  bool _isSaving = false;
  AdminMaintenanceEntity _data = const AdminMaintenanceEntity.empty();

  bool _startNow = true;
  DateTime? _startAt;
  DateTime? _endAt;
  final _messageCtr = TextEditingController();
  String? _formError;
  Timer? _tick;

  bool get _canEdit =>
      sl.isRegistered<AuthSession>() && sl<AuthSession>().role == 'superadmin';

  @override
  void initState() {
    super.initState();
    _load();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _data.isEnabled) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    _messageCtr.dispose();
    super.dispose();
  }

  DateTime get _now => DateTime.now();

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    try {
      final response = await sl<DioClient>().get(
        endpoint: '/admin/maintenance',
      );
      final json = Map<String, dynamic>.from(response as Map);
      final data = AdminMaintenanceEntity.fromJson(
        Map<String, dynamic>.from(json['data'] as Map),
      );
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _apply(data);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  /// Menyelaraskan form dengan keadaan server (dan nilai bawaan yang masuk akal).
  void _apply(AdminMaintenanceEntity data) {
    _data = data;
    final startsAt = data.startsAt?.toLocal();
    _startNow = !(data.isEnabled && startsAt != null && startsAt.isAfter(_now));
    _startAt = _startNow ? null : startsAt;
    _endAt = data.isEnabled && data.endsAt != null
        ? data.endsAt!.toLocal()
        : _now.add(const Duration(hours: 1));
    _messageCtr.text = data.message ?? '';
    _formError = null;
  }

  Future<DateTime?> _pickDateTime(DateTime initial) async {
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(_now.year, _now.month, _now.day),
      lastDate: _now.add(Duration(days: _data.maxDurationDays + 1)),
    );
    if (date == null || !mounted) return null;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null) return null;
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  String? _validate() {
    final l10n = AppLocalizations.of(context)!;
    final start = _startNow ? _now : (_startAt ?? _now);
    final end = _endAt;
    if (end == null || !end.isAfter(_now) || !end.isAfter(start)) {
      return l10n.adminMaintenanceEndInPast;
    }
    return null;
  }

  Future<void> _activate() async {
    final l10n = AppLocalizations.of(context)!;
    final error = _validate();
    if (error != null) {
      setState(() => _formError = error);
      return;
    }
    setState(() => _formError = null);

    final end = _endAt!;
    final body = _startNow
        ? l10n.adminMaintenanceConfirmBodyNow(_formatFull(end))
        : l10n.adminMaintenanceConfirmBodyLater(
            _formatFull(_startAt ?? _now),
            _formatFull(end),
          );
    final ok = await _confirm(
      title: l10n.adminMaintenanceConfirmTitle,
      body: body,
      action: l10n.adminMaintenanceConfirmAction,
    );
    if (ok != true || !mounted) return;

    await _send(
      () => sl<DioClient>().put(
        endpoint: '/admin/maintenance',
        body: {
          'is_enabled': true,
          if (!_startNow && _startAt != null)
            'starts_at': _startAt!.toUtc().toIso8601String(),
          'ends_at': end.toUtc().toIso8601String(),
          'message': _messageCtr.text.trim(),
        },
      ),
      l10n.adminMaintenanceSaved,
    );
  }

  Future<void> _endNow() async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await _confirm(
      title: l10n.adminMaintenanceEndConfirmTitle,
      body: l10n.adminMaintenanceEndConfirmBody,
      action: l10n.adminMaintenanceEndNow,
    );
    if (ok != true || !mounted) return;
    await _send(
      () => sl<DioClient>().post(endpoint: '/admin/maintenance/end', body: {}),
      l10n.adminMaintenanceEnded,
    );
  }

  Future<void> _send(
    Future<dynamic> Function() call,
    String successMessage,
  ) async {
    setState(() => _isSaving = true);
    try {
      final response = await call();
      if (!mounted) return;
      final json = Map<String, dynamic>.from(response as Map);
      setState(() {
        _isSaving = false;
        _apply(
          AdminMaintenanceEntity.fromJson(
            Map<String, dynamic>.from(json['data'] as Map),
          ),
        );
      });
      CommonUtils.showSnackbar(context: context, content: successMessage);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      CommonUtils.showSnackbar(
        context: context,
        content: e.toString().replaceFirst('Exception: ', ''),
        bgColor: colorDanger,
      );
    }
  }

  Future<bool?> _confirm({
    required String title,
    required String body,
    required String action,
  }) => showDialog<bool>(
    context: context,
    builder: (context) => AppDialog(
      title: title,
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          key: const ValueKey('maintenance-confirm-action'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(action),
        ),
      ],
      child: Text(
        body,
        style: TextStyle(
          color: AppPalette.of(context).inkSoft,
          fontSize: 14,
          height: 1.5,
        ),
      ),
    ),
  );

  String _formatFull(DateTime dt) {
    final tag = Localizations.localeOf(context).languageCode == 'id'
        ? 'id_ID'
        : 'en_US';
    try {
      return DateFormat('d MMM yyyy, HH:mm', tag).format(dt.toLocal());
    } catch (_) {
      return DateFormat('yyyy-MM-dd HH:mm').format(dt.toLocal());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AdminSubPage(
      title: l10n.adminMaintenanceTitle,
      subtitle: l10n.adminMaintenanceSubtitle,
      onBack: widget.onBack,
      children: [
        // Satu kolom selebar formulir; lebih lebar membuat barisnya sulit
        // diikuti.
        Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: _isLoading
                ? const AppPanel(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  )
                : _hasError
                ? AppPanel(
                    child: AppMessage(
                      text: l10n.adminMaintenanceLoadError,
                      actionLabel: l10n.activityHistoryRetry,
                      onAction: _load,
                    ),
                  )
                : AppPanel(
                    padding: EdgeInsets.zero,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: _status(l10n),
                        ),
                        const Divider(),
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: _form(l10n),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _status(AppLocalizations l10n) {
    final p = AppPalette.of(context);
    final (label, color, description) = _data.active
        ? (
            l10n.adminMaintenanceStateActive,
            p.danger,
            l10n.adminMaintenanceStateActiveDesc(
              _data.endsAt == null ? '-' : _formatFull(_data.endsAt!),
            ),
          )
        : _data.isScheduledAt(_now)
        ? (
            l10n.adminMaintenanceStateScheduled,
            p.ch4,
            l10n.adminMaintenanceStateScheduledDesc(
              _formatFull(_data.startsAt!),
            ),
          )
        : (
            l10n.adminMaintenanceStateOff,
            p.inkFaint,
            l10n.adminMaintenanceStateOffDesc,
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                key: const ValueKey('maintenance-state-chip'),
                style: TextStyle(
                  color: p.ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -.2,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          description,
          style: TextStyle(color: p.inkSoft, fontSize: 14, height: 1.5),
        ),
        if (_data.updatedBy != null)
          Text(
            l10n.adminMaintenanceUpdatedBy(_data.updatedBy!),
            style: TextStyle(color: p.inkFaint, fontSize: 13),
          ),
      ],
    );
  }

  Widget _form(AppLocalizations l10n) {
    final p = AppPalette.of(context);
    final canEdit = _canEdit && !_isSaving;

    Widget start(bool now, String label) => RadioListTile<bool>(
      key: ValueKey(now ? 'maintenance-start-now' : 'maintenance-start-later'),
      contentPadding: EdgeInsets.zero,
      dense: true,
      enabled: canEdit,
      value: now,
      title: Text(label, style: TextStyle(color: p.ink, fontSize: 14)),
    );

    // Efek tekan RadioListTile butuh Material di atas warna panel.
    return Material(
      type: MaterialType.transparency,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.adminMaintenanceSectionSchedule,
            style: appPanelTitleStyle(p),
          ),
          if (!_canEdit) ...[
            const SizedBox(height: 12),
            AppNotice(
              icon: Icons.lock_outline_rounded,
              text: l10n.adminMaintenanceSuperadminOnly,
            ),
          ],
          const SizedBox(height: 8),
          RadioGroup<bool>(
            groupValue: _startNow,
            onChanged: (value) {
              if (!canEdit || value == null) return;
              setState(() {
                _startNow = value;
                if (!value) _startAt ??= _now.add(const Duration(minutes: 30));
              });
            },
            child: Column(
              children: [
                start(true, l10n.adminMaintenanceStartNow),
                start(false, l10n.adminMaintenanceStartLater),
              ],
            ),
          ),
          const SizedBox(height: 10),
          if (!_startNow) ...[
            _DateTimeField(
              label: l10n.adminMaintenanceStartAt,
              value: _startAt == null ? null : _formatFull(_startAt!),
              enabled: canEdit,
              onTap: () async {
                final picked = await _pickDateTime(_startAt ?? _now);
                if (picked != null) setState(() => _startAt = picked);
              },
            ),
            const SizedBox(height: 16),
          ],
          _DateTimeField(
            key: const ValueKey('maintenance-end-field'),
            label: l10n.adminMaintenanceEndAt,
            value: _endAt == null ? null : _formatFull(_endAt!),
            enabled: canEdit,
            onTap: () async {
              final picked = await _pickDateTime(
                _endAt ?? _now.add(const Duration(hours: 1)),
              );
              if (picked != null) setState(() => _endAt = picked);
            },
          ),
          const SizedBox(height: 12),
          Text(
            l10n.adminMaintenanceQuickDuration,
            style: TextStyle(color: p.inkFaint, fontSize: 13),
          ),
          const SizedBox(height: 7),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final minutes in _quickMinutes)
                ActionChip(
                  key: ValueKey('maintenance-duration-$minutes'),
                  label: Text(
                    minutes < 60
                        ? l10n.adminMaintenanceDurationMinutes(minutes)
                        : l10n.adminMaintenanceDurationHours(minutes ~/ 60),
                  ),
                  onPressed: canEdit
                      ? () => setState(() {
                          final from = _startNow ? _now : (_startAt ?? _now);
                          _endAt = from.add(Duration(minutes: minutes));
                        })
                      : null,
                ),
            ],
          ),
          const SizedBox(height: 18),
          AppField(
            label: l10n.adminMaintenanceMessageLabel,
            child: TextField(
              key: const ValueKey('maintenance-message-field'),
              controller: _messageCtr,
              enabled: canEdit,
              maxLength: _data.messageMaxLength,
              minLines: 2,
              maxLines: 4,
              style: TextStyle(color: p.ink, fontSize: 14),
              decoration: appInputDecoration(
                context,
                hint: l10n.adminMaintenanceMessageHint,
              ),
            ),
          ),
          const SizedBox(height: 10),
          AppNotice(text: l10n.adminMaintenanceBlockNote),
          if (_formError != null) ...[
            const SizedBox(height: 12),
            Text(
              _formError!,
              key: const ValueKey('maintenance-form-error'),
              style: TextStyle(color: p.danger, fontWeight: FontWeight.w600),
            ),
          ],
          const SizedBox(height: 20),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 10,
            runSpacing: 10,
            children: [
              if (_data.isEnabled)
                OutlinedButton(
                  key: const ValueKey('maintenance-end-now'),
                  onPressed: canEdit ? _endNow : null,
                  style: OutlinedButton.styleFrom(foregroundColor: p.danger),
                  child: Text(l10n.adminMaintenanceEndNow),
                ),
              FilledButton(
                key: const ValueKey('maintenance-activate'),
                onPressed: canEdit ? _activate : null,
                child: _isSaving
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        _data.isEnabled
                            ? l10n.adminMaintenanceSave
                            : l10n.adminMaintenanceActivate,
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DateTimeField extends StatelessWidget {
  const _DateTimeField({
    super.key,
    required this.label,
    required this.value,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final String? value;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return AppField(
      label: label,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(AppPalette.controlRadius),
        child: InputDecorator(
          decoration: appInputDecoration(
            context,
            suffixIcon: Icon(
              Icons.calendar_today_outlined,
              size: 17,
              color: p.inkSoft,
            ),
          ).copyWith(enabled: enabled),
          child: Text(
            value ?? AppLocalizations.of(context)!.adminMaintenancePickDate,
            style: TextStyle(
              color: enabled ? p.ink : p.inkFaint,
              fontSize: 14,
              fontFeatures: AppPalette.figures,
            ),
          ),
        ),
      ),
    );
  }
}
