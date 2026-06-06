import 'package:flutter/material.dart';

import '../core/app_theme.dart';

String arNumber(num value) => value.toStringAsFixed(value % 1 == 0 ? 0 : 1);

String currency(Object? value) {
  final amount = num.tryParse('${value ?? 0}') ?? 0;
  return '${arNumber(amount)} ر.س';
}

String readField(
  Map<String, dynamic> item,
  List<String> keys, {
  String fallback = '-',
}) {
  for (final key in keys) {
    final parts = key.split('.');
    Object? cursor = item;
    for (final part in parts) {
      cursor = cursor is Map ? cursor[part] : null;
    }
    final text = cursor?.toString().trim();
    if (text != null && text.isNotEmpty && text != 'null') return text;
  }
  return fallback;
}

class MihaadLogo extends StatelessWidget {
  const MihaadLogo({
    super.key,
    this.size = 74,
    this.fit = BoxFit.contain,
    this.framed = true,
  });

  final double size;
  final BoxFit fit;
  final bool framed;

  @override
  Widget build(BuildContext context) {
    if (!framed) {
      return SizedBox(
        width: size,
        height: size,
        child: Image.asset('assets/images/logo.png', fit: fit),
      );
    }

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * .24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x220F4A43),
            blurRadius: 28,
            offset: Offset(0, 16),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * .18),
        child: Image.asset('assets/images/logo.png', fit: fit),
      ),
    );
  }
}

class LoginLogoBanner extends StatefulWidget {
  const LoginLogoBanner({super.key});

  @override
  State<LoginLogoBanner> createState() => _LoginLogoBannerState();
}

class _LoginLogoBannerState extends State<LoginLogoBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _lift;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
    _lift = Tween<double>(
      begin: 0,
      end: -5,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _scale = Tween<double>(
      begin: .99,
      end: 1.015,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _lift.value),
          child: Transform.scale(scale: _scale.value, child: child),
        );
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 118,
                height: 118,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x260F4A43),
                      blurRadius: 34,
                      offset: Offset(0, 18),
                    ),
                  ],
                ),
              ),
              MihaadLogo(size: 112, framed: false),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'مِهاد',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 34,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class MihaadLoading extends StatefulWidget {
  const MihaadLoading({
    super.key,
    this.label = 'جاري التحميل...',
    this.compact = false,
  });

  final String label;
  final bool compact;

  @override
  State<MihaadLoading> createState() => _MihaadLoadingState();
}

class _MihaadLoadingState extends State<MihaadLoading>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1350),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.compact ? 44.0 : 62.0;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: widget.compact ? 10 : 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: size + 16,
                      height: size + 16,
                      child: CircularProgressIndicator(
                        value: _controller.value,
                        strokeWidth: 2.4,
                        color: AppColors.gold,
                        backgroundColor: AppColors.line,
                      ),
                    ),
                    MihaadLogo(size: size, framed: false),
                  ],
                );
              },
            ),
            if (!widget.compact) ...[
              const SizedBox(height: 12),
              Text(
                widget.label,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle!,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      height: 1.5,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.caption,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: color.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                value,
                maxLines: 1,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            if (caption != null)
              Text(
                caption!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class DataTile extends StatelessWidget {
  const DataTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.badge,
    this.value,
    this.color = AppColors.primary,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String? badge;
  final String? value;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              if (value != null)
                Text(
                  value!,
                  style: TextStyle(color: color, fontWeight: FontWeight.w900),
                )
              else if (badge != null)
                Chip(
                  label: Text(
                    badge!,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  visualDensity: VisualDensity.compact,
                  backgroundColor: AppColors.surface,
                  side: const BorderSide(color: AppColors.line),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textMuted),
        ),
      ),
    );
  }
}
