import 'package:smart_emission_tracker/core/usecases/usecase.dart';
import 'package:smart_emission_tracker/features/eco_tips/domain/entities/eco_tip_entity.dart';
import 'package:smart_emission_tracker/features/eco_tips/domain/usecases/get_eco_tips_usecase.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Carousel "Tips Ramah Lingkungan" dipakai di beranda dan halaman
/// Pengukuran Emisi. Mengambil daftar tips aktif dari admin lewat
/// [GetEcoTipsUseCase]; kalau daftar kosong atau gagal dimuat, jatuh ke satu
/// tip statis bawaan supaya kartu tidak pernah terlihat kosong/rusak.
class EcoTipCarousel extends StatefulWidget {
  const EcoTipCarousel({super.key, this.lines = 4});

  final int lines;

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

  List<EcoTipEntity> _tips = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final result = await sl<GetEcoTipsUseCase>().call(NoParams());
    if (!mounted) return;
    result.fold(
      (_) => setState(() => _tips = const []),
      (tips) => setState(() => _tips = tips),
    );
  }

  @override
  Widget build(BuildContext context) => AppTextCarousel(
    lines: widget.lines,
    items: [
      for (final tip in _tips.isEmpty ? [_fallback] : _tips)
        (title: null, text: tip.description),
    ],
  );
}
