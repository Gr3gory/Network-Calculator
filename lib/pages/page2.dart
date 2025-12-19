import 'dart:io';
import 'package:flutter/material.dart';

// ---------------------------------------------------------
//                         PAGE 2
//      
// ---------------------------------------------------------
class SameNetCheck extends StatefulWidget {
  const SameNetCheck({super.key});

  @override
  State<SameNetCheck> createState() => _SameNetCheckPageState();
}

class _SameNetCheckPageState extends State<SameNetCheck> {
  // First IP
  final TextEditingController oct1_1 = TextEditingController();
  final TextEditingController oct2_1 = TextEditingController();
  final TextEditingController oct3_1 = TextEditingController();
  final TextEditingController oct4_1 = TextEditingController();

  // Second IP
  final TextEditingController oct1_2 = TextEditingController();
  final TextEditingController oct2_2 = TextEditingController();
  final TextEditingController oct3_2 = TextEditingController();
  final TextEditingController oct4_2 = TextEditingController();

  // Subnet mask
  final TextEditingController oct1_3 = TextEditingController();
  final TextEditingController oct2_3 = TextEditingController();
  final TextEditingController oct3_3 = TextEditingController();
  final TextEditingController oct4_3 = TextEditingController();

  // Error flags
  bool err1_1 = false, err2_1 = false, err3_1 = false, err4_1 = false;
  bool err1_2 = false, err2_2 = false, err3_2 = false, err4_2 = false;
  bool err1_3 = false, err2_3 = false, err3_3 = false, err4_3 = false;

  String _result = '';

  void _validateOctet(int index, String value) {
    int? val = int.tryParse(value);
    bool isError = val == null || val < 0 || val > 255;

    setState(() {
      if (index == 1) err1_1 = isError;
      if (index == 2) err2_1 = isError;
      if (index == 3) err3_1 = isError;
      if (index == 4) err4_1 = isError;

      if (index == 5) err1_2 = isError;
      if (index == 6) err2_2 = isError;
      if (index == 7) err3_2 = isError;
      if (index == 8) err4_2 = isError;

      if (index == 9) err1_3 = isError;
      if (index == 10) err2_3 = isError;
      if (index == 11) err3_3 = isError;
      if (index == 12) err4_3 = isError;
    });
  }

  void _identify() {
    final errors = [
      err1_1, err2_1, err3_1, err4_1,
      err1_2, err2_2, err3_2, err4_2,
      err1_3, err2_3, err3_3, err4_3
    ];

    if (errors.contains(true)) {
      setState(() {
        _result = "One or more fields contain invalid values.";
      });
      return;
    }

    final a_1 = int.parse(oct1_1.text);
    final a_2 = int.parse(oct2_1.text);
    final a_3 = int.parse(oct3_1.text);
    final a_4 = int.parse(oct4_1.text);

    final b_1 = int.parse(oct1_2.text);
    final b_2 = int.parse(oct2_2.text);
    final b_3 = int.parse(oct3_2.text);
    final b_4 = int.parse(oct4_2.text);

    final sm_1 = int.parse(oct1_3.text);
    final sm_2 = int.parse(oct2_3.text);
    final sm_3 = int.parse(oct3_3.text);
    final sm_4 = int.parse(oct4_3.text);

    final ip1 = "$a_1.$a_2.$a_3.$a_4";
    final ip2 = "$b_1.$b_2.$b_3.$b_4";
    final sm = "$sm_1.$sm_2.$sm_3.$sm_4";

    List<int> ip1Bytes = InternetAddress(ip1).rawAddress;
    List<int> ip2Bytes = InternetAddress(ip2).rawAddress;
    List<int> smBytes = InternetAddress(sm).rawAddress;

    final verification = _getParentship(ip1Bytes, ip2Bytes, smBytes);

    setState(() {
      _result = verification ? "Same network." : "Different network.";
    });
  }

  bool _getParentship(List<int> ip1, List<int> ip2, List<int> sm) {
    for (int i = 0; i < 4; i++) {
      if ((ip1[i] & sm[i]) != (ip2[i] & sm[i])) return false;
    }
    return true;
  }

  Widget _octetField(TextEditingController controller, bool errorFlag, int index) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 70,
      height: 50,
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        maxLength: 3,
        onChanged: (val) => _validateOctet(index, val),
        style: TextStyle(color: theme.textTheme.bodyMedium?.color),
        decoration: InputDecoration(
          counterText: "",
          border: OutlineInputBorder(borderSide: BorderSide(color: theme.dividerColor)),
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

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text("Enter IPv4 Addresses:", style: TextStyle(fontSize: 18, color: theme.textTheme.bodyMedium?.color)),
          const SizedBox(height: 12),

          Padding(padding: const EdgeInsets.all(10), child: Text("First IP", style: TextStyle(color: theme.textTheme.bodyMedium?.color))),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _octetField(oct1_1, err1_1, 1),
              Text(" . ", style: TextStyle(fontSize: 18, color: theme.textTheme.bodyMedium?.color)),
              _octetField(oct2_1, err2_1, 2),
              Text(" . ", style: TextStyle(fontSize: 18, color: theme.textTheme.bodyMedium?.color)),
              _octetField(oct3_1, err3_1, 3),
              Text(" . ", style: TextStyle(fontSize: 18, color: theme.textTheme.bodyMedium?.color)),
              _octetField(oct4_1, err4_1, 4),
            ],
          ),

          Padding(padding: const EdgeInsets.all(10), child: Text("Second IP", style: TextStyle(color: theme.textTheme.bodyMedium?.color))),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _octetField(oct1_2, err1_2, 5),
              Text(" . ", style: TextStyle(fontSize: 18, color: theme.textTheme.bodyMedium?.color)),
              _octetField(oct2_2, err2_2, 6),
              Text(" . ", style: TextStyle(fontSize: 18, color: theme.textTheme.bodyMedium?.color)),
              _octetField(oct3_2, err3_2, 7),
              Text(" . ", style: TextStyle(fontSize: 18, color: theme.textTheme.bodyMedium?.color)),
              _octetField(oct4_2, err4_2, 8),
            ],
          ),

          Padding(padding: const EdgeInsets.all(10), child: Text("Subnet Mask", style: TextStyle(color: theme.textTheme.bodyMedium?.color))),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _octetField(oct1_3, err1_3, 9),
              Text(" . ", style: TextStyle(fontSize: 18, color: theme.textTheme.bodyMedium?.color)),
              _octetField(oct2_3, err2_3, 10),
              Text(" . ", style: TextStyle(fontSize: 18, color: theme.textTheme.bodyMedium?.color)),
              _octetField(oct3_3, err3_3, 11),
              Text(" . ", style: TextStyle(fontSize: 18, color: theme.textTheme.bodyMedium?.color)),
              _octetField(oct4_3, err4_3, 12),
            ],
          ),

          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _identify,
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
          ),
        ],
      ),
    );
  }
}
