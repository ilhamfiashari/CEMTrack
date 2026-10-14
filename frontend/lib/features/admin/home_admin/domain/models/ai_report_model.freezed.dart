// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ai_report_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AiReportModel {
  @JsonKey(name: "total_prediction")
  double get totalPrediction;
  @JsonKey(name: "co2_prediction")
  double get co2Prediction;
  @JsonKey(name: "ch4_prediction")
  double get ch4Prediction;
  @JsonKey(name: "n2o_prediction")
  double get n2oPrediction;
  @JsonKey(name: "diesel_prediction")
  double get dieselPrediction;
  @JsonKey(name: "bensin_prediction")
  double get bensinPrediction;
  @JsonKey(name: "bensin_co2_prediction")
  double get bensinCo2Prediction;
  @JsonKey(name: "bensin_ch4_prediction")
  double get bensinCh4Prediction;
  @JsonKey(name: "bensin_n2o_prediction")
  double get bensinN2oPrediction;
  @JsonKey(name: "diesel_co2_prediction")
  double get dieselCo2Prediction;
  @JsonKey(name: "diesel_ch4_prediction")
  double get dieselCh4Prediction;
  @JsonKey(name: "diesel_n2o_prediction")
  double get dieselN2oPrediction;
  @JsonKey(name: "bensin_daily")
  List<double> get bensinDaily;
  @JsonKey(name: "diesel_daily")
  List<double> get dieselDaily;
  @JsonKey(name: "co2_daily")
  List<double> get co2Daily;
  @JsonKey(name: "ch4_daily")
  List<double> get ch4Daily;
  @JsonKey(name: "n2o_daily")
  List<double> get n2oDaily;
  @JsonKey(name: "actual_co2_daily")
  List<double> get actualCo2Daily;
  @JsonKey(name: "actual_ch4_daily")
  List<double> get actualCh4Daily;
  @JsonKey(name: "actual_n2o_daily")
  List<double> get actualN2oDaily;
  @JsonKey(name: "recommendations")
  List<RecommendationModel> get recommendations;
  @JsonKey(name: "xai_bensin")
  List<XaiFeatureModel> get xaiBensin;
  @JsonKey(name: "xai_diesel")
  List<XaiFeatureModel> get xaiDiesel;

  /// Create a copy of AiReportModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AiReportModelCopyWith<AiReportModel> get copyWith =>
      _$AiReportModelCopyWithImpl<AiReportModel>(
          this as AiReportModel, _$identity);

  /// Serializes this AiReportModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AiReportModel &&
            (identical(other.totalPrediction, totalPrediction) ||
                other.totalPrediction == totalPrediction) &&
            (identical(other.co2Prediction, co2Prediction) ||
                other.co2Prediction == co2Prediction) &&
            (identical(other.ch4Prediction, ch4Prediction) ||
                other.ch4Prediction == ch4Prediction) &&
            (identical(other.n2oPrediction, n2oPrediction) ||
                other.n2oPrediction == n2oPrediction) &&
            (identical(other.dieselPrediction, dieselPrediction) ||
                other.dieselPrediction == dieselPrediction) &&
            (identical(other.bensinPrediction, bensinPrediction) ||
                other.bensinPrediction == bensinPrediction) &&
            (identical(other.bensinCo2Prediction, bensinCo2Prediction) ||
                other.bensinCo2Prediction == bensinCo2Prediction) &&
            (identical(other.bensinCh4Prediction, bensinCh4Prediction) ||
                other.bensinCh4Prediction == bensinCh4Prediction) &&
            (identical(other.bensinN2oPrediction, bensinN2oPrediction) ||
                other.bensinN2oPrediction == bensinN2oPrediction) &&
            (identical(other.dieselCo2Prediction, dieselCo2Prediction) ||
                other.dieselCo2Prediction == dieselCo2Prediction) &&
            (identical(other.dieselCh4Prediction, dieselCh4Prediction) ||
                other.dieselCh4Prediction == dieselCh4Prediction) &&
            (identical(other.dieselN2oPrediction, dieselN2oPrediction) ||
                other.dieselN2oPrediction == dieselN2oPrediction) &&
            const DeepCollectionEquality()
                .equals(other.bensinDaily, bensinDaily) &&
            const DeepCollectionEquality()
                .equals(other.dieselDaily, dieselDaily) &&
            const DeepCollectionEquality().equals(other.co2Daily, co2Daily) &&
            const DeepCollectionEquality().equals(other.ch4Daily, ch4Daily) &&
            const DeepCollectionEquality().equals(other.n2oDaily, n2oDaily) &&
            const DeepCollectionEquality()
                .equals(other.actualCo2Daily, actualCo2Daily) &&
            const DeepCollectionEquality()
                .equals(other.actualCh4Daily, actualCh4Daily) &&
            const DeepCollectionEquality()
                .equals(other.actualN2oDaily, actualN2oDaily) &&
            const DeepCollectionEquality()
                .equals(other.recommendations, recommendations) &&
            const DeepCollectionEquality().equals(other.xaiBensin, xaiBensin) &&
            const DeepCollectionEquality().equals(other.xaiDiesel, xaiDiesel));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        totalPrediction,
        co2Prediction,
        ch4Prediction,
        n2oPrediction,
        dieselPrediction,
        bensinPrediction,
        bensinCo2Prediction,
        bensinCh4Prediction,
        bensinN2oPrediction,
        dieselCo2Prediction,
        dieselCh4Prediction,
        dieselN2oPrediction,
        const DeepCollectionEquality().hash(bensinDaily),
        const DeepCollectionEquality().hash(dieselDaily),
        const DeepCollectionEquality().hash(co2Daily),
        const DeepCollectionEquality().hash(ch4Daily),
        const DeepCollectionEquality().hash(n2oDaily),
        const DeepCollectionEquality().hash(actualCo2Daily),
        const DeepCollectionEquality().hash(actualCh4Daily),
        const DeepCollectionEquality().hash(actualN2oDaily),
        const DeepCollectionEquality().hash(recommendations),
        const DeepCollectionEquality().hash(xaiBensin),
        const DeepCollectionEquality().hash(xaiDiesel)
      ]);

  @override
  String toString() {
    return 'AiReportModel(totalPrediction: $totalPrediction, co2Prediction: $co2Prediction, ch4Prediction: $ch4Prediction, n2oPrediction: $n2oPrediction, dieselPrediction: $dieselPrediction, bensinPrediction: $bensinPrediction, bensinCo2Prediction: $bensinCo2Prediction, bensinCh4Prediction: $bensinCh4Prediction, bensinN2oPrediction: $bensinN2oPrediction, dieselCo2Prediction: $dieselCo2Prediction, dieselCh4Prediction: $dieselCh4Prediction, dieselN2oPrediction: $dieselN2oPrediction, bensinDaily: $bensinDaily, dieselDaily: $dieselDaily, co2Daily: $co2Daily, ch4Daily: $ch4Daily, n2oDaily: $n2oDaily, actualCo2Daily: $actualCo2Daily, actualCh4Daily: $actualCh4Daily, actualN2oDaily: $actualN2oDaily, recommendations: $recommendations, xaiBensin: $xaiBensin, xaiDiesel: $xaiDiesel)';
  }
}

