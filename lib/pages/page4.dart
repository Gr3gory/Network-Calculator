import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../utils/ipUtils.dart';
import '../utils/octectField.dart';
import '../utils/showInfoDialog.dart';
import '../utils/showError.dart';

// ---------------------------------------------------------
//                         PAGE 4
//
// THIS IS HARDLY VIBECODED BUT IT WORKS (idk how)
// ---------------------------------------------------------

class IPv4SubnetterPage extends ConsumerStatefulWidget {
  const IPv4SubnetterPage({super.key});

  @override
  ConsumerState<IPv4SubnetterPage> createState() => _IPv4SubnetterPageState();

}

// Every requested subnet
class HostRequest {
  final int index;
  final int hosts;
  
  // Class constructor with mandatory parameters
  HostRequest({
    required this.index,
    required this.hosts
  });
}

class SubnetAllocation {
  final int requestedHosts;
  final String network;
  final int prefix;
  final String mask;
  final String firstHost;
  final String lastHost;
  final String gateway;
  final String broadcast;
  final int usableHosts;

  // Class constructor with mandatory parameters
  SubnetAllocation({
    required this.requestedHosts,
    required this.network,
    required this.prefix,
    required this.mask,
    required this.firstHost,
    required this.lastHost,
    required this.gateway,
    required this.broadcast,
    required this.usableHosts,
  });

  // If no parameter is given
  factory SubnetAllocation.empty() => SubnetAllocation(
        requestedHosts: 0,
        network: '-',
        prefix: 32,
        mask: '-',
        firstHost: '-',
        lastHost: '-',
        gateway: '-',
        broadcast: '-',
        usableHosts: 0,
      );
}

// -----------------------------------------------------

class _IPv4SubnetterPageState extends ConsumerState<IPv4SubnetterPage> {
  final TextEditingController oct1 = TextEditingController();
  final TextEditingController oct2 = TextEditingController();
  final TextEditingController oct3 = TextEditingController();
  final TextEditingController oct4 = TextEditingController();

  final FocusNode _focus1 = FocusNode();
  final FocusNode _focus2 = FocusNode();
  final FocusNode _focus3 = FocusNode();
  final FocusNode _focus4 = FocusNode();

  final TextEditingController numSubnetsCtrl = TextEditingController();

  List<TextEditingController> hostsCtrls = [];

  List<SubnetAllocation> _allocations = [];

  void updateHostsList() {
    
    // Reading total subnets to calculate
    int? n = int.tryParse(numSubnetsCtrl.text);
    
    // if (n == null) n = 0;
    n??=0;

    // Add a request of host number for every subnet
    if (n > hostsCtrls.length) {
      for (int i = hostsCtrls.length; i < n; i++) {
        hostsCtrls.add(TextEditingController());
      }
    } else if (n < hostsCtrls.length) {
      hostsCtrls.removeRange(n, hostsCtrls.length);
    }

    // Update App UI
    setState(() {});
  }

  int requiredPrefixForHosts(int hosts) {
    if (hosts <= 0) return 32;
    int h = 0;

    // famoso calcolo 2^n-3
    while ((pow(2, h) as int) - 3 < hosts) {
      h++;
    }
    return 32 - h;
  }

