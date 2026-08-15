// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ai_report_raw_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AiReportRawResponse {
  @JsonKey(name: "status")
  String get status;
  @JsonKey(name: "data_bensin")
  List<AiTimestepResponse> get dataBensin;
  @JsonKey(name: "data_diesel")
  List<AiTimestepResponse> get dataDiesel;
  @JsonKey(name: "scalers")
  AiReportScalers get scalers;
  @JsonKey(name: "recommendations")
  List<RecommendationModel> get recommendations;
  @JsonKey(name: "xai_bensin")
  List<XaiFeatureModel> get xaiBensin;
  @JsonKey(name: "xai_diesel")
  List<XaiFeatureModel> get xaiDiesel;

  /// Create a copy of AiReportRawResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AiReportRawResponseCopyWith<AiReportRawResponse> get copyWith =>
      _$AiReportRawResponseCopyWithImpl<AiReportRawResponse>(
          this as AiReportRawResponse, _$identity);

  /// Serializes this AiReportRawResponse to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AiReportRawResponse &&
            (identical(other.status, status) || other.status == status) &&
            const DeepCollectionEquality()
                .equals(other.dataBensin, dataBensin) &&
            const DeepCollectionEquality()
                .equals(other.dataDiesel, dataDiesel) &&
            (identical(other.scalers, scalers) || other.scalers == scalers) &&
            const DeepCollectionEquality()
                .equals(other.recommendations, recommendations) &&
            const DeepCollectionEquality().equals(other.xaiBensin, xaiBensin) &&
            const DeepCollectionEquality().equals(other.xaiDiesel, xaiDiesel));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      status,
      const DeepCollectionEquality().hash(dataBensin),
      const DeepCollectionEquality().hash(dataDiesel),
      scalers,
      const DeepCollectionEquality().hash(recommendations),
      const DeepCollectionEquality().hash(xaiBensin),
      const DeepCollectionEquality().hash(xaiDiesel));

  @override
  String toString() {
    return 'AiReportRawResponse(status: $status, dataBensin: $dataBensin, dataDiesel: $dataDiesel, scalers: $scalers, recommendations: $recommendations, xaiBensin: $xaiBensin, xaiDiesel: $xaiDiesel)';
  }
}

/// @nodoc
abstract mixin class $AiReportRawResponseCopyWith<$Res> {
  factory $AiReportRawResponseCopyWith(
          AiReportRawResponse value, $Res Function(AiReportRawResponse) _then) =
      _$AiReportRawResponseCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: "status") String status,
      @JsonKey(name: "data_bensin") List<AiTimestepResponse> dataBensin,
      @JsonKey(name: "data_diesel") List<AiTimestepResponse> dataDiesel,
      @JsonKey(name: "scalers") AiReportScalers scalers,
      @JsonKey(name: "recommendations")
      List<RecommendationModel> recommendations,
      @JsonKey(name: "xai_bensin") List<XaiFeatureModel> xaiBensin,
      @JsonKey(name: "xai_diesel") List<XaiFeatureModel> xaiDiesel});

  $AiReportScalersCopyWith<$Res> get scalers;
}