/// @nodoc
abstract mixin class $AiReportModelCopyWith<$Res> {
  factory $AiReportModelCopyWith(
          AiReportModel value, $Res Function(AiReportModel) _then) =
      _$AiReportModelCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: "total_prediction") double totalPrediction,
      @JsonKey(name: "co2_prediction") double co2Prediction,
      @JsonKey(name: "ch4_prediction") double ch4Prediction,
      @JsonKey(name: "n2o_prediction") double n2oPrediction,
      @JsonKey(name: "diesel_prediction") double dieselPrediction,
      @JsonKey(name: "bensin_prediction") double bensinPrediction,
      @JsonKey(name: "bensin_co2_prediction") double bensinCo2Prediction,
      @JsonKey(name: "bensin_ch4_prediction") double bensinCh4Prediction,
      @JsonKey(name: "bensin_n2o_prediction") double bensinN2oPrediction,
      @JsonKey(name: "diesel_co2_prediction") double dieselCo2Prediction,
      @JsonKey(name: "diesel_ch4_prediction") double dieselCh4Prediction,
      @JsonKey(name: "diesel_n2o_prediction") double dieselN2oPrediction,
      @JsonKey(name: "bensin_daily") List<double> bensinDaily,
      @JsonKey(name: "diesel_daily") List<double> dieselDaily,
      @JsonKey(name: "co2_daily") List<double> co2Daily,
      @JsonKey(name: "ch4_daily") List<double> ch4Daily,
      @JsonKey(name: "n2o_daily") List<double> n2oDaily,
      @JsonKey(name: "actual_co2_daily") List<double> actualCo2Daily,
      @JsonKey(name: "actual_ch4_daily") List<double> actualCh4Daily,
      @JsonKey(name: "actual_n2o_daily") List<double> actualN2oDaily,
      @JsonKey(name: "recommendations")
      List<RecommendationModel> recommendations,
      @JsonKey(name: "xai_bensin") List<XaiFeatureModel> xaiBensin,
      @JsonKey(name: "xai_diesel") List<XaiFeatureModel> xaiDiesel});
}

/// @nodoc
class _$AiReportModelCopyWithImpl<$Res>
    implements $AiReportModelCopyWith<$Res> {
  _$AiReportModelCopyWithImpl(this._self, this._then);

  final AiReportModel _self;
  final $Res Function(AiReportModel) _then;

  /// Create a copy of AiReportModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? totalPrediction = null,
    Object? co2Prediction = null,
    Object? ch4Prediction = null,
    Object? n2oPrediction = null,
    Object? dieselPrediction = null,
    Object? bensinPrediction = null,
    Object? bensinCo2Prediction = null,
    Object? bensinCh4Prediction = null,
    Object? bensinN2oPrediction = null,
    Object? dieselCo2Prediction = null,
    Object? dieselCh4Prediction = null,
    Object? dieselN2oPrediction = null,
    Object? bensinDaily = null,
    Object? dieselDaily = null,
    Object? co2Daily = null,
    Object? ch4Daily = null,
    Object? n2oDaily = null,
    Object? actualCo2Daily = null,
    Object? actualCh4Daily = null,
    Object? actualN2oDaily = null,
    Object? recommendations = null,
    Object? xaiBensin = null,
    Object? xaiDiesel = null,
  }) {
    return _then(_self.copyWith(
      totalPrediction: null == totalPrediction
          ? _self.totalPrediction
          : totalPrediction // ignore: cast_nullable_to_non_nullable
              as double,
      co2Prediction: null == co2Prediction
          ? _self.co2Prediction
          : co2Prediction // ignore: cast_nullable_to_non_nullable
              as double,
      ch4Prediction: null == ch4Prediction
          ? _self.ch4Prediction
          : ch4Prediction // ignore: cast_nullable_to_non_nullable
              as double,
      n2oPrediction: null == n2oPrediction
          ? _self.n2oPrediction
          : n2oPrediction // ignore: cast_nullable_to_non_nullable
              as double,
      dieselPrediction: null == dieselPrediction
          ? _self.dieselPrediction
          : dieselPrediction // ignore: cast_nullable_to_non_nullable
              as double,
      bensinPrediction: null == bensinPrediction
          ? _self.bensinPrediction
          : bensinPrediction // ignore: cast_nullable_to_non_nullable
              as double,
      bensinCo2Prediction: null == bensinCo2Prediction
          ? _self.bensinCo2Prediction
          : bensinCo2Prediction // ignore: cast_nullable_to_non_nullable
              as double,
      bensinCh4Prediction: null == bensinCh4Prediction
          ? _self.bensinCh4Prediction
          : bensinCh4Prediction // ignore: cast_nullable_to_non_nullable
              as double,
      bensinN2oPrediction: null == bensinN2oPrediction
          ? _self.bensinN2oPrediction
          : bensinN2oPrediction // ignore: cast_nullable_to_non_nullable
              as double,
      dieselCo2Prediction: null == dieselCo2Prediction
          ? _self.dieselCo2Prediction
          : dieselCo2Prediction // ignore: cast_nullable_to_non_nullable
              as double,
      dieselCh4Prediction: null == dieselCh4Prediction
          ? _self.dieselCh4Prediction
          : dieselCh4Prediction // ignore: cast_nullable_to_non_nullable
              as double,
      dieselN2oPrediction: null == dieselN2oPrediction
          ? _self.dieselN2oPrediction
          : dieselN2oPrediction // ignore: cast_nullable_to_non_nullable
              as double,
      bensinDaily: null == bensinDaily
          ? _self.bensinDaily
          : bensinDaily // ignore: cast_nullable_to_non_nullable
              as List<double>,
      dieselDaily: null == dieselDaily
          ? _self.dieselDaily
          : dieselDaily // ignore: cast_nullable_to_non_nullable
              as List<double>,
      co2Daily: null == co2Daily
          ? _self.co2Daily
          : co2Daily // ignore: cast_nullable_to_non_nullable
              as List<double>,
      ch4Daily: null == ch4Daily
          ? _self.ch4Daily
          : ch4Daily // ignore: cast_nullable_to_non_nullable
              as List<double>,
      n2oDaily: null == n2oDaily
          ? _self.n2oDaily
          : n2oDaily // ignore: cast_nullable_to_non_nullable
              as List<double>,
      actualCo2Daily: null == actualCo2Daily
          ? _self.actualCo2Daily
          : actualCo2Daily // ignore: cast_nullable_to_non_nullable
              as List<double>,
      actualCh4Daily: null == actualCh4Daily
          ? _self.actualCh4Daily
          : actualCh4Daily // ignore: cast_nullable_to_non_nullable
              as List<double>,
      actualN2oDaily: null == actualN2oDaily
          ? _self.actualN2oDaily
          : actualN2oDaily // ignore: cast_nullable_to_non_nullable
              as List<double>,
      recommendations: null == recommendations
          ? _self.recommendations
          : recommendations // ignore: cast_nullable_to_non_nullable
              as List<RecommendationModel>,
      xaiBensin: null == xaiBensin
          ? _self.xaiBensin
          : xaiBensin // ignore: cast_nullable_to_non_nullable
              as List<XaiFeatureModel>,
      xaiDiesel: null == xaiDiesel
          ? _self.xaiDiesel
          : xaiDiesel // ignore: cast_nullable_to_non_nullable
              as List<XaiFeatureModel>,
    ));
  }
}

