import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'controllers/product_controller.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';
import 'constants/app_constants.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize FFI for desktop platforms (Windows, Linux, macOS)
  if (kIsWeb) {
    debugPrint('Running on Web: SQLite restricted');
  } else {
    _initializeDesktopDatabase();
  }

  runApp(const InventoryApp());
}

/// Helper to initialize database on desktop without breaking web
void _initializeDesktopDatabase() {
  try {
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      debugPrint('Initializing SQLite FFI for Desktop...');
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      debugPrint('SQLite FFI initialized successfully.');
    }
  } catch (e) {
    debugPrint('Database initialization error: $e');
  }
}

class InventoryApp extends StatelessWidget {
  const InventoryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,

      // Theme Configuration
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,

      // Initialize GetX Controller
      initialBinding: BindingsBuilder(() {
        Get.put(ProductController());
      }),

      // Default Transition
      defaultTransition: Transition.cupertino,

      // Home Screen
      home: const HomeScreen(),
    );
  }
}