/// @nodoc
class _$AiReportRawResponseCopyWithImpl<$Res>
    implements $AiReportRawResponseCopyWith<$Res> {
  _$AiReportRawResponseCopyWithImpl(this._self, this._then);

  final AiReportRawResponse _self;
  final $Res Function(AiReportRawResponse) _then;

  /// Create a copy of AiReportRawResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? status = null,
    Object? dataBensin = null,
    Object? dataDiesel = null,
    Object? scalers = null,
    Object? recommendations = null,
    Object? xaiBensin = null,
    Object? xaiDiesel = null,
  }) {
    return _then(_self.copyWith(
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      dataBensin: null == dataBensin
          ? _self.dataBensin
          : dataBensin // ignore: cast_nullable_to_non_nullable
              as List<AiTimestepResponse>,
      dataDiesel: null == dataDiesel
          ? _self.dataDiesel
          : dataDiesel // ignore: cast_nullable_to_non_nullable
              as List<AiTimestepResponse>,
      scalers: null == scalers
          ? _self.scalers
          : scalers // ignore: cast_nullable_to_non_nullable
              as AiReportScalers,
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

  /// Create a copy of AiReportRawResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $AiReportScalersCopyWith<$Res> get scalers {
    return $AiReportScalersCopyWith<$Res>(_self.scalers, (value) {
      return _then(_self.copyWith(scalers: value));
    });
  }
}

/// Adds pattern-matching-related methods to [AiReportRawResponse].
extension AiReportRawResponsePatterns on AiReportRawResponse {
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
    TResult Function(_AiReportRawResponse value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AiReportRawResponse() when $default != null:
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
    TResult Function(_AiReportRawResponse value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AiReportRawResponse():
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
    TResult? Function(_AiReportRawResponse value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AiReportRawResponse() when $default != null:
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
            @JsonKey(name: "status") String status,
            @JsonKey(name: "data_bensin") List<AiTimestepResponse> dataBensin,
            @JsonKey(name: "data_diesel") List<AiTimestepResponse> dataDiesel,
            @JsonKey(name: "scalers") AiReportScalers scalers,
            @JsonKey(name: "recommendations")
            List<RecommendationModel> recommendations,
            @JsonKey(name: "xai_bensin") List<XaiFeatureModel> xaiBensin,
            @JsonKey(name: "xai_diesel") List<XaiFeatureModel> xaiDiesel)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AiReportRawResponse() when $default != null:
        return $default(
            _that.status,
            _that.dataBensin,
            _that.dataDiesel,
            _that.scalers,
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
            @JsonKey(name: "status") String status,
            @JsonKey(name: "data_bensin") List<AiTimestepResponse> dataBensin,
            @JsonKey(name: "data_diesel") List<AiTimestepResponse> dataDiesel,
            @JsonKey(name: "scalers") AiReportScalers scalers,
            @JsonKey(name: "recommendations")
            List<RecommendationModel> recommendations,
            @JsonKey(name: "xai_bensin") List<XaiFeatureModel> xaiBensin,
            @JsonKey(name: "xai_diesel") List<XaiFeatureModel> xaiDiesel)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AiReportRawResponse():
        return $default(
            _that.status,
            _that.dataBensin,
            _that.dataDiesel,
            _that.scalers,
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
            @JsonKey(name: "status") String status,
            @JsonKey(name: "data_bensin") List<AiTimestepResponse> dataBensin,
            @JsonKey(name: "data_diesel") List<AiTimestepResponse> dataDiesel,
            @JsonKey(name: "scalers") AiReportScalers scalers,
            @JsonKey(name: "recommendations")
            List<RecommendationModel> recommendations,
            @JsonKey(name: "xai_bensin") List<XaiFeatureModel> xaiBensin,
            @JsonKey(name: "xai_diesel") List<XaiFeatureModel> xaiDiesel)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AiReportRawResponse() when $default != null:
        return $default(
            _that.status,
            _that.dataBensin,
            _that.dataDiesel,
            _that.scalers,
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
class _AiReportRawResponse implements AiReportRawResponse {
  const _AiReportRawResponse(
      {@JsonKey(name: "status") required this.status,
      @JsonKey(name: "data_bensin")
      required final List<AiTimestepResponse> dataBensin,
      @JsonKey(name: "data_diesel")
      required final List<AiTimestepResponse> dataDiesel,
      @JsonKey(name: "scalers") required this.scalers,
      @JsonKey(name: "recommendations")
      required final List<RecommendationModel> recommendations,
      @JsonKey(name: "xai_bensin")
      required final List<XaiFeatureModel> xaiBensin,
      @JsonKey(name: "xai_diesel")
      required final List<XaiFeatureModel> xaiDiesel})
      : _dataBensin = dataBensin,
        _dataDiesel = dataDiesel,
        _recommendations = recommendations,
        _xaiBensin = xaiBensin,
        _xaiDiesel = xaiDiesel;
  factory _AiReportRawResponse.fromJson(Map<String, dynamic> json) =>
      _$AiReportRawResponseFromJson(json);

  @override
  @JsonKey(name: "status")
  final String status;
  final List<AiTimestepResponse> _dataBensin;
  @override
  @JsonKey(name: "data_bensin")
  List<AiTimestepResponse> get dataBensin {
    if (_dataBensin is EqualUnmodifiableListView) return _dataBensin;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_dataBensin);
  }

  final List<AiTimestepResponse> _dataDiesel;
  @override
  @JsonKey(name: "data_diesel")
  List<AiTimestepResponse> get dataDiesel {
    if (_dataDiesel is EqualUnmodifiableListView) return _dataDiesel;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_dataDiesel);
  }

  @override
  @JsonKey(name: "scalers")
  final AiReportScalers scalers;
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

  /// Create a copy of AiReportRawResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$AiReportRawResponseCopyWith<_AiReportRawResponse> get copyWith =>
      __$AiReportRawResponseCopyWithImpl<_AiReportRawResponse>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$AiReportRawResponseToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _AiReportRawResponse &&
            (identical(other.status, status) || other.status == status) &&
            const DeepCollectionEquality()
                .equals(other._dataBensin, _dataBensin) &&
            const DeepCollectionEquality()
                .equals(other._dataDiesel, _dataDiesel) &&
            (identical(other.scalers, scalers) || other.scalers == scalers) &&
            const DeepCollectionEquality()
                .equals(other._recommendations, _recommendations) &&
            const DeepCollectionEquality()
                .equals(other._xaiBensin, _xaiBensin) &&
            const DeepCollectionEquality()
                .equals(other._xaiDiesel, _xaiDiesel));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      status,
      const DeepCollectionEquality().hash(_dataBensin),
      const DeepCollectionEquality().hash(_dataDiesel),
      scalers,
      const DeepCollectionEquality().hash(_recommendations),
      const DeepCollectionEquality().hash(_xaiBensin),
      const DeepCollectionEquality().hash(_xaiDiesel));

  @override
  String toString() {
    return 'AiReportRawResponse(status: $status, dataBensin: $dataBensin, dataDiesel: $dataDiesel, scalers: $scalers, recommendations: $recommendations, xaiBensin: $xaiBensin, xaiDiesel: $xaiDiesel)';
  }
}

/// @nodoc
abstract mixin class _$AiReportRawResponseCopyWith<$Res>
    implements $AiReportRawResponseCopyWith<$Res> {
  factory _$AiReportRawResponseCopyWith(_AiReportRawResponse value,
          $Res Function(_AiReportRawResponse) _then) =
      __$AiReportRawResponseCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: "status") String status,
      @JsonKey(name: "data_bensin") List<AiTimestepResponse> dataBensin,
      @JsonKey(name: "data_diesel") List<AiTimestepResponse> dataDiesel,
      @JsonKey(name: "scalers") AiReportScalers scalers,
      @JsonKey(name: "recommendations")
      List<RecommendationModel> recommendations,
      @JsonKey(name: "xai_bensin") List<XaiFeatureModel> xaiBensin,
      @JsonKey(name: "xai_diesel") List<XaiFeatureModel> xaiDiesel});

  @override
  $AiReportScalersCopyWith<$Res> get scalers;
}

