import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../utils/octectField.dart';
import '../utils/showInfoDialog.dart';
import '../utils/showError.dart';

// ---------------------------------------------------------
//                         PAGE 2
//      
// ---------------------------------------------------------
class SameNetCheck extends ConsumerStatefulWidget {
  const SameNetCheck({super.key});

  @override
  ConsumerState<SameNetCheck> createState() => _SameNetCheckPageState();
}

class _SameNetCheckPageState extends ConsumerState<SameNetCheck> {

  final FocusNode _focus1 = FocusNode();
  final FocusNode _focus2 = FocusNode();
  final FocusNode _focus3 = FocusNode();
  final FocusNode _focus4 = FocusNode();

  final FocusNode _focus5 = FocusNode();
  final FocusNode _focus6 = FocusNode();
  final FocusNode _focus7 = FocusNode();
  final FocusNode _focus8 = FocusNode();

  final FocusNode _focus9 = FocusNode();
  final FocusNode _focus10 = FocusNode();
  final FocusNode _focus11 = FocusNode();
  final FocusNode _focus12 = FocusNode();

  @override
  void dispose() {
    _focus1.dispose();
    _focus2.dispose();
    _focus3.dispose();
    _focus4.dispose();

    _focus5.dispose();
    _focus6.dispose();
    _focus7.dispose();
    _focus8.dispose();

    _focus9.dispose();
    _focus10.dispose();
    _focus11.dispose();
    _focus12.dispose();
    super.dispose();
  }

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


  String _result = '';

  void _identify() {

    int a_1 = 0;
    int a_2 = 0;
    int a_3 = 0;
    int a_4 = 0;

    int b_1 = 0;
    int b_2 = 0;
    int b_3 = 0;
    int b_4 = 0;

    int sm_1 = 0;
    int sm_2 = 0;
    int sm_3 = 0;
    int sm_4 = 0;

    try {
      a_1 = int.parse(oct1_1.text);
      a_4 = int.parse(oct2_1.text);
      a_2 = int.parse(oct3_1.text);
      a_3 = int.parse(oct4_1.text);

      b_1 = int.parse(oct1_2.text);
      b_4 = int.parse(oct2_2.text);
      b_2 = int.parse(oct3_2.text);
      b_3 = int.parse(oct4_2.text);

      sm_1 = int.parse(oct1_3.text);
      sm_4 = int.parse(oct2_3.text);
      sm_2 = int.parse(oct3_3.text);
      sm_3 = int.parse(oct4_3.text);

    } on FormatException {
      // ERROR EXCEPTION
      oct1_1.clear();
      oct2_1.clear();
      oct3_1.clear();
      oct4_1.clear();

      oct1_2.clear();
      oct2_2.clear();
      oct3_2.clear();
      oct4_2.clear();

      oct1_3.clear();
      oct2_3.clear();
      oct3_3.clear();
      oct4_3.clear();
      showError(ref: ref, context: context, message: "Please input a valid IPv4 Address.");
      _result = '';
      return;
    }

    final digits = [a_1, a_2, a_3, a_4, b_1, b_2, b_3, b_4, sm_1, sm_2, sm_3, sm_4];

    for (int r in digits) {
      // ERROR EXCEPTION
      if (r<0 || r>255) {
        showError(ref: ref, context: context, message: "Please input a valid IPv4 Address.");
        oct1_1.clear();
        oct2_1.clear();
        oct3_1.clear();
        oct4_1.clear();

        oct1_2.clear();
        oct2_2.clear();
        oct3_2.clear();
        oct4_2.clear();

        oct1_3.clear();
        oct2_3.clear();
        oct3_3.clear();
        oct4_3.clear();
        _result = '';
        return;
      }
    }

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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      floatingActionButton: FloatingActionButton(
      onPressed: () => InfoDialog.show(context, DialogType.page2),
      child: const Text(
        "?",
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    ),
    bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ElevatedButton(
            onPressed: _identify,
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.primaryColor,
                foregroundColor: theme.textTheme.bodyMedium?.color,
              ),
              child: const Text("Check"),
          ),
        ) 
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text("Enter IPv4 Addresses:", style: TextStyle(fontSize: 18, color: theme.textTheme.bodyMedium?.color)),
            const SizedBox(height: 12),

            Padding(padding: const EdgeInsets.all(10), child: Text("First IP", style: TextStyle(color: theme.textTheme.bodyMedium?.color))),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              // colonna, riga
              children: [
                octetField(theme, oct1_1, 1, focusNode: _focus1, nextFocusNode: _focus2),
                Text(' . ', style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 18)),
                octetField(theme, oct2_1, 2, focusNode: _focus2, nextFocusNode: _focus3),
                Text(' . ', style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 18)),
                octetField(theme, oct3_1, 3, focusNode: _focus3, nextFocusNode: _focus4),
                Text(' . ', style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 18)),
                octetField(theme, oct4_1, 4, focusNode: _focus4, nextFocusNode: _focus5), // last field, no nextFocusNode
              ],
            ),

            Padding(padding: const EdgeInsets.all(10), child: Text("Second IP", style: TextStyle(color: theme.textTheme.bodyMedium?.color))),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                octetField(theme, oct1_2, 1, focusNode: _focus5, nextFocusNode: _focus6),
                Text(' . ', style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 18)),
                octetField(theme, oct2_2, 2, focusNode: _focus6, nextFocusNode: _focus7),
                Text(' . ', style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 18)),
                octetField(theme, oct3_2, 3, focusNode: _focus7, nextFocusNode: _focus8),
                Text(' . ', style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 18)),
                octetField(theme, oct4_2, 4, focusNode: _focus8, nextFocusNode: _focus9), // last field, no nextFocusNode
              ],
            ),

            Padding(padding: const EdgeInsets.all(10), child: Text("Subnet Mask", style: TextStyle(color: theme.textTheme.bodyMedium?.color))),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                octetField(theme, oct1_3, 1, focusNode: _focus9, nextFocusNode: _focus10),
                Text(' . ', style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 18)),
                octetField(theme, oct2_3, 2, focusNode: _focus10, nextFocusNode: _focus11),
                Text(' . ', style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 18)),
                octetField(theme, oct3_3, 3, focusNode: _focus11, nextFocusNode: _focus12),
                Text(' . ', style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 18)),
                octetField(theme, oct4_3, 4, focusNode: _focus12), // last field, no nextFocusNode
              ],
            ),

            const SizedBox(height: 24),
            Text(
              _result,
              style: TextStyle(fontSize: 16, height: 1.5, color: theme.textTheme.bodyMedium?.color),
            ),
          ],
        ),
      )
    );
  }
}
