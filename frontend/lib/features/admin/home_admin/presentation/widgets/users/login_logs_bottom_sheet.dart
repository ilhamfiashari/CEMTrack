import 'package:smart_emission_tracker/imports.dart';

import '../../bloc/user_login_logs_bloc.dart';
import '../../bloc/user_login_logs_event.dart';
import '../../bloc/user_login_logs_state.dart';
import 'user_colors.dart';

/// Bottom sheet menampilkan riwayat login (kapan & dari IP mana) untuk satu
/// user - dibuka lewat tombol "Lihat" di daftar user admin.
class LoginLogsBottomSheet extends StatelessWidget {
  final int userId;
  final String userName;

  const LoginLogsBottomSheet({
    super.key,
    required this.userId,
    required this.userName,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocProvider(
      create: (context) => sl<UserLoginLogsBloc>()
        ..add(UserLoginLogsEvent.fetch(userId: userId)),
      child: DraggableScrollableSheet(
        initialChildSize: 0.65,
        minChildSize: 0.3,
        maxChildSize: 0.9,
        expand: false,
        builder: (sheetContext, scrollController) {
          return SafeArea(
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              decoration: BoxDecoration(
                color: UserColors.cardBg,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 5,
                      decoration: BoxDecoration(
                        color: UserColors.border,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(Icons.history, color: UserColors.bluePrimary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.adminLoginHistoryFor(userName),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: BlocBuilder<UserLoginLogsBloc, UserLoginLogsState>(
                      builder: (context, state) {
                        if (state.isLoading && state.page.items.isEmpty) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        if (state.errorMessage != null) {
                          return Center(
                            child: Text(
                              state.errorMessage!,
                              style: TextStyle(color: Colors.red.shade700),
                              textAlign: TextAlign.center,
                            ),
                          );
                        }

                        if (state.page.items.isEmpty) {
                          return Center(
                            child: Text(
                              l10n.adminNoLoginHistory,
                              style: TextStyle(
                                  fontSize: 13,
                                  color: UserColors.textSecondary),
                            ),
                          );
                        }

                        final page = state.page;

                        return Column(
                          children: [
                            Expanded(
                              child: ListView.separated(
                                controller: scrollController,
                                itemCount: page.items.length,
                                separatorBuilder: (_, __) => Divider(
                                    height: 1, color: UserColors.border),
                                itemBuilder: (_, index) {
                                  final log = page.items[index];
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 10),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: UserColors.bluePrimary
                                                .withAlpha(20),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: const Icon(
                                            Icons.login,
                                            size: 16,
                                            color: UserColors.bluePrimary,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                log.loggedInAtLabel,
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                'Lokasi: ${log.location ?? 'Tidak dapat ditentukan'}',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color:
                                                      UserColors.textSecondary,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                'IP: ${log.ipAddress ?? '-'}',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color:
                                                      UserColors.textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                            if (page.lastPage > 1) ...[
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  IconButton(
                                    onPressed: page.currentPage > 1
                                        ? () => context
                                            .read<UserLoginLogsBloc>()
                                            .add(UserLoginLogsEvent.fetch(
                                              userId: userId,
                                              page: page.currentPage - 1,
                                            ))
                                        : null,
                                    icon: const Icon(Icons.chevron_left),
                                  ),
                                  Text(
                                    l10n.adminPageOfShort(
                                        page.currentPage, page.lastPage),
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: UserColors.textSecondary),
                                  ),
                                  IconButton(
                                    onPressed: page.currentPage < page.lastPage
                                        ? () => context
                                            .read<UserLoginLogsBloc>()
                                            .add(UserLoginLogsEvent.fetch(
                                              userId: userId,
                                              page: page.currentPage + 1,
                                            ))
                                        : null,
                                    icon: const Icon(Icons.chevron_right),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
