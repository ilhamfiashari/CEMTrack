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
    description: 'Mengemudi dengan kecepatan stabil antara 40-60 km/jam '
        'dapat menurunkan emisi CO2 hingga 20%.',
    sortOrder: 0,
    isActive: true,
  );

  final PageController _pageController = PageController();
  List<EmissionInsightEntity> _insights = const [];
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final result = await sl<GetEmissionInsightsUseCase>().call(NoParams());
    if (!mounted) return;
    result.fold(
      (_) => setState(() => _insights = const []),
      (insights) => setState(() => _insights = insights),
    );
  }

  List<EmissionInsightEntity> get _effectiveInsights =>
      _insights.isEmpty ? [_fallback] : _insights;

  void _go(int delta) {
    final insights = _effectiveInsights;
    if (insights.length <= 1) return;
    final next = (_index + delta) % insights.length;
    _pageController.animateToPage(
      next < 0 ? insights.length - 1 : next,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final insights = _effectiveInsights;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 92,
          child: PageView.builder(
            controller: _pageController,
            itemCount: insights.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, i) => _InsightCard(insight: insights[i]),
          ),
        ),
        if (insights.length > 1) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              _ArrowButton(
                  icon: Icons.chevron_left_rounded, onTap: () => _go(-1)),
              const Spacer(),
              for (var i = 0; i < insights.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Container(
                    width: i == _index ? 16 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: i == _index
                          ? kPrimaryColor
                          : kPrimaryColor.withAlpha(60),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              const Spacer(),
              _ArrowButton(
                  icon: Icons.chevron_right_rounded, onTap: () => _go(1)),
            ],
          ),
        ],
      ],
    );
  }
}

class _InsightCard extends StatelessWidget {
  final EmissionInsightEntity insight;

  const _InsightCard({required this.insight});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kPrimaryColor.withAlpha(15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
                color: kPrimaryColor.withAlpha(30),
                borderRadius: BorderRadius.circular(8)),
            child:
                const Icon(Icons.eco_outlined, size: 18, color: kPrimaryColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(insight.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: styleTextPrimary(weight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(
                  insight.description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: styleTextGrey(fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ArrowButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _ArrowButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Icon(icon, size: 20, color: kPrimaryColor),
      ),
    );
  }
}
