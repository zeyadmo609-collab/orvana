import 'package:flutter/material.dart';
import 'package:orvana/core/routes/app_routes.dart';
import 'package:orvana/core/theme/app_colors.dart';
import 'package:orvana/providers/auth_provider.dart';
import 'package:orvana/providers/order_provider.dart';
import 'package:orvana/providers/theme_provider.dart';
import 'package:orvana/widgets/city_picker_sheet.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final ordersCount = context.watch<OrderProvider>().orders.length;
    final user = auth.currentUser;
    final initial = (user != null && user.name.trim().isNotEmpty)
        ? user.name.trim()[0].toUpperCase()
        : 'G';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.navyDark,
        foregroundColor: Colors.white,
        title: const Text('حسابي'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // كارت بيانات المستخدم العلوي الكحلي
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.navyDark, AppColors.navyPrimary],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.white.withOpacity(0.18),
                  child: Text(
                    initial,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.name ?? 'زائر',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user?.email ?? 'سجّل دخولك لمتابعة طلباتك',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // قائمة الإعدادات والخيارات
          Card(
            elevation: 0.5,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: Colors.grey.shade200),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.inventory_2_outlined,
                    color: AppColors.navyPrimary,
                  ),
                  title: const Text('طلباتي'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (ordersCount > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          margin: const EdgeInsets.only(left: 8),
                          decoration: BoxDecoration(
                            color: AppColors.primaryBlue.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '$ordersCount',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: AppColors.primaryBlue,
                            ),
                          ),
                        ),
                      const Icon(Icons.chevron_left, color: Colors.grey),
                    ],
                  ),
                  onTap: () => Navigator.pushNamed(context, AppRoutes.orders),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.favorite_border,
                    color: AppColors.navyPrimary,
                  ),
                  title: const Text('المفضلة'),
                  trailing: const Icon(Icons.chevron_left, color: Colors.grey),
                  onTap: () => Navigator.pushNamed(context, AppRoutes.favorites),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.notifications_none,
                    color: AppColors.navyPrimary,
                  ),
                  title: const Text('الإشعارات'),
                  trailing: const Icon(Icons.chevron_left, color: Colors.grey),
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.notifications),
                ),
                if (auth.isAdmin) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(
                      Icons.admin_panel_settings_outlined,
                      color: AppColors.primaryBlue,
                    ),
                    title: const Text(
                      'لوحة تحكم الأدمن',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    trailing:
                    const Icon(Icons.chevron_left, color: Colors.grey),
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.adminDashboard),
                  ),
                ],
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.location_on_outlined,
                    color: AppColors.navyPrimary,
                  ),
                  title: const Text('المدينة'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        themeProvider.selectedCity,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_left, color: Colors.grey),
                    ],
                  ),
                  onTap: () => CityPickerSheet.show(context),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(
                    Icons.dark_mode_outlined,
                    color: AppColors.navyPrimary,
                  ),
                  title: const Text('الوضع الليلي'),
                  value: themeProvider.isDarkMode,
                  onChanged: (_) => themeProvider.toggleTheme(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // زر تسجيل الخروج / الدخول
          Card(
            elevation: 0.5,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: Colors.grey.shade200),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () {
                auth.logout();
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.login,
                      (_) => false,
                );
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      auth.isLoggedIn ? Icons.logout : Icons.login,
                      color: auth.isLoggedIn
                          ? AppColors.error
                          : AppColors.primaryBlue,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      auth.isLoggedIn ? 'تسجيل الخروج' : 'تسجيل الدخول',
                      style: TextStyle(
                        color: auth.isLoggedIn
                            ? AppColors.error
                            : AppColors.primaryBlue,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}