/// @nodoc
class __$AiReportRawResponseCopyWithImpl<$Res>
    implements _$AiReportRawResponseCopyWith<$Res> {
  __$AiReportRawResponseCopyWithImpl(this._self, this._then);

  final _AiReportRawResponse _self;
  final $Res Function(_AiReportRawResponse) _then;

  /// Create a copy of AiReportRawResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? status = null,
    Object? dataBensin = null,
    Object? dataDiesel = null,
    Object? scalers = null,
    Object? recommendations = null,
    Object? xaiBensin = null,
    Object? xaiDiesel = null,
  }) {
    return _then(_AiReportRawResponse(
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      dataBensin: null == dataBensin
          ? _self._dataBensin
          : dataBensin // ignore: cast_nullable_to_non_nullable
              as List<AiTimestepResponse>,
      dataDiesel: null == dataDiesel
          ? _self._dataDiesel
          : dataDiesel // ignore: cast_nullable_to_non_nullable
              as List<AiTimestepResponse>,
      scalers: null == scalers
          ? _self.scalers
          : scalers // ignore: cast_nullable_to_non_nullable
              as AiReportScalers,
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

  /// Create a copy of AiReportRawResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $AiReportScalersCopyWith<$Res> get scalers {
    return $AiReportScalersCopyWith<$Res>(_self.scalers, (value) {
      return _then(_self.copyWith(scalers: value));
    });
  }
}

/// @nodoc
mixin _$AiReportScalers {
  @JsonKey(name: "co2_max")
  double get co2Max;
  @JsonKey(name: "co2_min")
  double get co2Min;
  @JsonKey(name: "ch4_max")
  double get ch4Max;
  @JsonKey(name: "ch4_min")
  double get ch4Min;
  @JsonKey(name: "n2o_max")
  double get n2oMax;
  @JsonKey(name: "n2o_min")
  double get n2oMin;

  /// Create a copy of AiReportScalers
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AiReportScalersCopyWith<AiReportScalers> get copyWith =>
      _$AiReportScalersCopyWithImpl<AiReportScalers>(
          this as AiReportScalers, _$identity);

  /// Serializes this AiReportScalers to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AiReportScalers &&
            (identical(other.co2Max, co2Max) || other.co2Max == co2Max) &&
            (identical(other.co2Min, co2Min) || other.co2Min == co2Min) &&
            (identical(other.ch4Max, ch4Max) || other.ch4Max == ch4Max) &&
            (identical(other.ch4Min, ch4Min) || other.ch4Min == ch4Min) &&
            (identical(other.n2oMax, n2oMax) || other.n2oMax == n2oMax) &&
            (identical(other.n2oMin, n2oMin) || other.n2oMin == n2oMin));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, co2Max, co2Min, ch4Max, ch4Min, n2oMax, n2oMin);

  @override
  String toString() {
    return 'AiReportScalers(co2Max: $co2Max, co2Min: $co2Min, ch4Max: $ch4Max, ch4Min: $ch4Min, n2oMax: $n2oMax, n2oMin: $n2oMin)';
  }
}

/// @nodoc
abstract mixin class $AiReportScalersCopyWith<$Res> {
  factory $AiReportScalersCopyWith(
          AiReportScalers value, $Res Function(AiReportScalers) _then) =
      _$AiReportScalersCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: "co2_max") double co2Max,
      @JsonKey(name: "co2_min") double co2Min,
      @JsonKey(name: "ch4_max") double ch4Max,
      @JsonKey(name: "ch4_min") double ch4Min,
      @JsonKey(name: "n2o_max") double n2oMax,
      @JsonKey(name: "n2o_min") double n2oMin});
}

