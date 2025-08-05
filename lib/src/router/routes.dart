 
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:webseowizz/src/features/screens/current_orders_screen.dart';
import 'package:webseowizz/src/router/route_transition.dart';

class MyAppRouter {
  static final router = GoRouter(
    initialLocation: '/${AppRoute.currentOrdersScreen}',
    routes: [
      GoRoute(
        path: '/${AppRoute.currentOrdersScreen}',
        name: AppRoute.currentOrdersScreen,
        pageBuilder:
            (context, state) => buildPageWithFadeTransition(
              context: context,
              state: state,
              child: CurrentOrdersScreen(),
            ),
      ),

      

     
    ],
  );

  static void clearAndNavigate(BuildContext context, String name) {
    while (context.canPop()) {
      context.pop();
    }
    context.pushReplacementNamed(name);
  }
}

class AppRoute {
  static const String currentOrdersScreen = 'currentOrdersScreen-page';
   
}
 