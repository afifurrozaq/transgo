import 'package:material_ui/material_ui.dart';
import 'screens/emoney_menu_screen.dart';
import 'screens/home_live_map_screen.dart';
import 'screens/route_detail_screen.dart';
import 'screens/search_screen.dart';
import 'screens/splash_first_run_screen.dart';
import 'screens/stop_detail_screen.dart';
import 'screens/trip_planner_screen.dart';
import 'services/transit_data_service.dart';
import 'theme/transgo_theme.dart';

final RouteObserver<PageRoute<dynamic>> appRouteObserver =
    RouteObserver<PageRoute<dynamic>>();

void main() {
  runApp(const TransGoApp());
}

class TransGoApp extends StatefulWidget {
  const TransGoApp({
    super.key,
    this.useFallbackMap = false,
    this.liveController,
  });

  /// Optional override for headless widget tests where MapLibre native/web view
  /// is unavailable.
  final bool useFallbackMap;
  final TransitLiveController? liveController;

  @override
  State<TransGoApp> createState() => _TransGoAppState();
}

class _TransGoAppState extends State<TransGoApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TransGo Jakarta',
      debugShowCheckedModeBanner: false,
      theme: buildTransGoTheme(Brightness.light),
      darkTheme: buildTransGoTheme(Brightness.dark),
      themeMode: _themeMode,
      navigatorObservers: [appRouteObserver],
      initialRoute: '/',
      routes: {
        '/': (context) => SplashFirstRunScreen(
              onToggleTheme: _toggleTheme,
              onContinue: () =>
                  Navigator.of(context).pushReplacementNamed('/home'),
            ),
        '/home': (context) => HomeLiveMapScreen(
              onToggleTheme: _toggleTheme,
              useFallbackMap: widget.useFallbackMap,
              liveController: widget.liveController,
              onOpenSearch: () => Navigator.of(context).pushNamed('/search'),
              onOpenStopDetail: () =>
                  Navigator.of(context).pushNamed('/stop-detail'),
              onOpenRouteDetail: () =>
                  Navigator.of(context).pushNamed('/route-detail'),
              onOpenTripPlanner: () =>
                  Navigator.of(context).pushNamed('/trip-planner'),
              onOpenEmoneyMenu: () =>
                  Navigator.of(context).pushNamed('/emoney-menu'),
            ),
        '/search': (context) => SearchScreen(
              onSelectStop: () =>
                  Navigator.of(context).pushNamed('/stop-detail'),
              onSelectRoute: () =>
                  Navigator.of(context).pushNamed('/route-detail'),
              onSelectPlace: () =>
                  Navigator.of(context).pushNamed('/trip-planner'),
            ),
        '/stop-detail': (context) => StopDetailScreen(
              onOpenRouteDetail: () =>
                  Navigator.of(context).pushNamed('/route-detail'),
            ),
        '/route-detail': (context) => RouteDetailScreen(
              onShowOnMap: () => Navigator.of(context)
                  .popUntil((route) => route.settings.name == '/home'),
            ),
        '/trip-planner': (context) => const TripPlannerScreen(),
        '/emoney-menu': (context) => EmoneyMenuScreen(
              onToggleTheme: _toggleTheme,
            ),
      },
    );
  }
}
