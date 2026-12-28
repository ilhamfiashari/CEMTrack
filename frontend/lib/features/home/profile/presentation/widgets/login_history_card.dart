import '../../../../../imports.dart';
import '../../domain/entities/login_history_entity.dart';
import '../../domain/usecases/get_my_login_history_usecase.dart';

/// Kartu "Aktivitas Akun" - tabel riwayat login (bukan cuma satu baris
/// login terbaru seperti sebelumnya) supaya pengguna bisa melihat beberapa
/// sesi login terakhir sekaligus, bukan cuma yang paling baru. Satu-satunya
/// implementasi dipakai DesktopProfileDashboard (sisi User) DAN
/// AdminProfileWidget - sebelumnya keduanya punya salinan _ActivityCard/
/// _ActivityRow sendiri-sendiri yang isinya identik.
class LoginHistoryCard extends StatefulWidget {
  const LoginHistoryCard({super.key});

  @override
  State<LoginHistoryCard> createState() => _LoginHistoryCardState();
}

class _LoginHistoryCardState extends State<LoginHistoryCard> {
  bool _isLoading = true;
  // Dibedakan dari "riwayat kosong" (_page.items.isEmpty) - kalau
  // digabung jadi satu kondisi, kegagalan request (mis. bug server) akan
  // kelihatan identik dengan pengguna yang memang belum pernah login,
  // sehingga bug baru ketahuan dari laporan pengguna, bukan dari UI-nya
  // sendiri (lihat regresi myLoginLogs() - AuthApiTest::
  // test_login_logs_me_history_mengembalikan_riwayat_yang_dicatat).
  bool _hasError = false;
  LoginHistoryPageEntity _page = LoginHistoryPageEntity.empty();

  @override
  void initState() {
    super.initState();
    _load(1);
  }

  Future<void> _load(int page) async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    final result = await sl<GetMyLoginHistoryUseCase>().call(page: page);
    if (!mounted) return;
    result.fold(
      (_) => setState(() {
        _isLoading = false;
        _hasError = true;
      }),
      (page) => setState(() {
        _isLoading = false;
        _page = page;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final l10n = AppLocalizations.of(context)!;
    return AppPanel(
      icon: AppDuotone.clockCounterClockwise,
      title: l10n.profileActivityTitle,
      child: _isLoading
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            )
          : _hasError
          ? AppMessage(
              text: l10n.profileHistoryLoadError,
              actionLabel: l10n.profileRetryButton,
              onAction: () => _load(_page.currentPage),
            )
          : _page.items.isEmpty
          ? AppMessage(text: l10n.profileNoHistory)
          : Column(
              children: [
                AppTable(
                  minWidth: 620,
                  columns: [
                    AppColumn(l10n.profileColumnTime, flex: 7),
                    AppColumn(l10n.profileColumnDevice, flex: 5),
                    AppColumn(l10n.profileColumnLocation, flex: 5),
                    AppColumn(l10n.profileColumnIp, flex: 4),
                    AppColumn(l10n.profileColumnStatus, width: 128),
                  ],
                  rows: [
                    for (final entry in _page.items)
                      AppTableRow([
                        entry.loggedInAt != null
                            ? DateFormat(
                                'd MMM yyyy, HH:mm',
                              ).format(entry.loggedInAt!.toLocal())
                            : '-',
                        entry.deviceLabel,
                        entry.location ?? l10n.profileUnknown,
                        entry.ipAddress ?? '-',
                        if (entry.isCurrentSession)
                          AppStatus(
                            label: l10n.profileSessionActiveBadge,
                            color: p.accent,
                          )
                        else
                          '-',
                      ]),
                  ],
                ),
                if (_page.lastPage > 1)
                  AppPager(
                    page: _page.currentPage,
                    lastPage: _page.lastPage,
                    onChanged: _load,
                  ),
              ],
            ),
    );
  }
}
