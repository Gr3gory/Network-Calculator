import 'package:flutter/material.dart';

import 'pages/page1.dart';
import 'pages/page2.dart';
import 'pages/page3.dart';
import 'pages/page4.dart';



void main() {
  runApp(const AppCore());
}

class AppCore extends StatelessWidget {
  const AppCore({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'APP PRIMO QUADRIMESTRE',
      debugShowCheckedModeBanner: false,

      // Detect system theme automatically
      themeMode: ThemeMode.system,

      // Light theme
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(backgroundColor: Colors.indigo),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
          ),
        ),
      ),

      // Dark theme
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: const Color.fromARGB(255, 33, 33, 33),
        appBarTheme: const AppBarTheme(backgroundColor: Color.fromARGB(255, 33, 33, 33)),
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
  final PageController _controller = PageController();
  int currentPage = 0;

  final List<String> pageTitles = [
    "IPv4 Checker",
    "Network Relation",
    "FLSM Calculator",
    "VLSM Calculator",
  ];

  void _onPageChanged(int index) {
    setState(() {
      currentPage = index;
    });
  }

  void _goToPage(int index) {
    _controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeIn,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      // selettore globale
      appBar: AppBar(
        backgroundColor: Colors.transparent, //transparent bar bg-color
        centerTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(pageTitles.length, (index) {
            final selected = currentPage == index;
            return GestureDetector(
              onTap: () => _goToPage(index),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  // Menu entries
                  children: [
                    Text(
                      pageTitles[index],
                      style: TextStyle(
                        fontSize: selected ? 18 : 16,
                        color: selected ? theme.colorScheme.primary : theme.textTheme.bodyMedium?.color,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Under-selected item line
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 100),
                      height: 2,
                      width: selected ? 35 : 0,
                      decoration: BoxDecoration(
                        color: selected ? theme.colorScheme.primary : theme.textTheme.bodyMedium?.color,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    )
                  ],
                ),
              ),
            );
          }),
        ),
      ),

      // ---------------- SWIPEABLE PAGE VIEW ----------------
      body: PageView(
        controller: _controller,
        onPageChanged: _onPageChanged,
        children: const [
          IPv4CheckerPage(),  
          SameNetCheck(),
          SubnetCalculatorPage(),
          IPv4SubnetterPage(),
        ],
      ),
    );
  }
}



