import 'package:flutter/material.dart';
import 'package:tdd_string_calculator/presentation/screens/items_screen.dart';
import 'package:tdd_string_calculator/presentation/screens/item_detail_screen.dart';

/// Route names
class AppRoutes {
  AppRoutes._();

  static const String items = '/';
  static const String itemDetail = '/item-detail';
}

/// App Router for navigation
class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.items:
        return MaterialPageRoute(
          builder: (_) => const ItemsScreen(),
        );

      case AppRoutes.itemDetail:
        final args = settings.arguments as Map<String, dynamic>?;
        final itemId = args?['itemId'] as int? ?? 0;
        return MaterialPageRoute(
          builder: (_) => ItemDetailScreen(itemId: itemId),
        );

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }

  /// Navigate to item detail
  static void navigateToItemDetail(BuildContext context, int itemId) {
    Navigator.pushNamed(
      context,
      AppRoutes.itemDetail,
      arguments: {'itemId': itemId},
    );
  }

  /// Navigate back
  static void goBack(BuildContext context, [dynamic result]) {
    Navigator.pop(context, result);
  }

  /// Navigate and replace current route
  static void replaceWith(BuildContext context, String routeName, {Object? arguments}) {
    Navigator.pushReplacementNamed(context, routeName, arguments: arguments);
  }

  /// Navigate and clear all previous routes
  static void navigateAndClearStack(BuildContext context, String routeName, {Object? arguments}) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      routeName,
      (route) => false,
      arguments: arguments,
    );
  }
}
