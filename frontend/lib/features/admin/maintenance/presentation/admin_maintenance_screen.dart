import 'dart:async';

import 'package:smart_emission_tracker/features/admin/home_admin/presentation/dashboard_colors.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/header/admin_page_header.dart';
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
      final response =
          await sl<DioClient>().get(endpoint: '/admin/maintenance');
      final json = Map<String, dynamic>.from(response as Map);
      final data = AdminMaintenanceEntity.fromJson(
          Map<String, dynamic>.from(json['data'] as Map));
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
            _formatFull(_startAt ?? _now), _formatFull(end));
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
        l10n.adminMaintenanceSaved);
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
      Future<dynamic> Function() call, String successMessage) async {
    setState(() => _isSaving = true);
    try {
      final response = await call();
      if (!mounted) return;
      final json = Map<String, dynamic>.from(response as Map);
      setState(() {
        _isSaving = false;
        _apply(AdminMaintenanceEntity.fromJson(
            Map<String, dynamic>.from(json['data'] as Map)));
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
  }) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
          ),
          FilledButton(
            key: const ValueKey('maintenance-confirm-action'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(action),
          ),
        ],
      ),
    );
  }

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

  // ------------------------------------------------------------------- UI

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isMobile = MediaQuery.sizeOf(context).width < 1024;

    return ColoredBox(
      color: DashboardColors.background,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
            28, 22, 28, 28 + MediaQuery.paddingOf(context).bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (isMobile && widget.onBack != null) ...[
                  IconButton(
                    tooltip:
                        MaterialLocalizations.of(context).backButtonTooltip,
                    onPressed: widget.onBack,
                    icon: const Icon(Icons.arrow_back),
                  ),
                  const SizedBox(width: 4),
                ],
                Expanded(
                  child: AdminPageHeader(
                    title: l10n.adminMaintenanceTitle,
                    subtitle: l10n.adminMaintenanceSubtitle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.all(48),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_hasError)
              _ErrorCard(
                  message: l10n.adminMaintenanceLoadError, onRetry: _load)
            else ...[
              _StatusPanel(data: _data, now: _now, formatter: _formatFull),
              const SizedBox(height: 18),
              _buildForm(l10n),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildForm(AppLocalizations l10n) {
    final canEdit = _canEdit && !_isSaving;
    final isEnabled = _data.isEnabled;

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.adminMaintenanceSectionSchedule,
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: DashboardColors.textPrimary)),
          if (!_canEdit) ...[
            const SizedBox(height: 10),
            _Notice(
                icon: Icons.lock_outline,
                text: l10n.adminMaintenanceSuperadminOnly,
                color: colorInfo),
          ],
          const SizedBox(height: 16),
          RadioGroup<bool>(
            groupValue: _startNow,
            onChanged: (v) {
              if (!canEdit || v == null) return;
              setState(() {
                _startNow = v;
                if (!v) _startAt ??= _now.add(const Duration(minutes: 30));
              });
            },
            child: Column(
              children: [
                RadioListTile<bool>(
                  key: const ValueKey('maintenance-start-now'),
                  contentPadding: EdgeInsets.zero,
                  value: true,
                  title: Text(l10n.adminMaintenanceStartNow),
                ),
                RadioListTile<bool>(
                  key: const ValueKey('maintenance-start-later'),
                  contentPadding: EdgeInsets.zero,
                  value: false,
                  title: Text(l10n.adminMaintenanceStartLater),
                ),
              ],
            ),
          ),
          if (!_startNow)
            _DateTimeField(
              label: l10n.adminMaintenanceStartAt,
              value: _startAt == null ? null : _formatFull(_startAt!),
              enabled: canEdit,
              onTap: () async {
                final picked = await _pickDateTime(_startAt ?? _now);
                if (picked != null) setState(() => _startAt = picked);
              },
            ),
          const SizedBox(height: 12),
          _DateTimeField(
            key: const ValueKey('maintenance-end-field'),
            label: l10n.adminMaintenanceEndAt,
            value: _endAt == null ? null : _formatFull(_endAt!),
            enabled: canEdit,
            onTap: () async {
              final picked = await _pickDateTime(
                  _endAt ?? _now.add(const Duration(hours: 1)));
              if (picked != null) setState(() => _endAt = picked);
            },
          ),
          const SizedBox(height: 12),
          Text(l10n.adminMaintenanceQuickDuration,
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: DashboardColors.textSecondary)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final m in _quickMinutes)
                ActionChip(
                  key: ValueKey('maintenance-duration-$m'),
                  label: Text(m < 60
                      ? l10n.adminMaintenanceDurationMinutes(m)
                      : l10n.adminMaintenanceDurationHours(m ~/ 60)),
                  onPressed: canEdit
                      ? () => setState(() {
                            final base = _startNow ? _now : (_startAt ?? _now);
                            _endAt = base.add(Duration(minutes: m));
                          })
                      : null,
                ),
            ],
          ),
          const SizedBox(height: 18),
          TextField(
            key: const ValueKey('maintenance-message-field'),
            controller: _messageCtr,
            enabled: canEdit,
            maxLength: _data.messageMaxLength,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: l10n.adminMaintenanceMessageLabel,
              hintText: l10n.adminMaintenanceMessageHint,
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 8),
          _Notice(
              icon: Icons.info_outline,
              text: l10n.adminMaintenanceBlockNote,
              color: colorWarning),
          if (_formError != null) ...[
            const SizedBox(height: 10),
            Text(_formError!,
                key: const ValueKey('maintenance-form-error'),
                style: const TextStyle(
                    color: colorDanger, fontWeight: FontWeight.w600)),
          ],
          const SizedBox(height: 18),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                key: const ValueKey('maintenance-activate'),
                onPressed: canEdit ? _activate : null,
                icon: _isSaving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.construction_rounded),
                label: Text(isEnabled
                    ? l10n.adminMaintenanceSave
                    : l10n.adminMaintenanceActivate),
              ),
              if (isEnabled)
                OutlinedButton.icon(
                  key: const ValueKey('maintenance-end-now'),
                  onPressed: canEdit ? _endNow : null,
                  style: OutlinedButton.styleFrom(foregroundColor: colorDanger),
                  icon: const Icon(Icons.stop_circle_outlined),
                  label: Text(l10n.adminMaintenanceEndNow),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusPanel extends StatelessWidget {
  const _StatusPanel({
    required this.data,
    required this.now,
    required this.formatter,
  });

  final AdminMaintenanceEntity data;
  final DateTime now;
  final String Function(DateTime) formatter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheduled = data.isScheduledAt(now);
    final (label, color, desc) = data.active
        ? (
            l10n.adminMaintenanceStateActive,
            colorDanger,
            l10n.adminMaintenanceStateActiveDesc(
                data.endsAt == null ? '-' : formatter(data.endsAt!))
          )
        : scheduled
            ? (
                l10n.adminMaintenanceStateScheduled,
                colorWarning,
                l10n.adminMaintenanceStateScheduledDesc(
                    formatter(data.startsAt!))
              )
            : (
                l10n.adminMaintenanceStateOff,
                colorSuccess,
                l10n.adminMaintenanceStateOffDesc
              );

    return _Card(
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
                shape: BoxShape.circle, color: color.withValues(alpha: .15)),
            child: Icon(
                data.active
                    ? Icons.construction_rounded
                    : Icons.check_circle_outline,
                color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  key: const ValueKey('maintenance-state-chip'),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                      color: color.withValues(alpha: .15),
                      borderRadius: BorderRadius.circular(20)),
                  child: Text(label,
                      style:
                          TextStyle(color: color, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(height: 6),
                Text(desc,
                    style: TextStyle(color: DashboardColors.textPrimary)),
                if (data.updatedBy != null)
                  Text(l10n.adminMaintenanceUpdatedBy(data.updatedBy!),
                      style: TextStyle(
                          fontSize: 12, color: DashboardColors.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: DashboardColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DashboardColors.border),
      ),
      // Material transparan: ripple RadioListTile terlihat di atas warna kartu
      // (Flutter 3.47 menolak ListTile di bawah DecoratedBox berwarna tanpa ini).
      child: Material(type: MaterialType.transparency, child: child),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.text, required this.color});

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 10),
          Expanded(
              child: Text(text,
                  style: TextStyle(color: DashboardColors.textPrimary))),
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
    final l10n = AppLocalizations.of(context)!;
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          enabled: enabled,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          suffixIcon: const Icon(Icons.event_outlined),
        ),
        child: Text(value ?? l10n.adminMaintenancePickDate),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        children: [
          Text(message, style: TextStyle(color: DashboardColors.textPrimary)),
          const SizedBox(height: 12),
          TextButton(
              onPressed: onRetry,
              child: Text(AppLocalizations.of(context)!.activityHistoryRetry)),
        ],
      ),
    );
  }
}
