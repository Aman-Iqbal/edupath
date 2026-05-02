import 'package:edupath/career_service.dart';
import 'package:edupath/career_track.dart';
import 'package:edupath/home_screen.dart';
import 'package:edupath/onboarding_screen.dart';
import 'package:edupath/splash_screen.dart';
import 'package:edupath/user_profile.dart';
import 'package:edupath/user_service.dart';
import 'package:edupath/career_fit_screen.dart';
import 'package:edupath/career_map_screen.dart';
import 'package:edupath/study_planner_screen.dart';
import 'package:edupath/progress_screen.dart';
import 'package:edupath/resources_screen.dart';
import 'package:edupath/services/model_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:google_fonts/google_fonts.dart';



void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Status bar style
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  // Initialize Hive for offline storage
  await Hive.initFlutter();
  Hive.registerAdapter(UserProfileAdapter());
  Hive.registerAdapter(CareerTrackAdapter());
  await Hive.openBox<UserProfile>('user_profiles');
  await Hive.openBox('app_settings');

  // Load ML models
  try {
    await ModelService().loadModels();
  } catch (e) {
    debugPrint('⚠ Warning: Could not load ML models: $e');
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserService()),
        ChangeNotifierProvider(create: (_) => CareerService()),
      ],
      child: const PathFinderApp(),
    ),
  );
}

class PathFinderApp extends StatelessWidget {
  const PathFinderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PathFinder',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(),
      initialRoute: '/splash',
      routes: {
        '/splash':        (_) => const SplashScreen(),
        '/onboarding':   (_) => const OnboardingScreen(),
        '/home':          (_) => const HomeScreen(),
        '/career-fit':    (_) => const CareerFitScreen(),
        '/career-map':    (_) => const CareerMapScreen(),
        '/study-planner': (_) => const StudyPlannerScreen(),
        '/progress':      (_) => const ProgressScreen(),
        '/resources':     (_) => const ResourcesScreen(),
      },
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(1.0),
          ),
          child: child!,
        );
      },
    );
  }

  ThemeData _buildTheme() {
    const primaryColor = Color(0xFF0A2463);    // Deep navy
    const accentColor  = Color(0xFF3E92CC);    // Sky blue
    const surfaceColor = Color(0xFF0D1B3E);    // Dark navy
    const bgColor      = Color(0xFF060E24);    // Near black

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary:   primaryColor,
        secondary: accentColor,
        surface:   surfaceColor,
        error:     Color(0xFFFF6B6B),
      ),
      scaffoldBackgroundColor: bgColor,
      textTheme: GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          fontFamily: 'Outfit',
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accentColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            fontFamily: 'Outfit',
          ),
        ),
      ),
    );
  }
}