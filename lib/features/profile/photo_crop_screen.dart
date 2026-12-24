import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../core/theme.dart';

/// Velikost vysledne profilovky v pixelech (ctverec).
const int kAvatarSizePx = 512;

/// Obrazovka pro vyber vyrezu profilovky: fotku posunes a priblizis tak,
/// aby to, co chces mit v kruhu, bylo uprostred. Vrati PNG ctverec
/// ([kAvatarSizePx] px), nebo `null` pri zruseni.
class PhotoCropScreen extends StatefulWidget {
  const PhotoCropScreen({super.key, required this.imageBytes});

  final Uint8List imageBytes;

  @override
  State<PhotoCropScreen> createState() => _PhotoCropScreenState();
}

class _PhotoCropScreenState extends State<PhotoCropScreen> {
  final _boundaryKey = GlobalKey();
  final _transform = TransformationController();
  ui.Image? _image;
  bool _centered = false;
  bool _saving = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _decode();
  }

  @override
  void dispose() {
    _transform.dispose();
    _image?.dispose();
    super.dispose();
  }

  Future<void> _decode() async {
    try {
      final codec = await ui.instantiateImageCodec(widget.imageBytes);
      final frame = await codec.getNextFrame();
      if (!mounted) {
        frame.image.dispose();
        return;
      }
      setState(() => _image = frame.image);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  /// Rozmery fotky tak, aby jeji kratsi strana vyplnila celou plochu.
  Size _childSize(double side) {
    final image = _image!;
    final scale =
        side / (image.width < image.height ? image.width : image.height);
    return Size(image.width * scale, image.height * scale);
  }

  void _center(double side) {
    final child = _childSize(side);
    _transform.value = Matrix4.translationValues(
      (side - child.width) / 2,
      (side - child.height) / 2,
      0,
    );
  }

  Future<void> _done() async {
    final boundary =
        _boundaryKey.currentContext?.findRenderObject()
            as RenderRepaintBoundary?;
    if (boundary == null || _saving) return;
    setState(() => _saving = true);
    try {
      final side = boundary.size.width;
      final captured = await boundary.toImage(pixelRatio: kAvatarSizePx / side);
      final data = await captured.toByteData(format: ui.ImageByteFormat.png);
      captured.dispose();
      if (!mounted) return;
      Navigator.of(context).pop(data!.buffer.asUint8List());
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not crop the photo.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('Move and zoom'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
        ),
        actions: [
          TextButton(
            onPressed: _image == null || _saving ? null : _done,
            child: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Done'),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: _failed
              ? const Text(
                  'This image cannot be opened.',
                  style: TextStyle(color: AppTheme.textMuted),
                )
              : _image == null
              ? const CircularProgressIndicator()
              : LayoutBuilder(
                  builder: (context, constraints) {
                    // Misto pro napovedu pod ctvercem, aby se obsah vzdy vesel.
                    final side = (constraints.maxHeight - 80).clamp(
                      120.0,
                      constraints.maxWidth,
                    );
                    final child = _childSize(side);
                    // Pri prvnim sestaveni vycentruje fotku.
                    if (!_centered) {
                      _centered = true;
                      _center(side);
                    }
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: side,
                          height: side,
                          child: Stack(
                            children: [
                              RepaintBoundary(
                                key: _boundaryKey,
                                child: ClipRect(
                                  child: InteractiveViewer(
                                    transformationController: _transform,
                                    constrained: false,
                                    minScale: 1,
                                    maxScale: 6,
                                    boundaryMargin: EdgeInsets.zero,
                                    child: SizedBox(
                                      width: child.width,
                                      height: child.height,
                                      child: Image.memory(
                                        widget.imageBytes,
                                        fit: BoxFit.fill,
                                        filterQuality: FilterQuality.medium,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              // Kruh je jen nahled – do vysledku se nepise.
                              IgnorePointer(
                                child: CustomPaint(
                                  size: Size.square(side),
                                  painter: _CircleMaskPainter(),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.fromLTRB(24, 20, 24, 0),
                          child: Text(
                            'Drag and pinch so that what you want to show '
                            'is inside the circle.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: AppTheme.textMuted,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
        ),
      ),
    );
  }
}

/// Ztmavi vse mimo kruh a nakresli jeho okraj.
class _CircleMaskPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final circle = Path()..addOval(rect.deflate(8));
    final mask = Path.combine(
      PathOperation.difference,
      Path()..addRect(rect),
      circle,
    );
    canvas.drawPath(mask, Paint()..color = Colors.black.withValues(alpha: 0.6));
    canvas.drawPath(
      circle,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white.withValues(alpha: 0.85),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
