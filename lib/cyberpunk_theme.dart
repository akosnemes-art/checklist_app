part of 'main.dart';

const _cyberpunkFont = 'Rajdhani';
const _cyberpunkCreateRed = Color(0xFFD91432);
const _cyberpunkCreateBlue = Color(0xFF165AC8);
const _cyberpunkProgressBlue = Color(0xFF379BFF);
const _cyberpunkBevel = BeveledRectangleBorder(
  borderRadius: BorderRadius.only(bottomRight: Radius.circular(16)),
);

class _CyberpunkLinkedNoteIcon extends StatelessWidget {
  const _CyberpunkLinkedNoteIcon({super.key});

  @override
  Widget build(BuildContext context) {
    const icon = Icon(
      Icons.sticky_note_2_rounded,
      size: 20,
      color: _brandYellow,
      shadows: [Shadow(color: Color(0x66F3ED23), blurRadius: 4)],
    );
    if (MediaQuery.disableAnimationsOf(context)) return icon;
    final glitch = _CyberpunkFrameScope.maybeOf(context)?.linkedNoteGlitch ??
        _CyberpunkFrameScope.still;
    return ValueListenableBuilder<int>(
      valueListenable: glitch,
      child: icon,
      builder: (context, frame, child) => frame == 0
          ? child!
          : KeyedSubtree(
              key: const ValueKey('linked-note-glitch'),
              child: _markGlitchFrame(
                child!,
                frame / (_linkedNoteGlitchFrames + 1),
                strong: false,
                animating: true,
              ),
            ),
    );
  }
}

const _cyberpunkPalette = _ModernPalette(
  background: Color(0xFF0A090D),
  panel: Color(0xFF120F17),
  checklistSidebar: Color(0xE81C101C),
  notesSidebar: Color(0xE8131A27),
  ink: Color(0xFFFFECE7),
  border: _cyberpunkProgressBlue,
  checklistAccent: Color(0xFFFF7881),
  notesAccent: Color(0xFF6EE5EB),
  buttonInk: Color(0xFF200F20),
  priorities: [Color(0xFF69CEE7), Color(0xFFF184C5), Color(0xFFFFCD72)],
);

ThemeData _buildCyberpunkTheme(ThemeData dark, {required bool notes}) {
  final base =
      _buildModernTheme(dark, _cyberpunkPalette, notes: notes, pixel: false);
  final accent = _cyberpunkPalette.accent(notes);
  final text = base.textTheme;
  final fields = base.inputDecorationTheme;
  final outline = fields.border! as OutlineInputBorder;
  TextStyle? technical(TextStyle? style, {double tracking = 0.6}) =>
      style?.copyWith(
        fontFamily: _cyberpunkFont,
        fontFamilyFallback: const ['sans-serif'],
        fontWeight: FontWeight.w700,
        letterSpacing: tracking,
      );
  const style = ButtonStyle(
    shape: WidgetStatePropertyAll(RoundedRectangleBorder()),
    side: WidgetStatePropertyAll(BorderSide(color: _cyberpunkProgressBlue)),
    backgroundBuilder: _cyberpunkButtonLayer,
    foregroundBuilder: _cyberpunkIconLayer,
  );
  return base.copyWith(
    inputDecorationTheme: fields.copyWith(
      focusedBorder: outline.copyWith(
        borderSide: outline.borderSide.copyWith(width: 2),
      ),
    ),
    popupMenuTheme: base.popupMenuTheme.copyWith(
      shape: _CyberpunkPopupFrame(
        side: BorderSide(color: _cyberpunkPalette.border, width: 2),
        accent: accent,
      ),
    ),
    textTheme: text.copyWith(
      headlineMedium: technical(text.headlineMedium, tracking: 0.25),
      headlineSmall: technical(text.headlineSmall, tracking: 0.25),
      titleLarge: technical(text.titleLarge),
      titleMedium: technical(text.titleMedium),
      labelLarge: technical(text.labelLarge, tracking: 0.9),
      labelMedium: technical(text.labelMedium),
      labelSmall: technical(text.labelSmall, tracking: 1.15),
    ),
    tooltipTheme: base.tooltipTheme.copyWith(
      decoration: const BoxDecoration(color: Color(0xFF342437)),
    ),
    filledButtonTheme: FilledButtonThemeData(style: style),
    outlinedButtonTheme: OutlinedButtonThemeData(style: style),
    textButtonTheme: TextButtonThemeData(style: style),
    iconButtonTheme: IconButtonThemeData(
      style: base.iconButtonTheme.style
          ?.copyWith(foregroundBuilder: _cyberpunkIconLayer),
    ),
  );
}

