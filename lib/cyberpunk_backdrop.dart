part of 'main.dart';

const _cyberpunkRed = Color(0xFFFF2349);
const _cyberpunkCyan = Color(0xFF56F1EA);
const _cyberpunkFrameInterval = Duration(milliseconds: 40);
const _wireframeGlitchFrames = 10;

class _CyberpunkFrames extends StatefulWidget {
  const _CyberpunkFrames({required this.enabled, required this.child});

  final bool enabled;
  final Widget child;

  @override
  State<_CyberpunkFrames> createState() => _CyberpunkFramesState();
}

class _CyberpunkFramesState extends State<_CyberpunkFrames> {
  final _frame = ValueNotifier<int>(0);
  final _rotation = ValueNotifier(Offset.zero);
  final _wireframeGlitch = ValueNotifier(0);
  final _random = math.Random();
  Timer? _nextWireframeGlitch;
  StreamSubscription<GyroscopeEvent>? _gyroscope;
  Timer? _clock;
  late final AppLifecycleListener _lifecycle;
  bool _visible = true;
  bool _motion = false;

  @override
  void initState() {
    super.initState();
    final state = WidgetsBinding.instance.lifecycleState;
    _visible = state == null || state == AppLifecycleState.resumed;
    _lifecycle = AppLifecycleListener(onStateChange: (state) {
      _visible = state == AppLifecycleState.resumed;
      _updateClock();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // ignore: deprecated_member_use
    final tickerEnabled = TickerMode.of(context);
    _motion = tickerEnabled && !MediaQuery.disableAnimationsOf(context);
    _updateClock();
  }

  @override
  void didUpdateWidget(covariant _CyberpunkFrames oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enabled != oldWidget.enabled) _updateClock();
  }

  void _scheduleWireframeGlitch() {
    _nextWireframeGlitch ??= Timer(
      Duration(milliseconds: 30000 + _random.nextInt(150001)),
      () {
        _nextWireframeGlitch = null;
        _wireframeGlitch.value = 1;
        _scheduleWireframeGlitch();
      },
    );
  }

  void _advanceFrame(Timer timer) {
    final glitch = _wireframeGlitch.value;
    if (glitch > 0) {
      _wireframeGlitch.value =
          glitch == _wireframeGlitchFrames ? 0 : glitch + 1;
    }
    _frame.value = (_frame.value + 1) % 1440;
  }

  void _updateClock() {
    if (widget.enabled && _visible && _motion) {
      _clock ??= Timer.periodic(_cyberpunkFrameInterval, _advanceFrame);
      _scheduleWireframeGlitch();
      if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
        _gyroscope ??= gyroscopeEventStream(
          samplingPeriod: _cyberpunkFrameInterval,
        ).listen((event) {
          final target = Offset(
            (event.y * .12).clamp(-.19, .19).toDouble(),
            (-event.x * .12).clamp(-.17, .17).toDouble(),
          );
          _rotation.value = Offset.lerp(_rotation.value, target, .18)!;
        }, onError: (Object _) {});
      }
    } else {
      _clock?.cancel();
      _clock = null;
      _nextWireframeGlitch?.cancel();
      _nextWireframeGlitch = null;
      _gyroscope?.cancel();
      _gyroscope = null;
      _rotation.value = Offset.zero;
      _wireframeGlitch.value = 0;
    }
  }

  @override
  void dispose() {
    _clock?.cancel();
    _nextWireframeGlitch?.cancel();
    _gyroscope?.cancel();
    _lifecycle.dispose();
    _rotation.dispose();
    _wireframeGlitch.dispose();
    _frame.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _CyberpunkFrameScope(
      frame: _frame,
      rotation: _rotation,
      wireframeGlitch: _wireframeGlitch,
      child: widget.child);
}

class _CyberpunkFrameScope extends InheritedWidget {
  const _CyberpunkFrameScope({
    required this.frame,
    required this.rotation,
    required this.wireframeGlitch,
    required super.child,
  });

  final ValueListenable<int> frame;
  final ValueListenable<Offset> rotation;
  final ValueListenable<int> wireframeGlitch;
  static const stillRotation = AlwaysStoppedAnimation(Offset.zero);
  static const still = AlwaysStoppedAnimation<int>(0);

  static ValueListenable<int> of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_CyberpunkFrameScope>()
          ?.frame ??
      still;

