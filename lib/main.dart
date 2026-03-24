import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'pages/page1.dart';
import 'pages/page2.dart';
import 'pages/page3.dart';
import 'pages/page4.dart';

void main() {
  runApp(
    const ProviderScope(
        child: AppCore()
      )
    );
}

class AppCore extends StatelessWidget {
  const AppCore({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Network Calculator',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF3F51B5)),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
          ),
        ),
      ),
      
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: const Color.fromARGB(255, 33, 33, 33),
        appBarTheme: const AppBarTheme(
            backgroundColor: Color.fromARGB(255, 33, 33, 33)),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
          ),
        ),
      ),
      home: const SwipeHome(),
    );
  }
}

// ---------------------------------------------------------
//                     SWIPE HOME PAGE
// ---------------------------------------------------------
class SwipeHome extends StatefulWidget {
  const SwipeHome({super.key});

  @override
  State<SwipeHome> createState() => _SwipeHomeState();
}

class _SwipeHomeState extends State<SwipeHome> {
  final PageController _pageController = PageController();
  final ScrollController _tabScrollController = ScrollController();

  // Key list to measure each tab's width and position
  final List<GlobalKey> _tabKeys = List.generate(4, (_) => GlobalKey());

  int _currentPage = 0;

  final List<String> pageTitles = [
    "IPv4 Checker",
    "Network Relation",
    "FLSM Calculator",
    "VLSM Calculator",
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollTabToCenter(0);
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _tabScrollController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() => _currentPage = index);
    _scrollTabToCenter(index);
  }

  void _goToPage(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  /// Scrolls the tab bar so that tab [index] is centered on screen.
  void _scrollTabToCenter(int index) {

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final keyContext = _tabKeys[index].currentContext;
      if (keyContext == null || !_tabScrollController.hasClients) return;

      final box = keyContext.findRenderObject() as RenderBox;
      final tabWidth = box.size.width;

      // Position of the tab's left edge within the scroll view
      double offset = 0;
      for (int i = 0; i < index; i++) {
        final ctx = _tabKeys[i].currentContext;
        if (ctx != null) {
          final b = ctx.findRenderObject() as RenderBox;
          offset += b.size.width;
        }
      }

      // Center it: scroll so tab center aligns with screen center
      final screenWidth = MediaQuery.of(keyContext).size.width;
      final targetScroll = offset + tabWidth / 2 - screenWidth / 2;

      _tabScrollController.animateTo(
        targetScroll.clamp(
          _tabScrollController.position.minScrollExtent,
          _tabScrollController.position.maxScrollExtent,
        ),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        // Use PreferredSize to keep standard AppBar height
        title: SizedBox(
          height: kToolbarHeight,
          child: SingleChildScrollView(
            controller: _tabScrollController,
            scrollDirection: Axis.horizontal,
            // Padding ensures first/last items can be centered
            padding: EdgeInsets.only(
              left: 16, // ← small left margin, first tab starts near the left edge
              right: MediaQuery.of(context).size.width / 2,
            ),
            child: Row(
              children: List.generate(pageTitles.length, (index) {
                final selected = _currentPage == index;
                return GestureDetector(
                  key: _tabKeys[index],
                  onTap: () => _goToPage(index),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          pageTitles[index],
                          style: TextStyle(
                            fontSize: selected ? 18 : 15,
                            fontWeight: selected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: selected
                                ? theme.colorScheme.primary
                                : theme.textTheme.bodyMedium?.color
                                    ?.withValues(alpha: 0.5),
                          ),
                        ),
                        const SizedBox(height: 4),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          height: 2,
                          width: selected ? 35 : 0,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),

      // ---------------- SWIPEABLE PAGE VIEW ----------------
      body: GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: PageView(
        controller: _pageController,
        onPageChanged: _onPageChanged,
        children: const [
          IPv4CheckerPage(),
          SameNetCheck(),
          SubnetCalculatorPage(),
          IPv4SubnetterPage(),
        ],
      ),
    ),
    );
  }
}