import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import '../widgets/custom_bottom_navigation.dart';
import 'dashboard_screen.dart';
import 'history_screen.dart';
import 'friends_screen.dart';
import 'profile_screen.dart';
import 'package:provider/provider.dart';
import '../providers/water_provider.dart';
import '../services/goal_watcher.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() =>
      _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  late final GoalWatcher _goalWatcher;

  final List<Widget> _pages = const [
    DashboardScreen(),
    HistoryScreen(),
    FriendsScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    NotificationService.requestedTab.addListener(_applyRequestedTab);
    // Kalau aplikasi dibuka dari notifikasi, permintaan tab sudah menunggu.
    WidgetsBinding.instance.addPostFrameCallback((_) => _applyRequestedTab());
    _goalWatcher = GoalWatcher(context.read<WaterProvider>())..start();
  }

  void _applyRequestedTab() {
    final tab = NotificationService.requestedTab.value;
    if (tab == null) return;
    NotificationService.requestedTab.value = null;
    if (!mounted) return;
    setState(() => _currentIndex = tab);
  }

  @override
  void dispose() {
    NotificationService.requestedTab.removeListener(_applyRequestedTab);
    _goalWatcher.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: CustomBottomNavigation(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}