import 'package:smart_emission_tracker/core/usecases/usecase.dart';
import 'package:smart_emission_tracker/features/eco_tips/domain/entities/eco_tip_entity.dart';
import 'package:smart_emission_tracker/features/eco_tips/domain/usecases/get_eco_tips_usecase.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Carousel "Tips Ramah Lingkungan" dipakai di beranda dan halaman
/// Pengukuran Emisi. Mengambil daftar tips aktif dari admin lewat
/// [GetEcoTipsUseCase]; kalau daftar kosong atau gagal dimuat, jatuh ke satu
/// tip statis bawaan supaya kartu tidak pernah terlihat kosong/rusak.
class EcoTipCarousel extends StatefulWidget {
  const EcoTipCarousel({super.key});

  @override
  State<EcoTipCarousel> createState() => _EcoTipCarouselState();
}

class _EcoTipCarouselState extends State<EcoTipCarousel> {
  static final _fallback = EcoTipEntity(
    id: -1,
    title: 'Tips Ramah Lingkungan',
    description:
        'Pertahankan kecepatan stabil 30–60 km/jam untuk membantu mengurangi emisi dan menghemat bahan bakar.',
    sortOrder: 0,
    isActive: true,
  );

  final PageController _pageController = PageController();
  List<EcoTipEntity> _tips = const [];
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
    final result = await sl<GetEcoTipsUseCase>().call(NoParams());
    if (!mounted) return;
    result.fold(
      (_) => setState(() => _tips = const []),
      (tips) => setState(() => _tips = tips),
    );
  }

  List<EcoTipEntity> get _effectiveTips => _tips.isEmpty ? [_fallback] : _tips;

  void _go(int delta) {
    final tips = _effectiveTips;
    if (tips.length <= 1) return;
    final next = (_index + delta) % tips.length;
    _pageController.animateToPage(
      next < 0 ? tips.length - 1 : next,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tips = _effectiveTips;
    final textColor =
        ThemeCubit.isDarkActive ? Colors.white : const Color(0xFF102044);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 76,
          child: PageView.builder(
            controller: _pageController,
            itemCount: tips.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, i) => _TipCard(
              tip: tips[i],
              textColor: textColor,
            ),
          ),
        ),
        if (tips.length > 1) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              _ArrowButton(
                  icon: Icons.chevron_left_rounded, onTap: () => _go(-1)),
              const Spacer(),
              for (var i = 0; i < tips.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Container(
                    width: i == _index ? 16 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: i == _index
                          ? colorSuccess
                          : colorSuccess.withAlpha(60),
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

class _TipCard extends StatelessWidget {
  final EcoTipEntity tip;
  final Color textColor;

  const _TipCard({required this.tip, required this.textColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: kPrimaryColor.withAlpha(10),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: colorSuccess.withAlpha(18),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.lightbulb_outline_rounded,
                color: colorSuccess),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              tip.description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: textColor, fontSize: 10, height: 1.35),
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
        child: Icon(icon, size: 20, color: colorSuccess),
      ),
    );
  }
}
