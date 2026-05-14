import 'package:shared_preferences/shared_preferences.dart';

class NavigationService {
  static const String _currentRouteKey = 'current_route';

  Future<void> saveCurrentRoute(String route) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentRouteKey, route);
  }

  Future<String?> getCurrentRoute() async {
    final prefs = await SharedPreferences.getInstance();
    final route = prefs.getString(_currentRouteKey);
    return route;
  }

  Future<void> clearCurrentRoute() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentRouteKey);
  }
}
