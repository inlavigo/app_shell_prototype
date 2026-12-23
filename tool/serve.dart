// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'dart:async';
import 'dart:io';

/// Serves the web build. Unlike the server of `flutter run` it answers every
/// path of the app with the app, so deep links can be opened from the address
/// bar.
Future<void> main(List<String> args) async {
  final port = args.isEmpty ? 8080 : int.parse(args.first);
  final root = Directory('build/web').absolute;
  if (!root.existsSync()) {
    stderr.writeln('Run "flutter build web" first.');
    exit(1);
  }

  // Only what is in this list is served, and links are not followed. So no
  // path leads out of the folder.
  final files = {
    for (final file
        in root.listSync(recursive: true, followLinks: false).whereType<File>())
      file.path.substring(root.path.length + 1): file,
  };

  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
  stdout.writeln('http://localhost:$port');

  // A large file must not keep the other requests waiting
  await for (final request in server) {
    unawaited(_answer(request, files));
  }
}

// .............................................................................
const _index = 'index.html';

const _types = {
  'html': 'text/html; charset=utf-8',
  'js': 'text/javascript',
  'mjs': 'text/javascript',
  'json': 'application/json',
  'map': 'application/json',
  'wasm': 'application/wasm',
  'css': 'text/css',
  'txt': 'text/plain; charset=utf-8',
  'png': 'image/png',
  'ico': 'image/x-icon',
  'svg': 'image/svg+xml',
  'ttf': 'font/ttf',
  'otf': 'font/otf',
};

// .............................................................................
Future<void> _answer(HttpRequest request, Map<String, File> files) async {
  final response = request.response;
  final path = request.uri.pathSegments.join('/');

  // A path with a dot in its last part asks for a file, any other for a
  // place of the app.
  final isFile = request.uri.pathSegments.lastOrNull?.contains('.') ?? false;
  final file = files[path] ?? (isFile ? null : files[_index]);

  try {
    if (file == null) {
      response.statusCode = HttpStatus.notFound;
    } else {
      final extension = file.path.split('.').last;
      response.headers
        ..set('content-type', _types[extension] ?? 'application/octet-stream')
        ..set('cache-control', 'no-cache');
      await response.addStream(file.openRead());
    }
    await response.close();
  } catch (_) {
    // The browser has gone away. There is nobody to answer.
  }
}
