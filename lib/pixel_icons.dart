part of 'main.dart';

class _AppIcon extends Icon {
  const _AppIcon(super.icon,
      {super.key,
      super.size,
      super.color,
      super.shadows,
      this.active = false,
      this.cyberpunkEffect = true});

  final bool active;
  final bool cyberpunkEffect;

  @override
  Widget build(BuildContext context) {
    final appearance = Theme.of(context).appearance;
    if (appearance == AppTheme.copper &&
        (icon == Icons.check_rounded ||
            icon == Icons.done ||
            icon == Icons.check_box_outlined)) {
      return _CopperGlyph(shine: true, child: super.build(context));
    }
    if (appearance == AppTheme.cyberpunk && cyberpunkEffect && icon != null) {
      return _CyberpunkActivation(
        active: active || _IconActivity.isActive(context),
        wordmarkMotion: true,
        builder: (colour, lit) => Icon(
          icon,
          size: size,
          color: colour,
          shadows: [
            Shadow(
                color: colour.withValues(alpha: lit ? .85 : .48),
                blurRadius: lit ? 8 : 5)
          ],
        ).build(context),
      );
    }
    final glyph = _pixelIconRows[icon];
    final pixel = appearance == AppTheme.pixel;
    if ((!pixel && appearance != AppTheme.sv) || glyph == null) {
      return super.build(context);
    }
    final iconTheme = IconTheme.of(context);
    final dimension = size ?? iconTheme.size ?? 24;
    final scale = iconTheme.applyTextScaling ?? false
        ? MediaQuery.textScalerOf(context).scale(dimension)
        : dimension;
    final colour =
        color ?? iconTheme.color ?? Theme.of(context).colorScheme.primary;
    return CustomPaint(
      key: ValueKey('${pixel ? 'pixel' : 'scribble'}-icon-${icon!.codePoint}'),
      size: Size.square(scale),
      painter: _PixelIconPainter(
        rows: glyph,
        colour: colour.withValues(alpha: colour.a * (iconTheme.opacity ?? 1)),
        active: pixel && (active || _IconActivity.isActive(context)),
        glow: pixel && (shadows?.isNotEmpty ?? false),
        mirrored: icon!.matchTextDirection &&
            Directionality.of(context) == TextDirection.rtl,
      ),
    );
  }
}

class _PixelIconPainter extends CustomPainter {
  const _PixelIconPainter({
    required this.rows,
    required this.colour,
    required this.active,
    required this.glow,
    required this.mirrored,
  });

  static const _resolution = 12;
  final String rows;
  final Color colour;
  final bool active;
  final bool glow;
  final bool mirrored;

  @override
  void paint(Canvas canvas, Size size) {
    final pixel = size.shortestSide / _resolution;
    final origin = Offset((size.width - _resolution * pixel) / 2,
        (size.height - _resolution * pixel) / 2);
    final path = Path();
    for (var y = 0; y < _resolution; y++) {
      final row = int.parse(rows.substring(y * 3, (y + 1) * 3), radix: 16);
      for (var x = 0; x < _resolution; x++) {
        if ((row & (1 << (_resolution - 1 - x))) != 0) {
          final column = mirrored ? _resolution - 1 - x : x;
          path.addRect(
              origin.translate(column * pixel, y * pixel) & Size.square(pixel));
        }
      }
    }
    if (active || glow) {
      canvas.drawPath(
        path,
        Paint()
          ..color = colour.withValues(alpha: colour.a * (active ? .74 : .48))
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, active ? 5 : 3),
      );
    }
    canvas.drawPath(
        path,
        Paint()
          ..color = colour
          ..isAntiAlias = false);
  }

  @override
  bool shouldRepaint(_PixelIconPainter oldDelegate) =>
      oldDelegate.rows != rows ||
      oldDelegate.colour != colour ||
      oldDelegate.active != active ||
      oldDelegate.glow != glow ||
      oldDelegate.mirrored != mirrored;
}

class _IconActivity extends InheritedWidget {
  const _IconActivity({required this.active, required super.child});

  final bool active;

  static bool isActive(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_IconActivity>()?.active ??
      false;

  @override
  bool updateShouldNotify(_IconActivity oldWidget) =>
      active != oldWidget.active;
}

Widget _cyberpunkIconLayer(
  BuildContext context,
  Set<WidgetState> states,
  Widget? child,
) =>
    _IconActivity(
      active: states.contains(WidgetState.pressed) ||
          states.contains(WidgetState.selected) ||
          _IconActivity.isActive(context),
      child: child ?? const SizedBox.shrink(),
    );

class _IconPressScope extends StatefulWidget {
  const _IconPressScope({required this.child});

