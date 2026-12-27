// Server lokal untuk mencoba build web yang sudah jadi, lengkap dengan API.
//
//   flutter build web --release
//   dart run tool/local_server.dart            # http://localhost:5001
//   dart run tool/local_server.dart --port=5001 --api=http://127.0.0.1:8000
//
// `flutter run --profile/--release` tidak mendukung aturan proxy di
// web_dev_config.yaml, padahal hanya build itulah yang mulus untuk menilai
// animasi. Server ini menyajikan build/web dan meneruskan /api serta /storage
// ke backend, sehingga browser melihat satu asal dan CORS tidak berlaku.
//
// Hanya untuk komputer sendiri: terikat ke loopback dan menolak nama host
// lain (mencegah DNS rebinding dari situs yang sedang terbuka).
import 'dart:io';

const _forwarded = ['/api/', '/storage/'];
const _hopByHop = {
  'connection',
  'keep-alive',
  'transfer-encoding',
  'upgrade',
  'host',
  'content-length',
  'content-encoding',
};

const _types = {
  'html': 'text/html; charset=utf-8',
  'js': 'text/javascript; charset=utf-8',
  'mjs': 'text/javascript; charset=utf-8',
  'json': 'application/json; charset=utf-8',
  'wasm': 'application/wasm',
  'css': 'text/css; charset=utf-8',
  'png': 'image/png',
  'jpg': 'image/jpeg',
  'webp': 'image/webp',
  'svg': 'image/svg+xml',
  'ico': 'image/x-icon',
  'ttf': 'font/ttf',
  'otf': 'font/otf',
  'woff2': 'font/woff2',
};

Future<void> main(List<String> args) async {
  String option(String name, String fallback) => args
      .firstWhere(
        (a) => a.startsWith('--$name='),
        orElse: () => '--$name=$fallback',
      )
      .split('=')
      .skip(1)
      .join('=');

  final port = int.parse(option('port', '5001'));
  final api = Uri.parse(option('api', 'https://cemtrack.id'));
  final root = Directory(option('dir', 'build/web')).absolute;
  if (!File('${root.path}/index.html').existsSync()) {
    stderr.writeln(
      'Belum ada build di ${root.path}. Jalankan: flutter build web',
    );
    exit(66);
  }

  // Kebijakan CSP produksi ikut dipasang, jadi sumber yang akan diblokir di
  // cemtrack.id sudah ketahuan di sini.
  final nginx = File('../deploy/docker/nginx/cemtrack.conf');
  final csp = nginx.existsSync()
      ? RegExp(
          r'add_header Content-Security-Policy "([^"]+)"',
        ).firstMatch(nginx.readAsStringSync())?.group(1)
      : null;

  final client = HttpClient()..autoUncompress = true;
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
  stdout.writeln('CEMTrack lokal: http://localhost:$port (API: $api)');

  await for (final request in server) {
    _handle(request, client, api, root, csp).catchError((Object error) async {
      stderr.writeln('${request.method} ${request.uri.path}: $error');
      try {
        request.response.statusCode = HttpStatus.badGateway;
        await request.response.close();
      } on Object {
        // Jawabannya sudah telanjur dimulai; koneksi ditutup apa adanya.
      }
    });
  }
}

Future<void> _handle(
  HttpRequest request,
  HttpClient client,
  Uri api,
  Directory root,
  String? csp,
) async {
  final host = request.headers.host;
  if (host != 'localhost' && host != '127.0.0.1') {
    request.response.statusCode = HttpStatus.forbidden;
    return request.response.close();
  }
  if (_forwarded.any(request.uri.path.startsWith)) {
    return _forward(request, client, api);
  }
  return _serveFile(request, root, csp);
}

Future<void> _forward(HttpRequest request, HttpClient client, Uri api) async {
  final target = api.replace(
    path: request.uri.path,
    query: request.uri.hasQuery ? request.uri.query : null,
  );
  final outgoing = await client.openUrl(request.method, target);
  outgoing.followRedirects = false;
  request.headers.forEach((name, values) {
    if (_hopByHop.contains(name) || name == 'origin' || name == 'referer') {
      return;
    }
    outgoing.headers.set(name, values);
  });
  outgoing.contentLength = request.contentLength;
  await outgoing.addStream(request);

  final incoming = await outgoing.close();
  final response = request.response..statusCode = incoming.statusCode;
  incoming.headers.forEach((name, values) {
    if (!_hopByHop.contains(name)) response.headers.set(name, values);
  });
  await response.addStream(incoming);
  await response.close();
}

Future<void> _serveFile(
  HttpRequest request,
  Directory root,
  String? csp,
) async {
  final response = request.response;
  if (request.method != 'GET' && request.method != 'HEAD') {
    response.statusCode = HttpStatus.methodNotAllowed;
    return response.close();
  }

  // pathSegments sudah didekode; ".." di dalamnya ditolak, bukan dirapikan.
  final segments = request.uri.pathSegments.where((s) => s.isNotEmpty).toList();
  final unsafe = segments.any(
    (s) => s == '..' || s.contains(RegExp(r'[/\\\x00]')),
  );
  var file = File([root.path, ...segments].join('/'));
  if (unsafe || segments.isEmpty || !file.existsSync()) {
    file = File('${root.path}/index.html'); // rute milik aplikasi
  }

  final extension = file.path.split('.').last.toLowerCase();
  response.headers
    ..set(
      HttpHeaders.contentTypeHeader,
      _types[extension] ?? 'application/octet-stream',
    )
    ..set(HttpHeaders.cacheControlHeader, 'no-cache')
    ..set('X-Content-Type-Options', 'nosniff')
    ..set('Cross-Origin-Opener-Policy', 'same-origin-allow-popups');
  if (csp != null) response.headers.set('Content-Security-Policy', csp);
  if (request.method == 'GET') await response.addStream(file.openRead());
  await response.close();
}
