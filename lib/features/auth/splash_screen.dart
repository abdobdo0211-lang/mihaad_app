import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../data/api_client.dart';
import '../../widgets/app_widgets.dart';
import '../dashboard/dashboard_shell.dart';
import '../landing/landing_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.api});

  final ApiClient api;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final AnimationController _loopController;
  late final Animation<double> _scale;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _loopController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1450),
    )..repeat();
    _scale = CurvedAnimation(parent: _controller, curve: Curves.easeOutBack);
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, .16),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _start();
  }

  Future<void> _start() async {
    _controller.forward();
    await Future.wait([
      widget.api.restoreSession(),
      Future<void>.delayed(const Duration(milliseconds: 1800)),
    ]);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => widget.api.isLoggedIn
            ? DashboardShell(api: widget.api)
            : LandingScreen(api: widget.api),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _loopController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE4F5ED), Color(0xFFFFFFFF), Color(0xFFF9F5ED)],
          ),
        ),
        child: Center(
          child: FadeTransition(
            opacity: _fade,
            child: SlideTransition(
              position: _slide,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedBuilder(
                    animation: _loopController,
                    builder: (context, child) {
                      final pulse =
                          0.97 +
                          (_loopController.value < .5
                                  ? _loopController.value
                                  : 1 - _loopController.value) *
                              .12;
                      final turn = _loopController.value;
                      return ScaleTransition(
                        scale: _scale,
                        child: Transform.scale(
                          scale: pulse,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                width: 128,
                                height: 128,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Color(0x220F4A43),
                                      blurRadius: 34,
                                      offset: Offset(0, 18),
                                    ),
                                  ],
                                ),
                              ),
                              Transform.rotate(
                                angle: turn * 6.283185307,
                                child: SizedBox(
                                  width: 134,
                                  height: 134,
                                  child: CircularProgressIndicator(
                                    value: .72,
                                    strokeWidth: 4,
                                    strokeCap: StrokeCap.round,
                                    color: AppColors.gold,
                                    backgroundColor: AppColors.line,
                                  ),
                                ),
                              ),
                              const MihaadLogo(size: 94, framed: false),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'مِهاد',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'تشغيل حضانتك من شاشة واحدة',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: 126,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(100),
                      child: AnimatedBuilder(
                        animation: _loopController,
                        builder: (context, _) => LinearProgressIndicator(
                          value: .35 + (_loopController.value * .55),
                          minHeight: 5,
                          color: AppColors.primary,
                          backgroundColor: AppColors.line,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