/// @nodoc
class _$AiReportScalersCopyWithImpl<$Res>
    implements $AiReportScalersCopyWith<$Res> {
  _$AiReportScalersCopyWithImpl(this._self, this._then);

  final AiReportScalers _self;
  final $Res Function(AiReportScalers) _then;

  /// Create a copy of AiReportScalers
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? co2Max = null,
    Object? co2Min = null,
    Object? ch4Max = null,
    Object? ch4Min = null,
    Object? n2oMax = null,
    Object? n2oMin = null,
  }) {
    return _then(_self.copyWith(
      co2Max: null == co2Max
          ? _self.co2Max
          : co2Max // ignore: cast_nullable_to_non_nullable
              as double,
      co2Min: null == co2Min
          ? _self.co2Min
          : co2Min // ignore: cast_nullable_to_non_nullable
              as double,
      ch4Max: null == ch4Max
          ? _self.ch4Max
          : ch4Max // ignore: cast_nullable_to_non_nullable
              as double,
      ch4Min: null == ch4Min
          ? _self.ch4Min
          : ch4Min // ignore: cast_nullable_to_non_nullable
              as double,
      n2oMax: null == n2oMax
          ? _self.n2oMax
          : n2oMax // ignore: cast_nullable_to_non_nullable
              as double,
      n2oMin: null == n2oMin
          ? _self.n2oMin
          : n2oMin // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// Adds pattern-matching-related methods to [AiReportScalers].
extension AiReportScalersPatterns on AiReportScalers {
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
    TResult Function(_AiReportScalers value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AiReportScalers() when $default != null:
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
    TResult Function(_AiReportScalers value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AiReportScalers():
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
    TResult? Function(_AiReportScalers value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AiReportScalers() when $default != null:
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
            @JsonKey(name: "co2_max") double co2Max,
            @JsonKey(name: "co2_min") double co2Min,
            @JsonKey(name: "ch4_max") double ch4Max,
            @JsonKey(name: "ch4_min") double ch4Min,
            @JsonKey(name: "n2o_max") double n2oMax,
            @JsonKey(name: "n2o_min") double n2oMin)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AiReportScalers() when $default != null:
        return $default(_that.co2Max, _that.co2Min, _that.ch4Max, _that.ch4Min,
            _that.n2oMax, _that.n2oMin);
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
            @JsonKey(name: "co2_max") double co2Max,
            @JsonKey(name: "co2_min") double co2Min,
            @JsonKey(name: "ch4_max") double ch4Max,
            @JsonKey(name: "ch4_min") double ch4Min,
            @JsonKey(name: "n2o_max") double n2oMax,
            @JsonKey(name: "n2o_min") double n2oMin)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AiReportScalers():
        return $default(_that.co2Max, _that.co2Min, _that.ch4Max, _that.ch4Min,
            _that.n2oMax, _that.n2oMin);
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
            @JsonKey(name: "co2_max") double co2Max,
            @JsonKey(name: "co2_min") double co2Min,
            @JsonKey(name: "ch4_max") double ch4Max,
            @JsonKey(name: "ch4_min") double ch4Min,
            @JsonKey(name: "n2o_max") double n2oMax,
            @JsonKey(name: "n2o_min") double n2oMin)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AiReportScalers() when $default != null:
        return $default(_that.co2Max, _that.co2Min, _that.ch4Max, _that.ch4Min,
            _that.n2oMax, _that.n2oMin);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _AiReportScalers implements AiReportScalers {
  const _AiReportScalers(
      {@JsonKey(name: "co2_max") required this.co2Max,
      @JsonKey(name: "co2_min") required this.co2Min,
      @JsonKey(name: "ch4_max") required this.ch4Max,
      @JsonKey(name: "ch4_min") required this.ch4Min,
      @JsonKey(name: "n2o_max") required this.n2oMax,
      @JsonKey(name: "n2o_min") required this.n2oMin});
  factory _AiReportScalers.fromJson(Map<String, dynamic> json) =>
      _$AiReportScalersFromJson(json);

  @override
  @JsonKey(name: "co2_max")
  final double co2Max;
  @override
  @JsonKey(name: "co2_min")
  final double co2Min;
  @override
  @JsonKey(name: "ch4_max")
  final double ch4Max;
  @override
  @JsonKey(name: "ch4_min")
  final double ch4Min;
  @override
  @JsonKey(name: "n2o_max")
  final double n2oMax;
  @override
  @JsonKey(name: "n2o_min")
  final double n2oMin;

  /// Create a copy of AiReportScalers
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$AiReportScalersCopyWith<_AiReportScalers> get copyWith =>
      __$AiReportScalersCopyWithImpl<_AiReportScalers>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$AiReportScalersToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _AiReportScalers &&
            (identical(other.co2Max, co2Max) || other.co2Max == co2Max) &&
            (identical(other.co2Min, co2Min) || other.co2Min == co2Min) &&
            (identical(other.ch4Max, ch4Max) || other.ch4Max == ch4Max) &&
            (identical(other.ch4Min, ch4Min) || other.ch4Min == ch4Min) &&
            (identical(other.n2oMax, n2oMax) || other.n2oMax == n2oMax) &&
            (identical(other.n2oMin, n2oMin) || other.n2oMin == n2oMin));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, co2Max, co2Min, ch4Max, ch4Min, n2oMax, n2oMin);

  @override
  String toString() {
    return 'AiReportScalers(co2Max: $co2Max, co2Min: $co2Min, ch4Max: $ch4Max, ch4Min: $ch4Min, n2oMax: $n2oMax, n2oMin: $n2oMin)';
  }
}

/// @nodoc
abstract mixin class _$AiReportScalersCopyWith<$Res>
    implements $AiReportScalersCopyWith<$Res> {
  factory _$AiReportScalersCopyWith(
          _AiReportScalers value, $Res Function(_AiReportScalers) _then) =
      __$AiReportScalersCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: "co2_max") double co2Max,
      @JsonKey(name: "co2_min") double co2Min,
      @JsonKey(name: "ch4_max") double ch4Max,
      @JsonKey(name: "ch4_min") double ch4Min,
      @JsonKey(name: "n2o_max") double n2oMax,
      @JsonKey(name: "n2o_min") double n2oMin});
}