  final Widget child;

  @override
  State<_IconPressScope> createState() => _IconPressScopeState();
}

class _IconPressScopeState extends State<_IconPressScope> {
  int? _pointer;
  bool _pressed = false;

  void _release(PointerEvent event) {
    if (event.pointer != _pointer) return;
    _pointer = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _pointer == null) setState(() => _pressed = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (Theme.of(context).appearance != AppTheme.cyberpunk) return widget.child;
    return Listener(
      onPointerDown: (event) => setState(() {
        _pointer = event.pointer;
        _pressed = true;
      }),
      onPointerUp: _release,
      onPointerCancel: _release,
      child: _IconActivity(active: _pressed, child: widget.child),
    );
  }
}

class _AppPopupMenuButton<T> extends StatefulWidget {
  const _AppPopupMenuButton({
    super.key,
    required this.itemBuilder,
    required this.tooltip,
    required this.onSelected,
    this.icon,
    this.child,
    this.initialValue,
    this.popUpAnimationStyle,
    this.padding = const EdgeInsets.all(8),
    this.position,
  }) : assert((icon == null) != (child == null));

  final PopupMenuItemBuilder<T> itemBuilder;
  final String tooltip;
  final PopupMenuItemSelected<T> onSelected;
  final Widget? icon;
  final Widget? child;
  final T? initialValue;
  final AnimationStyle? popUpAnimationStyle;
  final EdgeInsetsGeometry padding;
  final PopupMenuPosition? position;

  @override
  State<_AppPopupMenuButton<T>> createState() => _AppPopupMenuButtonState<T>();
}

class _AppPopupMenuButtonState<T> extends State<_AppPopupMenuButton<T>> {
  bool _open = false;

  Widget? _withActivity(Widget? child, bool themed) => child == null || !themed
      ? child
      : _IconActivity(active: _open, child: child);

  @override
  Widget build(BuildContext context) {
    final appearance = Theme.of(context).appearance;
    final themed =
        appearance == AppTheme.pixel || appearance == AppTheme.cyberpunk;
    return PopupMenuButton<T>(
      itemBuilder: widget.itemBuilder,
      onSelected: (value) {
        if (themed) setState(() => _open = false);
        widget.onSelected(value);
      },
      onOpened: themed ? () => setState(() => _open = true) : null,
      onCanceled: themed ? () => setState(() => _open = false) : null,
      tooltip: widget.tooltip,
      icon: _withActivity(widget.icon, themed),
      padding: widget.padding,
      initialValue: widget.initialValue,
      popUpAnimationStyle: widget.popUpAnimationStyle,
      position: widget.position,
      child: _withActivity(widget.child, themed),
    );
  }
}

class _AppDropdownGlyph extends StatefulWidget {
  const _AppDropdownGlyph({required this.builder});

  final Widget Function(Widget icon, VoidCallback? onTap) builder;

  @override
  State<_AppDropdownGlyph> createState() => _AppDropdownGlyphState();
}

class _AppDropdownGlyphState extends State<_AppDropdownGlyph> {
  bool _opened = false;

  @override
  Widget build(BuildContext context) {
    const icon = _AppIcon(Icons.arrow_drop_down);
    final appearance = Theme.of(context).appearance;
    if (appearance != AppTheme.pixel && appearance != AppTheme.cyberpunk) {
      return widget.builder(icon, null);
    }
    // The dropdown pushes a popup route before calling onTap.
    if (ModalRoute.isCurrentOf(context) ?? true) _opened = false;
    return widget.builder(
      _IconActivity(active: _opened, child: icon),
      () => setState(() => _opened = true),
    );
  }
}

PopupMenuItem<T> _appCheckedMenuItem<T>(
  BuildContext context, {
  Key? key,
  required T value,
  required bool checked,
  required Widget child,
}) {
  final appearance = Theme.of(context).appearance;
  if (appearance != AppTheme.pixel &&
      appearance != AppTheme.cyberpunk &&
      appearance != AppTheme.copper) {
    return CheckedPopupMenuItem<T>(
      key: key,
      value: value,
      checked: checked,
      child: child,
    );
  }
  return PopupMenuItem<T>(
    key: key,
    value: value,
    child: Semantics(
      checked: checked,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: checked
            ? (appearance == AppTheme.copper
                ? _copperCheckmark(22)
                : const _AppIcon(Icons.done))
            : const SizedBox.square(dimension: 24),
        title: child,
      ),
    ),
  );
}

