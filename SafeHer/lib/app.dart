import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/contacts_provider.dart';
import 'providers/profile_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/sos_provider.dart';
import 'screens/contacts_screen.dart';
import 'screens/home_screen.dart';
import 'screens/permission_gate.dart';
import 'screens/profile_screen.dart';
import 'screens/settings_screen.dart';
import 'services/preferences_service.dart';
import 'theme/app_theme.dart';

class SafeHerApp extends StatelessWidget {
  const SafeHerApp({super.key, required this.preferences});

  final PreferencesService preferences;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ProfileProvider>(
          create: (_) => ProfileProvider(preferences)..load(),
        ),
        ChangeNotifierProvider<ContactsProvider>(
          create: (_) => ContactsProvider(preferences)..load(),
        ),
        ChangeNotifierProvider<SettingsProvider>(
          create: (_) => SettingsProvider(preferences)..load(),
        ),
        ChangeNotifierProxyProvider3<ProfileProvider, ContactsProvider,
            SettingsProvider, SosProvider>(
          create: (_) => SosProvider(),
          update: (_, ProfileProvider profile, ContactsProvider contacts,
              SettingsProvider settings, SosProvider? sos) {
            return sos!
              ..bind(profile: profile, contacts: contacts, settings: settings);
          },
        ),
      ],
      child: MaterialApp(
        title: 'SafeHer',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const PermissionGate(child: RootShell()),
      ),
    );
  }
}

class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;

  void _goTo(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: <Widget>[
          HomeScreen(onOpenSettings: () => _goTo(3)),
          const ProfileScreen(),
          const ContactsScreen(),
          const SettingsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _goTo,
        backgroundColor: Colors.white,
        indicatorColor: AppColors.softPink,
        height: 66,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.shield_outlined),
            selectedIcon: Icon(Icons.shield, color: AppColors.red),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: AppColors.red),
            label: 'Profile',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups, color: AppColors.red),
            label: 'Contacts',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings, color: AppColors.red),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
