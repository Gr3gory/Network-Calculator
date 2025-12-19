import 'package:flutter/material.dart';

// ---------------------------------------------------------
//                         PAGE 1
//      
// ---------------------------------------------------------
class IPv4CheckerPage extends StatefulWidget {
  const IPv4CheckerPage({super.key});

  @override
  State<IPv4CheckerPage> createState() => _IPv4CheckerPageState();
}

class _IPv4CheckerPageState extends State<IPv4CheckerPage> {
  final TextEditingController oct1 = TextEditingController();
  final TextEditingController oct2 = TextEditingController();
  final TextEditingController oct3 = TextEditingController();
  final TextEditingController oct4 = TextEditingController();

  bool err1 = false;
  bool err2 = false;
  bool err3 = false;
  bool err4 = false;

  String _result = '';

  void _validateOctet(int index, String value) {
    int? val = int.tryParse(value);
    bool isError = val == null || val < 0 || val > 255;

    setState(() {
      if (index == 1) err1 = isError;
      if (index == 2) err2 = isError;
      if (index == 3) err3 = isError;
      if (index == 4) err4 = isError;
    });
  }

  void _checkIPv4() {
    final errors = [err1, err2, err3, err4];

    if (errors.contains(true)) {
      setState(() {
        _result = "One or more fields contain invalid values.";
      });
      return;
    }

    final a = int.parse(oct1.text);
    final b = int.parse(oct2.text);
    final c = int.parse(oct3.text);
    final d = int.parse(oct4.text);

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

  Widget _octetField(TextEditingController controller, bool errorFlag, int index) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 70,
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        maxLength: 3,
        onChanged: (val) => _validateOctet(index, val),
        style: TextStyle(color: theme.textTheme.bodyMedium?.color),
        decoration: InputDecoration(
          counterText: "",
          border: OutlineInputBorder(
            borderSide: BorderSide(color: theme.dividerColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(
              color: errorFlag ? Colors.red : theme.primaryColor,
              width: 2,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(
              color: errorFlag ? Colors.red : theme.dividerColor,
            ),
          ),
          fillColor: theme.inputDecorationTheme.fillColor,
          filled: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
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
              _octetField(oct1, err1, 1),
              Text(' . ', style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 18)),
              _octetField(oct2, err2, 2),
              Text(' . ', style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 18)),
              _octetField(oct3, err3, 3),
              Text(' . ', style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 18)),
              _octetField(oct4, err4, 4),
            ],
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _checkIPv4,
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.primaryColor,
              foregroundColor: theme.colorScheme.onPrimary,
            ),
            child: const Text("Check"),
          ),
          const SizedBox(height: 24),
          Text(
            _result,
            style: TextStyle(fontSize: 16, height: 1.5, color: theme.textTheme.bodyMedium?.color),
          )
        ],
      ),
    );
  }
}
