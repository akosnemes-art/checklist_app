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
  Timer? _clock;
  late final AppLifecycleListener _lifecycle;
  bool _visible = true;
  bool _motion = false;

  @override
  void initState() {
    super.initState();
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
    } else {
      _clock?.cancel();
      _clock = null;
    }
  }

  @override
  void dispose() {
    _clock?.cancel();
    _lifecycle.dispose();
    _frame.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _CyberpunkFrameScope(frame: _frame, child: widget.child);
}

class _CyberpunkFrameScope extends InheritedWidget {
  const _CyberpunkFrameScope({required this.frame, required super.child});

  final ValueListenable<int> frame;
  static const still = AlwaysStoppedAnimation<int>(0);

  static ValueListenable<int> of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_CyberpunkFrameScope>()
          ?.frame ??
      still;

  @override
  bool updateShouldNotify(_CyberpunkFrameScope oldWidget) =>
      frame != oldWidget.frame;
}

class _CyberpunkBackdrop extends StatelessWidget {
  const _CyberpunkBackdrop({required this.sidebar});

  final bool sidebar;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final frame = _CyberpunkFrameScope.of(context);
    final background = theme.custom(_ThemeColour.background);
    Color signal(_ThemeColour role, Color fallback) =>
        theme.custom(role) ??
        (background == null
            ? fallback
            : Color.lerp(fallback, background, .45)!);
    final warm = signal(_ThemeColour.checklistAccent, _cyberpunkRed);
    final cool = signal(_ThemeColour.notesAccent, _cyberpunkCyan);
    return IgnorePointer(
      child: CustomPaint(
        key: const ValueKey('cyberpunk-circuit-background'),
        painter: _CircuitBoard(
          theme.scaffoldBackgroundColor,
          warm,
          cool,
          sidebar: sidebar,
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: CustomPaint(
                painter: _CircuitSignals(frame, warm, cool, sidebar: sidebar),
              ),
            ),
            RepaintBoundary(
              key: const ValueKey('cyberpunk-background-grain'),
              child: CustomPaint(
                painter: _CyberpunkBackgroundGrain(
                  sidebar ? _CyberpunkFrameScope.still : frame,
                  sweep: !sidebar,
                ),
              ),
            ),
          ],
        ),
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

class _CircuitBoard extends CustomPainter {
  const _CircuitBoard(this.background, this.warm, this.cool,
      {required this.sidebar});

  final Color background;
  final Color warm;
  final Color cool;
  final bool sidebar;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = RadialGradient(
          radius: 0.92,
          center: const Alignment(0.72, -0.24),
          colors: [
            Color.lerp(background, const Color(0xFF133037), 0.53)!,
            background,
            Color.lerp(background, const Color(0xFF03070A), 0.67)!,
          ],
          stops: const [0, 0.58, 1],
        ).createShader(bounds),
    );

    final width = size.width;
    final height = size.height;
    final random = math.Random(712);
    canvas.save();
    canvas.clipRect(bounds);
    canvas.translate(0, -width * 0.04);
    canvas.rotate(0.165);

    final ink = Paint()..strokeWidth = 0.8;
    for (var line = 0; line < 44; line++) {
      final x = random.nextDouble() * (width + height * 0.18) - width * 0.10;
      final y = random.nextDouble() * height;
      final length = 10 + random.nextDouble() * width * 0.4;
      final angle = (line.isEven ? 1 : -1) * (10 + random.nextDouble() * 28);
      final wire = Path()
        ..moveTo(x, y)
        ..relativeLineTo(length * 0.48, 0)
        ..relativeLineTo(angle.abs(), angle)
        ..relativeLineTo(length * 0.28, 0);
      final hue = line % 4 == 0 ? warm : cool;
      ink
        ..style = PaintingStyle.stroke
        ..color = hue.withValues(alpha: 0.11 + random.nextDouble() * 0.15);
      canvas.drawPath(wire, ink);
      ink.style = PaintingStyle.fill;
      canvas.drawRect(Rect.fromLTWH(x - 2, y - 1, 3, 2), ink);
    }

    final span = width + height * 0.2;
    final railStrength = sidebar ? 1.0 : .42;
    _lightRail(canvas, span, height * 0.24, warm, strength: .68 * railStrength);
    _lightRail(canvas, span, height * 0.47, cool, strength: .80 * railStrength);
    _lightRail(canvas, span, height * 0.498, cool,
        strength: .42 * railStrength);
    _lightRail(canvas, span, height * 0.68, warm, strength: .53 * railStrength);
    _lightRail(canvas, span, height * 0.88, cool, strength: .30 * railStrength);
    canvas.restore();

    canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            background.withValues(alpha: sidebar ? 0.56 : 0.26),
            background.withValues(alpha: sidebar ? 0.28 : 0.07),
            background.withValues(alpha: sidebar ? 0.65 : 0.53),
          ],
          stops: const [0, 0.49, 1],
        ).createShader(bounds),
    );
  }

  void _lightRail(Canvas canvas, double span, double y, Color colour,
      {required double strength}) {
    final halo = Rect.fromLTWH(-span * 0.14, y - 13, span, 26);
    canvas.drawRect(
      halo,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            colour.withValues(alpha: 0),
            colour.withValues(alpha: strength * 0.26),
            colour.withValues(alpha: 0),
          ],
        ).createShader(halo),
    );
    final beam = Rect.fromLTWH(-span * 0.14, y, span, 2);
    canvas.drawRect(
      beam,
      Paint()
        ..shader = LinearGradient(
          colors: [
            colour.withValues(alpha: strength * 0.18),
            colour.withValues(alpha: strength),
            colour.withValues(alpha: strength * 0.23),
          ],
        ).createShader(beam),
    );
  }

  @override
  bool shouldRepaint(_CircuitBoard oldDelegate) =>
      oldDelegate.background != background ||
      oldDelegate.warm != warm ||
      oldDelegate.cool != cool ||
      oldDelegate.sidebar != sidebar;
}

class _CircuitSignals extends CustomPainter {
  _CircuitSignals(this.frame, this.warm, this.cool, {required this.sidebar})
      : super(repaint: frame);

  final ValueListenable<int> frame;
  final Color warm;
  final Color cool;
  final bool sidebar;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate(0, -size.width * 0.04);
    canvas.rotate(0.165);
    final tracks = [0.24, 0.47, 0.498, 0.68, 0.88];
    for (var i = 0; i < tracks.length; i++) {
      final distance = (frame.value ~/ 4 * (3 + i % 3) + i * 29) % 120 / 120;
      final x = size.width * (distance * 1.4 - 0.20);
      final y = size.height * tracks[i];
      final colour = i == 0 || i == 3 ? warm : cool;
      final alpha = sidebar ? 0.18 : 0.39;
      final tail = Rect.fromLTWH(x - 44, y - 1, 49, 4);
      canvas.drawRect(
        tail,
        Paint()
          ..shader = LinearGradient(colors: [
            colour.withValues(alpha: 0),
            colour.withValues(alpha: alpha),
          ]).createShader(tail),
      );
      canvas.drawRect(Rect.fromLTWH(x + 5, y, 8, 2),
          Paint()..color = colour.withValues(alpha: alpha));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CircuitSignals oldDelegate) =>
      oldDelegate.frame != frame ||
      oldDelegate.warm != warm ||
      oldDelegate.cool != cool ||
      oldDelegate.sidebar != sidebar;
}
