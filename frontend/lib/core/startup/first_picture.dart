import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';
import 'package:smart_emission_tracker/core/widgets/cemtrack_brand.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/living_landscape.dart';

/// Keeps the opening screen of the browser or the phone up until the first
/// Flutter frame can show the emblem and the lake, so the handover never
/// passes through an empty picture.
abstract final class FirstPicture {
  /// A slow connection does not hold the form back longer than this.
  static const patience = Duration(milliseconds: 1500);

  /// Loads what the first page shows. Never fails.
  static Future<void> load({required bool withLandscape}) => Future.wait([
    _decode(CemTrackEmblem.image),
    if (withLandscape)
      _decode(
        AssetImage(
          AtmosphereConditions(now: DateTime.now()).night
              ? AuthLandscapeGeometry.nightFor(AuthLandscapeScene.roadside)
              : AuthLandscapeGeometry.dayFor(AuthLandscapeScene.roadside),
        ),
      ),
  ]);

  /// Holds the first frame until [picture] is there. Call before `runApp`.
  static void holdFor(WidgetsBinding binding, Future<void> picture) {
    binding.deferFirstFrame();
    unawaited(
      // `then<void>` first: what arrives here may be a Future<List<void>>, and
      // `timeout` on that rejects a callback without a list at run time. In an
      // installed app that threw before runApp and nothing was ever drawn.
      picture
          .then<void>((_) {})
          .timeout(patience, onTimeout: () {})
          .whenComplete(binding.allowFirstFrame),
    );
  }

  static Future<void> _decode(ImageProvider provider) {
    final done = Completer<void>();
    final stream = provider.resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;
    void finish() {
      if (!done.isCompleted) done.complete();
      stream.removeListener(listener);
    }

    listener = ImageStreamListener(
      (info, _) {
        info.dispose();
        finish();
      },
      onError: (_, _) => finish(),
    );
    stream.addListener(listener);
    return done.future;
  }
}
