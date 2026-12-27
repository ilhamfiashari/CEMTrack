import 'package:smart_emission_tracker/imports.dart';

import '../../bloc/user_login_logs_bloc.dart';
import '../../bloc/user_login_logs_event.dart';
import '../../bloc/user_login_logs_state.dart';

/// Kapan dan dari mana satu pengguna masuk; dibuka dari menu barisnya di
/// daftar pengguna.
class LoginLogsDialog extends StatelessWidget {
  const LoginLogsDialog({
    super.key,
    required this.userId,
    required this.userName,
  });

  final int userId;
  final String userName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    return BlocProvider(
      create: (_) =>
          sl<UserLoginLogsBloc>()
            ..add(UserLoginLogsEvent.fetch(userId: userId)),
      child: AppDialog(
        title: l10n.adminLoginHistory,
        subtitle: userName,
        child: BlocBuilder<UserLoginLogsBloc, UserLoginLogsState>(
          builder: (context, state) {
            final page = state.page;
            void fetch(int number) => context.read<UserLoginLogsBloc>().add(
              UserLoginLogsEvent.fetch(userId: userId, page: number),
            );
            return AppListBody(
              isLoading: state.isLoading && page.items.isEmpty,
              hasError: state.errorMessage != null,
              isEmpty: page.items.isEmpty,
              emptyText: l10n.adminNoLoginHistory,
              onRetry: () => fetch(page.currentPage),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, log) in page.items.indexed) ...[
                    if (i > 0) const Divider(),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            log.loggedInAtLabel,
                            style: TextStyle(
                              color: p.ink,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            [
                              log.location ??
                                  '${l10n.activityHistoryDetailLocation} '
                                      '${l10n.activityHistoryUnknownLocation.toLowerCase()}',
                              if (log.ipAddress != null) 'IP ${log.ipAddress}',
                            ].join(' · '),
                            style: TextStyle(color: p.inkSoft, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (page.lastPage > 1)
                    AppPager(
                      page: page.currentPage,
                      lastPage: page.lastPage,
                      onChanged: fetch,
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