  void computeSubnetsBinary() {
    computeSubnets(); // First, compute normally

    if (_allocations.isEmpty) return; // No allocations, nothing to show

    String binaryString(SubnetAllocation s) {
      String ipToBinary(String ip) {
        return ip.split('.')
            .map((e) => int.parse(e).toRadixString(2).padLeft(8, '0'))
            .join('.');
      }

      return '''
  Subnet (required: ${s.requestedHosts})
  Net-ID: ${ipToBinary(s.network)}/${s.prefix}
  Subnet mask: ${ipToBinary(s.mask)}
  Gateway: ${ipToBinary(s.gateway)}
  First host: ${ipToBinary(s.firstHost)}
  Last host: ${ipToBinary(s.lastHost)}
  Broadcast: ${ipToBinary(s.broadcast)}
  Available hosts: ${s.usableHosts}
  ''';
    }

    String output = _allocations.map(binaryString).join('\n');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Subnet Binary Output'),
        content: SingleChildScrollView(
          child: Text(output, style: const TextStyle(fontFamily: 'Courier')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          )
        ],
      ),
    );
  }


  // FINAL CALCULATION

  void computeSubnets() {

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
      showError(ref: ref, context: context, message: "Please input a valid IPv4 Address.");
      oct1.clear();
      oct2.clear();
      oct3.clear();
      oct4.clear();
      return;
    }
    final digits = [a, b, c, d];

    if (digits.contains(null)) {
      
      showError(
        ref: ref,
        context: context,
        message: "Insert every part of the IP address."
      );
      
      return;
    }

    for (int i in digits) {
      if (i<0 || i>255) {
        showError(ref: ref, context: context, message: "Please input a valid IPv4 Address.");
        oct1.clear();
        oct2.clear();
        oct3.clear();
        oct4.clear();
        return;
      }
    }

    final ip = "${oct1.text}.${oct2.text}.${oct3.text}.${oct4.text}";

    int basePrefix = classfulPrefix(ip);
    int baseNetInt = ipToInt(ip) &
        ((basePrefix == 0) ? 0 : (0xFFFFFFFF << (32 - basePrefix)) & 0xFFFFFFFF);

    int baseBroadcastInt = baseNetInt + (1 << (32 - basePrefix)) - 1;

    // Every amount of hosts per subnet
    List<int> hostsReq = [];
    for (var ctrl in hostsCtrls) {
      int? hv = int.tryParse(ctrl.text);
      if (hv == null || hv < 0) {
        
        showError(
          ref: ref,
          context: context,
          message: 'Insert only valid numerical digits for every required host.'
        );
        
        return;
      }
      hostsReq.add(hv);
    }

    if (hostsReq.isEmpty) {
      
      showError(
          ref: ref,
          context: context,
          message: 'Input the amount of subnets and the respectives host numbers.'
      );

      return;
    }

    List<HostRequest> reqs = [];
    for (int i = 0; i < hostsReq.length; i++) {
      reqs.add(HostRequest(index: i, hosts: hostsReq[i]));
    }

    // Sort from the highest to the lowest amount of hosts
    reqs.sort((x, y) => y.hosts.compareTo(x.hosts));

    List<SubnetAllocation> allocations = List.filled(hostsReq.length, SubnetAllocation.empty());

    int current = baseNetInt;

    for (var r in reqs) {
      int neededPrefix = requiredPrefixForHosts(r.hosts);
      int blockSize = (1 << (32 - neededPrefix));
      int remainder = current % blockSize;
      if (remainder != 0) current += (blockSize - remainder);

      int net = current;
      int broadcast = net + blockSize - 1;

      if (broadcast > baseBroadcastInt) {
        
        showError(
          ref: ref,
          context: context,
          message: 'Unable to allocate subnets: no space left in the base network (classful /$basePrefix).'
        );
        return;
      }

      int firstHost = net + 1;
      int lastHost = broadcast - 2;
      String gateway = intToIp(lastHost+1);
      String mask = maskFromPrefix(neededPrefix).toString();

      allocations[r.index] = SubnetAllocation(
        requestedHosts: r.hosts,
        network: intToIp(net),
        prefix: neededPrefix,
        mask: mask,
        firstHost: intToIp(firstHost),
        lastHost: intToIp(lastHost),
        gateway: gateway,
        broadcast: intToIp(broadcast),
        usableHosts: (blockSize >= 2) ? blockSize - 2 : 0,
      );

      current = broadcast + 1;
    }

    setState(() {
      _allocations = allocations;
    });
  }

  Widget subnetsCountField() {
    final theme = Theme.of(context);
    // Subnets label + field, same height as octet fields
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        
        // SUBNETS INPUT FIELD LABEL
        SizedBox(
          width: 110, // ← same fixed width
          child: Text("Subnets:",
          style: TextStyle(fontSize: 18, color: theme.textTheme.bodyMedium?.color)),
        ),
        
        // SUBNETS INPUT FIELD
        SizedBox(
          width: 40,
          child: TextField(
            controller: numSubnetsCtrl,
            keyboardType: TextInputType.numberWithOptions(signed: false, decimal: false),
            onChanged: (_) => updateHostsList(),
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

  @override
  void dispose() {

    _focus1.dispose();
    _focus2.dispose();
    _focus3.dispose();
    _focus4.dispose();

    oct1.dispose();
    oct2.dispose();
    oct3.dispose();
    oct4.dispose();
    numSubnetsCtrl.dispose();
    for (var c in hostsCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // The color of the text
    final textResultColor = theme.textTheme.bodyMedium?.color;

    return Scaffold(
      floatingActionButton: FloatingActionButton(
      onPressed: () => InfoDialog.show(context, DialogType.page4),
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
                onPressed: computeSubnets,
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
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            // IP label only
            // IPv4 Address label + octets on the same row
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SizedBox(
                  width: 110, // ← fixed width for both labels
                  child: Text("IPv4 Address: ",
                      style: TextStyle(fontSize: 18, color: textResultColor)),
                ),

                octetField(theme, oct1, 1, focusNode: _focus1, nextFocusNode: _focus2),
                Text(' . ', style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 18)),
                octetField(theme, oct2, 2, focusNode: _focus2, nextFocusNode: _focus3),
                Text(' . ', style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 18)),
                octetField(theme, oct3, 3, focusNode: _focus3, nextFocusNode: _focus4),
                Text(' . ', style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 18)),
                octetField(theme, oct4, 4, focusNode: _focus4), // last field, no nextFocusNode

              ],
            ),

            const SizedBox(height: 12),
            subnetsCountField(),
            const SizedBox(height: 12),
            Column(
              children: List.generate(hostsCtrls.length, (i) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6.0),
                  child: Row(
                    children: [
                      const SizedBox(width: 8),
                      Text("Subnet ${i+1} - required hosts:", style: TextStyle(color: textResultColor)),
                      const SizedBox(width: 8),
        
                      SizedBox(
                        width: 120,
                        child: TextField(controller: hostsCtrls[i],
                        keyboardType: TextInputType.number,
                        style: TextStyle(color: textResultColor),
                        decoration: InputDecoration(
                              border: OutlineInputBorder(),
                              counterText: '',
                              fillColor: theme.inputDecorationTheme.fillColor,
                              filled: true,
                          ),
                        )
                      )
                    ], // fine array widget riga
                  ), // fine riga
                );
              }
            ),
          ),

          if (_allocations.isNotEmpty)
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _allocations.length,
              itemBuilder: (context, idx) {
                final s = _allocations[idx];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SelectableText('Subnet ${idx + 1} (required: ${s.requestedHosts})',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        SelectableText('Net-ID: ${s.network}/${s.prefix}', style: TextStyle(color: textResultColor)),
                        SelectableText('Subnet mask: ${s.mask}', style: TextStyle(color: textResultColor)),
                        SelectableText('Gateway: ${s.gateway}', style: TextStyle(color: textResultColor)),
                        SelectableText('First host: ${s.firstHost}', style: TextStyle(color: textResultColor)),
                        SelectableText('Last host: ${s.lastHost}', style: TextStyle(color: textResultColor)),
                        SelectableText('Broadcast Address: ${s.broadcast}', style: TextStyle(color: textResultColor)),
                        SelectableText('Available hosts for this network: ${s.usableHosts}',
                            style: TextStyle(color: textResultColor)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      )
    );
  }
}