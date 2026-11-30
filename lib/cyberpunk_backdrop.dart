part of 'main.dart';

const _cyberpunkRed = Color(0xFFFF2349);
const _cyberpunkCyan = Color(0xFF56F1EA);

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

  void _updateClock() {
    if (widget.enabled && _visible && _motion) {
      _clock ??= Timer.periodic(const Duration(milliseconds: 40), (_) {
        _frame.value = (_frame.value + 1) % 1440;
      });
      if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
        _gyroscope ??= gyroscopeEventStream(
          samplingPeriod: const Duration(milliseconds: 40),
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
      _gyroscope?.cancel();
      _gyroscope = null;
      _rotation.value = Offset.zero;
    }
  }

  @override
  void dispose() {
    _clock?.cancel();
    _gyroscope?.cancel();
    _lifecycle.dispose();
    _rotation.dispose();
    _frame.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _CyberpunkFrameScope(
      frame: _frame, rotation: _rotation, child: widget.child);
}

class _CyberpunkFrameScope extends InheritedWidget {
  const _CyberpunkFrameScope({
    required this.frame,
    required this.rotation,
    required super.child,
  });

  final ValueListenable<int> frame;
  final ValueListenable<Offset> rotation;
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

  @override
  bool updateShouldNotify(_CyberpunkFrameScope oldWidget) =>
      frame != oldWidget.frame || rotation != oldWidget.rotation;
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
    this.rotation, {
    required this.background,
    required this.laser,
    required this.sidebar,
    required this.motion,
  }) : super(repaint: Listenable.merge([frame, rotation]));

  final ValueListenable<int> frame;
  final ValueListenable<Offset> rotation;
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
  static final _glitchBlocks = _makeGlitchBlocks();

  static List<({double x, double y, double width, double height, double ink})>
      _makeGlitchBlocks() {
    final random = math.Random(642);
    return List.generate(
        80,
        (index) => (
              x: random.nextDouble(),
              y: random.nextDouble(),
              width: .006 + random.nextDouble() * (index % 8 == 0 ? .29 : .085),
              height: index % 9 == 0 ? 3.5 : 1.4,
              ink: .11 + random.nextDouble() * .34,
            ));
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final bounds = Offset.zero & size;
    final paint = Paint();
    canvas.drawRect(
        bounds,
        paint
          ..shader = RadialGradient(
            radius: .86,
            colors: [
              Color.lerp(
                  background, const Color(0xFF331021), sidebar ? .16 : .46)!,
              background,
              Color.lerp(background, const Color(0xFF070308), .48)!,
            ],
            stops: const [0, .59, 1],
          ).createShader(bounds));
    if (sidebar) return;

    final tick = frame.value;
    final phase = (tick % 180) / 180;
    final float = math.sin(tick * math.pi / 72) * 5.5;
    final center = size.center(Offset(0, float));
    final span = math.min(size.width * .70, size.height * .60);
    final shadow = Rect.fromCenter(
      center: center.translate(0, span * .46 - float * .86),
      width: span * .91,
      height: span * .16,
    );
    canvas.drawOval(
        shadow,
        paint
          ..shader = RadialGradient(
            colors: [laser.withValues(alpha: .20), laser.withValues(alpha: 0)],
          ).createShader(shadow));
    paint.shader = null;

    final tilt = rotation.value;
    final yaw = -.42 + tilt.dx;
    final pitch = .29 + tilt.dy;
    final cosineYaw = math.cos(yaw);
    final sineYaw = math.sin(yaw);
    final cosinePitch = math.cos(pitch);
    final sinePitch = math.sin(pitch);
    final corners = List.generate(8, (i) {
      final x = i.isEven ? -.57 : .57;
      final y = i & 2 == 0 ? -.34 : .34;
      final z = i & 4 == 0 ? -.21 : .21;
      final u = x * cosineYaw + z * sineYaw;
      final depth = z * cosineYaw - x * sineYaw;
      final v = y * cosinePitch - depth * sinePitch;
      final perspective = 3.1 / (3.1 + y * sinePitch + depth * cosinePitch);
      return center + Offset(u, v) * (span * perspective);
    });

    final edgePaint = Paint()..strokeCap = StrokeCap.round;
    final core = Color.lerp(laser, const Color(0xFFFFC0C7), .54)!;
    for (final (a, b) in _edges) {
      final intensity = a >= 4 && b >= 4 ? .44 : .88;
      canvas.drawLine(
          corners[a],
          corners[b],
          edgePaint
            ..color = laser.withValues(alpha: intensity * .66)
            ..strokeWidth = 6
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
      canvas.drawLine(
          corners[a],
          corners[b],
          edgePaint
            ..maskFilter = null
            ..color = laser.withValues(alpha: intensity * .60)
            ..strokeWidth = 2.8);
      canvas.drawLine(
          corners[a],
          corners[b],
          edgePaint
            ..color = core.withValues(alpha: intensity)
            ..strokeWidth = .95);
    }

    if (motion) _paintGlitch(canvas, size, phase);
  }

  void _paintGlitch(Canvas canvas, Size size, double phase) {
    final strength = math.sin(phase * math.pi);
    final band = size.height * (1.11 - phase * 1.22);
    final depth = size.height * .19;
    final strip = Rect.fromLTWH(0, band - depth / 2, size.width, depth);
    final clear = laser.withValues(alpha: 0);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(
        strip,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [clear, laser.withValues(alpha: .105 * strength), clear],
          ).createShader(strip));
    final ink = Paint()..isAntiAlias = false;
    for (final block in _glitchBlocks) {
      final y = band + (block.y - .5) * depth;
      final x = (block.x * size.width + (frame.value % 6) * 2).roundToDouble();
      canvas.drawRect(
          Rect.fromLTWH(
            x,
            y.roundToDouble(),
            block.width * size.width,
            block.height,
          ),
          ink..color = laser.withValues(alpha: block.ink * strength));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CyberpunkHologram oldDelegate) =>
      oldDelegate.frame != frame ||
      oldDelegate.rotation != rotation ||
      oldDelegate.background != background ||
      oldDelegate.laser != laser ||
      oldDelegate.sidebar != sidebar ||
      oldDelegate.motion != motion;
}
