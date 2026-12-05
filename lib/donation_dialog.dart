part of 'main.dart';

const _donationMessage =
    'Hi. Its Akos and Lydia here. We are a couple and currently living far '
    'apart. Akos in England and Lydia is in Australia. For our love to be '
    'together we have a final problem to tackle which is the partnership visa '
    'costs. We are not high earners and we are looking for ways to seek founds '
    'and this is why we are here sharing our talent with you as a well deserved '
    'thank you for your support!\n💕';

class _DonationDialog extends StatelessWidget {
  const _DonationDialog({required this.onOpenLink});

  final ValueChanged<Uri> onOpenLink;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appearance = theme.appearance;
    final typography = appearance == AppTheme.sv
        ? _svDialogTheme(theme).textTheme
        : theme.textTheme;
    final keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;
    final body = typography.bodyLarge?.copyWith(
      color: theme.colorScheme.onSurface,
      height: appearance == AppTheme.sv ? 1.08 : 1.25,
      fontFamily: switch (appearance) {
        AppTheme.cyberpunk => _cyberpunkFont,
        AppTheme.copper || AppTheme.blackMetal => _metalSerif,
        _ => null,
      },
    );
    final linkInk = appearance == AppTheme.cyberpunk
        ? _cyberpunkRed
        : _noteLinkColour(theme);
    const viewType = 'checklist/donation_widget';
    return Dialog.fullscreen(
      key: const ValueKey('donation-dialog'),
      backgroundColor: theme.scaffoldBackgroundColor,
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: _donationFrame(
                theme,
                key: const ValueKey('donation-page-frame'),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 2, 8, 8),
                  child: LayoutBuilder(
                    builder: (context, size) {
                      final gap =
                          ((size.maxHeight - 465) * .10).clamp(4.0, 30.0);
                      final message = ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: size.maxHeight *
                              (appearance == AppTheme.sv ? .35 : .26),
                        ),
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(10, 4, 10, 8),
                          child: Text(
                            _donationMessage,
                            key: const ValueKey('donation-message'),
                            style: body,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding:
                                const EdgeInsetsDirectional.only(start: 10),
                            child: Row(
                              children: [
                                Expanded(
                                  child: AppText(
                                    'donate',
                                    style: typography.titleLarge?.copyWith(
                                      color: theme.colorScheme.onSurface,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  key: const ValueKey('donation-close'),
                                  tooltip: MaterialLocalizations.of(context)
                                      .closeButtonTooltip,
                                  onPressed: () => Navigator.pop(context),
                                  icon: const _AppIcon(Icons.close),
                                ),
                              ],
                            ),
                          ),
                          if (!keyboardVisible) ...[
                            SizedBox(height: gap * .5),
                            if (appearance == AppTheme.sv)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Center(
                                    child: CustomPaint(
                                      key: const ValueKey('donation-hanger'),
                                      size: const Size(54, 18),
                                      painter: _DonationHanger(
                                          theme.colorScheme.outline),
                                    ),
                                  ),
                                  _donationFrame(
                                    theme,
                                    key: const ValueKey(
                                        'donation-message-frame'),
                                    child: Padding(
                                      padding: const EdgeInsets.all(4),
                                      child: message,
                                    ),
                                  ),
                                ],
                              )
                            else
                              message,
                            SizedBox(height: gap),
                            Center(
                              child: _donationFrame(
                                theme,
                                key: const ValueKey('donation-logo-frame'),
                                inset: true,
                                child: Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Image.asset(
                                    'assets/donations/kofi_symbol.png',
                                    key: const ValueKey('donation-logo'),
                                    width: size.maxHeight < 460 ? 48 : 64,
                                    height: size.maxHeight < 460 ? 39 : 52,
                                    fit: BoxFit.contain,
                                    semanticLabel: 'Ko-fi',
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: gap),
                            Center(
                              child: OutlinedButton(
                                key: const ValueKey('donation-browser'),
                                style: _cyberpunkCutAction(context),
                                onPressed: () => onOpenLink(
                                    Uri.https('ko-fi.com', '/akosnemes')),
                                child: const AppText('Open Ko-fi in browser',
                                    textAlign: TextAlign.center),
                              ),
                            ),
                            SizedBox(height: gap * .65),
                            Center(
                              child: TextButton(
                                key: const ValueKey('donation-email'),
                                style: TextButton.styleFrom(
                                  foregroundColor: linkInk,
                                  side: BorderSide.none,
                                  textStyle: body?.copyWith(
                                    fontSize: typography.bodyMedium?.fontSize,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                                onPressed: () => onOpenLink(Uri(
                                    scheme: 'mailto', path: _designerEmail)),
                                child: const Text(_designerEmail,
                                    textAlign: TextAlign.center),
                              ),
                            ),
                            SizedBox(height: gap),
                          ],
                          Expanded(
                            key: const ValueKey('donation-widget-slot'),
                            child: switch (defaultTargetPlatform) {
                              TargetPlatform.android =>
                                const AndroidView(viewType: viewType),
                              TargetPlatform.iOS =>
                                const UiKitView(viewType: viewType),
                              _ => const SizedBox.shrink(),
                            },
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DonationHanger extends CustomPainter {
  const _DonationHanger(this.ink);

  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final pin = Offset(size.width / 2, 4);
    final cord = Path()
      ..moveTo(2, size.height)
      ..lineTo(pin.dx, pin.dy)
      ..lineTo(size.width - 2, size.height);
    final paint = Paint()..color = ink;
    canvas.drawPath(
        cord,
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);
    canvas.drawRect(Rect.fromCenter(center: pin, width: 6, height: 6),
        paint..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(_DonationHanger oldDelegate) => oldDelegate.ink != ink;
}

Widget _donationFrame(ThemeData theme,
    {required Key key, required Widget child, bool inset = false}) {
  final appearance = theme.appearance;
  final surface =
      theme.dialogTheme.backgroundColor ?? theme.colorScheme.surface;
  if (appearance == AppTheme.pastel) {
    return KeyedSubtree(
      key: key,
      child: _pastelLift(theme, child, inset: inset, colour: surface),
    );
  }
  final accent = theme.colorScheme.primary;
  final shape = switch (appearance) {
    AppTheme.cyberpunk => _CyberpunkPopupFrame(
        side: BorderSide(color: theme.colorScheme.outline, width: 1.5),
        accent: accent,
        cutCorners: true,
      ),
    AppTheme.pixel => RoundedRectangleBorder(
        side: BorderSide(color: accent, width: 1.5),
      ),
    _ =>
      _copperFrame(theme, theme.dialogTheme.shape! as RoundedRectangleBorder),
  };
  return DecoratedBox(
    key: key,
    decoration: ShapeDecoration(
      color: surface,
      shape: shape,
      shadows: appearance == AppTheme.pixel
          ? [BoxShadow(color: accent.withValues(alpha: .24), blurRadius: 8)]
          : null,
    ),
    child: child,
  );
}