Widget _cyberpunkHudTitle(BuildContext context, String label) {
  final theme = Theme.of(context);
  if (theme.appearance != AppTheme.cyberpunk) return AppText(label);
  final text = localizeText(context, label);
  return Text(
    text.toUpperCase(),
    semanticsLabel: text,
    style: theme.textTheme.headlineSmall?.copyWith(
      color: _cyberpunkCalendarEdge(theme),
      fontStyle: FontStyle.italic,
      fontWeight: FontWeight.w800,
    ),
  );
}

ButtonStyle? _cyberpunkCutAction(BuildContext context, {ButtonStyle? style}) {
  if (Theme.of(context).appearance != AppTheme.cyberpunk) return style;
  return (style ?? const ButtonStyle()).copyWith(
    shape: const WidgetStatePropertyAll(_cyberpunkBevel),
    backgroundBuilder: (context, states, child) =>
        _cyberpunkButtonLayer(context, states, child, shape: _cyberpunkBevel),
  );
}

Widget _cyberpunkNoteControl(BuildContext context, Widget child,
    {required Key key}) {
  final theme = Theme.of(context);
  final shape = _cyberpunkBevel.copyWith(
      side: BorderSide(color: theme.colorScheme.outline, width: 1));
  return SizedBox.square(
    key: key,
    dimension: 40,
    child: _cyberpunkOutline(
      theme,
      Material(
        color: Colors.transparent,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: _cyberpunkPanelGrain(context, child),
      ),
      shape: shape,
    ),
  );
}

Widget _cyberpunkButtonLayer(
  BuildContext context,
  Set<WidgetState> states,
  Widget? child, {
  ShapeBorder shape = const RoundedRectangleBorder(),
}) {
  return _CyberpunkButtonGlitch(
    enabled: !states.contains(WidgetState.disabled),
    hovered: states.contains(WidgetState.hovered),
    child: _cyberpunkOutline(
      Theme.of(context),
      child ?? const SizedBox.shrink(),
      shape: shape,
    ),
  );
}

class _CyberpunkButtonGlitch extends StatefulWidget {
  const _CyberpunkButtonGlitch({
    required this.enabled,
    required this.hovered,
    required this.child,
    this.ambient,
    this.checklistFace,
    this.notesMode,
  });

  final bool enabled;
  final bool hovered;
  final Widget child;
  final bool? ambient;
  final Color? checklistFace;
  final bool? notesMode;

  @override
  State<_CyberpunkButtonGlitch> createState() => _CyberpunkButtonGlitchState();
}

