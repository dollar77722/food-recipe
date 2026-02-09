import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/admin_provider.dart';
import './recipe_management_screen.dart';
import './user_management_screen.dart';
import './admin_reviews_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  static const routeName = '/admin-dashboard';
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5), // Light grey background
      appBar: AppBar(
        title: const Text(
          'Admin Dashboard',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF1A237E), // Dark Blue
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.exit_to_app),
            onPressed: () {
              Provider.of<AuthProvider>(context, listen: false).logout();
            },
          ),
        ],
      ),
      body: FutureBuilder(
        future: Provider.of<AdminProvider>(context, listen: false).fetchStats(),
        builder: (ctx, snapshot) =>
            snapshot.connectionState == ConnectionState.waiting
            ? const Center(child: CircularProgressIndicator())
            : Consumer<AdminProvider>(
                builder: (ctx, adminData, _) => SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Operation Overview',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          'Real-time Statistics of your restaurant',
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                        const SizedBox(height: 20),
                        GridView(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 1.0,
                                crossAxisSpacing: 15,
                                mainAxisSpacing: 15,
                              ),
                          children: [
                            _buildDashboardCard(
                              context,
                              title: 'Manage Recipes',
                              count: adminData.stats['recipes'].toString(),
                              icon: Icons.restaurant_menu,
                              iconColor: Colors.orange,
                              bgColor: Colors.orange.shade50,
                              onTap: () {
                                Navigator.of(context)
                                    .pushNamed(RecipeManagementScreen.routeName)
                                    .then((_) {
                                      // Refresh stats when coming back
                                      Provider.of<AdminProvider>(
                                        context,
                                        listen: false,
                                      ).fetchStats();
                                    });
                              },
                            ),

                            _buildDashboardCard(
                              context,
                              title: 'User',
                              count: adminData.stats['users'].toString(),
                              icon: Icons.people,
                              iconColor: Colors.green,
                              bgColor: Colors.green.shade50,
                              onTap: () {
                                Navigator.of(context)
                                    .pushNamed(UserManagementScreen.routeName)
                                    .then((_) {
                                      Provider.of<AdminProvider>(
                                        context,
                                        listen: false,
                                      ).fetchStats();
                                    });
                              },
                            ),
                            _buildDashboardCard(
                              context,
                              title: 'Review',
                              count: adminData.stats['reviews'].toString(),
                              icon: Icons.chat_bubble,
                              iconColor: Colors.blue,
                              bgColor: Colors.blue.shade50,
                              onTap: () {
                                Navigator.of(
                                  context,
                                ).pushNamed(AdminReviewsScreen.routeName);
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildDashboardCard(
    BuildContext context, {
    required String title,
    required String count,
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
              child: Icon(icon, size: 30, color: iconColor),
            ),
            const SizedBox(height: 10),
            Text(
              count,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