/// Adds pattern-matching-related methods to [AiReportModel].
extension AiReportModelPatterns on AiReportModel {
  /// A variant of `map` that fallback to returning `orElse`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_AiReportModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AiReportModel() when $default != null:
        return $default(_that);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// Callbacks receives the raw object, upcasted.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case final Subclass2 value:
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_AiReportModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AiReportModel():
        return $default(_that);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `map` that fallback to returning `null`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_AiReportModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AiReportModel() when $default != null:
        return $default(_that);
      case _:
        return null;
    }
  }

  /// A variant of `when` that fallback to an `orElse` callback.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(
            @JsonKey(name: "total_prediction") double totalPrediction,
            @JsonKey(name: "co2_prediction") double co2Prediction,
            @JsonKey(name: "ch4_prediction") double ch4Prediction,
            @JsonKey(name: "n2o_prediction") double n2oPrediction,
            @JsonKey(name: "diesel_prediction") double dieselPrediction,
            @JsonKey(name: "bensin_prediction") double bensinPrediction,
            @JsonKey(name: "bensin_co2_prediction") double bensinCo2Prediction,
            @JsonKey(name: "bensin_ch4_prediction") double bensinCh4Prediction,
            @JsonKey(name: "bensin_n2o_prediction") double bensinN2oPrediction,
            @JsonKey(name: "diesel_co2_prediction") double dieselCo2Prediction,
            @JsonKey(name: "diesel_ch4_prediction") double dieselCh4Prediction,
            @JsonKey(name: "diesel_n2o_prediction") double dieselN2oPrediction,
            @JsonKey(name: "bensin_daily") List<double> bensinDaily,
            @JsonKey(name: "diesel_daily") List<double> dieselDaily,
            @JsonKey(name: "co2_daily") List<double> co2Daily,
            @JsonKey(name: "ch4_daily") List<double> ch4Daily,
            @JsonKey(name: "n2o_daily") List<double> n2oDaily,
            @JsonKey(name: "actual_co2_daily") List<double> actualCo2Daily,
            @JsonKey(name: "actual_ch4_daily") List<double> actualCh4Daily,
            @JsonKey(name: "actual_n2o_daily") List<double> actualN2oDaily,
            @JsonKey(name: "recommendations")
            List<RecommendationModel> recommendations,
            @JsonKey(name: "xai_bensin") List<XaiFeatureModel> xaiBensin,
            @JsonKey(name: "xai_diesel") List<XaiFeatureModel> xaiDiesel)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AiReportModel() when $default != null:
        return $default(
            _that.totalPrediction,
            _that.co2Prediction,
            _that.ch4Prediction,
            _that.n2oPrediction,
            _that.dieselPrediction,
            _that.bensinPrediction,
            _that.bensinCo2Prediction,
            _that.bensinCh4Prediction,
            _that.bensinN2oPrediction,
            _that.dieselCo2Prediction,
            _that.dieselCh4Prediction,
            _that.dieselN2oPrediction,
            _that.bensinDaily,
            _that.dieselDaily,
            _that.co2Daily,
            _that.ch4Daily,
            _that.n2oDaily,
            _that.actualCo2Daily,
            _that.actualCh4Daily,
            _that.actualN2oDaily,
            _that.recommendations,
            _that.xaiBensin,
            _that.xaiDiesel);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// As opposed to `map`, this offers destructuring.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case Subclass2(:final field2):
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(
            @JsonKey(name: "total_prediction") double totalPrediction,
            @JsonKey(name: "co2_prediction") double co2Prediction,
            @JsonKey(name: "ch4_prediction") double ch4Prediction,
            @JsonKey(name: "n2o_prediction") double n2oPrediction,
            @JsonKey(name: "diesel_prediction") double dieselPrediction,
            @JsonKey(name: "bensin_prediction") double bensinPrediction,
            @JsonKey(name: "bensin_co2_prediction") double bensinCo2Prediction,
            @JsonKey(name: "bensin_ch4_prediction") double bensinCh4Prediction,
            @JsonKey(name: "bensin_n2o_prediction") double bensinN2oPrediction,
            @JsonKey(name: "diesel_co2_prediction") double dieselCo2Prediction,
            @JsonKey(name: "diesel_ch4_prediction") double dieselCh4Prediction,
            @JsonKey(name: "diesel_n2o_prediction") double dieselN2oPrediction,
            @JsonKey(name: "bensin_daily") List<double> bensinDaily,
            @JsonKey(name: "diesel_daily") List<double> dieselDaily,
            @JsonKey(name: "co2_daily") List<double> co2Daily,
            @JsonKey(name: "ch4_daily") List<double> ch4Daily,
            @JsonKey(name: "n2o_daily") List<double> n2oDaily,
            @JsonKey(name: "actual_co2_daily") List<double> actualCo2Daily,
            @JsonKey(name: "actual_ch4_daily") List<double> actualCh4Daily,
            @JsonKey(name: "actual_n2o_daily") List<double> actualN2oDaily,
            @JsonKey(name: "recommendations")
            List<RecommendationModel> recommendations,
            @JsonKey(name: "xai_bensin") List<XaiFeatureModel> xaiBensin,
            @JsonKey(name: "xai_diesel") List<XaiFeatureModel> xaiDiesel)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AiReportModel():
        return $default(
            _that.totalPrediction,
            _that.co2Prediction,
            _that.ch4Prediction,
            _that.n2oPrediction,
            _that.dieselPrediction,
            _that.bensinPrediction,
            _that.bensinCo2Prediction,
            _that.bensinCh4Prediction,
            _that.bensinN2oPrediction,
            _that.dieselCo2Prediction,
            _that.dieselCh4Prediction,
            _that.dieselN2oPrediction,
            _that.bensinDaily,
            _that.dieselDaily,
            _that.co2Daily,
            _that.ch4Daily,
            _that.n2oDaily,
            _that.actualCo2Daily,
            _that.actualCh4Daily,
            _that.actualN2oDaily,
            _that.recommendations,
            _that.xaiBensin,
            _that.xaiDiesel);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `when` that fallback to returning `null`
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(
            @JsonKey(name: "total_prediction") double totalPrediction,
            @JsonKey(name: "co2_prediction") double co2Prediction,
            @JsonKey(name: "ch4_prediction") double ch4Prediction,
            @JsonKey(name: "n2o_prediction") double n2oPrediction,
            @JsonKey(name: "diesel_prediction") double dieselPrediction,
            @JsonKey(name: "bensin_prediction") double bensinPrediction,
            @JsonKey(name: "bensin_co2_prediction") double bensinCo2Prediction,
            @JsonKey(name: "bensin_ch4_prediction") double bensinCh4Prediction,
            @JsonKey(name: "bensin_n2o_prediction") double bensinN2oPrediction,
            @JsonKey(name: "diesel_co2_prediction") double dieselCo2Prediction,
            @JsonKey(name: "diesel_ch4_prediction") double dieselCh4Prediction,
            @JsonKey(name: "diesel_n2o_prediction") double dieselN2oPrediction,
            @JsonKey(name: "bensin_daily") List<double> bensinDaily,
            @JsonKey(name: "diesel_daily") List<double> dieselDaily,
            @JsonKey(name: "co2_daily") List<double> co2Daily,
            @JsonKey(name: "ch4_daily") List<double> ch4Daily,
            @JsonKey(name: "n2o_daily") List<double> n2oDaily,
            @JsonKey(name: "actual_co2_daily") List<double> actualCo2Daily,
            @JsonKey(name: "actual_ch4_daily") List<double> actualCh4Daily,
            @JsonKey(name: "actual_n2o_daily") List<double> actualN2oDaily,
            @JsonKey(name: "recommendations")
            List<RecommendationModel> recommendations,
            @JsonKey(name: "xai_bensin") List<XaiFeatureModel> xaiBensin,
            @JsonKey(name: "xai_diesel") List<XaiFeatureModel> xaiDiesel)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AiReportModel() when $default != null:
        return $default(
            _that.totalPrediction,
            _that.co2Prediction,
            _that.ch4Prediction,
            _that.n2oPrediction,
            _that.dieselPrediction,
            _that.bensinPrediction,
            _that.bensinCo2Prediction,
            _that.bensinCh4Prediction,
            _that.bensinN2oPrediction,
            _that.dieselCo2Prediction,
            _that.dieselCh4Prediction,
            _that.dieselN2oPrediction,
            _that.bensinDaily,
            _that.dieselDaily,
            _that.co2Daily,
            _that.ch4Daily,
            _that.n2oDaily,
            _that.actualCo2Daily,
            _that.actualCh4Daily,
            _that.actualN2oDaily,
            _that.recommendations,
            _that.xaiBensin,
            _that.xaiDiesel);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _AiReportModel implements AiReportModel {
  const _AiReportModel(
      {@JsonKey(name: "total_prediction") required this.totalPrediction,
      @JsonKey(name: "co2_prediction") required this.co2Prediction,
      @JsonKey(name: "ch4_prediction") required this.ch4Prediction,
      @JsonKey(name: "n2o_prediction") required this.n2oPrediction,
      @JsonKey(name: "diesel_prediction") required this.dieselPrediction,
      @JsonKey(name: "bensin_prediction") required this.bensinPrediction,
      @JsonKey(name: "bensin_co2_prediction") required this.bensinCo2Prediction,
      @JsonKey(name: "bensin_ch4_prediction") required this.bensinCh4Prediction,
      @JsonKey(name: "bensin_n2o_prediction") required this.bensinN2oPrediction,
      @JsonKey(name: "diesel_co2_prediction") required this.dieselCo2Prediction,
      @JsonKey(name: "diesel_ch4_prediction") required this.dieselCh4Prediction,
      @JsonKey(name: "diesel_n2o_prediction") required this.dieselN2oPrediction,
      @JsonKey(name: "bensin_daily") required final List<double> bensinDaily,
      @JsonKey(name: "diesel_daily") required final List<double> dieselDaily,
      @JsonKey(name: "co2_daily") required final List<double> co2Daily,
      @JsonKey(name: "ch4_daily") required final List<double> ch4Daily,
      @JsonKey(name: "n2o_daily") required final List<double> n2oDaily,
      @JsonKey(name: "actual_co2_daily")
      required final List<double> actualCo2Daily,
      @JsonKey(name: "actual_ch4_daily")
      required final List<double> actualCh4Daily,
      @JsonKey(name: "actual_n2o_daily")
      required final List<double> actualN2oDaily,
      @JsonKey(name: "recommendations")
      required final List<RecommendationModel> recommendations,
      @JsonKey(name: "xai_bensin")
      required final List<XaiFeatureModel> xaiBensin,
      @JsonKey(name: "xai_diesel")
      required final List<XaiFeatureModel> xaiDiesel})
      : _bensinDaily = bensinDaily,
        _dieselDaily = dieselDaily,
        _co2Daily = co2Daily,
        _ch4Daily = ch4Daily,
        _n2oDaily = n2oDaily,
        _actualCo2Daily = actualCo2Daily,
        _actualCh4Daily = actualCh4Daily,
        _actualN2oDaily = actualN2oDaily,
        _recommendations = recommendations,
        _xaiBensin = xaiBensin,
        _xaiDiesel = xaiDiesel;
  factory _AiReportModel.fromJson(Map<String, dynamic> json) =>
      _$AiReportModelFromJson(json);

  @override
  @JsonKey(name: "total_prediction")
  final double totalPrediction;
  @override
  @JsonKey(name: "co2_prediction")
  final double co2Prediction;
  @override
  @JsonKey(name: "ch4_prediction")
  final double ch4Prediction;
  @override
  @JsonKey(name: "n2o_prediction")
  final double n2oPrediction;
  @override
  @JsonKey(name: "diesel_prediction")
  final double dieselPrediction;
  @override
  @JsonKey(name: "bensin_prediction")
  final double bensinPrediction;
  @override
  @JsonKey(name: "bensin_co2_prediction")
  final double bensinCo2Prediction;
  @override
  @JsonKey(name: "bensin_ch4_prediction")
  final double bensinCh4Prediction;
  @override
  @JsonKey(name: "bensin_n2o_prediction")
  final double bensinN2oPrediction;
  @override
  @JsonKey(name: "diesel_co2_prediction")
  final double dieselCo2Prediction;
  @override
  @JsonKey(name: "diesel_ch4_prediction")
  final double dieselCh4Prediction;
  @override
  @JsonKey(name: "diesel_n2o_prediction")
  final double dieselN2oPrediction;
  final List<double> _bensinDaily;
  @override
  @JsonKey(name: "bensin_daily")
  List<double> get bensinDaily {
    if (_bensinDaily is EqualUnmodifiableListView) return _bensinDaily;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_bensinDaily);
  }

  final List<double> _dieselDaily;
  @override
  @JsonKey(name: "diesel_daily")
  List<double> get dieselDaily {
    if (_dieselDaily is EqualUnmodifiableListView) return _dieselDaily;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_dieselDaily);
  }

  final List<double> _co2Daily;
  @override
  @JsonKey(name: "co2_daily")
  List<double> get co2Daily {
    if (_co2Daily is EqualUnmodifiableListView) return _co2Daily;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_co2Daily);
  }

  final List<double> _ch4Daily;
  @override
  @JsonKey(name: "ch4_daily")
  List<double> get ch4Daily {
    if (_ch4Daily is EqualUnmodifiableListView) return _ch4Daily;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_ch4Daily);
  }

  final List<double> _n2oDaily;
  @override
  @JsonKey(name: "n2o_daily")
  List<double> get n2oDaily {
    if (_n2oDaily is EqualUnmodifiableListView) return _n2oDaily;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_n2oDaily);
  }

  final List<double> _actualCo2Daily;
  @override
  @JsonKey(name: "actual_co2_daily")
  List<double> get actualCo2Daily {
    if (_actualCo2Daily is EqualUnmodifiableListView) return _actualCo2Daily;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_actualCo2Daily);
  }

  final List<double> _actualCh4Daily;
  @override
  @JsonKey(name: "actual_ch4_daily")
  List<double> get actualCh4Daily {
    if (_actualCh4Daily is EqualUnmodifiableListView) return _actualCh4Daily;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_actualCh4Daily);
  }

  final List<double> _actualN2oDaily;
  @override
  @JsonKey(name: "actual_n2o_daily")
  List<double> get actualN2oDaily {
    if (_actualN2oDaily is EqualUnmodifiableListView) return _actualN2oDaily;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_actualN2oDaily);
  }

  final List<RecommendationModel> _recommendations;
  @override
  @JsonKey(name: "recommendations")
  List<RecommendationModel> get recommendations {
    if (_recommendations is EqualUnmodifiableListView) return _recommendations;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_recommendations);
  }

  final List<XaiFeatureModel> _xaiBensin;
  @override
  @JsonKey(name: "xai_bensin")
  List<XaiFeatureModel> get xaiBensin {
    if (_xaiBensin is EqualUnmodifiableListView) return _xaiBensin;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_xaiBensin);
  }

  final List<XaiFeatureModel> _xaiDiesel;
  @override
  @JsonKey(name: "xai_diesel")
  List<XaiFeatureModel> get xaiDiesel {
    if (_xaiDiesel is EqualUnmodifiableListView) return _xaiDiesel;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_xaiDiesel);
  }

  /// Create a copy of AiReportModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$AiReportModelCopyWith<_AiReportModel> get copyWith =>
      __$AiReportModelCopyWithImpl<_AiReportModel>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$AiReportModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _AiReportModel &&
            (identical(other.totalPrediction, totalPrediction) ||
                other.totalPrediction == totalPrediction) &&
            (identical(other.co2Prediction, co2Prediction) ||
                other.co2Prediction == co2Prediction) &&
            (identical(other.ch4Prediction, ch4Prediction) ||
                other.ch4Prediction == ch4Prediction) &&
            (identical(other.n2oPrediction, n2oPrediction) ||
                other.n2oPrediction == n2oPrediction) &&
            (identical(other.dieselPrediction, dieselPrediction) ||
                other.dieselPrediction == dieselPrediction) &&
            (identical(other.bensinPrediction, bensinPrediction) ||
                other.bensinPrediction == bensinPrediction) &&
            (identical(other.bensinCo2Prediction, bensinCo2Prediction) ||
                other.bensinCo2Prediction == bensinCo2Prediction) &&
            (identical(other.bensinCh4Prediction, bensinCh4Prediction) ||
                other.bensinCh4Prediction == bensinCh4Prediction) &&
            (identical(other.bensinN2oPrediction, bensinN2oPrediction) ||
                other.bensinN2oPrediction == bensinN2oPrediction) &&
            (identical(other.dieselCo2Prediction, dieselCo2Prediction) ||
                other.dieselCo2Prediction == dieselCo2Prediction) &&
            (identical(other.dieselCh4Prediction, dieselCh4Prediction) ||
                other.dieselCh4Prediction == dieselCh4Prediction) &&
            (identical(other.dieselN2oPrediction, dieselN2oPrediction) ||
                other.dieselN2oPrediction == dieselN2oPrediction) &&
            const DeepCollectionEquality()
                .equals(other._bensinDaily, _bensinDaily) &&
            const DeepCollectionEquality()
                .equals(other._dieselDaily, _dieselDaily) &&
            const DeepCollectionEquality().equals(other._co2Daily, _co2Daily) &&
            const DeepCollectionEquality().equals(other._ch4Daily, _ch4Daily) &&
            const DeepCollectionEquality().equals(other._n2oDaily, _n2oDaily) &&
            const DeepCollectionEquality()
                .equals(other._actualCo2Daily, _actualCo2Daily) &&
            const DeepCollectionEquality()
                .equals(other._actualCh4Daily, _actualCh4Daily) &&
            const DeepCollectionEquality()
                .equals(other._actualN2oDaily, _actualN2oDaily) &&
            const DeepCollectionEquality()
                .equals(other._recommendations, _recommendations) &&
            const DeepCollectionEquality()
                .equals(other._xaiBensin, _xaiBensin) &&
            const DeepCollectionEquality()
                .equals(other._xaiDiesel, _xaiDiesel));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        totalPrediction,
        co2Prediction,
        ch4Prediction,
        n2oPrediction,
        dieselPrediction,
        bensinPrediction,
        bensinCo2Prediction,
        bensinCh4Prediction,
        bensinN2oPrediction,
        dieselCo2Prediction,
        dieselCh4Prediction,
        dieselN2oPrediction,
        const DeepCollectionEquality().hash(_bensinDaily),
        const DeepCollectionEquality().hash(_dieselDaily),
        const DeepCollectionEquality().hash(_co2Daily),
        const DeepCollectionEquality().hash(_ch4Daily),
        const DeepCollectionEquality().hash(_n2oDaily),
        const DeepCollectionEquality().hash(_actualCo2Daily),
        const DeepCollectionEquality().hash(_actualCh4Daily),
        const DeepCollectionEquality().hash(_actualN2oDaily),
        const DeepCollectionEquality().hash(_recommendations),
        const DeepCollectionEquality().hash(_xaiBensin),
        const DeepCollectionEquality().hash(_xaiDiesel)
      ]);

  @override
  String toString() {
    return 'AiReportModel(totalPrediction: $totalPrediction, co2Prediction: $co2Prediction, ch4Prediction: $ch4Prediction, n2oPrediction: $n2oPrediction, dieselPrediction: $dieselPrediction, bensinPrediction: $bensinPrediction, bensinCo2Prediction: $bensinCo2Prediction, bensinCh4Prediction: $bensinCh4Prediction, bensinN2oPrediction: $bensinN2oPrediction, dieselCo2Prediction: $dieselCo2Prediction, dieselCh4Prediction: $dieselCh4Prediction, dieselN2oPrediction: $dieselN2oPrediction, bensinDaily: $bensinDaily, dieselDaily: $dieselDaily, co2Daily: $co2Daily, ch4Daily: $ch4Daily, n2oDaily: $n2oDaily, actualCo2Daily: $actualCo2Daily, actualCh4Daily: $actualCh4Daily, actualN2oDaily: $actualN2oDaily, recommendations: $recommendations, xaiBensin: $xaiBensin, xaiDiesel: $xaiDiesel)';
  }
}

