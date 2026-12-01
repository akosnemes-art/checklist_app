part of 'main.dart';

enum _MeltdownKind { shard, wire, text, pixel, corruption }

typedef _MeltdownPose = ({double opacity, Offset shift, Offset scale});
typedef _MeltdownKeyframe = ({double time, _MeltdownPose pose});

// Native rendering of the supplied Meltdown V3 layers on a transparent ground.
class _CyberpunkMeltdown extends CustomPainter {
  _CyberpunkMeltdown(this.frame, {required this.motion})
      : super(repaint: frame);

  final ValueListenable<int> frame;
  final bool motion;

  static const speed = .9;
  static const intensity = .55;
  static const glitchIntensity = .33;
  static const pixelSize = 2.0;
  static const bloom = 6.0;
  static const fragmentDensity = 75;
  static const pixelDensity = 29;

  static const _primary = _cyberpunkRed;
  static const _accent = _cyberpunkCreateRed;
  static const _secondary = Color(0xFFFF7881);
  static const _dark = Color(0xFF380812);

  static final _pieces = _makePieces();
  static final _stripes = ui.Gradient.linear(
    Offset.zero,
    const Offset(0, 35),
    const [
      Colors.transparent,
      Colors.transparent,
      _primary,
      _primary,
      Colors.transparent,
      Colors.transparent,
      _secondary,
      _secondary,
      Colors.transparent,
      Colors.transparent,
      _primary,
      _primary,
      _accent,
      _accent,
      Colors.transparent,
      Colors.transparent,
    ],
    const [
      0,
      3 / 35,
      3 / 35,
      5 / 35,
      5 / 35,
      9 / 35,
      9 / 35,
      10 / 35,
      10 / 35,
      17 / 35,
      17 / 35,
      23 / 35,
      23 / 35,
      25 / 35,
      25 / 35,
      1,
    ],
    TileMode.repeated,
  );

  static final _corruption = _tile(6 * pixelSize, [_dark, _primary, _accent]);
  static final _checkerboards = [_primary, _accent, _secondary, _dark]
      .map((colour) => _tile(4 * pixelSize, [colour, colour]))
      .toList(growable: false);

  static ui.ImageShader _tile(double side, List<Color> colours) {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final half = side / 2;
    final paint = Paint()..isAntiAlias = false;
    canvas.drawRect(Offset.zero & Size.square(half), paint..color = colours[0]);
    canvas.drawRect(
        Offset(half, half) & Size.square(half), paint..color = colours[1]);
    if (colours.length == 3) {
      canvas.drawRect(
          Offset(0, half) & Size.square(half), paint..color = colours[2]);
    }
    final picture = recorder.endRecording();
    final image = picture.toImageSync(side.toInt(), side.toInt());
    picture.dispose();
    final shader = ui.ImageShader(image, TileMode.repeated, TileMode.repeated,
        Matrix4.identity().storage);
    image.dispose();
    return shader;
  }

