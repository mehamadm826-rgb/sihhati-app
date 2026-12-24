import 'package:material_ui/material_ui.dart';

import 'providers/health_controller.dart';
import 'screens/main_shell.dart';
import 'theme/app_theme.dart';

class SihhatiApp extends StatefulWidget {
  final HealthController? controller;

  const SihhatiApp({super.key, this.controller});

  @override
  State<SihhatiApp> createState() => _SihhatiAppState();
}

class _SihhatiAppState extends State<SihhatiApp> {
  late final HealthController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? HealthController();
    if (!_controller.isLoaded) {
      _controller.initialize();
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'صحتي - المساعد الصحي اليومي',
          debugShowCheckedModeBanner: false,
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: _controller.settings.isDarkMode
              ? ThemeMode.dark
              : ThemeMode.light,
          builder: (context, child) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: _controller.isLoaded
              ? MainShell(controller: _controller)
              : const _SplashScreen(),
        );
      },
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.primaryTeal.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(
                Icons.favorite_rounded,
                color: AppColors.primaryTeal,
                size: 38,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'صحتي',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 16),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
