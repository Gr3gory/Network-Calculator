import 'package:flutter/material.dart';
import 'dart:math';

// ---------------------------------------------------------
//                         PAGE 3
// FIXED LENGHT SUBNETTING
// ---------------------------------------------------------

class SubnetCalculatorPage extends StatefulWidget {
  const SubnetCalculatorPage({super.key});

  @override
  State<SubnetCalculatorPage> createState() => _SubnetCalculatorPageState();
}

class _SubnetCalculatorPageState extends State<SubnetCalculatorPage> {
  final TextEditingController oct1 = TextEditingController();
  final TextEditingController oct2 = TextEditingController();
  final TextEditingController oct3 = TextEditingController();
  final TextEditingController oct4 = TextEditingController();

  // Number of subnets
  final TextEditingController subnetCountController =
      TextEditingController(text: "4");

  String result = "";

  bool error1 = false;
  bool error2 = false;
  bool error3 = false;
  bool error4 = false;

  // ---------------- IP UTILITIES ----------------

  int ipToInt(String ip) {
    final parts = ip.split('.').map(int.parse).toList();
    return (parts[0] << 24) |
        (parts[1] << 16) |
        (parts[2] << 8) |
        parts[3];
  }

  String intToIp(int value) {
    return "${(value >> 24) & 0xff}."
        "${(value >> 16) & 0xff}."
        "${(value >> 8) & 0xff}."
        "${value & 0xff}";
  }

  int maskFromPrefix(int prefix) {
    return prefix == 0
        ? 0
        : (0xffffffff << (32 - prefix)) & 0xffffffff;

  }

  String maskToDotted(int mask) => intToIp(mask);

  // ---------------- SUBNETTING LOGIC ----------------

  Map<String, String> calculateSingleNetwork(
      String baseIp, int subnetCount, int basePrefix) {
    final originalNetwork = ipToInt(baseIp);

    final bitsNeeded = (log(subnetCount) / log(2)).ceil();
    final newPrefix = basePrefix + bitsNeeded;

    final hostsPerSubnet = pow(2, (32 - newPrefix)).toInt();
    final mask = maskFromPrefix(newPrefix);

    // Only the FIRST subnet is returned
    final networkId = (originalNetwork & mask);
    final firstHost = networkId + 1;
    final broadcast = networkId + hostsPerSubnet - 1;
    final gateway =  broadcast - 1;
    final lastHost = broadcast - 2;

    return {
      "Network ID": intToIp(networkId),
      "First Host": intToIp(firstHost),
      "Gateway": intToIp(gateway),
      "Last Host": intToIp(lastHost),
      "Broadcast": intToIp(broadcast),
      "Usable Hosts": "${hostsPerSubnet - 2}",
      "Mask": maskToDotted(mask),
      "Prefix": "/$newPrefix",
    };
  }

  String ipToBinary(String ip) {
  return ip
      .split('.')
      .map((e) => int.parse(e).toRadixString(2).padLeft(8, '0'))
      .join('.');
  }

