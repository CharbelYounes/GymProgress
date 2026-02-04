import 'package:fitness/firebase_services/database_services.dart';
import 'package:fitness/model/user_model.dart';
import 'package:fitness/widgets/my_drawer.dart';
import 'package:flutter/material.dart';
import 'package:fitness/pages/dashboard/diet_planner.dart';
import 'package:fitness/pages/dashboard/home_page.dart';
import 'package:fitness/pages/dashboard/settings_page.dart';
import 'package:fitness/pages/dashboard/work_out.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MainDashboardPage extends StatefulWidget {
  const MainDashboardPage({super.key});

  @override
  State<MainDashboardPage> createState() => _MainDashboardPageState();
}

class _MainDashboardPageState extends State<MainDashboardPage> {
  int _selectedPageIndex = 0;
  bool _isLoading = true;
  String? _error;

  final DatabaseService bdservices = DatabaseService();

  final List<String> _pagesTitle = [
    "Home",
    "WorkOut",
    "Diet Planner",
    "Profile",
  ];

  // Helper to build pages lazily
  Widget _buildBody() {
    switch (_selectedPageIndex) {
      case 0: return const HomePage();
      case 1: return const WorkOut();
      case 2: return const DietPlanner();
      case 3: return const SettingsPage();
      default: return const HomePage();
    }
  }

  void _changePage(int index) {
    setState(() {
      _selectedPageIndex = index;
    });
  }

  Future<void> fetchUserInfo() async {
    try {
      UserProfile? user = await bdservices.getUserProfile();
      if (user != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('id', user.id);
        await prefs.setInt('age', user.age);
        await prefs.setString('name', user.name);
        await prefs.setString('gender', user.gender);
        await prefs.setDouble('height', user.height);
        await prefs.setDouble('weight', user.weight);
        debugPrint('User Info successfully fetched and cached: \${user.name}');
      } else {
        debugPrint('No user profile found in Firestore.');
      }
    } catch (e) {
      debugPrint('Error fetching user profile: \$e');
      // If it's a permission error, we still want to show the app, 
      // but maybe some data will be missing.
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    fetchUserInfo();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_pagesTitle[_selectedPageIndex]),
        centerTitle: true,
        titleTextStyle: Theme.of(context).textTheme.titleMedium,
      ),
      drawer: MyDrawer(onItemTap: _changePage),
      body: _buildBody(), // Lazily build the active page
    );
  }
}
