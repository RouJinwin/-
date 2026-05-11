import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/theme_state.dart';
import 'screens/builder_screen.dart';
import 'screens/library_screen.dart';
import 'screens/plans_screen.dart';
import 'screens/import_screen.dart';

const _defaultSeed = Color(0xFF1E90FF);

ThemeData _buildTheme(Color seed, Brightness brightness) {
  final isLight = brightness == Brightness.light;
  return ThemeData(
    brightness: brightness,
    colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: brightness),
    useMaterial3: true,
    appBarTheme: AppBarTheme(
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: isLight ? const Color(0xFF1A1A1A) : const Color(0xFFE8EAED),
        fontSize: 22,
        fontWeight: FontWeight.w700,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: isLight ? Colors.white : const Color(0xFF303134),
      contentTextStyle: TextStyle(
        color: isLight ? const Color(0xFF1A1A1A) : const Color(0xFFE8EAED),
        fontSize: 14,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      behavior: SnackBarBehavior.floating,
    ),
  );
}

// ─── App ──────────────────────────────────────

class ZhuangjiApp extends StatefulWidget {
  const ZhuangjiApp({super.key});

  @override
  State<ZhuangjiApp> createState() => _ZhuangjiAppState();
}

class _ZhuangjiAppState extends State<ZhuangjiApp> {
  ThemeMode _themeMode = ThemeMode.dark;
  Color _seedColor = _defaultSeed;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool('theme_dark') ?? true;
    final colorHex = prefs.getInt('theme_color');
    setState(() {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
      if (colorHex != null) _seedColor = Color(colorHex);
      _loaded = true;
    });
  }

  void _toggleTheme() async {
    final newMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('theme_dark', newMode == ThemeMode.dark);
    setState(() => _themeMode = newMode);
  }

  void _setSeedColor(Color? color) {
    final c = color ?? _defaultSeed;
    setState(() => _seedColor = c);
    SharedPreferences.getInstance().then(
      (prefs) => prefs.setInt('theme_color', c.value),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const MaterialApp(
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }

    return ThemeState(
      themeMode: _themeMode,
      toggleTheme: _toggleTheme,
      seedColor: _seedColor,
      onColorChanged: _setSeedColor,
      child: MaterialApp(
        title: '装机助手',
        debugShowCheckedModeBanner: false,
        themeMode: _themeMode,
        theme: _buildTheme(_seedColor, Brightness.light),
        darkTheme: _buildTheme(_seedColor, Brightness.dark),
        home: const MainScaffold(),
      ),
    );
  }
}

// ─── 主框架 ───────────────────────────────────

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _currentIndex = 0;

  final _screens = [
    BuilderScreen(),
    const PlansScreen(),
    const LibraryScreen(),
    const ImportScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.tune_outlined),
            selectedIcon: Icon(Icons.tune),
            label: '装机',
          ),
          NavigationDestination(
            icon: Icon(Icons.folder_copy_outlined),
            selectedIcon: Icon(Icons.folder_copy),
            label: '方案',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: '配件库',
          ),
          NavigationDestination(
            icon: Icon(Icons.upload_file_outlined),
            selectedIcon: Icon(Icons.upload_file),
            label: '导入',
          ),
        ],
      ),
    );
  }
}
