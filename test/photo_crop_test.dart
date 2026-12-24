import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:alphalift/features/profile/photo_crop_screen.dart';

/// Vytvori jednoduchy PNG (nelctverec), ktery se da otevrit.
Future<Uint8List> _png(int width, int height) async {
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawRect(
    Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    Paint()..color = Colors.red,
  );
  final image = await recorder.endRecording().toImage(width, height);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

void main() {
  testWidgets('Done returns a square avatar image', (tester) async {
    Uint8List? result;
    final bytes = (await tester.runAsync(() => _png(300, 200)))!;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await Navigator.of(context).push<Uint8List>(
                  MaterialPageRoute(
                    builder: (_) => PhotoCropScreen(imageBytes: bytes),
                  ),
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump(const Duration(milliseconds: 500));
    // Dekodovani fotky bezi mimo fake async zonu.
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();

    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(() async {
      await tester.tap(find.text('Done'));
      await Future.delayed(const Duration(milliseconds: 500));
    });
    await tester.pump(const Duration(milliseconds: 500));

    expect(result, isNotNull);
    final decoded = (await tester.runAsync(() async {
      final codec = await ui.instantiateImageCodec(result!);
      return (await codec.getNextFrame()).image;
    }))!;
    expect(decoded.width, kAvatarSizePx);
    expect(decoded.height, kAvatarSizePx);
  });

  testWidgets('close returns null', (tester) async {
    Uint8List? result = Uint8List(0);
    final bytes = (await tester.runAsync(() => _png(100, 100)))!;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await Navigator.of(context).push<Uint8List>(
                MaterialPageRoute(
                  builder: (_) => PhotoCropScreen(imageBytes: bytes),
                ),
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pump(const Duration(milliseconds: 500));
    expect(result, isNull);
  });
}