/// @nodoc
abstract mixin class _$AiReportModelCopyWith<$Res>
    implements $AiReportModelCopyWith<$Res> {
  factory _$AiReportModelCopyWith(
          _AiReportModel value, $Res Function(_AiReportModel) _then) =
      __$AiReportModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: "total_prediction") double totalPrediction,
      @JsonKey(name: "co2_prediction") double co2Prediction,
      @JsonKey(name: "ch4_prediction") double ch4Prediction,
      @JsonKey(name: "n2o_prediction") double n2oPrediction,
      @JsonKey(name: "diesel_prediction") double dieselPrediction,
      @JsonKey(name: "bensin_prediction") double bensinPrediction,
      @JsonKey(name: "bensin_co2_prediction") double bensinCo2Prediction,
      @JsonKey(name: "bensin_ch4_prediction") double bensinCh4Prediction,
      @JsonKey(name: "bensin_n2o_prediction") double bensinN2oPrediction,
      @JsonKey(name: "diesel_co2_prediction") double dieselCo2Prediction,
      @JsonKey(name: "diesel_ch4_prediction") double dieselCh4Prediction,
      @JsonKey(name: "diesel_n2o_prediction") double dieselN2oPrediction,
      @JsonKey(name: "bensin_daily") List<double> bensinDaily,
      @JsonKey(name: "diesel_daily") List<double> dieselDaily,
      @JsonKey(name: "co2_daily") List<double> co2Daily,
      @JsonKey(name: "ch4_daily") List<double> ch4Daily,
      @JsonKey(name: "n2o_daily") List<double> n2oDaily,
      @JsonKey(name: "actual_co2_daily") List<double> actualCo2Daily,
      @JsonKey(name: "actual_ch4_daily") List<double> actualCh4Daily,
      @JsonKey(name: "actual_n2o_daily") List<double> actualN2oDaily,
      @JsonKey(name: "recommendations")
      List<RecommendationModel> recommendations,
      @JsonKey(name: "xai_bensin") List<XaiFeatureModel> xaiBensin,
      @JsonKey(name: "xai_diesel") List<XaiFeatureModel> xaiDiesel});
}

