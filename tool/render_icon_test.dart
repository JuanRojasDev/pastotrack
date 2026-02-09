import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('render launcher icons', (tester) async {
    await _loadMaterialIconsFont();
    const size = 1024.0;

    await _renderToFile(
      tester,
      size,
      const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF1B5E20),
              Color(0xFF7AC663),
              Color(0xFFFFCF57),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
      'assets/icon/pasto_app_icon_bg.png',
    );

    await _renderToFile(
      tester,
      size,
      const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF1B5E20),
              Color(0xFF7AC663),
              Color(0xFFFFCF57),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Icon(Icons.grass, color: Colors.white, size: 620),
        ),
      ),
      'assets/icon/pasto_app_icon.png',
    );

    await _renderToFile(
      tester,
      size,
      const ColoredBox(
        color: Colors.transparent,
        child: Center(
          child: Icon(Icons.grass, color: Colors.white, size: 620),
        ),
      ),
      'assets/icon/pasto_app_icon_fg.png',
    );
  });
}

Future<void> _renderToFile(
  WidgetTester tester,
  double size,
  Widget content,
  String path,
) async {
  final boundaryKey = GlobalKey();

  await tester.pumpWidget(
    MaterialApp(
      home: RepaintBoundary(
        key: boundaryKey,
        child: SizedBox(width: size, height: size, child: content),
      ),
    ),
  );

  await tester.pumpAndSettle();

  await tester.runAsync(() async {
    final boundary = boundaryKey.currentContext?.findRenderObject()
        as RenderRepaintBoundary?;
    if (boundary == null) {
      throw Exception('Boundary not found for $path');
    }

    final image = await boundary.toImage(pixelRatio: 1.0);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) {
      throw Exception('Failed to encode PNG for $path');
    }

    final bytes = byteData.buffer.asUint8List();
    final output = File(path);
    await output.parent.create(recursive: true);
    await output.writeAsBytes(bytes);
  });
}

Future<void> _loadMaterialIconsFont() async {
  final loader = FontLoader('MaterialIcons');
  final data = await rootBundle.load(
    'assets/fonts/MaterialIcons-Regular.otf',
  );
  loader.addFont(Future.value(data));
  await loader.load();
}
