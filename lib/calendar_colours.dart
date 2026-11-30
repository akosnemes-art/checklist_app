part of 'main.dart';

Color _defaultCalendarEntryColour(ThemeData theme, CalendarEntryKind kind) {
  final role = kind == CalendarEntryKind.task
      ? _ThemeColour.checklistAccent
      : _ThemeColour.notesAccent;
  return theme.custom(role) ??
      _themeColourDefaults(theme.appearance!, false)[role]!;
}

Color _calendarEntryColour(ThemeData theme, CalendarEntry entry) =>
    switch (entry.colour) {
      final value? => Color(value),
      null => _defaultCalendarEntryColour(theme, entry.kind),
    };

List<Color> _calendarThemeColours(ThemeData theme) {
  final defaults = _themeColourDefaults(theme.appearance!, false);
  return {
    for (final role in [
      _ThemeColour.checklistAccent,
      _ThemeColour.notesAccent,
      _ThemeColour.high,
      _ThemeColour.low,
      _ThemeColour.medium,
      _ThemeColour.borders,
      _ThemeColour.links,
      _ThemeColour.text,
      _ThemeColour.buttons,
      _ThemeColour.sidebar,
      _ThemeColour.panel,
    ])
      (theme.custom(role) ?? defaults[role]!).withValues(alpha: 1),
    // A custom theme can set every role to the same colour.
    for (final alpha in [.15, .30, .45, .60, .75, .90])
      Color.lerp(theme.colorScheme.surface,
          _contrastingInk(theme.colorScheme.surface), alpha)!,
  }.take(6).toList();
}

typedef _CalendarColourChoice = ({int? colour, List<int?> palette});

class _CalendarColourDialog extends StatefulWidget {
  const _CalendarColourDialog({required this.palette, required this.selected});

  final List<int?> palette;
  final int? selected;

  @override
  State<_CalendarColourDialog> createState() => _CalendarColourDialogState();
}

class _CalendarColourDialogState extends State<_CalendarColourDialog> {
  late final _palette = List<int?>.of(widget.palette);
  late int? _selected = widget.selected;
  int? _editing;
  HSVColor? _draft;

  void _selectTheme(Color colour) => setState(() {
        _selected = colour.toARGB32();
        _editing = null;
        _draft = null;
      });

  void _selectCustom(int index, Color fallback) => setState(() {
        _editing = index;
        final value = _palette[index];
        _draft = HSVColor.fromColor(value == null ? fallback : Color(value));
        _selected = _draft!.toColor().toARGB32();
      });

  void _save() {
    if (_editing case final index?) _palette[index] = _selected;
    Navigator.pop(context, (colour: _selected, palette: _palette));
  }