/// @nodoc
class __$AiReportModelCopyWithImpl<$Res>
    implements _$AiReportModelCopyWith<$Res> {
  __$AiReportModelCopyWithImpl(this._self, this._then);

  final _AiReportModel _self;
  final $Res Function(_AiReportModel) _then;

  /// Create a copy of AiReportModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? totalPrediction = null,
    Object? co2Prediction = null,
    Object? ch4Prediction = null,
    Object? n2oPrediction = null,
    Object? dieselPrediction = null,
    Object? bensinPrediction = null,
    Object? bensinCo2Prediction = null,
    Object? bensinCh4Prediction = null,
    Object? bensinN2oPrediction = null,
    Object? dieselCo2Prediction = null,
    Object? dieselCh4Prediction = null,
    Object? dieselN2oPrediction = null,
    Object? bensinDaily = null,
    Object? dieselDaily = null,
    Object? co2Daily = null,
    Object? ch4Daily = null,
    Object? n2oDaily = null,
    Object? actualCo2Daily = null,
    Object? actualCh4Daily = null,
    Object? actualN2oDaily = null,
    Object? recommendations = null,
    Object? xaiBensin = null,
    Object? xaiDiesel = null,
  }) {
    return _then(_AiReportModel(
      totalPrediction: null == totalPrediction
          ? _self.totalPrediction
          : totalPrediction // ignore: cast_nullable_to_non_nullable
              as double,
      co2Prediction: null == co2Prediction
          ? _self.co2Prediction
          : co2Prediction // ignore: cast_nullable_to_non_nullable
              as double,
      ch4Prediction: null == ch4Prediction
          ? _self.ch4Prediction
          : ch4Prediction // ignore: cast_nullable_to_non_nullable
              as double,
      n2oPrediction: null == n2oPrediction
          ? _self.n2oPrediction
          : n2oPrediction // ignore: cast_nullable_to_non_nullable
              as double,
      dieselPrediction: null == dieselPrediction
          ? _self.dieselPrediction
          : dieselPrediction // ignore: cast_nullable_to_non_nullable
              as double,
      bensinPrediction: null == bensinPrediction
          ? _self.bensinPrediction
          : bensinPrediction // ignore: cast_nullable_to_non_nullable
              as double,
      bensinCo2Prediction: null == bensinCo2Prediction
          ? _self.bensinCo2Prediction
          : bensinCo2Prediction // ignore: cast_nullable_to_non_nullable
              as double,
      bensinCh4Prediction: null == bensinCh4Prediction
          ? _self.bensinCh4Prediction
          : bensinCh4Prediction // ignore: cast_nullable_to_non_nullable
              as double,
      bensinN2oPrediction: null == bensinN2oPrediction
          ? _self.bensinN2oPrediction
          : bensinN2oPrediction // ignore: cast_nullable_to_non_nullable
              as double,
      dieselCo2Prediction: null == dieselCo2Prediction
          ? _self.dieselCo2Prediction
          : dieselCo2Prediction // ignore: cast_nullable_to_non_nullable
              as double,
      dieselCh4Prediction: null == dieselCh4Prediction
          ? _self.dieselCh4Prediction
          : dieselCh4Prediction // ignore: cast_nullable_to_non_nullable
              as double,
      dieselN2oPrediction: null == dieselN2oPrediction
          ? _self.dieselN2oPrediction
          : dieselN2oPrediction // ignore: cast_nullable_to_non_nullable
              as double,
      bensinDaily: null == bensinDaily
          ? _self._bensinDaily
          : bensinDaily // ignore: cast_nullable_to_non_nullable
              as List<double>,
      dieselDaily: null == dieselDaily
          ? _self._dieselDaily
          : dieselDaily // ignore: cast_nullable_to_non_nullable
              as List<double>,
      co2Daily: null == co2Daily
          ? _self._co2Daily
          : co2Daily // ignore: cast_nullable_to_non_nullable
              as List<double>,
      ch4Daily: null == ch4Daily
          ? _self._ch4Daily
          : ch4Daily // ignore: cast_nullable_to_non_nullable
              as List<double>,
      n2oDaily: null == n2oDaily
          ? _self._n2oDaily
          : n2oDaily // ignore: cast_nullable_to_non_nullable
              as List<double>,
      actualCo2Daily: null == actualCo2Daily
          ? _self._actualCo2Daily
          : actualCo2Daily // ignore: cast_nullable_to_non_nullable
              as List<double>,
      actualCh4Daily: null == actualCh4Daily
          ? _self._actualCh4Daily
          : actualCh4Daily // ignore: cast_nullable_to_non_nullable
              as List<double>,
      actualN2oDaily: null == actualN2oDaily
          ? _self._actualN2oDaily
          : actualN2oDaily // ignore: cast_nullable_to_non_nullable
              as List<double>,
      recommendations: null == recommendations
          ? _self._recommendations
          : recommendations // ignore: cast_nullable_to_non_nullable
              as List<RecommendationModel>,
      xaiBensin: null == xaiBensin
          ? _self._xaiBensin
          : xaiBensin // ignore: cast_nullable_to_non_nullable
              as List<XaiFeatureModel>,
      xaiDiesel: null == xaiDiesel
          ? _self._xaiDiesel
          : xaiDiesel // ignore: cast_nullable_to_non_nullable
              as List<XaiFeatureModel>,
    ));
  }
}