class _CyberpunkButtonGlitchState extends State<_CyberpunkButtonGlitch>
    with SingleTickerProviderStateMixin {
  final _random = math.Random();
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
    value: 1,
  );
  Timer? _idle;
  AppLifecycleListener? _lifecycle;
  bool _motion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // ignore: deprecated_member_use
    final tickerEnabled = TickerMode.of(context);
    _motion = tickerEnabled && !MediaQuery.disableAnimationsOf(context);
    _updateAmbient();
    if (!_motion) _pulse.stop();
  }

  @override
  void didUpdateWidget(covariant _CyberpunkButtonGlitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateAmbient();
    final modeChanged = widget.notesMode != oldWidget.notesMode;
    if (modeChanged ||
        (oldWidget.checklistFace != null &&
            (widget.checklistFace == null ||
                (!widget.hovered && oldWidget.hovered)))) {
      _pulse.stop();
    }
    if (modeChanged || (widget.hovered && !oldWidget.hovered)) _flash();
  }

  void _updateAmbient() {
    if (widget.ambient != null) {
      _lifecycle ??=
          AppLifecycleListener(onStateChange: (_) => _updateAmbient());
    } else if (_lifecycle != null) {
      _lifecycle?.dispose();
      _lifecycle = null;
    }
    final state = WidgetsBinding.instance.lifecycleState;
    final foreground = state == null || state == AppLifecycleState.resumed;
    if (_motion && foreground && widget.enabled && widget.ambient == true) {
      _idle ??=
          Timer(Duration(milliseconds: 5000 + _random.nextInt(10001)), () {
        _idle = null;
        _flash();
        _updateAmbient();
      });
    } else {
      _idle?.cancel();
      _idle = null;
    }
  }

  void _flash() {
    if (!widget.enabled || !_motion) return;
    if (widget.checklistFace != null) {
      _pulse.duration = const Duration(seconds: 4);
      if (widget.hovered) {
        if (!_pulse.isAnimating) {
          _pulse.value = 0;
          _pulse.repeat();
        }
      } else {
        _pulse.forward(from: 0);
      }
      return;
    }
    _pulse.duration =
        Duration(milliseconds: widget.ambient == null ? 280 : 620);
    _pulse.forward(from: 0);
  }

  @override
  void dispose() {
    _idle?.cancel();
    _lifecycle?.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) => _flash(),
      child: AnimatedBuilder(
        animation: _pulse,
        child: widget.child,
        builder: (context, child) {
          final step = (_pulse.value * 9).floor();
          final active = _pulse.isAnimating && _motion;
          final checklistFace = widget.checklistFace;
          if (checklistFace != null) {
            return _CyberpunkChecklistSlices(
              progress: active ? _pulse.value : 1,
              face: checklistFace,
              child: child!,
            );
          }
          // Short, displaced frames evoke a signal glitch without looping.
          const offsets = [2.0, -2.5, 1.0, 0.0, 2.5, -1.5, 0.5, -0.5, 0.0];
          final dx = active ? offsets[math.min(step, offsets.length - 1)] : 0.0;
          if (widget.ambient != null) {
            return _CyberpunkCreateSlices(
              frame: active ? step : null,
              child: child!,
            );
          }
          return CustomPaint(
            key: const ValueKey('cyberpunk-button-glitch'),
            foregroundPainter: _CyberpunkSlices(active ? step : null),
            child: Transform.translate(
              offset: Offset(dx, 0),
              transformHitTests: false,
              child: child,
            ),
          );
        },
      ),
    );
  }
}

// alddesign's cyber-button clips and shimmies a second face over the button.
// The face keeps CHECKLIST's own shape, colour and label style.
class _CyberpunkChecklistSlices extends StatelessWidget {
  const _CyberpunkChecklistSlices({
    required this.progress,
    required this.face,
    required this.child,
  });

  final double progress;
  final Color face;
  final Widget child;

  static const _hidden = (0.0, 0.0, 0.0, 0.0);
  static const _full = (.02, .95, .70, .90);
  static const _bottom = (.78, 1.0, .78, .90);
  static const _middle = (.44, .54, .54, .54);
  static const _wide = (.40, .85, .70, .85);
  static const _narrow = (.63, .80, .70, .80);
  static const _frames = [
    (0.0, _full, 0.0),
    (.02, _bottom, -.05),
    (.06, _bottom, .05),
    (.08, _bottom, -.05),
    (.09, _bottom, 0.0),
    (.10, _middle, .05),
    (.13, _middle, 0.0),
    (.14, _hidden, .05),
    (.25, _hidden, .05),
    (.31, _hidden, -.05),
    (.35, _wide, -.05),
    (.40, _wide, .05),
    (.45, _wide, -.05),
    (.50, _wide, 0.0),
    (.55, _narrow, .05),
    (.60, _narrow, 0.0),
    (.61, _hidden, 0.0),
  ];