  static List<_MeltdownPiece> _makePieces() {
    var seed = 741;
    double range(double low, double high) {
      seed = (seed * 1664525 + 1013904223) & 0xFFFFFFFF;
      return low + (high - low) * seed / 4294967296;
    }

    final pieces = <_MeltdownPiece>[];
    _MeltdownPiece piece(
        _MeltdownKind kind, double x, double y, double width, double height) {
      final period = range(1.8, 6) / speed;
      final delay = range(0, 15);
      final alpha = range(.2, 1);
      final shift = Offset(range(-15, 15), range(-10, 10));
      final colour = range(0, 4).floor();
      final threshold = range(0, 100);
      return _MeltdownPiece(kind, Offset(x / 100, y / 100), Size(width, height),
          period, delay, alpha, shift, colour, threshold);
    }

    final clusters =
        List.generate(12, (_) => Offset(range(3, 94), range(-8, 95)));
    for (var index = 0; index < 60; index++) {
      final cluster = clusters[index % clusters.length];
      final shard = piece(
          _MeltdownKind.shard,
          ((cluster.dx + range(-9, 9)) / 3).round() * 3.0,
          cluster.dy + range(-9, 15),
          range(1, 6),
          range(4, 24));
      if (shard.threshold <= fragmentDensity) pieces.add(shard);
    }
    for (var index = 0; index < 18; index++) {
      pieces.add(piece(_MeltdownKind.wire, (range(0, 90) / 5).round() * 5.0,
          (range(0, 90) / 5).round() * 5.0, range(4, 20), range(4, 30)));
    }
    for (var index = 0; index < 18; index++) {
      final text = piece(_MeltdownKind.text, range(2, 90), range(2, 98), 0, 0);
      final prefix = ['0x', '//', 'A', '::'][range(0, 4).floor()];
      final hex = range(1000, 99999).floor().toRadixString(16).toUpperCase();
      text.glyphs = {
        for (final opacity in [.1, .8, .4])
          opacity: TextPainter(
            text: TextSpan(
              text: '$prefix$hex',
              style: TextStyle(
                color: _primary.withValues(alpha: opacity * intensity),
                fontSize: 5,
                fontFamily: 'monospace',
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout(),
      };
      pieces.add(text);
    }
    final pixelClusters =
        List.generate(20, (_) => Offset(range(0, 98), range(0, 98)));
    for (final kind in [_MeltdownKind.pixel, _MeltdownKind.corruption]) {
      final checker = kind == _MeltdownKind.pixel;
      for (var index = 0; index < (checker ? 60 : 24); index++) {
        final cluster = pixelClusters[index % pixelClusters.length];
        final pixel = piece(
          kind,
          cluster.dx + (checker ? range(-5, 5) : range(-3, 3)),
          cluster.dy + (checker ? range(-4, 4) : range(-3, 3)),
          checker ? range(4, 15) : range(8, 26),
          checker ? range(4, 19) : range(8, 30),
        );
        if (pixel.threshold <= pixelDensity) pieces.add(pixel);
      }
    }
    return pieces;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final seconds = frame.value * _cyberpunkFrameInterval.inMilliseconds / 1000;
    final phase = (seconds * speed / 12.7) % 1;
    final phaseScale = _meltdownSample(phase, _shardPhase, 0).scale;
    final paint = Paint();
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(phaseScale.dx, phaseScale.dy);
    canvas.translate(-size.width / 2, -size.height / 2);

    var drawingShards = true;
    for (final piece in _pieces) {
      final kind = piece.kind;
      if (drawingShards && kind != _MeltdownKind.shard) {
        canvas.restore();
        drawingShards = false;
      }
      if (!motion &&
          (kind == _MeltdownKind.pixel || kind == _MeltdownKind.corruption)) {
        continue;
      }
      final pose = piece.at(seconds);
      final opacity = pose.opacity * intensity;
      if (opacity == 0) continue;

      final origin = Offset(
          piece.position.dx * size.width, piece.position.dy * size.height);
      if (kind == _MeltdownKind.text) {
        piece.glyphs![pose.opacity]!.paint(canvas, origin + pose.shift);
        continue;
      }

      final relative =
          kind == _MeltdownKind.shard || kind == _MeltdownKind.wire;
      final extent = relative
          ? Size(piece.extent.width * size.width / 100,
              piece.extent.height * size.height / 100)
          : piece.extent * pixelSize;
      final bounds = Offset.zero & extent;
      canvas.save();
      final anchor = relative ? bounds.center : Offset.zero;
      final translation = origin + pose.shift + anchor;
      canvas.translate(translation.dx, translation.dy);
      canvas.scale(pose.scale.dx, pose.scale.dy);
      canvas.translate(-anchor.dx, -anchor.dy);
      paint
        ..shader = null
        ..maskFilter = null
        ..style = PaintingStyle.fill
        ..isAntiAlias = relative;

      switch (kind) {
        case _MeltdownKind.shard:
          canvas.drawRect(
            bounds,
            paint
              ..color = _primary.withValues(alpha: opacity * .24)
              ..maskFilter = MaskFilter.blur(
                  BlurStyle.outer, ui.Shadow.convertRadiusToSigma(bloom)),
          );
          canvas.drawRect(
            bounds,
            paint
              ..maskFilter = null
              ..color = Colors.white.withValues(alpha: opacity)
              ..shader = _stripes,
          );
        case _MeltdownKind.wire:
          canvas.drawRect(
            bounds.deflate(.5),
            paint
              ..color = _primary.withValues(alpha: opacity * .24)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1,
          );
        case _MeltdownKind.pixel:
          canvas.drawRect(
            bounds,
            paint
              ..color = Colors.white.withValues(alpha: opacity)
              ..shader = _checkerboards[piece.colour],
          );
        case _MeltdownKind.corruption:
          final path = Path()
            ..lineTo(extent.width * .7, 0)
            ..lineTo(extent.width * .7, extent.height * .3)
            ..lineTo(extent.width, extent.height * .3)
            ..lineTo(extent.width, extent.height)
            ..lineTo(extent.width * .3, extent.height)
            ..lineTo(extent.width * .3, extent.height * .65)
            ..lineTo(0, extent.height * .65)
            ..close();
          canvas.drawPath(
            path,
            paint
              ..color = Colors.white.withValues(alpha: opacity)
              ..shader = _corruption,
          );
        case _MeltdownKind.text:
          break;
      }
      canvas.restore();
    }
    if (drawingShards) canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CyberpunkMeltdown oldDelegate) =>
      frame != oldDelegate.frame || motion != oldDelegate.motion;
}

_MeltdownKeyframe _meltdownKey(double time, double opacity,
        {double x = 0, double y = 0, double sx = 1, double sy = 1}) =>
    (
      time: time,
      pose: (opacity: opacity, shift: Offset(x, y), scale: Offset(sx, sy))
    );

final _shardPhase = [
  _meltdownKey(0, 1),
  _meltdownKey(.28, 1, sx: 1.02, sy: 1.02),
  _meltdownKey(.47, 1, sx: 1.08, sy: 1.08),
  _meltdownKey(.70, 1, sx: .85),
  _meltdownKey(.88, 1),
  _meltdownKey(1, 1),
];

_MeltdownPose _meltdownSample(
    double progress, List<_MeltdownKeyframe> keys, int steps) {
  for (var index = 1; index < keys.length; index++) {
    final next = keys[index];
    if (progress >= next.time) continue;
    final start = keys[index - 1];
    final fraction = (progress - start.time) / (next.time - start.time);
    if (steps == 1) return start.pose;
    final blend = steps == 0 ? fraction : (fraction * steps).floor() / steps;
    return (
      opacity: ui.lerpDouble(start.pose.opacity, next.pose.opacity, blend)!,
      shift: Offset.lerp(start.pose.shift, next.pose.shift, blend)!,
      scale: Offset.lerp(start.pose.scale, next.pose.scale, blend)!,
    );
  }
  return keys.last.pose;
}

class _MeltdownPiece {
  _MeltdownPiece(this.kind, this.position, this.extent, this.period, this.delay,
      this.alpha, this.shift, this.colour, this.threshold);

  final _MeltdownKind kind;
  final Offset position;
  final Size extent;
  final double period;
  final double delay;
  final double alpha;
  final Offset shift;
  final int colour;
  final double threshold;
  Map<double, TextPainter>? glyphs;

  static const _glitch = _CyberpunkMeltdown.glitchIntensity;

  late final (List<_MeltdownKeyframe>, int) _animation = switch (kind) {
    _MeltdownKind.shard => (
        [
          _meltdownKey(0, .3, y: -20, sy: .8),
          _meltdownKey(.15, alpha, x: 2, y: 10, sy: 1.1),
          _meltdownKey(.35, .6, x: -1, y: 35, sy: .5),
          _meltdownKey(.55, 1, y: -5, sy: 1.4),
          _meltdownKey(.75, .25, x: 3, y: 65, sy: .7),
          _meltdownKey(1, .3, y: -20, sy: .8),
        ],
        7
      ),
    _MeltdownKind.wire => (
        [
          _meltdownKey(0, .07, y: -10),
          _meltdownKey(.35, .8, y: 8),
          _meltdownKey(.70, .3, x: -8),
          _meltdownKey(1, .07, y: -10),
        ],
        4
      ),
    _MeltdownKind.text => (
        [
          _meltdownKey(0, .1),
          _meltdownKey(.25, .8),
          _meltdownKey(.50, 0, y: 5),
          _meltdownKey(.75, .4),
          _meltdownKey(1, .1),
        ],
        1
      ),
    _MeltdownKind.pixel => (
        [
          _meltdownKey(0, 0),
          _meltdownKey(.12, _glitch * alpha),
          _meltdownKey(.21, _glitch * .6, x: shift.dx, y: shift.dy),
          _meltdownKey(.27, 0),
          _meltdownKey(.52, _glitch * alpha, x: shift.dx, sx: 1.5),
          _meltdownKey(.61, _glitch * .25, y: shift.dy),
          _meltdownKey(.68, 0),
          _meltdownKey(.84, _glitch * .5, x: 2, y: -4),
          _meltdownKey(.89, 0),
          _meltdownKey(1, 0),
        ],
        1
      ),
    _MeltdownKind.corruption => (
        [
          _meltdownKey(0, 0),
          _meltdownKey(.19, _glitch * .35),
          _meltdownKey(.27, _glitch * .6,
              x: shift.dx, y: shift.dy, sx: 1.4, sy: .8),
          _meltdownKey(.33, 0),
          _meltdownKey(.73, _glitch * .4, x: -5, y: 6),
          _meltdownKey(.81, 0),
          _meltdownKey(1, 0),
        ],
        1
      ),
  };

  _MeltdownPose at(double seconds) {
    final (keys, steps) = _animation;
    return _meltdownSample(((seconds + delay) % period) / period, keys, steps);
  }
}