/// @nodoc
mixin _$RecommendationModel {
  @JsonKey(name: "title")
  String get title;
  @JsonKey(name: "description")
  String get description;
  @JsonKey(name: "priority")
  String get priority;

  /// Create a copy of RecommendationModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $RecommendationModelCopyWith<RecommendationModel> get copyWith =>
      _$RecommendationModelCopyWithImpl<RecommendationModel>(
          this as RecommendationModel, _$identity);

  /// Serializes this RecommendationModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is RecommendationModel &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.priority, priority) ||
                other.priority == priority));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, title, description, priority);

  @override
  String toString() {
    return 'RecommendationModel(title: $title, description: $description, priority: $priority)';
  }
}

/// @nodoc
abstract mixin class $RecommendationModelCopyWith<$Res> {
  factory $RecommendationModelCopyWith(
          RecommendationModel value, $Res Function(RecommendationModel) _then) =
      _$RecommendationModelCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: "title") String title,
      @JsonKey(name: "description") String description,
      @JsonKey(name: "priority") String priority});
}

/// @nodoc
class _$RecommendationModelCopyWithImpl<$Res>
    implements $RecommendationModelCopyWith<$Res> {
  _$RecommendationModelCopyWithImpl(this._self, this._then);

  final RecommendationModel _self;
  final $Res Function(RecommendationModel) _then;

  /// Create a copy of RecommendationModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? title = null,
    Object? description = null,
    Object? priority = null,
  }) {
    return _then(_self.copyWith(
      title: null == title
          ? _self.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      priority: null == priority
          ? _self.priority
          : priority // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// Adds pattern-matching-related methods to [RecommendationModel].
extension RecommendationModelPatterns on RecommendationModel {
  /// A variant of `map` that fallback to returning `orElse`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_RecommendationModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _RecommendationModel() when $default != null:
        return $default(_that);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// Callbacks receives the raw object, upcasted.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case final Subclass2 value:
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_RecommendationModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RecommendationModel():
        return $default(_that);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `map` that fallback to returning `null`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_RecommendationModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RecommendationModel() when $default != null:
        return $default(_that);
      case _:
        return null;
    }
  }

  /// A variant of `when` that fallback to an `orElse` callback.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(
            @JsonKey(name: "title") String title,
            @JsonKey(name: "description") String description,
            @JsonKey(name: "priority") String priority)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _RecommendationModel() when $default != null:
        return $default(_that.title, _that.description, _that.priority);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// As opposed to `map`, this offers destructuring.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case Subclass2(:final field2):
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(
            @JsonKey(name: "title") String title,
            @JsonKey(name: "description") String description,
            @JsonKey(name: "priority") String priority)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RecommendationModel():
        return $default(_that.title, _that.description, _that.priority);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `when` that fallback to returning `null`
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(
            @JsonKey(name: "title") String title,
            @JsonKey(name: "description") String description,
            @JsonKey(name: "priority") String priority)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RecommendationModel() when $default != null:
        return $default(_that.title, _that.description, _that.priority);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _RecommendationModel implements RecommendationModel {
  const _RecommendationModel(
      {@JsonKey(name: "title") required this.title,
      @JsonKey(name: "description") required this.description,
      @JsonKey(name: "priority") required this.priority});
  factory _RecommendationModel.fromJson(Map<String, dynamic> json) =>
      _$RecommendationModelFromJson(json);

  @override
  @JsonKey(name: "title")
  final String title;
  @override
  @JsonKey(name: "description")
  final String description;
  @override
  @JsonKey(name: "priority")
  final String priority;

  /// Create a copy of RecommendationModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$RecommendationModelCopyWith<_RecommendationModel> get copyWith =>
      __$RecommendationModelCopyWithImpl<_RecommendationModel>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$RecommendationModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _RecommendationModel &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.priority, priority) ||
                other.priority == priority));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, title, description, priority);

  @override
  String toString() {
    return 'RecommendationModel(title: $title, description: $description, priority: $priority)';
  }
}