  @override
  Widget build(BuildContext context) {
    if (progress >= _frames.last.$1) return child;
    final end = _frames.indexWhere((frame) => frame.$1 > progress);
    final (startTime, start, startShift) = _frames[end - 1];
    final (endTime, next, nextShift) = _frames[end];
    if (start == _hidden && next == _hidden) return child;
    final blend = (progress - startTime) / (endTime - startTime);
    double lerp(double a, double b) => ui.lerpDouble(a, b, blend)!;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        child,
        Positioned.fill(
          key: const ValueKey('cyberpunk-create-ghost'),
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: FractionalTranslation(
                translation: Offset(lerp(startShift, nextShift), 0),
                child: ClipPath(
                  key: const ValueKey('cyberpunk-checklist-glitch-clip'),
                  clipper: _CyberpunkChecklistGlitchClip(
                    top: lerp(start.$1, next.$1),
                    bottom: lerp(start.$2, next.$2),
                    leftBottom: lerp(start.$3, next.$3),
                    notch: lerp(start.$4, next.$4),
                  ),
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: face,
                      shape: _cyberpunkBevel.copyWith(
                        side: const BorderSide(color: _brandYellow),
                      ),
                    ),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CyberpunkChecklistGlitchClip extends CustomClipper<Path> {
  const _CyberpunkChecklistGlitchClip({
    required this.top,
    required this.bottom,
    required this.leftBottom,
    required this.notch,
  });

  final double top;
  final double bottom;
  final double leftBottom;
  final double notch;

  @override
  Path getClip(Size size) => Path()
    ..moveTo(0, top * size.height)
    ..lineTo(size.width, top * size.height)
    ..lineTo(size.width, bottom * size.height)
    ..lineTo(.95 * size.width, bottom * size.height)
    ..lineTo(.95 * size.width, notch * size.height)
    ..lineTo(.85 * size.width, notch * size.height)
    ..lineTo(.85 * size.width, bottom * size.height)
    ..lineTo(.08 * size.width, bottom * size.height)
    ..lineTo(0, leftBottom * size.height)
    ..close();

  @override
  bool shouldReclip(_CyberpunkChecklistGlitchClip oldClipper) =>
      top != oldClipper.top ||
      bottom != oldClipper.bottom ||
      leftBottom != oldClipper.leftBottom ||
      notch != oldClipper.notch;
}

class _CyberpunkCreateSlices extends StatelessWidget {
  const _CyberpunkCreateSlices({required this.frame, required this.child});

  final int? frame;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final step = frame;
    final direction = step == null || step.isEven ? 1.0 : -1.0;
    return CustomPaint(
      key: const ValueKey('cyberpunk-create-glitch'),
      foregroundPainter: _CyberpunkSlices(step),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          child,
          if (step != null)
            Positioned.fill(
              key: const ValueKey('cyberpunk-create-ghost'),
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      for (final (hue, top, height, offset) in [
                        (_cyberpunkCyan, 0.32 + (step % 3) * 0.05, 0.11, 4.0),
                        (_cyberpunkRed, 0.45 + (step % 3) * 0.04, 0.10, -5.0),
                        (
                          const Color(0xFFFFF3DE),
                          0.58 - (step % 3) * 0.04,
                          0.08,
                          6.0
                        ),
                      ])
                        ClipRect(
                          clipper: _CyberpunkGlitchBand(top, height),
                          child: Transform.translate(
                            offset: Offset(offset * direction, 0),
                            child: ColorFiltered(
                              colorFilter:
                                  ColorFilter.mode(hue, BlendMode.srcIn),
                              child: child,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CyberpunkGlitchBand extends CustomClipper<Rect> {
  const _CyberpunkGlitchBand(this.top, this.height);

  final double top;
  final double height;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, size.height * top, size.width, size.height * height);

  @override
  bool shouldReclip(_CyberpunkGlitchBand oldClipper) =>
      oldClipper.top != top || oldClipper.height != height;
}

class _CyberpunkSlices extends CustomPainter {
  const _CyberpunkSlices(this.step);

  final int? step;

  @override
  void paint(Canvas canvas, Size size) {
    final frame = step;
    if (frame == null || size.isEmpty) return;
    final cyan = Paint()..color = const Color(0x826EE5EB);
    final coral = Paint()..color = const Color(0xA4FF7881);
    final y = size.height * (0.12 + (frame * 3 % 7) * 0.095);
    final change = frame.isEven ? 0.58 : 0.31;
    canvas.drawRect(
        Rect.fromLTWH(size.width * change, y, size.width * (0.9 - change), 2),
        cyan);
    canvas.drawRect(
        Rect.fromLTWH(
            1, math.min(y + 4, size.height), size.width * (change - 0.08), 1),
        coral);
  }

  @override
  bool shouldRepaint(_CyberpunkSlices oldDelegate) => oldDelegate.step != step;
}
