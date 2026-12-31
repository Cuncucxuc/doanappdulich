import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_fonts/google_fonts.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'screens/home_screen.dart';
import 'screens/destinations_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/login_screen.dart';
import 'providers/favorite_provider.dart';
import 'providers/review_provider.dart';
import 'providers/destination_provider.dart';
import 'providers/travel_post_provider.dart';
import 'providers/comment_provider.dart';
import 'providers/accommodation_provider.dart';
import 'screens/community_screen.dart';
import 'screens/tour_routes_screen.dart';
import 'screens/rest_screen.dart';
import 'package:flutter_animate/flutter_animate.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Khởi tạo Firebase
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('Firebase initialized successfully');
  } catch (e) {
    print('Firebase initialization error: $e');
  }

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const TravelGuideApp());
}

class TravelGuideApp extends StatelessWidget {
  const TravelGuideApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => FavoriteProvider()),
        ChangeNotifierProvider(create: (_) => ReviewProvider()),
        ChangeNotifierProvider(create: (_) => DestinationProvider()),
        ChangeNotifierProvider(create: (_) => TravelPostProvider()),
        ChangeNotifierProvider(create: (_) => CommentProvider()),
        ChangeNotifierProvider(create: (_) => AccommodationProvider()),
      ],
      child: MaterialApp(
        title: 'Hướng dẫn Du lịch',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF4CAF82),
            brightness: Brightness.light,
            primary: const Color(0xFF4CAF82),
            secondary: const Color(0xFF80C9A0),
          ),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            elevation: 0,
          ),
          textTheme: GoogleFonts.nunitoTextTheme().copyWith(
            displayLarge: GoogleFonts.nunito(fontWeight: FontWeight.w300, letterSpacing: -0.5),
            displayMedium: GoogleFonts.nunito(fontWeight: FontWeight.w300),
            headlineLarge: GoogleFonts.nunito(fontWeight: FontWeight.w600),
            headlineMedium: GoogleFonts.nunito(fontWeight: FontWeight.w600),
            headlineSmall: GoogleFonts.nunito(fontWeight: FontWeight.w600),
            titleLarge: GoogleFonts.nunito(fontWeight: FontWeight.w500),
            titleMedium: GoogleFonts.nunito(fontWeight: FontWeight.w500),
            bodyLarge: GoogleFonts.nunito(fontWeight: FontWeight.w400, height: 1.6),
            bodyMedium: GoogleFonts.nunito(fontWeight: FontWeight.w400, height: 1.6),
            labelLarge: GoogleFonts.nunito(fontWeight: FontWeight.w500, letterSpacing: 0.3),
          ),
        ),
        home: Consumer<AuthProvider>(
          builder: (context, auth, _) {
            if (auth.isLoading) {
              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(color: Color(0xFF388E5E)),
                ),
              );
            }
            if (!auth.isLoggedIn) {
              return const LoginScreen();
            }
            return const MainNavigationScreen();
          },
        ),
      ),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const CommunityScreen(),
    const DestinationsScreen(),
    const RestScreen(),
    const FavoritesScreen(),
    const TourRoutesScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      floatingActionButton: _currentIndex == 1
          ? null
          : Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF388E5E).withValues(alpha: 0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: FloatingActionButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ChatScreen(),
                    ),
                  );
                },
                backgroundColor: Colors.transparent,
                elevation: 0,
                highlightElevation: 0,
                shape: const CircleBorder(),
                child: Ink(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF4CAF82), Color(0xFF2E7D52)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Container(
                    width: 56,
                    height: 56,
                    alignment: Alignment.center,
                    child: const Stack(
                      alignment: Alignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                        Positioned(
                          right: 12,
                          top: 12,
                          child: Icon(
                            Icons.auto_awesome_rounded,
                            color: Colors.amberAccent,
                            size: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
              .animate(onPlay: (controller) => controller.repeat(reverse: true))
              .slideY(begin: 0, end: -0.06, duration: 1500.ms, curve: Curves.easeInOut)
              .then()
              .shake(delay: 5000.ms, duration: 800.ms),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFF388E5E).withValues(alpha: 0.2),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        height: 60,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Khám phá',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Check-in',
          ),
          NavigationDestination(
            icon: Icon(Icons.place_outlined),
            selectedIcon: Icon(Icons.place),
            label: 'Điểm đến',
          ),
          NavigationDestination(
            icon: Icon(Icons.hotel_outlined),
            selectedIcon: Icon(Icons.hotel),
            label: 'Nghỉ ngơi',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_outline),
            selectedIcon: Icon(Icons.favorite),
            label: 'Yêu thích',
          ),
          NavigationDestination(
            icon: Icon(Icons.route_outlined),
            selectedIcon: Icon(Icons.route_rounded),
            label: 'Tour',
          ),
        ],
      ),
    );
  }
}
