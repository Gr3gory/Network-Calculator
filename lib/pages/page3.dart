import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:math';

import '../utils/octectField.dart';
import '../utils/ipUtils.dart';
import '../utils/showInfoDialog.dart';

import '../utils/showError.dart';

// ---------------------------------------------------------
//                         PAGE 3
// FIXED LENGHT SUBNETTING
// ---------------------------------------------------------

class SubnetCalculatorPage extends ConsumerStatefulWidget {
  const SubnetCalculatorPage({super.key});

  @override
  ConsumerState<SubnetCalculatorPage> createState() => _SubnetCalculatorPageState();
}

class _SubnetCalculatorPageState extends ConsumerState<SubnetCalculatorPage> {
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

  // Number of subnets
  final TextEditingController subnetCountController =
      TextEditingController(text: "4");

  String result = "";

  // ---------------- IP UTILITIES ----------------

  

  // ---------------- SUBNETTING LOGIC ----------------

  // Checking if the request is mathematiccaly possible
  bool validateSubnetRequest(String ip, int subnetCount) {

    if(!isValidIp(ip)) {
      oct1.clear();
      oct2.clear();
      oct3.clear();
      oct4.clear();
      showError(ref: ref, context: context, message: "Please input a valid IPv4 Address.");
      return false;
    }

    int basePrefix = classfulPrefix(ip);

    if (subnetCount<=0) {
      showError(
        ref: ref,
        context: context,
        message: "Subnet count must be a number greater than 0."
      );
      return false;
    }

    int maxSubnets;

    // Max classful subnet counts
    if (basePrefix == 24) {
      maxSubnets = 64;        // Class C
    } else if (basePrefix == 16) {
      maxSubnets = 16384;     // Class B
    } else {
      maxSubnets = 4194304;   // Class A
    }

    if (subnetCount > maxSubnets) {
      showError(
        ref: ref,
        context: context,
        message: "Too many subnets for this IP class.\nMaximum allowed: $maxSubnets"
      );
      
      return false;
    }

    final bitsNeeded = (log(subnetCount) / log(2)).ceil();
    final newPrefix = basePrefix + bitsNeeded;

    if (newPrefix >= 32) {
      showError(
        ref: ref,
        context: context,
        message: "Subnetting results in negative or zero usable hosts."
      );
      return false;
    }

    return true;
  }

  // --------- CALCULATIONS ---------

  // Returns a network configuration as a Map
  Map<String, String> calculateSingleNetwork(String baseIp, int subnetCount, int basePrefix) {
    
    final originalNetwork = ipToInt(baseIp);

    // calculating how many bits are needed
    final bitsNeeded = (log(subnetCount) / log(2)).ceil();
    final newPrefix = basePrefix + bitsNeeded;

    // calculating how many host are in this subnet
    final hostsPerSubnet = pow(2, (32 - newPrefix)).toInt();

    // getting the new correct CIDR prefix
    final mask = maskFromPrefix(newPrefix);

    // formatting the resulting subnet for the map
    final networkId = (originalNetwork & mask);
    final firstHost = networkId + 1;
    final broadcast = networkId + hostsPerSubnet - 1;
    final gateway =  broadcast - 1;
    final lastHost = broadcast - 2;

    // FINAL OUTPUT
    return {
      "Network ID": intToIp(networkId),
      "First Host": intToIp(firstHost),
      "Gateway": intToIp(gateway),
      "Last Host": intToIp(lastHost),
      "Broadcast": intToIp(broadcast),
      "Usable Hosts": "${hostsPerSubnet - 3}",
      "Mask": intToIp(mask),
      "Prefix": "/$newPrefix",
    };
  }
  // Returns a network configuration as a Map (binary)
  Map<String, String> calculateSingleBinaryNetwork(String baseIp, int subnetCount, int basePrefix) {
    final originalNetwork = ipToInt(baseIp);

    // calculating how many bits are needed
    final bitsNeeded = (log(subnetCount) / log(2)).ceil();
    final newPrefix = basePrefix + bitsNeeded;

    // calculating how many host are in this subnet
    final hostsPerSubnet = pow(2, (32 - newPrefix)).toInt();

    // getting the new correct CIDR prefix
    final mask = maskFromPrefix(newPrefix);

    // formatting the resulting subnet for the map
    final networkId = (originalNetwork & mask);
    final firstHost = networkId + 1;
    final broadcast = networkId + hostsPerSubnet - 1;
    final gateway =  broadcast - 1;
    final lastHost = broadcast - 2;
    
    // FINAL OUTPUT
    return {
      "Network ID": ipToBinary(intToIp(networkId)),
      "First Host": ipToBinary(intToIp(firstHost)),
      "Gateway": ipToBinary(intToIp(gateway)),
      "Last Host": ipToBinary(intToIp(lastHost)),
      "Broadcast": ipToBinary(intToIp(broadcast)),
      "Usable Hosts": "${hostsPerSubnet - 3}",
      "Mask": ipToBinary(intToIp(mask)),
      "Prefix": "/$newPrefix",
    };
  }

