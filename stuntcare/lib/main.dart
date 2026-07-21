import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/child_provider.dart';
import 'providers/prediction_provider.dart';
import 'providers/admin_provider.dart';

import 'screens/splash/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/children/add_child_screen.dart';
import 'screens/children/edit_child_screen.dart';
import 'screens/children/child_detail_screen.dart';
import 'screens/prediction/prediction_input_screen.dart';
import 'screens/prediction/prediction_result_screen.dart';
import 'screens/history/history_detail_screen.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/admin/admin_user_detail_screen.dart';
import 'screens/admin/admin_edit_user_screen.dart';

void main() {
  runApp(const StuntCareApp());
}

class StuntCareApp extends StatelessWidget {
  const StuntCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ChildProvider()),
        ChangeNotifierProvider(create: (_) => PredictionProvider()),
        ChangeNotifierProvider(create: (_) => AdminProvider()),
      ],
      child: MaterialApp(
        title: 'StuntCare',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF2E7D32),
            brightness: Brightness.light,
          ),
          fontFamily: 'Roboto',
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            elevation: 0,
          ),
          snackBarTheme: const SnackBarThemeData(
            behavior: SnackBarBehavior.floating,
          ),
        ),

        // Initial route: Splash
        initialRoute: '/',

        // Named Routes
        routes: {
          '/':                  (ctx) => const SplashScreen(),
          '/login':             (ctx) => const LoginScreen(),
          '/register':          (ctx) => const RegisterScreen(),
          '/dashboard':         (ctx) => const DashboardScreen(),
          '/add-child':         (ctx) => const AddChildScreen(),
          '/edit-child':        (ctx) => const EditChildScreen(),
          '/child-detail':      (ctx) => const ChildDetailScreen(),
          '/prediction-input':  (ctx) => const PredictionInputScreen(),
          '/prediction-result': (ctx) => const PredictionResultScreen(),
          '/history-detail':    (ctx) => const HistoryDetailScreen(),
          // ─── Admin Routes ───────────────────────────────
          '/admin-dashboard':   (ctx) => const AdminDashboardScreen(),
          '/admin-user-detail': (ctx) => const AdminUserDetailScreen(),
          '/admin-edit-user':   (ctx) => const AdminEditUserScreen(),
        },
      ),
    );
  }
}
