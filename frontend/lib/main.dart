import 'package:device_preview/device_preview.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import './providers/auth_provider.dart';
import './providers/recipe_provider.dart';
import './screens/auth_screen.dart';
import './screens/splash_screen.dart';
import './screens/customer_home_screen.dart';
import './screens/customer_tabs_screen.dart';
import './screens/admin_dashboard_screen.dart';
import './screens/recipe_detail_screen.dart';
import './providers/admin_provider.dart';
import './screens/user_management_screen.dart';
import './screens/recipe_management_screen.dart'; // Will be created next
import './screens/edit_recipe_screen.dart'; // Will be created next
import './screens/admin_reviews_screen.dart';

void main() {
  runApp(DevicePreview(builder: (context) => const MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProxyProvider<AuthProvider, RecipeProvider>(
          create: (ctx) => RecipeProvider('', []),
          update: (ctx, auth, previousRecipes) => RecipeProvider(
            auth.token,
            previousRecipes == null ? [] : previousRecipes.items,
          ),
        ),
        ChangeNotifierProxyProvider<AuthProvider, AdminProvider>(
          create: (ctx) => AdminProvider('', []),
          update: (ctx, auth, previousUsers) => AdminProvider(
            auth.token,
            previousUsers == null ? [] : previousUsers.users,
          ),
        ),
      ],
      child: Consumer<AuthProvider>(
        builder: (ctx, auth, _) => MaterialApp(
          locale: DevicePreview.locale(context),
          builder: DevicePreview.appBuilder,
          debugShowCheckedModeBanner: false,
          title: 'Food Recipe App',
          theme: ThemeData(
            primaryColor: const Color(0xFF2E7D32), // Green
            colorScheme: ColorScheme.fromSwatch().copyWith(
              primary: const Color(0xFF2E7D32),
              secondary: const Color(0xFFFFC107), // Orange/Yellow
            ),
            scaffoldBackgroundColor: Colors.white,
            visualDensity: VisualDensity.adaptivePlatformDensity,
          ),
          home: auth.isAuth
              ? (auth.role == 'admin'
                    ? const AdminDashboardScreen()
                    : const CustomerTabsScreen())
              : FutureBuilder(
                  future: auth.tryAutoLogin(),
                  builder: (ctx, authResultSnapshot) =>
                      authResultSnapshot.connectionState ==
                          ConnectionState.waiting
                      ? const SplashScreen()
                      : const AuthScreen(),
                ),
          routes: {
            CustomerHomeScreen.routeName: (ctx) => const CustomerHomeScreen(),
            CustomerTabsScreen.routeName: (ctx) => const CustomerTabsScreen(),
            AdminDashboardScreen.routeName: (ctx) =>
                const AdminDashboardScreen(),
            RecipeDetailScreen.routeName: (ctx) => const RecipeDetailScreen(),
            RecipeManagementScreen.routeName: (ctx) =>
                const RecipeManagementScreen(),
            EditRecipeScreen.routeName: (ctx) => const EditRecipeScreen(),
            UserManagementScreen.routeName: (ctx) =>
                const UserManagementScreen(),
            AdminReviewsScreen.routeName: (ctx) => const AdminReviewsScreen(),
          },
        ),
      ),
    );
  }
}
