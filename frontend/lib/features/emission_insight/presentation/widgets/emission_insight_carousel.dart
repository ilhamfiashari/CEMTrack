import 'package:smart_emission_tracker/core/usecases/usecase.dart';
import 'package:smart_emission_tracker/features/emission_insight/domain/entities/emission_insight_entity.dart';
import 'package:smart_emission_tracker/features/emission_insight/domain/usecases/get_emission_insights_usecase.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Carousel kartu "Tahukah Anda?" di halaman Pengukuran Emisi (Home) -
/// sebelumnya cuma menampilkan SATU insight tetap (TrackingWidget._buildTipCard,
/// dari GetEmissionInsightUseCase yang selalu mengambil baris server
/// terbaru). Sekarang mengambil DAFTAR insight aktif dari
/// [GetEmissionInsightsUseCase] dan menampilkannya bergantian lewat
/// PageView, sama seperti pola [EcoTipCarousel] - kalau daftar kosong atau
/// gagal dimuat, jatuh ke satu insight statis bawaan supaya kartu tidak
/// pernah terlihat kosong/rusak.
class EmissionInsightCarousel extends StatefulWidget {
  const EmissionInsightCarousel({super.key});

  @override
  State<EmissionInsightCarousel> createState() =>
      _EmissionInsightCarouselState();
}

class _EmissionInsightCarouselState extends State<EmissionInsightCarousel> {
  static final _fallback = EmissionInsightEntity(
    id: -1,
    title: 'Tahukah Anda?',
    description:
        'Mengemudi dengan kecepatan stabil antara 40-60 km/jam '
        'dapat menurunkan emisi CO2 hingga 20%.',
    sortOrder: 0,
    isActive: true,
  );

  List<EmissionInsightEntity> _insights = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final result = await sl<GetEmissionInsightsUseCase>().call(NoParams());
    if (!mounted) return;
    result.fold(
      (_) => setState(() => _insights = const []),
      (insights) => setState(() => _insights = insights),
    );
  }

  @override
  Widget build(BuildContext context) => AppPanel(
    child: AppTextCarousel(
      items: [
        for (final insight in _insights.isEmpty ? [_fallback] : _insights)
          (title: insight.title, text: insight.description),
      ],
    ),
  );
}