  // BINARY OUTPUT
  void computeSubnetsBinary() {

    final ip = "${oct1.text}.${oct2.text}.${oct3.text}.${oct4.text}";
    final subnetCount = int.tryParse(subnetCountController.text) ?? 0;

    if (!validateSubnetRequest(ip, subnetCount)) {
      return;
    }

    int basePrefix = classfulPrefix(ip);

    final tabelleBinary = [];
    int nextIp;
    tabelleBinary.add(calculateSingleNetwork(ip, subnetCount, basePrefix));

    for (var i = 1; i < subnetCount; i++) {
      nextIp = ipToInt(tabelleBinary[i-1]["Broadcast"])+1;
      tabelleBinary.add(calculateSingleBinaryNetwork(intToIp(nextIp), subnetCount, basePrefix));
    }

    var binaryOut = "Results:\n-----------------------\n";

    for (var i = 0; i < subnetCount; i++) {
      binaryOut += "\n"
        "Subnet no. #{$i}" "\n"
        "-----------------------"
        "Network ID: ${tabelleBinary[i]["Network ID"]}" "\n"
        "First Host: ${tabelleBinary[i]["First Host"]}" "\n"
        "Gateway: ${tabelleBinary[i]["Gateway"]}" "\n"
        "Last Host: ${tabelleBinary[i]["Last Host"]}" "\n"
        "Broadcast: ${tabelleBinary[i]["Broadcast"]}" "\n"
        "Available Hosts: ${tabelleBinary[i]["Usable Hosts"]}" "\n"
        "Subnet Mask: ${tabelleBinary[i]["Mask"]}  (${tabelleBinary[i]["Prefix"]})" "\n"
        "-----------------------" "\n"
        "";
    }
              
    // Show popup
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Subnet in Binary"),
        content: SingleChildScrollView(
          child: Text(binaryOut, style: const TextStyle(fontFamily: 'monospace')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }

  // DECIMAL OUTPUTS
  String computeSubnetsDecimal() {

    final ip = "${oct1.text}.${oct2.text}.${oct3.text}.${oct4.text}";
    final subnetCount = int.tryParse(subnetCountController.text) ?? 0;

    if (!validateSubnetRequest(ip, subnetCount)) {
      return "";
    }

    int basePrefix = classfulPrefix(ip);

    final tabelle = [];
    int nextIp;
    tabelle.add(calculateSingleNetwork(ip, subnetCount, basePrefix));

    for (var i = 1; i < subnetCount; i++) {
      nextIp = ipToInt(tabelle[i-1]["Broadcast"])+1;
      tabelle.add(calculateSingleNetwork(intToIp(nextIp), subnetCount, basePrefix));
    }

    var out = "Results:\n-----------------------\n";

    for (var i = 0; i < subnetCount; i++) {
      out += "\n"
        "Subnet no. #$i" "\n"
        "-----------------------" "\n"
        "Network ID: ${tabelle[i]["Network ID"]}" "\n"
        "First Host: ${tabelle[i]["First Host"]}" "\n"
        "Gateway: ${tabelle[i]["Gateway"]}" "\n"
        "Last Host: ${tabelle[i]["Last Host"]}" "\n"
        "Broadcast: ${tabelle[i]["Broadcast"]}" "\n"
        "Available Hosts: ${tabelle[i]["Usable Hosts"]}" "\n"
        "Subnet Mask: ${tabelle[i]["Mask"]}  (${tabelle[i]["Prefix"]})" "\n"
        "-----------------------" "\n"
        "";
  
    }

  return out;

  }

  // -----------------------------------------------------
  // -----------------------------------------------------

  // ---------------- VALIDATION of INPUT ----------------

  Widget subnetsCountField() {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        SizedBox(
          width: 40,
          child: TextField(
            controller: subnetCountController,
            keyboardType: TextInputType.numberWithOptions(signed: false, decimal: false),
            style: TextStyle(color: theme.textTheme.bodyMedium?.color),
            decoration: InputDecoration(
              counterText: '',
              border: UnderlineInputBorder(
                borderSide: BorderSide(color: theme.dividerColor),
              ),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: theme.dividerColor,
                ),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: theme.primaryColor,
                  width: 2,
                ),
              ),
              filled: false,
            ),
          ),
        ),
      ],
    );
  }

  // -----------------------------------------------------

  // ------------------ UI BUILD METHOD ------------------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      floatingActionButton: FloatingActionButton(
      onPressed: () => InfoDialog.show(context, DialogType.page3),
      child: const Text(
        "?",
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    ),
    bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ElevatedButton(
                onPressed: () {

                  final out = computeSubnetsDecimal();

                  setState(() => result = out);

                },
                
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 48),
                  backgroundColor: theme.primaryColor,
                  foregroundColor: theme.textTheme.bodyMedium?.color,
                ),
                child: const Text("Calculate"),
              ),

              const SizedBox(height: 12),

              ElevatedButton(

                // There is no set state in here because by design this output is showed in a dialog
                onPressed: computeSubnetsBinary,
                
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 48),
                  backgroundColor: theme.primaryColor,
                  foregroundColor: theme.textTheme.bodyMedium?.color,
                ),
                child: const Text('Calculate (binary output)'),
              ),
            ],
          ),
        )
      ),
      body: Scaffold(
        body: Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("IPv4 Address",
                      style: TextStyle(fontSize: 18, color: theme.textTheme.bodyMedium?.color)),
                  Text("Subnets",
                      style: TextStyle(fontSize: 18, color: theme.textTheme.bodyMedium?.color)),
                ],
              ),
              
              const SizedBox(height: 20),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      octetField(theme, oct1, 1, focusNode: _focus1, nextFocusNode: _focus2),
                      Text(' . ', style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 18)),
                      octetField(theme, oct2, 2, focusNode: _focus2, nextFocusNode: _focus3),
                      Text(' . ', style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 18)),
                      octetField(theme, oct3, 3, focusNode: _focus3, nextFocusNode: _focus4),
                      Text(' . ', style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 18)),
                      octetField(theme, oct4, 4, focusNode: _focus4), // last field, no nextFocusNode
                    ],
                  ),
                  
                  // Input field of subents to calcuate
                  subnetsCountField(),
                
                ],
              ),

              // DECIMAL CALCULATE
              const SizedBox(height: 20),
              
              const SizedBox(height: 20),
              
              Expanded(
                child: SingleChildScrollView(
                  child: SizedBox(
                    width: double.infinity,
                    child: SelectableText(
                      result,
                      style: TextStyle(
                        fontSize: 16,
                        color: theme.textTheme.bodyMedium?.color,
                      ),
                    ),
                  ),
                ),
              )
            ],
          ),
        )
      )
    );
  }
}


// -----------------------------------------------------