/// @nodoc
abstract mixin class _$RecommendationModelCopyWith<$Res>
    implements $RecommendationModelCopyWith<$Res> {
  factory _$RecommendationModelCopyWith(_RecommendationModel value,
          $Res Function(_RecommendationModel) _then) =
      __$RecommendationModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: "title") String title,
      @JsonKey(name: "description") String description,
      @JsonKey(name: "priority") String priority});
}

/// @nodoc
class __$RecommendationModelCopyWithImpl<$Res>
    implements _$RecommendationModelCopyWith<$Res> {
  __$RecommendationModelCopyWithImpl(this._self, this._then);

  final _RecommendationModel _self;
  final $Res Function(_RecommendationModel) _then;

  /// Create a copy of RecommendationModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? title = null,
    Object? description = null,
    Object? priority = null,
  }) {
    return _then(_RecommendationModel(
      title: null == title
          ? _self.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      priority: null == priority
          ? _self.priority
          : priority // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
mixin _$XaiFeatureModel {
  @JsonKey(name: "feature")
  String get feature;
  @JsonKey(name: "impact")
  double get impact;

  /// Create a copy of XaiFeatureModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $XaiFeatureModelCopyWith<XaiFeatureModel> get copyWith =>
      _$XaiFeatureModelCopyWithImpl<XaiFeatureModel>(
          this as XaiFeatureModel, _$identity);

  /// Serializes this XaiFeatureModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is XaiFeatureModel &&
            (identical(other.feature, feature) || other.feature == feature) &&
            (identical(other.impact, impact) || other.impact == impact));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, feature, impact);

  @override
  String toString() {
    return 'XaiFeatureModel(feature: $feature, impact: $impact)';
  }
}

/// @nodoc
abstract mixin class $XaiFeatureModelCopyWith<$Res> {
  factory $XaiFeatureModelCopyWith(
          XaiFeatureModel value, $Res Function(XaiFeatureModel) _then) =
      _$XaiFeatureModelCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: "feature") String feature,
      @JsonKey(name: "impact") double impact});
}

