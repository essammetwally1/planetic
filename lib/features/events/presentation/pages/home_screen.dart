import 'package:flutter/material.dart';
import 'package:planetic/app/app_theme.dart';
import 'package:planetic/features/events/presentation/pages/create_event_screen.dart';
import 'package:planetic/features/events/presentation/pages/home_tab.dart';
import 'package:planetic/features/events/presentation/pages/love_tab.dart';
import 'package:planetic/features/events/presentation/widgets/nav_bar_icon.dart';
import 'package:planetic/features/maps/presentation/pages/map_tab_page.dart';
import 'package:planetic/features/profile/presentaion/pages/profile_tab.dart';
import 'package:planetic/shared/providers/setting_provider.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  static const String routeName = '/home';
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;
  final PageStorageBucket _bucket = PageStorageBucket();

  late final List<Widget> _pages = const [
    HomeTab(key: PageStorageKey('homeTab')),
    MapTab(),
    LoveTab(),
    ProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {
    final bool isDark = context.watch<SettingsProvider>().isDark;

    return Scaffold(
      body: PageStorage(
        bucket: _bucket,
        child: IndexedStack(index: selectedIndex, children: _pages),
      ),
      floatingActionButton: FloatingActionButton(
        shape: isDark
            ? const CircleBorder(
                side: BorderSide(color: AppTheme.backgroundWhite, width: 4),
              )
            : null,
        onPressed: () {
          Navigator.of(context).pushNamed(CreateEventScreen.routeName);
        },
        child: const Icon(Icons.add, size: 36),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        padding: EdgeInsets.zero,
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        clipBehavior: Clip.antiAlias,
        child: BottomNavigationBar(
          currentIndex: selectedIndex,
          onTap: (index) => setState(() => selectedIndex = index),
          items: [
            const BottomNavigationBarItem(
              icon: NavbarIcon(iconName: 'home'),
              activeIcon: NavbarIcon(iconName: 'homeActive'),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: NavbarIcon(iconName: 'location'),
              activeIcon: NavbarIcon(
                iconName: isDark ? 'locationActiveDark' : 'locationActive',
              ),
              label: 'Map',
            ),
            const BottomNavigationBarItem(
              icon: NavbarIcon(iconName: 'like'),
              activeIcon: NavbarIcon(iconName: 'likeActive'),
              label: 'Love',
            ),
            const BottomNavigationBarItem(
              icon: NavbarIcon(iconName: 'profile'),
              activeIcon: NavbarIcon(iconName: 'profileActive'),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