// Each three-digit hex group is one row of a 12-by-12 Material glyph.
final _pixelIconRows = <IconData, String>{
  Icons.access_time: '0001f839c60666644246261260639c1f8000',
  Icons.add_photo_alternate_outlined: '00000c7de7de40c40040c46c5ec40c7fc000',
  Icons.add_rounded: '0000600600600607fe7fe060060060060000',
  Icons.arrow_back_rounded: '0000600c01803007fe7fe3001800c0060000',
  Icons.arrow_drop_down: '0000000007fe3fc1f80f0060000000000000',
  Icons.block_rounded: '0001f839c60e61642244268670639c1f8000',
  Icons.bolt_outlined: '0000200600600e00f81f0070060040040000',
  Icons.calendar_month_outlined: '0003187fc4047fc4045544045544047fc000',
  Icons.camera_alt_outlined: '0000f079e4624f259a59a4f24627fe000000',
  Icons.cameraswitch_outlined: '00007802c0661fa1fa5f84f8200360000000',
  Icons.check_box_outline_blank: '0007fe4024024024024024024024027fe000',
  Icons.check_box_outlined: '0007fe40240241a4325625c24824027fe000',
  Icons.check_rounded: '00000000600e00c0186306603c0180000000',
  Icons.checklist_rounded: '0000000807be31e0000807be300000000000',
  Icons.chevron_left: '0000180380700e01c01c00e0070038018000',
  Icons.chevron_right: '0001801c00e00700380380700e01c0180000',
  Icons.close_rounded: '00060670e39c1f80f00f01f839c70e606000',
  Icons.dark_mode_outlined: '0001c03c06c06c046047e61e60639c1f8000',
  Icons.done: '00000000600600c0186303601c0180000000',
  Icons.edit_note_rounded: '0000007e00007e000678e71c038030000000',
  Icons.edit_outlined: '00000c00e0360780d81b03606c0780700000',
  Icons.edit_rounded: '00000c00e0360780f81f03e07c0780700000',
  Icons.error_outline: '0001f839c60666646240260666639c1f8000',
  Icons.event_available_outlined: '0003187fc4047fc4044345644c44047fc000',
  Icons.event_outlined: '0003187fc4047fc4044344744744047fc000',
  Icons.file_download_outlined: '0000600600600601f80f00606067fe7fe000',
  Icons.file_upload_outlined: '0000600f01f81680600600606067fe7fe000',
  Icons.format_bold_rounded: '0003f03f831c39c3f83f839c30c3fc3f8000',
  Icons.format_italic_rounded: '00007c07c0380300600600e00c03e03e0000',
  Icons.format_underlined_rounded: '00030c30c30c30c30c1981f80f00003fc000',
  Icons.grass_rounded: '0000000800d80d003030c1981d87de000000',
  Icons.import_export_rounded: '0001803c01801801b01b0030030078030000',
  Icons.info_outline_rounded: '0001f839c66660640246266660639c1f8000',
  Icons.keyboard_arrow_down_rounded: '00000000060670e39c1f80f0060000000000',
  Icons.keyboard_outlined: '0000007fe7fe7fe7fe4f24f27fe000000000',
  Icons.label_outline_rounded: '0000007f840c40640640640c7f8000000000',
  Icons.language_rounded: '0001f83fc6967fe59a59a7fe6963fc1f8000',
  Icons.memory_rounded: '0000f03fc30c6666f66f666630c3fc0f0000',
  Icons.menu_rounded: '0000007fe0000007fe0000007fe000000000',
  Icons.more_vert_rounded: '0000e00e00400000e00e00000400e00e0000',
  Icons.nights_stay_outlined: '0000c01c03402c064006073079e78e078000',
  Icons.note_rounded: '0000007f87fc7f67fe7fe7fe7fe7fe000000',
  Icons.notifications_rounded: '0000600f01f81f81f81f81f83fc3fc060000',
  Icons.palette_outlined: '0001f839c6f669270e50641c6383a01e0000',
  Icons.schedule_rounded: '0001f839c60666644246261260639c1f8000',
  Icons.settings_outlined: '0000602f479e6f62942946f679e2f4060000',
  Icons.sort_rounded: '0000007fe0000007f0000000700000000000',
  Icons.sticky_note_2_rounded: '0007fe7fe7fe70e7fe73e7f67e47f87f0000',
  Icons.translate_rounded: '0000c07f00201680cc1dc31c23e022000000',
  Icons.tune_rounded: '0000187ee0181007fe7be10006077e060000',
  Icons.videogame_asset_outlined: '0000000007fe50e79e5327fe000000000000',
};