/// @nodoc
class _$XaiFeatureModelCopyWithImpl<$Res>
    implements $XaiFeatureModelCopyWith<$Res> {
  _$XaiFeatureModelCopyWithImpl(this._self, this._then);

  final XaiFeatureModel _self;
  final $Res Function(XaiFeatureModel) _then;

  /// Create a copy of XaiFeatureModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? feature = null,
    Object? impact = null,
  }) {
    return _then(_self.copyWith(
      feature: null == feature
          ? _self.feature
          : feature // ignore: cast_nullable_to_non_nullable
              as String,
      impact: null == impact
          ? _self.impact
          : impact // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// Adds pattern-matching-related methods to [XaiFeatureModel].
extension XaiFeatureModelPatterns on XaiFeatureModel {
  /// A variant of `map` that fallback to returning `orElse`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_XaiFeatureModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _XaiFeatureModel() when $default != null:
        return $default(_that);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// Callbacks receives the raw object, upcasted.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case final Subclass2 value:
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_XaiFeatureModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _XaiFeatureModel():
        return $default(_that);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `map` that fallback to returning `null`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_XaiFeatureModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _XaiFeatureModel() when $default != null:
        return $default(_that);
      case _:
        return null;
    }
  }

  /// A variant of `when` that fallback to an `orElse` callback.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(@JsonKey(name: "feature") String feature,
            @JsonKey(name: "impact") double impact)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _XaiFeatureModel() when $default != null:
        return $default(_that.feature, _that.impact);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// As opposed to `map`, this offers destructuring.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case Subclass2(:final field2):
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(@JsonKey(name: "feature") String feature,
            @JsonKey(name: "impact") double impact)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _XaiFeatureModel():
        return $default(_that.feature, _that.impact);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `when` that fallback to returning `null`
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(@JsonKey(name: "feature") String feature,
            @JsonKey(name: "impact") double impact)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _XaiFeatureModel() when $default != null:
        return $default(_that.feature, _that.impact);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _XaiFeatureModel implements XaiFeatureModel {
  const _XaiFeatureModel(
      {@JsonKey(name: "feature") required this.feature,
      @JsonKey(name: "impact") required this.impact});
  factory _XaiFeatureModel.fromJson(Map<String, dynamic> json) =>
      _$XaiFeatureModelFromJson(json);

  @override
  @JsonKey(name: "feature")
  final String feature;
  @override
  @JsonKey(name: "impact")
  final double impact;

  /// Create a copy of XaiFeatureModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$XaiFeatureModelCopyWith<_XaiFeatureModel> get copyWith =>
      __$XaiFeatureModelCopyWithImpl<_XaiFeatureModel>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$XaiFeatureModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _XaiFeatureModel &&
            (identical(other.feature, feature) || other.feature == feature) &&
            (identical(other.impact, impact) || other.impact == impact));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, feature, impact);

  @override
  String toString() {
    return 'XaiFeatureModel(feature: $feature, impact: $impact)';
  }
}

/// @nodoc
abstract mixin class _$XaiFeatureModelCopyWith<$Res>
    implements $XaiFeatureModelCopyWith<$Res> {
  factory _$XaiFeatureModelCopyWith(
          _XaiFeatureModel value, $Res Function(_XaiFeatureModel) _then) =
      __$XaiFeatureModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: "feature") String feature,
      @JsonKey(name: "impact") double impact});
}

/// @nodoc
class __$XaiFeatureModelCopyWithImpl<$Res>
    implements _$XaiFeatureModelCopyWith<$Res> {
  __$XaiFeatureModelCopyWithImpl(this._self, this._then);

  final _XaiFeatureModel _self;
  final $Res Function(_XaiFeatureModel) _then;

  /// Create a copy of XaiFeatureModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? feature = null,
    Object? impact = null,
  }) {
    return _then(_XaiFeatureModel(
      feature: null == feature
          ? _self.feature
          : feature // ignore: cast_nullable_to_non_nullable
              as String,
      impact: null == impact
          ? _self.impact
          : impact // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

// dart format on
