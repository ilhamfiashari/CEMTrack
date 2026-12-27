import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'dart:ui_web' as ui_web;

import 'package:web/web.dart' as web;

import 'scene_models.dart';

/// What `web/scene3d.js` needs from the browser.
bool get sceneModelsSupported => const [
  'OffscreenCanvas',
  'DecompressionStream',
  'WebGL2RenderingContext',
].every((name) => (web.window as JSObject).has(name));

extension type _Module(JSObject _) implements JSObject {
  external JSPromise<_Renderer> create(String url);
}

extension type _Renderer(JSObject _) implements JSObject {
  external _Result? render(
    int count,
    JSFloat32Array objects,
    JSFloat32Array view,
  );
}

extension type _Result(JSObject _) implements JSObject {
  external web.ImageBitmap get bitmap;
  external JSFloat32Array get places;
}

@JS('cemtrackScene3d')
external _Module? get _module;

/// Adds the renderer to the page the first time a scene needs it, so other
/// pages never download it.
Future<SceneModelRenderer?> loadSceneModels() async {
  if (_module == null) {
    final loaded = Completer<void>();
    final script = web.HTMLScriptElement()
      ..src = 'scene3d.js'
      ..onload = ((web.Event _) => loaded.complete()).toJS
      ..onerror = ((JSAny? _) {
        loaded.completeError(StateError('scene3d.js not found'));
      }).toJS;
    web.document.head!.append(script);
    await loaded.future;
  }
  return _WebRenderer(await _module!.create('scene3d.bin').toDart);
}

class _WebRenderer implements SceneModelRenderer {
  _WebRenderer(this._renderer);

  final _Renderer _renderer;

  @override
  SceneModelImage? render(int count, Float32List objects, Float32List view) {
    final result = _renderer.render(count, objects.toJS, view.toJS);
    if (result == null) return null;
    final image = ui_web.createImageFromImageBitmap(result.bitmap);
    // Both web renderers answer at once.
    return image is ui.Image
        // The renderer writes the next picture's places into the same array,
        // and two scenes share it while one melts into the other.
        ? (image: image, places: Float32List.fromList(result.places.toDart))
        : null;
  }
}
