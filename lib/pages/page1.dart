import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../utils/octectField.dart';
import '../utils/showInfoDialog.dart';
import '../utils/showError.dart';

// ---------------------------------------------------------
//                         PAGE 1
//      
// ---------------------------------------------------------
class IPv4CheckerPage extends ConsumerStatefulWidget {
  const IPv4CheckerPage({super.key});

  @override
  ConsumerState<IPv4CheckerPage> createState() => _IPv4CheckerPageState();
}

class _IPv4CheckerPageState extends ConsumerState<IPv4CheckerPage> {
  final TextEditingController oct1 = TextEditingController();
  final TextEditingController oct2 = TextEditingController();
  final TextEditingController oct3 = TextEditingController();
  final TextEditingController oct4 = TextEditingController();

  final FocusNode _focus1 = FocusNode();
  final FocusNode _focus2 = FocusNode();
  final FocusNode _focus3 = FocusNode();
  final FocusNode _focus4 = FocusNode();

  @override
  void dispose() {
    _focus1.dispose();
    _focus2.dispose();
    _focus3.dispose();
    _focus4.dispose();
    super.dispose();
  }

  String _result = "";

  void _checkIPv4() {
    
    int a = 0; 
    int b = 0;
    int c = 0;
    int d = 0;

    try {
      a = int.parse(oct1.text);
      b = int.parse(oct2.text);
      c = int.parse(oct3.text);
      d = int.parse(oct4.text);
    } on FormatException {
      oct1.clear();
      oct2.clear();
      oct3.clear();
      oct4.clear();
      showError(ref: ref, context: context, message: "Please input a valid IPv4 Address.");
      return;
    }

    if ([a,b,c,d].contains(null)) {
      showError(ref: ref, context: context, message: "There are some missing values.");
    }

    if (
      a < 0 || a>255 ||
      b < 0 || b>255 ||
      c < 0 || c>255 ||
      c < 0 || c>255 
    ) {
      showError(ref: ref, context: context, message: "Please input a valid IPv4 Address.");
    }


    final ip = "$a.$b.$c.$d";
    final ipClass = _getIPv4Class(a);
    final isPrivate = _isPrivateIPv4(a, b);

    setState(() {
      _result = """
IP: $ip
Class: $ipClass
Private/Public: ${isPrivate ? "Private" : "Public"}
""";
    });
  }

  String _getIPv4Class(int firstOctet) {
    if (firstOctet >= 1 && firstOctet <= 126) return "A";
    if (firstOctet >= 128 && firstOctet <= 191) return "B";
    if (firstOctet >= 192 && firstOctet <= 223) return "C";
    if (firstOctet >= 224 && firstOctet <= 239) return "D (Multicast)";
    if (firstOctet >= 240 && firstOctet <= 255) return "E (Experimental)";
    return "Unknown";
  }

  bool _isPrivateIPv4(int a, int b) {
    if (a == 10) return true;
    if (a == 172 && (b >= 16 && b <= 31)) return true;
    if (a == 192 && b == 168) return true;
    return false;
  }

  @override
  Widget build(BuildContext context) {
  final theme = Theme.of(context);
  return Scaffold(
    floatingActionButton: FloatingActionButton(
      onPressed: () => InfoDialog.show(context, DialogType.page1),
      child: const Text(
        "?",
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    ),
    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton(
          onPressed: _checkIPv4,
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.primaryColor,
            foregroundColor: theme.textTheme.bodyMedium?.color,
          ),
          child: const Text("Check"),
        ),
      ),
    ),
    body: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text(
            "Enter IPv4 Address:",
            style: TextStyle(fontSize: 18, color: theme.textTheme.bodyMedium?.color),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              octetField(theme, oct1, 1, focusNode: _focus1, nextFocusNode: _focus2),
              Text(' . ', style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 18)),
              octetField(theme, oct2, 2, focusNode: _focus2, nextFocusNode: _focus3),
              Text(' . ', style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 18)),
              octetField(theme, oct3, 3, focusNode: _focus3, nextFocusNode: _focus4),
              Text(' . ', style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 18)),
              octetField(theme, oct4, 4, focusNode: _focus4),
            ],
          ),
          const SizedBox(height: 20),
          const SizedBox(height: 24),
          Text(
            _result,
            style: TextStyle(fontSize: 16, height: 1.5, color: theme.textTheme.bodyMedium?.color),
          ),
        ],
      ),
    ),
  );
}
}