  static ValueListenable<Offset> rotationOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_CyberpunkFrameScope>()
          ?.rotation ??
      stillRotation;

  static ValueListenable<int> wireframeGlitchOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_CyberpunkFrameScope>()
          ?.wireframeGlitch ??
      still;

  @override
  bool updateShouldNotify(_CyberpunkFrameScope oldWidget) =>
      frame != oldWidget.frame ||
      rotation != oldWidget.rotation ||
      wireframeGlitch != oldWidget.wireframeGlitch;
}

class _CyberpunkBackdrop extends StatelessWidget {
  const _CyberpunkBackdrop({required this.sidebar});

  final bool sidebar;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final frame = _CyberpunkFrameScope.of(context);
    final motion = !sidebar && !MediaQuery.disableAnimationsOf(context);
    final base = theme.scaffoldBackgroundColor;
    final tint = theme.custom(_ThemeColour.checklistAccent);
    final laser =
        tint == null ? _cyberpunkRed : Color.lerp(_cyberpunkRed, tint, .25)!;
    return IgnorePointer(
      child: Stack(
        key: const ValueKey('cyberpunk-hologram-background'),
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            key: const ValueKey('cyberpunk-hologram'),
            child: CustomPaint(
              painter: _CyberpunkHologram(
                sidebar ? _CyberpunkFrameScope.still : frame,
                motion
                    ? _CyberpunkFrameScope.rotationOf(context)
                    : _CyberpunkFrameScope.stillRotation,
                motion
                    ? _CyberpunkFrameScope.wireframeGlitchOf(context)
                    : _CyberpunkFrameScope.still,
                background: base,
                laser: laser,
                sidebar: sidebar,
                motion: motion,
              ),
            ),
          ),
          RepaintBoundary(
            key: const ValueKey('cyberpunk-background-grain'),
            child: CustomPaint(
              painter: _CyberpunkBackgroundGrain(
                sidebar ? _CyberpunkFrameScope.still : frame,
                sweep: motion,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CyberpunkBackgroundGrain extends CustomPainter {
  _CyberpunkBackgroundGrain(this.frame, {this.sweep = true})
      : super(repaint: frame);

  final ValueListenable<int> frame;
  final bool sweep;
  static const _stepsPerBlend = 3;
  static final _textures = [8107, 5231, 9619, 4517, 5833, 2939].map((seed) {
    final picture = _CyberpunkFinish.makeGrain(seed);
    final tileSize = _CyberpunkFinish._tileSize.toInt();
    final image = picture.toImageSync(tileSize, tileSize);
    picture.dispose();
    return ui.ImageShader(
      image,
      TileMode.repeated,
      TileMode.repeated,
      Matrix4.identity().storage,
    );
  }).toList(growable: false);

  @override
  void paint(Canvas canvas, Size size) =>
      paintFrame(canvas, size, frame.value, sweep: sweep);

  static void paintFrame(Canvas canvas, Size size, int tick,
      {required bool sweep}) {
    final index = (tick ~/ _stepsPerBlend) % _textures.length;
    final blend = (tick % _stepsPerBlend) / _stepsPerBlend;
    final bounds = Offset.zero & size;
    final paint = Paint()
      ..shader = _textures[index]
      ..color = Colors.white.withValues(alpha: .68 * (1 - blend));
    canvas.drawRect(bounds, paint);
    if (blend > 0) {
      canvas.drawRect(
        bounds,
        paint
          ..shader = _textures[(index + 1) % _textures.length]
          ..color = Colors.white.withValues(alpha: .68 * blend),
      );
    }

    final tracking = ((tick + 188) % 240) / 36;
    if (tracking < 1 && sweep && size.height > 0) {
      final strength = math.sin(math.pi * tracking);
      final y = size.height * tracking;
      final band = Rect.fromCenter(
        center: Offset(size.width / 2, y),
        width: size.width,
        height: 18,
      );
      canvas.save();
      canvas.clipRect(band);
      final shift = (tick % 5 - 2) * 2.0;
      canvas.translate(shift, -2);
      canvas.drawRect(
        band.inflate(6),
        paint
          ..shader = _textures[(index + 2) % _textures.length]
          ..color = Colors.white.withValues(alpha: .42 * strength),
      );
      canvas.restore();
      canvas.drawRect(
        Rect.fromLTWH(0, y.floorToDouble(), size.width, 1),
        paint
          ..shader = null
          ..color = Colors.white.withValues(alpha: .023 * strength),
      );
    }
  }

  @override
  bool shouldRepaint(_CyberpunkBackgroundGrain oldDelegate) =>
      oldDelegate.frame != frame || oldDelegate.sweep != sweep;
}

class _CyberpunkHologram extends CustomPainter {
  _CyberpunkHologram(
    this.frame,
    this.rotation,
    this.wireframeGlitch, {
    required this.background,
    required this.laser,
    required this.sidebar,
    required this.motion,
  }) : super(repaint: Listenable.merge([frame, rotation, wireframeGlitch]));

  final ValueListenable<int> frame;
  final ValueListenable<Offset> rotation;
  final ValueListenable<int> wireframeGlitch;
  final Color background;
  final Color laser;
  final bool sidebar;
  final bool motion;

  static const _edges = [
    (0, 1),
    (1, 3),
    (3, 2),
    (2, 0),
    (4, 5),
    (5, 7),
    (7, 6),
    (6, 4),
    (0, 4),
    (1, 5),
    (2, 6),
    (3, 7),
  ];
  static const _pixel = 3.0;
  static const _sweepFrames = 180;
  static final _scanTears = _makeScanTears();

  static List<({double x, double y, double width, int rows, int shift})>
      _makeScanTears() {
    final random = math.Random(642);
    return List.generate(
        44,
        (index) => (
              x: random.nextDouble(),
              y: random.nextDouble(),
              width: .016 + random.nextDouble() * (index % 7 == 0 ? .42 : .15),
              rows: index % 6 == 0 ? 2 : 1,
              shift: random.nextInt(11) - 5,
            ));
  }

  double _wireframeSpan(Size size) =>
      math.min(size.width * .70, size.height * .60) / 6;

  Offset _wireframeCenter(Size size) =>
      size.center(Offset(0, math.sin(frame.value * math.pi / 72) * 3));

  List<Offset> projectCorners(Size size) {
    final center = _wireframeCenter(size);
    final span = _wireframeSpan(size);
    final tilt = rotation.value;
    final yaw = -.42 + tilt.dx;
    final pitch = .29 + tilt.dy;
    final cosineYaw = math.cos(yaw);
    final sineYaw = math.sin(yaw);
    final cosinePitch = math.cos(pitch);
    final sinePitch = math.sin(pitch);
    return List.generate(8, (i) {
      final x = i.isEven ? -.34 : .34;
      final y = i & 2 == 0 ? -.57 : .57;
      final z = i & 4 == 0 ? -.21 : .21;
      final u = x * cosineYaw + z * sineYaw;
      final depth = z * cosineYaw - x * sineYaw;
      final v = y * cosinePitch - depth * sinePitch;
      final perspective = 3.1 / (3.1 + y * sinePitch + depth * cosinePitch);
      return center + Offset(u, v) * (span * perspective);
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = RadialGradient(
          radius: .86,
          colors: [
            Color.lerp(
                background, const Color(0xFF331021), sidebar ? .16 : .46)!,
            background,
            Color.lerp(background, const Color(0xFF070308), .48)!,
          ],
          stops: const [0, .59, 1],
        ).createShader(bounds),
    );
    if (sidebar) return;

    final span = _wireframeSpan(size);
    final shadow = Rect.fromCenter(
      center: size.center(Offset(0, span * .73)),
      width: span * .82,
      height: span * .20,
    );
    canvas.drawOval(
      shadow,
      Paint()
        ..shader = RadialGradient(
          colors: [laser.withValues(alpha: .23), laser.withValues(alpha: 0)],
        ).createShader(shadow),
    );
    _paintWireframe(canvas, size);
    if (motion) _paintScan(canvas, size);
  }

  void _paintWireframe(Canvas canvas, Size size) {
    final corners = projectCorners(size);
    final back = Path();
    final front = Path();
    for (final (a, b) in _edges) {
      final path = a >= 4 && b >= 4 ? back : front;
      path.moveTo(corners[a].dx, corners[a].dy);
      path.lineTo(corners[b].dx, corners[b].dy);
    }

    final glitch = wireframeGlitch.value;
    if (glitch == 0) {
      _paintLaser(canvas, back, laser, .44);
      _paintLaser(canvas, front, laser, .88);
      return;
    }

    // Briefly lose sync between horizontal strips of the projected box.
    final span = _wireframeSpan(size);
    final middle = _wireframeCenter(size);
    final top = middle.dy - span * .86;
    final sliceHeight = span * 1.72 / 6;
    final amplitude = math.sin(glitch * math.pi / (_wireframeGlitchFrames + 1));
    for (var slice = 0; slice < 6; slice++) {
      if (slice == (glitch * 3) % 7 && amplitude > .75) continue;
      final offset = ((slice * 7 + glitch * 3) % 9 - 4) * _pixel * amplitude;
      canvas.save();
      canvas.clipRect(Rect.fromLTWH(
        0,
        top + slice * sliceHeight,
        size.width,
        sliceHeight,
      ));
      canvas.translate(offset, 0);
      _paintLaser(canvas, back, laser, .42);
      _paintLaser(
        canvas,
        front,
        Color.lerp(laser, const Color(0xFFFF9F61), slice.isEven ? .32 : 0)!,
        .85,
      );
      canvas.restore();
    }
  }

  void _paintLaser(Canvas canvas, Path path, Color colour, double intensity) {
    final paint = Paint()
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(
        path,
        paint
          ..color = colour.withValues(alpha: intensity * .61)
          ..strokeWidth = 3.8
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.5));
    canvas.drawPath(
        path,
        paint
          ..maskFilter = null
          ..color = colour.withValues(alpha: intensity * .69)
          ..strokeWidth = 2);
    canvas.drawPath(
        path,
        paint
          ..color = Color.lerp(colour, const Color(0xFFFFC0C7), .54)!
              .withValues(alpha: intensity)
          ..strokeWidth = .85);
  }

  // Step the scan up a low-resolution grid. Stagger the strip positions and
  // separate their highlights to make the sweep look like a corrupted signal.
  void _paintScan(Canvas canvas, Size size) {
    final tick = frame.value % _sweepFrames;
    final phase = tick / _sweepFrames;
    final strength = math.sin(phase * math.pi);
    final band = _snap(size.height * (1.095 - phase * 1.19));
    final depth = size.height * .16;
    final strip = Rect.fromLTWH(0, band - depth / 2, size.width, depth);
    final clear = laser.withValues(alpha: 0);
    final paint = Paint()..isAntiAlias = false;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(
      strip,
      paint
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [clear, laser.withValues(alpha: .10 * strength), clear],
        ).createShader(strip),
    );
    paint.shader = null;

    final magenta = Color.lerp(laser, const Color(0xFFEE32A1), .63)!;
    final hot = Color.lerp(laser, const Color(0xFFFFA55F), .60)!;
    for (var i = 0; i < _scanTears.length; i++) {
      final tear = _scanTears[i];
      if ((tick ~/ 3 + i * 5) % 9 < 2) continue;
      final y = _snap(band + (tear.y - .52) * depth);
      final shift = tear.shift * _pixel * (tick ~/ 2 % 4 - 1);
      final x = _snap(tear.x * size.width + shift);
      final width = math.max(_pixel, _snap(tear.width * size.width));
      final height = _pixel * tear.rows;
      final block = Rect.fromLTWH(x, y, width, height);
      final opacity = strength * (i % 7 == 0 ? .44 : .20);
      canvas.drawRect(block, paint..color = background.withValues(alpha: .55));
      canvas.drawRect(
        block.shift(const Offset(-_pixel * 2, _pixel)),
        paint..color = magenta.withValues(alpha: opacity * .62),
      );
      canvas.drawRect(
        block.shift(const Offset(_pixel, 0)),
        paint..color = laser.withValues(alpha: opacity),
      );
      if (i % 4 == 0) {
        canvas.drawRect(
          Rect.fromLTWH(x + _pixel, y, math.min(width, _pixel * 5), _pixel),
          paint..color = hot.withValues(alpha: opacity),
        );
      }
    }
    canvas.restore();
  }

  static double _snap(double value) => (value / _pixel).round() * _pixel;

  @override
  bool shouldRepaint(_CyberpunkHologram oldDelegate) =>
      oldDelegate.frame != frame ||
      oldDelegate.rotation != rotation ||
      oldDelegate.wireframeGlitch != wireframeGlitch ||
      oldDelegate.background != background ||
      oldDelegate.laser != laser ||
      oldDelegate.sidebar != sidebar ||
      oldDelegate.motion != motion;
}
