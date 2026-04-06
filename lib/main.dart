import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

// --- Database Service ---
// This class handles the initialization and access to the local SQLite database.
// In a larger application, this would typically reside in a separate file
// (e.g., lib/services/database_service.dart) and be provided via Riverpod.
class DatabaseService {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    String databasesPath = await getDatabasesPath();
    String path = join(databasesPath, 'weekly_summary.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE habits (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            description TEXT,
            frequency TEXT NOT NULL,
            startDate TEXT NOT NULL,
            isCompleted INTEGER DEFAULT 0
          )
        ''');
        await db.execute('''
          CREATE TABLE expenses (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            description TEXT NOT NULL,
            amount REAL NOT NULL,
            category TEXT NOT NULL,
            date TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE grocery_items (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            quantity TEXT,
            isBought INTEGER DEFAULT 0
          )
        ''');
        // Additional tables for other features can be added here as needed.
      },
    );
  }
}

// --- GoRouter Configuration ---
// This defines the application's routing structure.
// In a larger application, this would typically reside in a separate file
// (e.g., lib/config/app_router.dart).
final GoRouter _router = GoRouter(
  routes: <RouteBase>[
    GoRoute(
      path: '/',
      builder: (BuildContext context, GoRouterState state) {
        return const MainScreen();
      },
    ),
    GoRoute(
      path: '/habits',
      builder: (BuildContext context, GoRouterState state) {
        return const HabitListScreen();
      },
    ),
    GoRoute(
      path: '/expenses',
      builder: (BuildContext context, GoRouterState state) {
        return const ExpenseListScreen();
      },
    ),
    GoRoute(
      path: '/grocery',
      builder: (BuildContext context, GoRouterState state) {
        return const GroceryListScreen();
      },
    ),
    // Add more routes for EMI calculator, unit converter, photo-to-PDF, etc.
  ],
);

// --- Placeholder Screens ---
// These are minimal screen implementations to make the application runnable.
// In a larger application, each screen would reside in its own file
// (e.g., lib/screens/main_screen.dart).
class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weekly Summary'),
        actions: [
          IconButton(
            icon: const Icon(Icons.list_alt),
            onPressed: () => GoRouter.of(context).go('/habits'),
          ),
          IconButton(
            icon: const Icon(Icons.money),
            onPressed: () => GoRouter.of(context).go('/expenses'),
          ),
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () => GoRouter.of(context).go('/grocery'),
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Welcome to Weekly Summary!',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // Simulate an action that might trigger an interstitial ad
                // e.g., after completing an EMI calculation
                debugPrint('Simulating a task completion...');
              },
              child: const Text('Complete a Task (e.g., EMI Calc)'),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        child: Container(
          height: 50.0,
          alignment: Alignment.center,
          child: const Text('Banner Ad Placeholder'), // AdMob Banner Ad location
        ),
      ),
    );
  }
}

class HabitListScreen extends StatelessWidget {
  const HabitListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Habit Tracker'),
      ),
      body: const Center(
        child: Text('Your habits will be listed here.'),
      ),
      bottomNavigationBar: BottomAppBar(
        child: Container(
          height: 50.0,
          alignment: Alignment.center,
          child: const Text('Banner Ad Placeholder'), // AdMob Banner Ad location
        ),
      ),
    );
  }
}

class ExpenseListScreen extends StatelessWidget {
  const ExpenseListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Manager'),
      ),
      body: const Center(
        child: Text('Your expenses will be listed here.'),
      ),
      bottomNavigationBar: BottomAppBar(
        child: Container(
          height: 50.0,
          alignment: Alignment.center,
          child: const Text('Banner Ad Placeholder'), // AdMob Banner Ad location
        ),
      ),
    );
  }
}

class GroceryListScreen extends StatelessWidget {
  const GroceryListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Grocery List'),
      ),
      body: const Center(
        child: Text('Your grocery items will be listed here.'),
      ),
      bottomNavigationBar: BottomAppBar(
        child: Container(
          height: 50.0,
          alignment: Alignment.center,
          child: const Text('Banner Ad Placeholder'), // AdMob Banner Ad location
        ),
      ),
    );
  }
}

// --- Main Entry Point ---
void main() async {
  // Ensure Flutter widgets are initialized before any other operations.
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize the AdMob SDK.
  await MobileAds.instance.initialize();

  // Initialize the local database.
  // The DatabaseService instance could be provided via Riverpod for better
  // dependency management in a larger application.
  await DatabaseService().database;

  // Run the application, wrapped with ProviderScope for Riverpod state management.
  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

// --- Main Application Widget ---
class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Weekly Summary',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      routerConfig: _router,
    );
  }
}