import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pomodoist/ui/core/localization/app_l10n.dart';
import 'package:pomodoist/ui/core/themes/app_motion.dart';
import 'package:pomodoist/ui/core/themes/app_theme.dart';
import 'package:pomodoist/ui/settings/view_models/theme_settings_view_model.dart';

class LoginWelcomeCard extends StatelessWidget {
  const LoginWelcomeCard({
    required this.child,
    required this.registerRoute,
    super.key,
  });
  final Widget child;
  final String registerRoute;

  static AppThemePalette paletteOf(BuildContext context) {
    final sepia = builtinAppThemes.firstWhere((theme) => theme.id == 'sepia');
    return Theme.of(context).brightness == Brightness.dark
        ? sepia.dark
        : sepia.light;
  }

  @override
  Widget build(BuildContext context) {
    final colors = paletteOf(context);
    final text = Theme.of(context).textTheme;
    return ColoredBox(
      color: colors.surfaceTint,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, bounds) {
            final wide = bounds.maxWidth >= 720;
            final headingStyle = (wide
                ? text.displayMedium
                : text.displaySmall)!;
            final heading = Text(
              context.l10n.loginWelcomeBack,
              style: headingStyle.copyWith(
                height: 1.12,
                letterSpacing: -1.2,
                fontWeight: FontWeight.w700,
                color: colors.primaryText,
              ),
            );
            // Allow wrapping instead of cancelling an accessibility text increase.
            final size = headingStyle.fontSize!;
            final enlarged =
                MediaQuery.textScalerOf(context).scale(size) > size;
            final form = Padding(
              padding: EdgeInsets.symmetric(
                horizontal: wide ? 44 : 24,
                vertical: wide ? 40 : 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: enlarged
                        ? heading
                        : FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: heading,
                          ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    context.l10n.onboardingAccountSubtitle,
                    style: text.bodyLarge?.copyWith(
                      color: colors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Theme(
                    data: Theme.of(context).copyWith(
                      extensions: [
                        ...Theme.of(context).extensions.values.where(
                          (extension) => extension is! AppThemePalette,
                        ),
                        colors,
                      ],
                    ),
                    child: child,
                  ),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        context.l10n.loginCreateAccountPrompt,
                        style: text.bodySmall?.copyWith(
                          color: colors.secondaryText,
                        ),
                      ),
                      TextButton(
                        key: const Key('login-register-link'),
                        onPressed: () => context.go(registerRoute),
                        child: Text(
                          context.l10n.loginCreateAccountAction,
                          style: text.labelLarge?.copyWith(
                            color: colors.primaryText,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
            return Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(wide ? 24 : 16),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: wide ? 910 : 440),
                  child: Material(
                    color: colors.surface,
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                      side: BorderSide(color: colors.border),
                    ),
                    child: wide
                        ? IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const Expanded(
                                  child: _PomoPoster(compact: false),
                                ),
                                Expanded(child: form),
                              ],
                            ),
                          )
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SizedBox(
                                height: 142,
                                child: _PomoPoster(compact: true),
                              ),
                              form,
                            ],
                          ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PomoPoster extends StatefulWidget {
  const _PomoPoster({required this.compact});
  final bool compact;
  @override
  State<_PomoPoster> createState() => _PomoPosterState();
}

class _PomoPosterState extends State<_PomoPoster> {
  static const moods = ['greeting', 'happy', 'focus'];
  int taps = 0;

  @override
  Widget build(BuildContext context) {
    final compact = widget.compact;
    final size = compact ? 136.0 : 315.0;
    return ClipRect(
      child: CustomPaint(
        painter: _PosterPattern(compact),
        child: Stack(
          children: [
            Align(
              alignment: compact
                  ? AlignmentDirectional.centerEnd
                  : Alignment.center,
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  end: compact ? 8 : 0,
                  top: compact ? 0 : 42,
                ),
                child: IconButton(
                  key: const Key('login-pomo'),
                  padding: EdgeInsets.zero,
                  tooltip: context.l10n.loginGreetPomo,
                  onPressed: () => setState(() => taps++),
                  icon: TweenAnimationBuilder<double>(
                    key: ValueKey(taps),
                    duration: AppMotion.duration(context, AppMotion.panel),
                    tween: Tween(begin: taps == 0 ? 1.0 : 0.0, end: 1),
                    builder: (context, t, child) => Transform.translate(
                      offset: Offset(0, -8 * math.sin(t * math.pi)),
                      child: child,
                    ),
                    child: Image.asset(
                      'assets/pomo/${moods[taps % moods.length]}-still.webp',
                      width: size,
                      height: size,
                      gaplessPlayback: true,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              start: compact ? 18 : 26,
              top: compact ? 16 : 22,
              child: Text(
                'Pomodoist',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: const Color(0xff54281c),
                  fontWeight: FontWeight.w700,
                  letterSpacing: -1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PosterPattern extends CustomPainter {
  const _PosterPattern(this.compact);
  final bool compact;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xffffb190);
    canvas.drawRect(Offset.zero & size, paint);
    paint.color = const Color(0x33993c2b);
    for (double x = 3; x < size.width; x += 7) {
      for (double y = 3; y < size.height; y += 7) {
        canvas.drawCircle(Offset(x, y), .8, paint);
      }
    }
    final oval = Rect.fromLTWH(
      compact ? size.width * .14 : -size.width * .16,
      size.height * (compact ? .43 : .2),
      size.width * (compact ? 1.23 : 1.32),
      size.height * 1.3,
    );
    canvas.drawOval(oval.inflate(18), paint..color = const Color(0xffffa777));
    canvas.drawOval(oval, paint..color = const Color(0xffffe0a7));
  }

  @override
  bool shouldRepaint(_PosterPattern oldDelegate) =>
      oldDelegate.compact != compact;
}
