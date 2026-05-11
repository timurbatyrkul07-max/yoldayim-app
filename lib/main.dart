import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/location/location_provider.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_colors.dart';
import 'core/widgets/yoldayim_logo.dart';
import 'features/home/home_page.dart';

void main() {
  runApp(
    const ProviderScope(
      child: YoldayimApp(),
    ),
  );
}

class YoldayimApp extends StatelessWidget {
  const YoldayimApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Yoldayım',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      locale: const Locale('tr', 'TR'),
      supportedLocales: const [
        Locale('tr', 'TR'),
        Locale('en', 'US'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const SplashScreen(),
    );
  }
}

/// Splash screen.
/// — Показывает логотип
/// — Запрашивает разрешение на геолокацию (через userLocationProvider)
/// — После 2 секунд переходит на HomePage
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Триггер загрузки локации параллельно с показом splash.
    // ref.read() запускает провайдер; .build() выполнит запрос разрешения + GPS.
    // Виджет не watch'ит этот провайдер — нам важно ТРИГГЕРНУТЬ загрузку,
    // а результат подхватят другие страницы (карта, route_details).
    Future.microtask(() => ref.read(userLocationProvider));

    // Через 2.2 сек переключаемся на главную
    Future.delayed(const Duration(milliseconds: 2200), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomePage()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final topCircle = size.width * 0.70;
    final bottomCircle = size.width * 0.55;

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Stack(
        children: [
          // === Круг 1: Galata Tower (вверху-слева) ===
          Positioned(
            top: -topCircle * 0.18,
            left: -topCircle * 0.18,
            child: _PhotoCircle(
              size: topCircle,
              asset: 'assets/images/galata.jpg',
            ),
          ),
          // === Круг 2: Голубая мечеть (внизу-слева) ===
          Positioned(
            bottom: -bottomCircle * 0.22,
            left: -bottomCircle * 0.22,
            child: _PhotoCircle(
              size: bottomCircle,
              asset: 'assets/images/bosphorus.jpg',
            ),
          ),
          // === ЛОГО ПО ЦЕНТРУ ===
          Center(
            child: Padding(
              padding: EdgeInsets.only(left: size.width * 0.25),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const YoldayimLogo(size: 110),
                  const SizedBox(height: 20),
                  // Wordmark "yoldayım♥" белым (фирменный текст)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'yoldayım',
                        style: GoogleFonts.poppins(
                          fontSize: 36,
                          fontWeight: FontWeight.w800,
                          fontStyle: FontStyle.italic,
                          color: Colors.white,
                          letterSpacing: -1,
                          height: 1,
                        ),
                      ),
                      const SizedBox(width: 3),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Icon(
                          Icons.favorite,
                          color: Colors.white.withValues(alpha: 0.95),
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'İstanbul ulaşım rehberin',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.8),
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoCircle extends StatelessWidget {
  final double size;
  final String asset;

  const _PhotoCircle({required this.size, required this.asset});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        image: DecorationImage(
          image: AssetImage(asset),
          fit: BoxFit.cover,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
    );
  }
}
