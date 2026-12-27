import 'package:smart_emission_tracker/features/home/profile/domain/entities/login_history_entity.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Peringatan "login tidak lazim" - muncul sekali setelah login berhasil
/// kalau login itu ditandai tidak biasa oleh backend (lihat
/// LoginAnomalyService/SecurityAlertController). Dicek lewat
/// [AuthRepositoryImpl.login] memakai [checkUnusualLoginAlert], jadi
/// dialognya bisa muncul di atas layar manapun yang aktif setelah login -
/// sama seperti [EmailOtpLoginDialog]/[TotpLoginDialog], dibuka lewat
/// navigator root, bukan BuildContext layar tertentu.
class UnusualLoginDialog {
  static Future<void> show(Map<String, dynamic> alert) async {
    final context = rootNavigatorKey.currentState?.overlay?.context;
    if (context == null) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _UnusualLoginDialog(alert: alert),
    );
  }
}

/// Dipanggil sekali setelah login sukses (lihat auth_repository_impl.dart).
/// Gagal diam-diam (dicatat tapi tidak melempar) - ini pengingat keamanan
/// tambahan, bukan bagian dari alur login yang boleh menggagalkannya.
Future<void> checkUnusualLoginAlert() async {
  try {
    final response = await sl<DioClient>().get(
      endpoint: '/security/login-alert',
    );
    if (response is! Map || response['data'] == null) return;

    await UnusualLoginDialog.show(
      Map<String, dynamic>.from(response['data'] as Map),
    );
  } catch (_) {
    // Tidak kritis - jangan ganggu pengguna dengan error di sini.
  }
}

class _UnusualLoginDialog extends StatefulWidget {
  final Map<String, dynamic> alert;

  const _UnusualLoginDialog({required this.alert});

  @override
  State<_UnusualLoginDialog> createState() => _UnusualLoginDialogState();
}

class _UnusualLoginDialogState extends State<_UnusualLoginDialog> {
  bool _isBusy = false;
  String? _error;

  AppLocalizations get _l10n => AppLocalizations.of(context)!;

  int get _id => (widget.alert['id'] as num).toInt();

  Future<void> _respond(String action) async {
    setState(() {
      _isBusy = true;
      _error = null;
    });
    try {
      await sl<DioClient>().post(
        endpoint: '/security/login-alert/$_id/acknowledge',
        body: {'action': action},
      );
      if (!mounted) return;
      Navigator.pop(context);
      CommonUtils.showSnackbar(
        context: context,
        content: action == 'secure'
            ? _l10n.unusualLoginSecured
            : _l10n.unusualLoginConfirmed,
        bgColor: colorSuccess,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _error = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = _l10n;
    final loggedInAt = DateTime.tryParse(
      widget.alert['logged_in_at'] as String? ?? '',
    );
    final device = deviceLabelFromUserAgent(
      widget.alert['user_agent'] as String?,
    );
    final location = widget.alert['location'] as String?;
    final ip = widget.alert['ip_address'] as String?;
    final isHighRisk = widget.alert['risk_level'] == 'high';

    final p = AppPalette.of(context);

    return PopScope(
      canPop: false,
      child: AppDialog(
        title: l10n.unusualLoginTitle,
        closable: false,
        actions: [
          OutlinedButton(
            onPressed: _isBusy ? null : () => _respond('confirm'),
            child: Text(l10n.unusualLoginConfirmItsMe),
          ),
          FilledButton(
            style: appDangerButtonStyle(p),
            onPressed: _isBusy ? null : () => _respond('secure'),
            child: _isBusy
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.unusualLoginSecureAccount),
          ),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.unusualLoginBody,
              style: TextStyle(color: p.inkSoft, fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 12),
            AppDetailList(
              items: {
                l10n.unusualLoginTime: loggedInAt == null
                    ? '-'
                    : DateFormat(
                        'd MMM yyyy, HH:mm',
                      ).format(loggedInAt.toLocal()),
                l10n.unusualLoginDevice: device,
                l10n.unusualLoginLocation:
                    location ?? l10n.unusualLoginUnknownLocation,
                l10n.unusualLoginIpAddress: ip ?? '-',
                l10n.unusualLoginRiskLevel: isHighRisk
                    ? l10n.unusualLoginRiskHigh
                    : l10n.unusualLoginRiskMedium,
              },
            ),
            const SizedBox(height: 12),
            Text(
              l10n.unusualLoginWarning,
              style: TextStyle(color: p.danger, fontSize: 13.5, height: 1.5),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: TextStyle(color: p.danger, fontSize: 13)),
            ],
          ],
        ),
      ),
    );
  }
}
