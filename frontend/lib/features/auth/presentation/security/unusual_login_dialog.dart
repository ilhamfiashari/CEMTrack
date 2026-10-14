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
    final response = await sl<DioClient>().get(endpoint: '/security/login-alert');
    if (response is! Map || response['data'] == null) return;

    await UnusualLoginDialog.show(Map<String, dynamic>.from(response['data'] as Map));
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
    final loggedInAt = DateTime.tryParse(widget.alert['logged_in_at'] as String? ?? '');
    final device = deviceLabelFromUserAgent(widget.alert['user_agent'] as String?);
    final location = widget.alert['location'] as String?;
    final ip = widget.alert['ip_address'] as String?;
    final isHighRisk = widget.alert['risk_level'] == 'high';

    return PopScope(
      canPop: false,
      child: AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.gpp_maybe_outlined, color: colorDanger, size: 26),
            const SizedBox(width: 10),
            Expanded(child: Text(l10n.unusualLoginTitle)),
          ],
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.unusualLoginBody),
                const SizedBox(height: 16),
                _row(l10n.unusualLoginTime,
                    loggedInAt != null ? DateFormat('d MMM yyyy, HH:mm').format(loggedInAt.toLocal()) : '-'),
                _row(l10n.unusualLoginDevice, device),
                _row(l10n.unusualLoginLocation, location ?? l10n.unusualLoginUnknownLocation),
                _row(l10n.unusualLoginIpAddress, ip ?? '-'),
                _row(
                  l10n.unusualLoginRiskLevel,
                  isHighRisk ? l10n.unusualLoginRiskHigh : l10n.unusualLoginRiskMedium,
                  valueColor: isHighRisk ? colorDanger : colorWarning,
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colorDanger.withAlpha(20),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    l10n.unusualLoginWarning,
                    style: const TextStyle(color: colorDanger, fontSize: 13),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(_error!, style: const TextStyle(color: colorDanger, fontSize: 13)),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _isBusy ? null : () => _respond('confirm'),
            child: Text(l10n.unusualLoginConfirmItsMe),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: colorDanger),
            onPressed: _isBusy ? null : () => _respond('secure'),
            child: _isBusy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : Text(l10n.unusualLoginSecureAccount),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: styleTextGrey(fontSize: 13)),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
