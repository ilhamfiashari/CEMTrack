import '../../../../../imports.dart';
import '../../domain/entities/login_history_entity.dart';
import '../../domain/usecases/get_my_login_history_usecase.dart';
import 'profile_card.dart';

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
    final l10n = AppLocalizations.of(context)!;
    return ProfileCardWidget(
      label: l10n.profileActivityTitle,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: _isLoading
            ? const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: CircularProgressIndicator()),
              )
            : _hasError
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.profileHistoryLoadError,
                            style: styleTextGrey(fontSize: 14)),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () => _load(_page.currentPage),
                          child: Text(l10n.profileRetryButton),
                        ),
                      ],
                    ),
                  )
                : _page.items.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Text(l10n.profileNoHistory,
                            style: styleTextGrey(fontSize: 14)),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Cukup lebar: kolom mengisi kartu dan teks membungkus,
                          // jadi kolom Status tidak terpotong di tepi. Hanya
                          // layar sangat sempit yang memakai geser horizontal.
                          LayoutBuilder(
                            builder: (context, constraints) {
                              if (constraints.maxWidth >=
                                  _LoginHistoryTable.minFillWidth) {
                                return _LoginHistoryTable(
                                  page: _page,
                                  l10n: l10n,
                                  fillWidth: true,
                                );
                              }
                              return SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child:
                                    _LoginHistoryTable(page: _page, l10n: l10n),
                              );
                            },
                          ),
                          if (_page.lastPage > 1) ...[
                            const SizedBox(height: 12),
                            _Pager(
                              page: _page,
                              l10n: l10n,
                              onPageChanged: _load,
                            ),
                          ],
                        ],
                      ),
      ),
    );
  }
}

class _LoginHistoryTable extends StatelessWidget {
  final LoginHistoryPageEntity page;
  final AppLocalizations l10n;

  /// Mengisi lebar yang tersedia (kolom fleksibel) alih-alih lebar tetap.
  final bool fillWidth;

  const _LoginHistoryTable({
    required this.page,
    required this.l10n,
    this.fillWidth = false,
  });

  static const List<double> _columnWidths = [170, 150, 170, 130, 160];

  /// Lebar minimum kartu agar kolom fleksibel masih terbaca (teks membungkus).
  static const double minFillWidth = 520;

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A24);
    final greyColor = isDark ? Colors.white60 : Colors.grey.shade600;
    final borderColor = isDark ? Colors.white12 : Colors.grey.shade300;

    return Table(
      columnWidths: {
        for (var i = 0; i < _columnWidths.length; i++)
          i: fillWidth
              ? FlexColumnWidth(_columnWidths[i])
              : FixedColumnWidth(_columnWidths[i]),
      },
      children: [
        TableRow(
          decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: borderColor))),
          children: [
            _HeaderCell(l10n.profileColumnTime, greyColor),
            _HeaderCell(l10n.profileColumnDevice, greyColor),
            _HeaderCell(l10n.profileColumnLocation, greyColor),
            _HeaderCell(l10n.profileColumnIp, greyColor),
            _HeaderCell(l10n.profileColumnStatus, greyColor),
          ],
        ),
        for (final entry in page.items)
          TableRow(
            decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: borderColor))),
            children: [
              _Cell(
                entry.loggedInAt != null
                    ? DateFormat('d MMM yyyy, HH:mm')
                        .format(entry.loggedInAt!.toLocal())
                    : '-',
                textColor,
              ),
              _Cell(entry.deviceLabel, textColor),
              _Cell(entry.location ?? l10n.profileUnknown, textColor),
              _Cell(entry.ipAddress ?? '-', textColor),
              entry.isCurrentSession
                  ? _StatusBadge(l10n.profileSessionActiveBadge)
                  : _Cell('-', greyColor),
            ],
          ),
      ],
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final String text;
  final Color color;

  const _HeaderCell(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      child: Text(
        text,
        style:
            TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: color),
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  final String text;
  final Color color;

  const _Cell(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      child: Text(
        text,
        style: TextStyle(fontSize: 13.5, color: color),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String text;

  const _StatusBadge(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: colorSuccess.withAlpha(30),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          children: [
            const Icon(Icons.circle, size: 8, color: colorSuccess),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                text,
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: colorSuccess),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Pager extends StatelessWidget {
  final LoginHistoryPageEntity page;
  final AppLocalizations l10n;
  final void Function(int page) onPageChanged;

  const _Pager({
    required this.page,
    required this.l10n,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white60 : Colors.grey.shade600;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: page.currentPage > 1
              ? () => onPageChanged(page.currentPage - 1)
              : null,
          icon: const Icon(Icons.chevron_left),
        ),
        Text(
          l10n.adminPageOfShort(page.currentPage, page.lastPage),
          style: TextStyle(fontSize: 12, color: textColor),
        ),
        IconButton(
          onPressed: page.currentPage < page.lastPage
              ? () => onPageChanged(page.currentPage + 1)
              : null,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}