/// @nodoc
class __$AiReportScalersCopyWithImpl<$Res>
    implements _$AiReportScalersCopyWith<$Res> {
  __$AiReportScalersCopyWithImpl(this._self, this._then);

  final _AiReportScalers _self;
  final $Res Function(_AiReportScalers) _then;

  /// Create a copy of AiReportScalers
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? co2Max = null,
    Object? co2Min = null,
    Object? ch4Max = null,
    Object? ch4Min = null,
    Object? n2oMax = null,
    Object? n2oMin = null,
  }) {
    return _then(_AiReportScalers(
      co2Max: null == co2Max
          ? _self.co2Max
          : co2Max // ignore: cast_nullable_to_non_nullable
              as double,
      co2Min: null == co2Min
          ? _self.co2Min
          : co2Min // ignore: cast_nullable_to_non_nullable
              as double,
      ch4Max: null == ch4Max
          ? _self.ch4Max
          : ch4Max // ignore: cast_nullable_to_non_nullable
              as double,
      ch4Min: null == ch4Min
          ? _self.ch4Min
          : ch4Min // ignore: cast_nullable_to_non_nullable
              as double,
      n2oMax: null == n2oMax
          ? _self.n2oMax
          : n2oMax // ignore: cast_nullable_to_non_nullable
              as double,
      n2oMin: null == n2oMin
          ? _self.n2oMin
          : n2oMin // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// @nodoc
mixin _$AiTimestepResponse {
  @JsonKey(name: "f1")
  double get f1;
  @JsonKey(name: "f2")
  double get f2;
  @JsonKey(name: "f3")
  double get f3;
  @JsonKey(name: "f4")
  double get f4;
  @JsonKey(name: "f5")
  double get f5;
  @JsonKey(name: "f6")
  double get f6;
  @JsonKey(name: "f7")
  double get f7;
  @JsonKey(name: "f8")
  double get f8;
  @JsonKey(name: "f9")
  double get f9;
  @JsonKey(name: "f10")
  double get f10;
  @JsonKey(name: "f11")
  double get f11;
  @JsonKey(name: "f12")
  double get f12;
  @JsonKey(name: "f13")
  double get f13;
  @JsonKey(name: "f14")
  double get f14;
  @JsonKey(name: "f15")
  double get f15;
  @JsonKey(name: "f16")
  double get f16;
  @JsonKey(name: "f17")
  double get f17;
  @JsonKey(name: "f18")
  double get f18;
  @JsonKey(name: "f19")
  double get f19;
  @JsonKey(name: "f20")
  double get f20;
  @JsonKey(name: "f21")
  double get f21;
  @JsonKey(name: "f22")
  double get f22;
  @JsonKey(name: "f23")
  double get f23;

  /// Create a copy of AiTimestepResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AiTimestepResponseCopyWith<AiTimestepResponse> get copyWith =>
      _$AiTimestepResponseCopyWithImpl<AiTimestepResponse>(
          this as AiTimestepResponse, _$identity);

  /// Serializes this AiTimestepResponse to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AiTimestepResponse &&
            (identical(other.f1, f1) || other.f1 == f1) &&
            (identical(other.f2, f2) || other.f2 == f2) &&
            (identical(other.f3, f3) || other.f3 == f3) &&
            (identical(other.f4, f4) || other.f4 == f4) &&
            (identical(other.f5, f5) || other.f5 == f5) &&
            (identical(other.f6, f6) || other.f6 == f6) &&
            (identical(other.f7, f7) || other.f7 == f7) &&
            (identical(other.f8, f8) || other.f8 == f8) &&
            (identical(other.f9, f9) || other.f9 == f9) &&
            (identical(other.f10, f10) || other.f10 == f10) &&
            (identical(other.f11, f11) || other.f11 == f11) &&
            (identical(other.f12, f12) || other.f12 == f12) &&
            (identical(other.f13, f13) || other.f13 == f13) &&
            (identical(other.f14, f14) || other.f14 == f14) &&
            (identical(other.f15, f15) || other.f15 == f15) &&
            (identical(other.f16, f16) || other.f16 == f16) &&
            (identical(other.f17, f17) || other.f17 == f17) &&
            (identical(other.f18, f18) || other.f18 == f18) &&
            (identical(other.f19, f19) || other.f19 == f19) &&
            (identical(other.f20, f20) || other.f20 == f20) &&
            (identical(other.f21, f21) || other.f21 == f21) &&
            (identical(other.f22, f22) || other.f22 == f22) &&
            (identical(other.f23, f23) || other.f23 == f23));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        f1,
        f2,
        f3,
        f4,
        f5,
        f6,
        f7,
        f8,
        f9,
        f10,
        f11,
        f12,
        f13,
        f14,
        f15,
        f16,
        f17,
        f18,
        f19,
        f20,
        f21,
        f22,
        f23
      ]);

  @override
  String toString() {
    return 'AiTimestepResponse(f1: $f1, f2: $f2, f3: $f3, f4: $f4, f5: $f5, f6: $f6, f7: $f7, f8: $f8, f9: $f9, f10: $f10, f11: $f11, f12: $f12, f13: $f13, f14: $f14, f15: $f15, f16: $f16, f17: $f17, f18: $f18, f19: $f19, f20: $f20, f21: $f21, f22: $f22, f23: $f23)';
  }
}

/// @nodoc
abstract mixin class $AiTimestepResponseCopyWith<$Res> {
  factory $AiTimestepResponseCopyWith(
          AiTimestepResponse value, $Res Function(AiTimestepResponse) _then) =
      _$AiTimestepResponseCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: "f1") double f1,
      @JsonKey(name: "f2") double f2,
      @JsonKey(name: "f3") double f3,
      @JsonKey(name: "f4") double f4,
      @JsonKey(name: "f5") double f5,
      @JsonKey(name: "f6") double f6,
      @JsonKey(name: "f7") double f7,
      @JsonKey(name: "f8") double f8,
      @JsonKey(name: "f9") double f9,
      @JsonKey(name: "f10") double f10,
      @JsonKey(name: "f11") double f11,
      @JsonKey(name: "f12") double f12,
      @JsonKey(name: "f13") double f13,
      @JsonKey(name: "f14") double f14,
      @JsonKey(name: "f15") double f15,
      @JsonKey(name: "f16") double f16,
      @JsonKey(name: "f17") double f17,
      @JsonKey(name: "f18") double f18,
      @JsonKey(name: "f19") double f19,
      @JsonKey(name: "f20") double f20,
      @JsonKey(name: "f21") double f21,
      @JsonKey(name: "f22") double f22,
      @JsonKey(name: "f23") double f23});
}

