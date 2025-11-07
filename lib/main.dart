import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:water_delivery/login.dart';
import 'package:water_delivery/provider/auth_provider.dart';
import 'package:water_delivery/route_screen.dart';
import 'package:water_delivery/notification_screen.dart';
import 'package:water_delivery/history_screen.dart';
import 'package:water_delivery/profile_screen.dart';
import 'package:water_delivery/splash_screen.dart';

void main() {
  runApp(const ProviderScope(child: DeliveryStaffApp()));
}
final routerProvider = Provider<GoRouter>((ref) {
  final authCheck = ref.watch(authCheckProvider);

  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
      GoRoute(path: '/home', builder: (context, state) => const DeliveryStaffHome()),
    ],
    redirect: (context, state) {
      // While checking token, stay on splash
      if (authCheck.isLoading) return '/splash';

      final isLoggedIn = authCheck.value ?? false;

      // Not logged in → go to login
      if (!isLoggedIn && state.matchedLocation != '/login') {
        return '/login';
      }

      // Logged in → go to home
      if (isLoggedIn && state.matchedLocation == '/login') {
        return '/home';
      }

      // Otherwise, no redirect
      return null;
    },
  );
});

class DeliveryStaffApp extends ConsumerWidget {
  const DeliveryStaffApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Delivery Staff',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
        primaryColor: Colors.green,
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Colors.white),
        ),
      ),
      routerConfig: router,
    );
  }
}

class DeliveryStaffHome extends StatefulWidget {
  const DeliveryStaffHome({super.key});

  @override
  State<DeliveryStaffHome> createState() => _DeliveryStaffHomeState();
}

class _DeliveryStaffHomeState extends State<DeliveryStaffHome> {
  int _currentIndex = 0;

  // Pages for each tab
  final List<Widget> pages = [
    const RoutePage(),
    const NotificationPage(),
    const DeliveryHistoryScreen(),
    const ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading:false,
        backgroundColor: Colors.green.shade700,
        title: const Row(
          children: [
            Icon(Icons.delivery_dining),
            SizedBox(width: 8),
            Text('Delivery Staff', style: TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16.0),
            child: Center(
              child: Text(
                'DS-000',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ),
          ),
        ],
      ),

      body: pages[_currentIndex],

      bottomNavigationBar: CurvedNavigationBar(
        index: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: List.generate(4, (index) {
          bool isSelected = index == _currentIndex;

          IconData featureIcon;
          String label;

          switch (index) {
            case 0:
              featureIcon = Icons.location_on;
              label = "Route";
              break;
            case 1:
              featureIcon = Icons.notifications;
              label = "Noti";
              break;
            case 2:
              featureIcon = Icons.history_rounded;
              label = "History";
              break;
            case 3:
              featureIcon = Icons.person_rounded;
              label = "Profile";
              break;
            default:
              featureIcon = Icons.home_rounded;
              label = "Route";
          }

          return Transform.translate(
            offset: const Offset(0, 25),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    if (isSelected)
                      ClipPath(
                        clipper: FlippedWaterDropClipper(),
                        child: Container(
                          width: 65,
                          height: 55,
                          decoration: const BoxDecoration(
                            color: Color.fromARGB(255, 87, 151, 89),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 10,
                                offset: Offset(0, 5),
                              ),
                            ],
                          ),
                        ),
                      ),
                    Icon(featureIcon, size: 30, color: Colors.white),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  isSelected ?" ":label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: isSelected ? Colors.white : Colors.white70,
                  ),
                ),
              ],
            ),
          );
        }),
        color:  Colors.green,
        buttonBackgroundColor: Colors.transparent,
        backgroundColor: Colors.transparent,
        animationCurve: Curves.easeInOut,
        animationDuration: const Duration(milliseconds: 250),
      ),
    );
  }
}








// -----------------------
// Custom Shape for Navbar
// -----------------------

class FlippedWaterDropClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();

    final width = size.width;
    final height = size.height;

    path.moveTo(width / 2, 0);

    final c1X = width * 0.0;
    final c1Y = height * 0.5;
    final c2X = width * 0.2;
    final c2Y = height;
    final endX = width / 2;
    final endY = height;

    path.cubicTo(c1X, c1Y, c2X, c2Y, endX, endY);

    final c3X = width * 0.8;
    final c3Y = height;
    final c4X = width * 1.0;
    final c4Y = height * 0.5;
    final finalX = width / 2;
    final finalY = 0.0;

    path.cubicTo(c3X, c3Y, c4X, c4Y, finalX, finalY);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}


