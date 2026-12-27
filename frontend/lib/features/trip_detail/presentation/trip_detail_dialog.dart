import '../../../imports.dart';
import 'cubit/trip_detail_cubit.dart';
import 'cubit/trip_detail_state.dart';
import 'widgets/trip_detail_panel.dart';

/// Popup "Rute Perjalanan": peta, waktu, dan angka satu perjalanan.
class TripDetailDialog extends StatelessWidget {
  const TripDetailDialog({
    super.key,
    required this.tripId,
    this.asAdmin = false,
  });

  final int tripId;
  final bool asAdmin;

  /// [asAdmin] untuk perjalanan milik pengguna lain: lewat
  /// `/admin/chem-track/{id}`, bukan endpoint milik akun sendiri.
  static Future<void> show(
    BuildContext context, {
    required int tripId,
    bool asAdmin = false,
  }) => showDialog<void>(
    context: context,
    builder: (_) => BlocProvider(
      create: (_) =>
          sl<TripDetailCubit>()..fetchDetail(tripId, asAdmin: asAdmin),
      child: TripDetailDialog(tripId: tripId, asAdmin: asAdmin),
    ),
  );

  @override
  Widget build(BuildContext context) => AppDialog(
    title: AppLocalizations.of(context)!.tripRouteDialogTitle,
    maxWidth: 640,
    child: BlocBuilder<TripDetailCubit, TripDetailState>(
      builder: (context, state) {
        final detail = state.detail;
        return AppListBody(
          isLoading: detail == null && state.isLoading,
          hasError: detail == null,
          isEmpty: false,
          onRetry: () => context.read<TripDetailCubit>().fetchDetail(
            tripId,
            asAdmin: asAdmin,
          ),
          child: detail == null
              ? const SizedBox.shrink()
              : TripDetailPanel(detail: detail),
        );
      },
    ),
  );
}
