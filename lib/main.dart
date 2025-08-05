 
 
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:webseowizz/src/providers/orders_provider.dart';
import 'package:webseowizz/src/router/routes.dart';
import 'package:webseowizz/src/theme/theme.dart' show AppTheme;
 

void main() async {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => OrdersProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.instance.lightTheme,
        routerConfig: MyAppRouter.router,
        
        
      ),
    );
  }
}