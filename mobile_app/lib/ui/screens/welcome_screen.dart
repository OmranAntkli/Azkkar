import 'package:flutter/material.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({required this.onStart, super.key});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [
                  scheme.primaryContainer.withValues(alpha: 0.72),
                  theme.scaffoldBackgroundColor,
                  scheme.secondaryContainer.withValues(alpha: 0.5),
                ],
                stops: const [0, 0.55, 1],
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _WelcomePatternPainter(
                  color: scheme.primary.withValues(alpha: 0.075),
                ),
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxHeight < 900;
                final horizontalPadding = constraints.maxWidth >= 720
                    ? 56.0
                    : 22.0;

                return SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    compact ? 18 : 28,
                    horizontalPadding,
                    24,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: (constraints.maxHeight - (compact ? 42 : 52))
                          .clamp(0, double.infinity),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _BrandHeader(compact: compact),
                        SizedBox(height: compact ? 28 : 48),
                        _HeroMark(compact: compact),
                        SizedBox(height: compact ? 22 : 34),
                        Text(
                          'رفيقك للذكر\nفي كل يوم',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineLarge?.copyWith(
                            color: scheme.onSurface,
                            fontWeight: FontWeight.w900,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'لحظات هادئة تقرّبك من الذكر، بنصوص واضحة وتجربة صُمّمت لترافقك ببساطة وطمأنينة.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        SizedBox(height: compact ? 24 : 34),
                        LayoutBuilder(
                          builder: (context, featureConstraints) {
                            const spacing = 10.0;
                            final wide = featureConstraints.maxWidth >= 680;
                            final itemWidth = wide
                                ? (featureConstraints.maxWidth - spacing * 2) /
                                      3
                                : featureConstraints.maxWidth;
                            return Wrap(
                              spacing: spacing,
                              runSpacing: spacing,
                              children: [
                                _FeatureCard(
                                  width: itemWidth,
                                  icon: Icons.verified_outlined,
                                  title: '٧٧ ذكرًا موثّقًا',
                                  subtitle: 'مع المصدر وعدد التكرار',
                                ),
                                _FeatureCard(
                                  width: itemWidth,
                                  icon: Icons.cloud_off_rounded,
                                  title: 'يعمل دون إنترنت',
                                  subtitle: 'وردك معك أينما كنت',
                                ),
                                _FeatureCard(
                                  width: itemWidth,
                                  icon: Icons.notifications_active_outlined,
                                  title: 'تذكير لطيف',
                                  subtitle: 'ذكر مناسب خلال يومك',
                                ),
                              ],
                            );
                          },
                        ),
                        SizedBox(height: compact ? 28 : 42),
                        FilledButton.icon(
                          key: const ValueKey('welcome-start-button'),
                          onPressed: onStart,
                          icon: const Icon(Icons.arrow_back_rounded),
                          label: const Text('ابدأ رحلتك'),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(58),
                            textStyle: theme.textTheme.titleMedium?.copyWith(
                              fontFamily: 'NotoKufiArabic',
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'خصوصيتك محفوظة • لا يحتاج إلى حساب',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: compact ? 42 : 48,
          height: compact ? 42 : 48,
          decoration: BoxDecoration(
            color: scheme.primary,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: scheme.primary.withValues(alpha: 0.22),
                blurRadius: 18,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            'و',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontFamily: 'Amiri',
              color: scheme.onPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('وِرد', style: Theme.of(context).textTheme.titleLarge),
            Text(
              'ذكرٌ يرافق يومك',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ],
    );
  }
}

class _HeroMark extends StatelessWidget {
  const _HeroMark({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final size = compact ? 112.0 : 140.0;
    return Center(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: scheme.surface.withValues(alpha: 0.82),
          border: Border.all(
            color: scheme.secondary.withValues(alpha: 0.4),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: scheme.primary.withValues(alpha: 0.18),
              blurRadius: 34,
              offset: const Offset(0, 16),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              Icons.nightlight_round,
              size: size * 0.58,
              color: scheme.primary,
            ),
            Positioned(
              top: size * 0.2,
              left: size * 0.23,
              child: Icon(
                Icons.auto_awesome_rounded,
                size: size * 0.2,
                color: scheme.secondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.width,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final double width;
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: width,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: scheme.surface.withValues(alpha: 0.76),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: Icon(icon, color: scheme.onPrimaryContainer, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WelcomePatternPainter extends CustomPainter {
  const _WelcomePatternPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    const radius = 38.0;
    for (var row = -1; row < size.height / (radius * 1.5) + 1; row++) {
      for (var column = -1; column < size.width / (radius * 2) + 1; column++) {
        final offset = row.isEven ? 0.0 : radius;
        final center = Offset(column * radius * 2 + offset, row * radius * 1.5);
        canvas.drawCircle(center, radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _WelcomePatternPainter oldDelegate) =>
      oldDelegate.color != color;
}