/// @nodoc
class _$AiTimestepResponseCopyWithImpl<$Res>
    implements $AiTimestepResponseCopyWith<$Res> {
  _$AiTimestepResponseCopyWithImpl(this._self, this._then);

  final AiTimestepResponse _self;
  final $Res Function(AiTimestepResponse) _then;

  /// Create a copy of AiTimestepResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? f1 = null,
    Object? f2 = null,
    Object? f3 = null,
    Object? f4 = null,
    Object? f5 = null,
    Object? f6 = null,
    Object? f7 = null,
    Object? f8 = null,
    Object? f9 = null,
    Object? f10 = null,
    Object? f11 = null,
    Object? f12 = null,
    Object? f13 = null,
    Object? f14 = null,
    Object? f15 = null,
    Object? f16 = null,
    Object? f17 = null,
    Object? f18 = null,
    Object? f19 = null,
    Object? f20 = null,
    Object? f21 = null,
    Object? f22 = null,
    Object? f23 = null,
  }) {
    return _then(_self.copyWith(
      f1: null == f1
          ? _self.f1
          : f1 // ignore: cast_nullable_to_non_nullable
              as double,
      f2: null == f2
          ? _self.f2
          : f2 // ignore: cast_nullable_to_non_nullable
              as double,
      f3: null == f3
          ? _self.f3
          : f3 // ignore: cast_nullable_to_non_nullable
              as double,
      f4: null == f4
          ? _self.f4
          : f4 // ignore: cast_nullable_to_non_nullable
              as double,
      f5: null == f5
          ? _self.f5
          : f5 // ignore: cast_nullable_to_non_nullable
              as double,
      f6: null == f6
          ? _self.f6
          : f6 // ignore: cast_nullable_to_non_nullable
              as double,
      f7: null == f7
          ? _self.f7
          : f7 // ignore: cast_nullable_to_non_nullable
              as double,
      f8: null == f8
          ? _self.f8
          : f8 // ignore: cast_nullable_to_non_nullable
              as double,
      f9: null == f9
          ? _self.f9
          : f9 // ignore: cast_nullable_to_non_nullable
              as double,
      f10: null == f10
          ? _self.f10
          : f10 // ignore: cast_nullable_to_non_nullable
              as double,
      f11: null == f11
          ? _self.f11
          : f11 // ignore: cast_nullable_to_non_nullable
              as double,
      f12: null == f12
          ? _self.f12
          : f12 // ignore: cast_nullable_to_non_nullable
              as double,
      f13: null == f13
          ? _self.f13
          : f13 // ignore: cast_nullable_to_non_nullable
              as double,
      f14: null == f14
          ? _self.f14
          : f14 // ignore: cast_nullable_to_non_nullable
              as double,
      f15: null == f15
          ? _self.f15
          : f15 // ignore: cast_nullable_to_non_nullable
              as double,
      f16: null == f16
          ? _self.f16
          : f16 // ignore: cast_nullable_to_non_nullable
              as double,
      f17: null == f17
          ? _self.f17
          : f17 // ignore: cast_nullable_to_non_nullable
              as double,
      f18: null == f18
          ? _self.f18
          : f18 // ignore: cast_nullable_to_non_nullable
              as double,
      f19: null == f19
          ? _self.f19
          : f19 // ignore: cast_nullable_to_non_nullable
              as double,
      f20: null == f20
          ? _self.f20
          : f20 // ignore: cast_nullable_to_non_nullable
              as double,
      f21: null == f21
          ? _self.f21
          : f21 // ignore: cast_nullable_to_non_nullable
              as double,
      f22: null == f22
          ? _self.f22
          : f22 // ignore: cast_nullable_to_non_nullable
              as double,
      f23: null == f23
          ? _self.f23
          : f23 // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// Adds pattern-matching-related methods to [AiTimestepResponse].
extension AiTimestepResponsePatterns on AiTimestepResponse {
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
    TResult Function(_AiTimestepResponse value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AiTimestepResponse() when $default != null:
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
    TResult Function(_AiTimestepResponse value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AiTimestepResponse():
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
    TResult? Function(_AiTimestepResponse value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AiTimestepResponse() when $default != null:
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
            @JsonKey(name: "f1") double f1,
            @JsonKey(name: "f2") double f2,
            @JsonKey(name: "f3") double f3,
            @JsonKey(name: "f4") double f4,
            @JsonKey(name: "f5") double f5,
            @JsonKey(name: "f6") double f6,
            @JsonKey(name: "f7") double f7,
            @JsonKey(name: "f8") double f8,
            @JsonKey(name: "f9") double f9,
            @JsonKey(name: "f10") double f10,
            @JsonKey(name: "f11") double f11,
            @JsonKey(name: "f12") double f12,
            @JsonKey(name: "f13") double f13,
            @JsonKey(name: "f14") double f14,
            @JsonKey(name: "f15") double f15,
            @JsonKey(name: "f16") double f16,
            @JsonKey(name: "f17") double f17,
            @JsonKey(name: "f18") double f18,
            @JsonKey(name: "f19") double f19,
            @JsonKey(name: "f20") double f20,
            @JsonKey(name: "f21") double f21,
            @JsonKey(name: "f22") double f22,
            @JsonKey(name: "f23") double f23)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AiTimestepResponse() when $default != null:
        return $default(
            _that.f1,
            _that.f2,
            _that.f3,
            _that.f4,
            _that.f5,
            _that.f6,
            _that.f7,
            _that.f8,
            _that.f9,
            _that.f10,
            _that.f11,
            _that.f12,
            _that.f13,
            _that.f14,
            _that.f15,
            _that.f16,
            _that.f17,
            _that.f18,
            _that.f19,
            _that.f20,
            _that.f21,
            _that.f22,
            _that.f23);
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
            @JsonKey(name: "f1") double f1,
            @JsonKey(name: "f2") double f2,
            @JsonKey(name: "f3") double f3,
            @JsonKey(name: "f4") double f4,
            @JsonKey(name: "f5") double f5,
            @JsonKey(name: "f6") double f6,
            @JsonKey(name: "f7") double f7,
            @JsonKey(name: "f8") double f8,
            @JsonKey(name: "f9") double f9,
            @JsonKey(name: "f10") double f10,
            @JsonKey(name: "f11") double f11,
            @JsonKey(name: "f12") double f12,
            @JsonKey(name: "f13") double f13,
            @JsonKey(name: "f14") double f14,
            @JsonKey(name: "f15") double f15,
            @JsonKey(name: "f16") double f16,
            @JsonKey(name: "f17") double f17,
            @JsonKey(name: "f18") double f18,
            @JsonKey(name: "f19") double f19,
            @JsonKey(name: "f20") double f20,
            @JsonKey(name: "f21") double f21,
            @JsonKey(name: "f22") double f22,
            @JsonKey(name: "f23") double f23)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AiTimestepResponse():
        return $default(
            _that.f1,
            _that.f2,
            _that.f3,
            _that.f4,
            _that.f5,
            _that.f6,
            _that.f7,
            _that.f8,
            _that.f9,
            _that.f10,
            _that.f11,
            _that.f12,
            _that.f13,
            _that.f14,
            _that.f15,
            _that.f16,
            _that.f17,
            _that.f18,
            _that.f19,
            _that.f20,
            _that.f21,
            _that.f22,
            _that.f23);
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
            @JsonKey(name: "f1") double f1,
            @JsonKey(name: "f2") double f2,
            @JsonKey(name: "f3") double f3,
            @JsonKey(name: "f4") double f4,
            @JsonKey(name: "f5") double f5,
            @JsonKey(name: "f6") double f6,
            @JsonKey(name: "f7") double f7,
            @JsonKey(name: "f8") double f8,
            @JsonKey(name: "f9") double f9,
            @JsonKey(name: "f10") double f10,
            @JsonKey(name: "f11") double f11,
            @JsonKey(name: "f12") double f12,
            @JsonKey(name: "f13") double f13,
            @JsonKey(name: "f14") double f14,
            @JsonKey(name: "f15") double f15,
            @JsonKey(name: "f16") double f16,
            @JsonKey(name: "f17") double f17,
            @JsonKey(name: "f18") double f18,
            @JsonKey(name: "f19") double f19,
            @JsonKey(name: "f20") double f20,
            @JsonKey(name: "f21") double f21,
            @JsonKey(name: "f22") double f22,
            @JsonKey(name: "f23") double f23)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AiTimestepResponse() when $default != null:
        return $default(
            _that.f1,
            _that.f2,
            _that.f3,
            _that.f4,
            _that.f5,
            _that.f6,
            _that.f7,
            _that.f8,
            _that.f9,
            _that.f10,
            _that.f11,
            _that.f12,
            _that.f13,
            _that.f14,
            _that.f15,
            _that.f16,
            _that.f17,
            _that.f18,
            _that.f19,
            _that.f20,
            _that.f21,
            _that.f22,
            _that.f23);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _AiTimestepResponse implements AiTimestepResponse {
  const _AiTimestepResponse(
      {@JsonKey(name: "f1") required this.f1,
      @JsonKey(name: "f2") required this.f2,
      @JsonKey(name: "f3") required this.f3,
      @JsonKey(name: "f4") required this.f4,
      @JsonKey(name: "f5") required this.f5,
      @JsonKey(name: "f6") required this.f6,
      @JsonKey(name: "f7") required this.f7,
      @JsonKey(name: "f8") required this.f8,
      @JsonKey(name: "f9") required this.f9,
      @JsonKey(name: "f10") required this.f10,
      @JsonKey(name: "f11") required this.f11,
      @JsonKey(name: "f12") required this.f12,
      @JsonKey(name: "f13") required this.f13,
      @JsonKey(name: "f14") required this.f14,
      @JsonKey(name: "f15") required this.f15,
      @JsonKey(name: "f16") required this.f16,
      @JsonKey(name: "f17") required this.f17,
      @JsonKey(name: "f18") required this.f18,
      @JsonKey(name: "f19") required this.f19,
      @JsonKey(name: "f20") required this.f20,
      @JsonKey(name: "f21") required this.f21,
      @JsonKey(name: "f22") required this.f22,
      @JsonKey(name: "f23") required this.f23});
  factory _AiTimestepResponse.fromJson(Map<String, dynamic> json) =>
      _$AiTimestepResponseFromJson(json);

  @override
  @JsonKey(name: "f1")
  final double f1;
  @override
  @JsonKey(name: "f2")
  final double f2;
  @override
  @JsonKey(name: "f3")
  final double f3;
  @override
  @JsonKey(name: "f4")
  final double f4;
  @override
  @JsonKey(name: "f5")
  final double f5;
  @override
  @JsonKey(name: "f6")
  final double f6;
  @override
  @JsonKey(name: "f7")
  final double f7;
  @override
  @JsonKey(name: "f8")
  final double f8;
  @override
  @JsonKey(name: "f9")
  final double f9;
  @override
  @JsonKey(name: "f10")
  final double f10;
  @override
  @JsonKey(name: "f11")
  final double f11;
  @override
  @JsonKey(name: "f12")
  final double f12;
  @override
  @JsonKey(name: "f13")
  final double f13;
  @override
  @JsonKey(name: "f14")
  final double f14;
  @override
  @JsonKey(name: "f15")
  final double f15;
  @override
  @JsonKey(name: "f16")
  final double f16;
  @override
  @JsonKey(name: "f17")
  final double f17;
  @override
  @JsonKey(name: "f18")
  final double f18;
  @override
  @JsonKey(name: "f19")
  final double f19;
  @override
  @JsonKey(name: "f20")
  final double f20;
  @override
  @JsonKey(name: "f21")
  final double f21;
  @override
  @JsonKey(name: "f22")
  final double f22;
  @override
  @JsonKey(name: "f23")
  final double f23;

  /// Create a copy of AiTimestepResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$AiTimestepResponseCopyWith<_AiTimestepResponse> get copyWith =>
      __$AiTimestepResponseCopyWithImpl<_AiTimestepResponse>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$AiTimestepResponseToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _AiTimestepResponse &&
            (identical(other.f1, f1) || other.f1 == f1) &&
            (identical(other.f2, f2) || other.f2 == f2) &&
            (identical(other.f3, f3) || other.f3 == f3) &&
            (identical(other.f4, f4) || other.f4 == f4) &&
            (identical(other.f5, f5) || other.f5 == f5) &&
            (identical(other.f6, f6) || other.f6 == f6) &&
            (identical(other.f7, f7) || other.f7 == f7) &&
            (identical(other.f8, f8) || other.f8 == f8) &&
            (identical(other.f9, f9) || other.f9 == f9) &&
            (identical(other.f10, f10) || other.f10 == f10) &&
            (identical(other.f11, f11) || other.f11 == f11) &&
            (identical(other.f12, f12) || other.f12 == f12) &&
            (identical(other.f13, f13) || other.f13 == f13) &&
            (identical(other.f14, f14) || other.f14 == f14) &&
            (identical(other.f15, f15) || other.f15 == f15) &&
            (identical(other.f16, f16) || other.f16 == f16) &&
            (identical(other.f17, f17) || other.f17 == f17) &&
            (identical(other.f18, f18) || other.f18 == f18) &&
            (identical(other.f19, f19) || other.f19 == f19) &&
            (identical(other.f20, f20) || other.f20 == f20) &&
            (identical(other.f21, f21) || other.f21 == f21) &&
            (identical(other.f22, f22) || other.f22 == f22) &&
            (identical(other.f23, f23) || other.f23 == f23));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        f1,
        f2,
        f3,
        f4,
        f5,
        f6,
        f7,
        f8,
        f9,
        f10,
        f11,
        f12,
        f13,
        f14,
        f15,
        f16,
        f17,
        f18,
        f19,
        f20,
        f21,
        f22,
        f23
      ]);

  @override
  String toString() {
    return 'AiTimestepResponse(f1: $f1, f2: $f2, f3: $f3, f4: $f4, f5: $f5, f6: $f6, f7: $f7, f8: $f8, f9: $f9, f10: $f10, f11: $f11, f12: $f12, f13: $f13, f14: $f14, f15: $f15, f16: $f16, f17: $f17, f18: $f18, f19: $f19, f20: $f20, f21: $f21, f22: $f22, f23: $f23)';
  }
}

/// @nodoc
abstract mixin class _$AiTimestepResponseCopyWith<$Res>
    implements $AiTimestepResponseCopyWith<$Res> {
  factory _$AiTimestepResponseCopyWith(
          _AiTimestepResponse value, $Res Function(_AiTimestepResponse) _then) =
      __$AiTimestepResponseCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: "f1") double f1,
      @JsonKey(name: "f2") double f2,
      @JsonKey(name: "f3") double f3,
      @JsonKey(name: "f4") double f4,
      @JsonKey(name: "f5") double f5,
      @JsonKey(name: "f6") double f6,
      @JsonKey(name: "f7") double f7,
      @JsonKey(name: "f8") double f8,
      @JsonKey(name: "f9") double f9,
      @JsonKey(name: "f10") double f10,
      @JsonKey(name: "f11") double f11,
      @JsonKey(name: "f12") double f12,
      @JsonKey(name: "f13") double f13,
      @JsonKey(name: "f14") double f14,
      @JsonKey(name: "f15") double f15,
      @JsonKey(name: "f16") double f16,
      @JsonKey(name: "f17") double f17,
      @JsonKey(name: "f18") double f18,
      @JsonKey(name: "f19") double f19,
      @JsonKey(name: "f20") double f20,
      @JsonKey(name: "f21") double f21,
      @JsonKey(name: "f22") double f22,
      @JsonKey(name: "f23") double f23});
}

