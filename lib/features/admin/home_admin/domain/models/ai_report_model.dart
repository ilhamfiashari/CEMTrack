import 'package:freezed_annotation/freezed_annotation.dart';

part 'ai_report_model.freezed.dart';
part 'ai_report_model.g.dart';

@freezed
abstract class AiReportModel with _$AiReportModel {
  const factory AiReportModel({
    @JsonKey(name: "total_prediction") required double totalPrediction,
    @JsonKey(name: "co2_prediction") required double co2Prediction,
    @JsonKey(name: "ch4_prediction") required double ch4Prediction,
    @JsonKey(name: "n2o_prediction") required double n2oPrediction,
    @JsonKey(name: "diesel_prediction") required double dieselPrediction,
    @JsonKey(name: "bensin_prediction") required double bensinPrediction,
    @JsonKey(name: "bensin_co2_prediction") required double bensinCo2Prediction,
    @JsonKey(name: "bensin_ch4_prediction") required double bensinCh4Prediction,
    @JsonKey(name: "bensin_n2o_prediction") required double bensinN2oPrediction,
    @JsonKey(name: "diesel_co2_prediction") required double dieselCo2Prediction,
    @JsonKey(name: "diesel_ch4_prediction") required double dieselCh4Prediction,
    @JsonKey(name: "diesel_n2o_prediction") required double dieselN2oPrediction,
    @JsonKey(name: "bensin_daily") required List<double> bensinDaily,
    @JsonKey(name: "diesel_daily") required List<double> dieselDaily,
    @JsonKey(name: "co2_daily") required List<double> co2Daily,
    @JsonKey(name: "ch4_daily") required List<double> ch4Daily,
    @JsonKey(name: "n2o_daily") required List<double> n2oDaily,
    @JsonKey(name: "actual_co2_daily") required List<double> actualCo2Daily,
    @JsonKey(name: "actual_ch4_daily") required List<double> actualCh4Daily,
    @JsonKey(name: "actual_n2o_daily") required List<double> actualN2oDaily,
    @JsonKey(name: "recommendations")
    required List<RecommendationModel> recommendations,
    @JsonKey(name: "xai_bensin") required List<XaiFeatureModel> xaiBensin,
    @JsonKey(name: "xai_diesel") required List<XaiFeatureModel> xaiDiesel,
  }) = _AiReportModel;

  factory AiReportModel.fromJson(Map<String, dynamic> json) =>
      _$AiReportModelFromJson(json);

  // Factory untuk Dummy Data yang sudah DIVERIFIKASI fiturnya (f1-f23)
  factory AiReportModel.dummy() => AiReportModel(
        totalPrediction: 1599.20,
        co2Prediction: 1254.20,
        ch4Prediction: 201.50,
        n2oPrediction: 143.50,
        dieselPrediction: 850.20,
        bensinPrediction: 749.00,
        bensinCo2Prediction: 600.00,
        bensinCh4Prediction: 100.00,
        bensinN2oPrediction: 49.00,
        dieselCo2Prediction: 654.20,
        dieselCh4Prediction: 101.50,
        dieselN2oPrediction: 94.50,
        bensinDaily: List.filled(48, 25.0),
        dieselDaily: List.filled(48, 35.0),
        co2Daily: List.filled(5, 1200.0),
        ch4Daily: List.filled(5, 200.0),
        n2oDaily: List.filled(5, 140.0),
        actualCo2Daily: List.filled(5, 1100.0),
        actualCh4Daily: List.filled(5, 180.0),
        actualN2oDaily: List.filled(5, 130.0),
        recommendations: [
          RecommendationModel.dummyAltis(),
          RecommendationModel.dummyDiesel(),
        ],
        // Nilai sama dengan default backend di PredictionController.php,
        // diambil dari analisis KernelSHAP notebook training (lihat komentar
        // di sana) - dipakai hanya saat API belum bisa dihubungi.
        xaiBensin: [
          const XaiFeatureModel(
              feature: "Tahun Kendaraan (f8) - CO2", impact: 0.20),
          const XaiFeatureModel(
              feature: "Riwayat CH4 24 Jam Lalu (f17)", impact: 0.62),
          const XaiFeatureModel(
              feature: "Tren CH4 Mingguan (f19) - N2O", impact: 0.18),
        ],
        xaiDiesel: [
          const XaiFeatureModel(
              feature: "Tren CO2 Mingguan (f15)", impact: 0.45),
          const XaiFeatureModel(
              feature: "Standar Euro Kendaraan (f10) - N2O", impact: 0.35),
          const XaiFeatureModel(
              feature: "Tren N2O Mingguan (f23) - CH4", impact: 0.20),
        ],
      );
}

@freezed
abstract class RecommendationModel with _$RecommendationModel {
  const factory RecommendationModel({
    @JsonKey(name: "title") required String title,
    @JsonKey(name: "description") required String description,
    @JsonKey(name: "priority") required String priority,
  }) = _RecommendationModel;

  factory RecommendationModel.fromJson(Map<String, dynamic> json) =>
      _$RecommendationModelFromJson(json);

  factory RecommendationModel.dummyAltis() => const RecommendationModel(
        title: "Evaluasi Efisiensi Toyota Altis 2003",
        description:
            "Sistem mendeteksi lonjakan emisi pada unit Toyota Altis 2003. Disarankan melakukan pengecekan sistem pendingin.",
        priority: "Tinggi",
      );

  factory RecommendationModel.dummyDiesel() => const RecommendationModel(
        title: "Optimasi Rute Kendaraan Diesel",
        description:
            "Terdapat peningkatan emisi pada armada diesel saat jam sibuk. Hindari rute kemacetan.",
        priority: "Sedang",
      );
}

@freezed
abstract class XaiFeatureModel with _$XaiFeatureModel {
  const factory XaiFeatureModel({
    @JsonKey(name: "feature") required String feature,
    @JsonKey(name: "impact") required double impact,
  }) = _XaiFeatureModel;

  factory XaiFeatureModel.fromJson(Map<String, dynamic> json) =>
      _$XaiFeatureModelFromJson(json);
}
