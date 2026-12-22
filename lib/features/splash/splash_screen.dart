import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Shows the static splash artwork briefly on each app start.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 2500), () {
      if (mounted) widget.onFinished();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final landscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    return Scaffold(
      backgroundColor: const Color(0xFFFEFEFE),
      body: SizedBox.expand(
        child: Image.asset(
          'docs/splash_screen.png',
          fit: landscape ? BoxFit.contain : BoxFit.cover,
        ),
      ),
    );
  }
}