/// @nodoc
class __$AiTimestepResponseCopyWithImpl<$Res>
    implements _$AiTimestepResponseCopyWith<$Res> {
  __$AiTimestepResponseCopyWithImpl(this._self, this._then);

  final _AiTimestepResponse _self;
  final $Res Function(_AiTimestepResponse) _then;

  /// Create a copy of AiTimestepResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? f1 = null,
    Object? f2 = null,
    Object? f3 = null,
    Object? f4 = null,
    Object? f5 = null,
    Object? f6 = null,
    Object? f7 = null,
    Object? f8 = null,
    Object? f9 = null,
    Object? f10 = null,
    Object? f11 = null,
    Object? f12 = null,
    Object? f13 = null,
    Object? f14 = null,
    Object? f15 = null,
    Object? f16 = null,
    Object? f17 = null,
    Object? f18 = null,
    Object? f19 = null,
    Object? f20 = null,
    Object? f21 = null,
    Object? f22 = null,
    Object? f23 = null,
  }) {
    return _then(_AiTimestepResponse(
      f1: null == f1
          ? _self.f1
          : f1 // ignore: cast_nullable_to_non_nullable
              as double,
      f2: null == f2
          ? _self.f2
          : f2 // ignore: cast_nullable_to_non_nullable
              as double,
      f3: null == f3
          ? _self.f3
          : f3 // ignore: cast_nullable_to_non_nullable
              as double,
      f4: null == f4
          ? _self.f4
          : f4 // ignore: cast_nullable_to_non_nullable
              as double,
      f5: null == f5
          ? _self.f5
          : f5 // ignore: cast_nullable_to_non_nullable
              as double,
      f6: null == f6
          ? _self.f6
          : f6 // ignore: cast_nullable_to_non_nullable
              as double,
      f7: null == f7
          ? _self.f7
          : f7 // ignore: cast_nullable_to_non_nullable
              as double,
      f8: null == f8
          ? _self.f8
          : f8 // ignore: cast_nullable_to_non_nullable
              as double,
      f9: null == f9
          ? _self.f9
          : f9 // ignore: cast_nullable_to_non_nullable
              as double,
      f10: null == f10
          ? _self.f10
          : f10 // ignore: cast_nullable_to_non_nullable
              as double,
      f11: null == f11
          ? _self.f11
          : f11 // ignore: cast_nullable_to_non_nullable
              as double,
      f12: null == f12
          ? _self.f12
          : f12 // ignore: cast_nullable_to_non_nullable
              as double,
      f13: null == f13
          ? _self.f13
          : f13 // ignore: cast_nullable_to_non_nullable
              as double,
      f14: null == f14
          ? _self.f14
          : f14 // ignore: cast_nullable_to_non_nullable
              as double,
      f15: null == f15
          ? _self.f15
          : f15 // ignore: cast_nullable_to_non_nullable
              as double,
      f16: null == f16
          ? _self.f16
          : f16 // ignore: cast_nullable_to_non_nullable
              as double,
      f17: null == f17
          ? _self.f17
          : f17 // ignore: cast_nullable_to_non_nullable
              as double,
      f18: null == f18
          ? _self.f18
          : f18 // ignore: cast_nullable_to_non_nullable
              as double,
      f19: null == f19
          ? _self.f19
          : f19 // ignore: cast_nullable_to_non_nullable
              as double,
      f20: null == f20
          ? _self.f20
          : f20 // ignore: cast_nullable_to_non_nullable
              as double,
      f21: null == f21
          ? _self.f21
          : f21 // ignore: cast_nullable_to_non_nullable
              as double,
      f22: null == f22
          ? _self.f22
          : f22 // ignore: cast_nullable_to_non_nullable
              as double,
      f23: null == f23
          ? _self.f23
          : f23 // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

// dart format on