  Widget _slot(
      {required Key key,
      required String label,
      required int index,
      required bool selected,
      required VoidCallback onTap,
      Color? colour}) {
    return Expanded(
      child: Semantics(
        selected: selected,
        child: Tooltip(
          message: localizeText(context, label, {'slot': index + 1}),
          child: _IconPressScope(
            child: InkWell(
              key: key,
              onTap: onTap,
              child: SizedBox(
                height: 44,
                child: Center(
                  child: _CalendarSwatchFace(
                      size: 27,
                      colour: colour,
                      selected: selected,
                      add: colour == null),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colours = _calendarThemeColours(theme);
    return _popupAlert(
      context,
      key: const ValueKey('calendar-colour-dialog'),
      title: const AppText('colour'),
      scrollable: true,
      content: SizedBox(
        width: 380,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppText('theme colours'),
            Row(children: [
              for (var i = 0; i < colours.length; i++)
                _slot(
                    key: ValueKey('calendar-theme-colour-$i'),
                    label: 'theme colour {slot}',
                    index: i,
                    colour: colours[i],
                    selected:
                        _editing == null && _selected == colours[i].toARGB32(),
                    onTap: () => _selectTheme(colours[i])),
            ]),
            const AppText('custom colours'),
            Row(children: [
              for (var i = 0; i < _palette.length; i++)
                _slot(
                    key: ValueKey('calendar-custom-colour-$i'),
                    label: 'custom colour {slot}',
                    index: i,
                    colour: _editing == i
                        ? _draft?.toColor()
                        : switch (_palette[i]) {
                            final value? => Color(value),
                            null => null,
                          },
                    selected: _editing == i ||
                        (_editing == null &&
                            _palette[i] != null &&
                            _palette[i] == _selected),
                    onTap: () => _selectCustom(i, colours.first)),
            ]),
            if (_draft case final draft?)
              _HsvColourSliders(
                value: draft,
                keyPrefix: 'calendar',
                onChanged: (change) => setState(() {
                  _draft = change(_draft!);
                  _selected = _draft!.toColor().toARGB32();
                  _palette[_editing!] = _selected;
                }),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const AppText('cancel')),
        _BrightActionButton(onPressed: _save, child: const AppText('save')),
      ],
    );
  }
}

class _CalendarSwatchFace extends StatelessWidget {
  const _CalendarSwatchFace(
      {required this.size,
      this.colour,
      this.selected = false,
      this.add = false});
  final double size;
  final Color? colour;
  final bool selected;
  final bool add;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final edge = BorderSide(
      color: theme.appearance == AppTheme.cyberpunk
          ? _cyberpunkRed
          : theme.colorScheme.outline,
      width: selected ? 2 : 1,
    );
    final shape = switch (theme.appearance) {
      AppTheme.cyberpunk => _cyberpunkCalendarBevel.copyWith(
          side: edge,
          borderRadius:
              const BorderRadius.only(bottomRight: Radius.circular(6))),
      AppTheme.sv => _svControlFrame(theme).copyWith(side: edge),
      _ => _copperFrame(
          theme,
          RoundedRectangleBorder(
              borderRadius: _pastelRadius(theme, scale: .45), side: edge)),
    };
    final fill = colour ?? theme.colorScheme.surface;
    final mark = Center(
      child: add || selected
          ? _AppIcon(
              add ? Icons.add_rounded : Icons.check_rounded,
              size: 15,
              color: _contrastingInk(fill),
            )
          : null,
    );
    return SizedBox.square(
      dimension: size,
      child: theme.appearance == AppTheme.pastel
          ? _PastelPressFace(
              radius: _pastelRadius(theme, scale: .45),
              colour: fill,
              pressed: selected,
              restingDepth: add ? .8 : 0,
              child: mark,
            )
          : DecoratedBox(
              decoration: ShapeDecoration(color: fill, shape: shape),
              child: mark,
            ),
    );
  }
}

SliderComponentShape _calendarSliderThumb(ThemeData theme) {
  final border = BorderSide(color: theme.colorScheme.outline, width: 1.2);
  final shape = switch (theme.appearance) {
    AppTheme.cyberpunk => const BeveledRectangleBorder(
        side: BorderSide(color: _cyberpunkRed, width: 1.2),
        borderRadius: BorderRadius.only(bottomRight: Radius.circular(4)),
      ),
    AppTheme.sv => _svControlFrame(theme),
    _ => _copperFrame(
        theme,
        RoundedRectangleBorder(
            borderRadius: _pastelRadius(theme), side: border)),
  };
  final colour = switch (theme.appearance) {
    AppTheme.cyberpunk => _cyberpunkRed,
    AppTheme.pastel => _pastelLavender,
    AppTheme.sv => _svControlFace(theme),
    _ => theme.colorScheme.primary,
  };
  return _CalendarSliderThumb(shape, colour,
      glow: theme.appearance == AppTheme.pixel ||
          theme.appearance == AppTheme.cyberpunk);
}

class _CalendarSliderThumb extends SliderComponentShape {
  const _CalendarSliderThumb(this.shape, this.colour, {required this.glow});
  final OutlinedBorder shape;
  final Color colour;
  final bool glow;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) => const Size(13, 16);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final rect = Rect.fromCenter(center: center, width: 13, height: 16);
    final path = shape.getOuterPath(rect, textDirection: textDirection);
    final canvas = context.canvas;
    if (glow) {
      canvas.drawPath(
          path,
          Paint()
            ..color =
                colour.withValues(alpha: .42 + activationAnimation.value * .35)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3));
    }
    canvas.drawPath(path, Paint()..color = colour);
    shape.paint(canvas, rect, textDirection: textDirection);
  }
}

class _CalendarPaletteIcon extends StatefulWidget {
  const _CalendarPaletteIcon();

  @override
  State<_CalendarPaletteIcon> createState() => _CalendarPaletteIconState();
}

class _CalendarPaletteIconState extends State<_CalendarPaletteIcon>
    with SingleTickerProviderStateMixin {
  late final _sweep = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _sweep
        ..stop()
        ..value = 0;
    } else if (!_sweep.isAnimating) {
      _sweep.repeat();
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appearance = Theme.of(context).appearance;
    final glow =
        appearance == AppTheme.pixel || appearance == AppTheme.cyberpunk;
    final rainbow = AnimatedBuilder(
      key: const ValueKey('calendar-palette-rainbow'),
      animation: _sweep,
      child: const _AppIcon(Icons.palette_outlined,
          size: 24, color: Colors.white, cyberpunkEffect: false),
      builder: (context, child) {
        final hue = 360 * _sweep.value;
        final face = ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) => SweepGradient(
            colors: const [
              Color(0xFFFF4564),
              Color(0xFFFFC038),
              Color(0xFF8BE347),
              Color(0xFF32D9DF),
              Color(0xFF728CFF),
              Color(0xFFE860F3),
              Color(0xFFFF4564),
            ],
            transform: GradientRotation(2 * math.pi * _sweep.value),
          ).createShader(bounds),
          child: child,
        );
        if (!glow) return face;
        final colour = HSVColor.fromAHSV(1, hue, .72, 1).toColor();
        return Stack(
          alignment: Alignment.center,
          children: [
            _AppIcon(
              Icons.palette_outlined,
              key: const ValueKey('calendar-palette-glow'),
              size: 24,
              color: colour,
              cyberpunkEffect: false,
              shadows: [
                Shadow(color: colour.withValues(alpha: .72), blurRadius: 7)
              ],
            ),
            face,
          ],
        );
      },
    );
    return appearance == AppTheme.cyberpunk
        ? _CyberpunkActivation(
            active: _IconActivity.isActive(context),
            wordmarkMotion: true,
            builder: (colour, lit) => rainbow,
          )
        : rainbow;
  }
}