  // BINARY OUTPUT
  void _computeSubnetsBinary() {
  
    if (error1 || error2 || error3 || error4) return;

    final ip = "${oct1.text}.${oct2.text}.${oct3.text}.${oct4.text}";
    final subnetCount = int.tryParse(subnetCountController.text) ?? 1;

    const int basePrefix = 24;
    final s = calculateSingleNetwork(ip, subnetCount, basePrefix);

    // final output formatted string for showing results
    final binaryOut = """
  Subnet in Binary
  -----------------------
  Network ID: ${ipToBinary(s["Network ID"]!)}
  First Host: ${ipToBinary(s["First Host"]!)}
  Gateway: ${ipToBinary(s["Gateway"]!)}
  Last Host: ${ipToBinary(s["Last Host"]!)}
  Broadcast: ${ipToBinary(s["Broadcast"]!)}
  Available Hosts: ${s["Usable Hosts"]}
  Subnet Mask: ${ipToBinary(s["Mask"]!)}  (${s["Prefix"]})
  """;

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

  // ---------------- VALIDATION of INPUT ----------------

  void validateOctet(int index, String value) {
    int? v = int.tryParse(value);
    bool err = (v == null || v < 0 || v > 255);

    setState(() {
      switch (index) {
        case 1:
          error1 = err;
          break;
        case 2:
          error2 = err;
          break;
        case 3:
          error3 = err;
          break;
        case 4:
          error4 = err;
          break;
      }
    });
  }

  // calulates where the next subnet starts
  /*
  String calculateNextIp(String ip, subnetCount, basePrefix) {
      final Map <String,String>nextIp = calculateSingleNetwork(ip, subnetCount, basePrefix);
      return intToIp(ipToInt(nextIp["Broadcast"]!)+1);
  }
  */

  Widget octetField(TextEditingController c, bool err, int index) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 70,
      child: TextField(
        controller: c,
        keyboardType: TextInputType.number,
        maxLength: 3,
        onChanged: (val) => validateOctet(index, val),
        style: TextStyle(color: theme.textTheme.bodyMedium?.color),
        decoration: InputDecoration(
          counterText: "",
          border: OutlineInputBorder(
              borderSide: BorderSide(color: theme.dividerColor)),
          enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(
                  color: err ? Colors.red : theme.dividerColor)),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(
              color: err ? Colors.red : theme.primaryColor,
              width: 2,
            ),
          ),
          fillColor: theme.inputDecorationTheme.fillColor,
          filled: true,
        ),
      ),
    );
  }

  // metodo build per la grafica

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(20),
      child: ListView(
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
              Row(children: [
                octetField(oct1, error1, 1),
                Text(' . ', style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 18)),
                octetField(oct2, error2, 2),
                Text(' . ', style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 18)),
                octetField(oct3, error3, 3),
                Text(' . ', style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 18)),
                octetField(oct4, error4, 4),
              ]),
              SizedBox(
                width: 70,
                child: TextField(
                  controller: subnetCountController,
                  keyboardType: TextInputType.number,
                  style: TextStyle(color: theme.textTheme.bodyMedium?.color),
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                        borderSide: BorderSide(color: theme.dividerColor)),
                    isDense: true,
                    fillColor: theme.inputDecorationTheme.fillColor,
                    filled: true,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              if (error1 || error2 || error3 || error4) return;

              final ip = "${oct1.text}.${oct2.text}.${oct3.text}.${oct4.text}";
              final subnetCount = int.tryParse(subnetCountController.text) ?? 1;

              const int basePrefix = 24;

              //final s = calculateSingleNetwork(ip, subnetCount, basePrefix);

              final tabelle = [];
              int nextIp;
              tabelle.add(calculateSingleNetwork(ip, subnetCount, basePrefix));
              for (var i = 1; i < subnetCount; i++) {
                //tabelle.add(calculateSingleNetwork(calculateNextIp(tabelle[i]["Broadcast"], subnetCount, basePrefix), subnetCount, basePrefix));
                nextIp = ipToInt(tabelle[i-1]["Broadcast"])+1;
                tabelle.add(calculateSingleNetwork(intToIp(nextIp), subnetCount, basePrefix));
              }

              var out = "Results:\n-----------------------\n";

              for (var i = 0; i < subnetCount; i++) {
                out += """

Subnet no. #$i
-----------------------
Network ID: ${tabelle[i]["Network ID"]}
First Host: ${tabelle[i]["First Host"]}
Gateway: ${tabelle[i]["Gateway"]}
Last Host: ${tabelle[i]["Last Host"]}
Broadcast: ${tabelle[i]["Broadcast"]}
Available Hosts: ${tabelle[i]["Usable Hosts"]}
Subnet Mask: ${tabelle[i]["Mask"]}  (${tabelle[i]["Prefix"]})
-----------------------
""";
            }
              
              setState(() => result = out);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.primaryColor,
              foregroundColor: theme.colorScheme.onPrimary,
            ),
            child: const Text("Calculate"),
          ),
          const SizedBox(height: 12),
          SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _computeSubnetsBinary,
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.primaryColor,
                  foregroundColor: theme.colorScheme.onPrimary,
                ),
                child: const Text('Calculate (but in 100101001)'),
              ),
            ),
          const SizedBox(height: 20),
          Text(result,
              style: TextStyle(fontSize: 16, color: theme.textTheme.bodyMedium?.color)),
        ],
      ),
    );
  }
}
