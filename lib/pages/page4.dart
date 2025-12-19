import 'dart:math';
import 'package:flutter/material.dart';


// ---------------------------------------------------------
//                         PAGE 4
//      
// ---------------------------------------------------------

class IPv4SubnetterPage extends StatefulWidget {
  const IPv4SubnetterPage({super.key});

  @override
  State<IPv4SubnetterPage> createState() => _IPv4SubnetterPageState();
}

class _IPv4SubnetterPageState extends State<IPv4SubnetterPage> {
  final TextEditingController oct1 = TextEditingController();
  final TextEditingController oct2 = TextEditingController();
  final TextEditingController oct3 = TextEditingController();
  final TextEditingController oct4 = TextEditingController();

  final TextEditingController numSubnetsCtrl = TextEditingController();

  List<TextEditingController> hostsCtrls = [];

  bool err1 = false, err2 = false, err3 = false, err4 = false;
  String _summary = '';
  List<SubnetAllocation> _allocations = [];

  void _validateOctet(int index, String value) {
    int? val = int.tryParse(value);
    bool isError = (val == null || val < 0 || val > 255);

    setState(() {
      if (index == 1) err1 = isError;
      if (index == 2) err2 = isError;
      if (index == 3) err3 = isError;
      if (index == 4) err4 = isError;
    });
  }

  void _updateHostsList() {
    int? n = int.tryParse(numSubnetsCtrl.text);
    n ??= 0;

    if (n > hostsCtrls.length) {
      for (int i = hostsCtrls.length; i < n; i++) {
        hostsCtrls.add(TextEditingController());
      }
    } else if (n < hostsCtrls.length) {
      hostsCtrls.removeRange(n, hostsCtrls.length);
    }
    setState(() {});
  }

  int _ipToInt(int a, int b, int c, int d) =>
      ((a & 0xFF) << 24) | ((b & 0xFF) << 16) | ((c & 0xFF) << 8) | (d & 0xFF);

  String _intToIp(int ip) {
    int a = (ip >> 24) & 0xFF;
    int b = (ip >> 16) & 0xFF;
    int c = (ip >> 8) & 0xFF;
    int d = ip & 0xFF;
    return '$a.$b.$c.$d';
  }

  String _maskFromPrefix(int prefix) {
    int mask = prefix == 0 ? 0 : (0xFFFFFFFF << (32 - prefix)) & 0xFFFFFFFF;
    return _intToIp(mask);
  }

  int _classfulPrefix(int firstOctet) {
    if (firstOctet >= 1 && firstOctet <= 126) return 8;
    if (firstOctet >= 128 && firstOctet <= 191) return 16;
    if (firstOctet >= 192 && firstOctet <= 223) return 24;
    return 24;
  }

  int _requiredPrefixForHosts(int hosts) {
    if (hosts <= 0) return 32;
    int h = 0;
    while ((pow(2, h) as int) - 2 < hosts) {
      h++;
    }
    return 32 - h;
  }

  void _computeSubnetsBinary() {
    _computeSubnets(); // First, compute normally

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


  void _computeSubnets() {
    final errors = [err1, err2, err3, err4];
    if (errors.contains(true)) {
      _showError('One ore more fields containes invalid vales (0-255).');
      return;
    }

    final a = int.tryParse(oct1.text);
    final b = int.tryParse(oct2.text);
    final c = int.tryParse(oct3.text);
    final d = int.tryParse(oct4.text);

    if ([a, b, c, d].contains(null)) {
      _showError('Insert every part of the IP address.');
      return;
    }

    int basePrefix = _classfulPrefix(a!);
    int baseNetInt = _ipToInt(a, b!, c!, d!) &
        ((basePrefix == 0) ? 0 : (0xFFFFFFFF << (32 - basePrefix)) & 0xFFFFFFFF);

    int baseBroadcastInt = baseNetInt + (1 << (32 - basePrefix)) - 1;

    List<int> hostsReq = [];
    for (var ctrl in hostsCtrls) {
      int? hv = int.tryParse(ctrl.text);
      if (hv == null || hv < 0) {
        _showError('Insert only valid numerical digits for every required host.');
        return;
      }
      hostsReq.add(hv);
    }

    if (hostsReq.isEmpty) {
      _showError('Input the amount of subnets and the respectives host numbers.');
      return;
    }

    List<_HostRequest> reqs = [];
    for (int i = 0; i < hostsReq.length; i++) {
      reqs.add(_HostRequest(index: i, hosts: hostsReq[i]));
    }
    reqs.sort((x, y) => y.hosts.compareTo(x.hosts));

    List<SubnetAllocation> allocations = List.filled(hostsReq.length, SubnetAllocation.empty());

    int current = baseNetInt;

    for (var r in reqs) {
      int neededPrefix = _requiredPrefixForHosts(r.hosts);
      int blockSize = (1 << (32 - neededPrefix));
      int remainder = current % blockSize;
      if (remainder != 0) current += (blockSize - remainder);

      int net = current;
      int broadcast = net + blockSize - 1;

      if (broadcast > baseBroadcastInt) {
        _showError(
            'Unable to allocate subnets: no space left in the base network (classful /$basePrefix).');
        return;
      }

      int firstHost = net + 1;
      int lastHost = broadcast - 1;
      String gateway = _intToIp(firstHost);
      String mask = _maskFromPrefix(neededPrefix);

      allocations[r.index] = SubnetAllocation(
        requestedHosts: r.hosts,
        network: _intToIp(net),
        prefix: neededPrefix,
        mask: mask,
        firstHost: _intToIp(firstHost),
        lastHost: _intToIp(lastHost),
        gateway: gateway,
        broadcast: _intToIp(broadcast),
        usableHosts: (blockSize >= 2) ? blockSize - 2 : 0,
      );

      current = broadcast + 1;
    }

    int totalUsable = allocations.fold(0, (s, e) => s + e.usableHosts);

    setState(() {
      _allocations = allocations;
      _summary =
          'Starting network: ${_intToIp(baseNetInt)}/$basePrefix\nNetwork broadcast: ${_intToIp(baseBroadcastInt)}\nTotal allocable hosts: $totalUsable';
    });
  }

  void _showError(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Errore'),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))
        ],
      ),
    );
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
          counterText: '',
          border: OutlineInputBorder(),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(
              color: errorFlag ? Colors.red : theme.dividerColor,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(
              color: errorFlag ? Colors.red : theme.primaryColor,
              width: 2,
            ),
          ),
          fillColor: theme.inputDecorationTheme.fillColor,
          filled: true,
        ),
      ),
    );
  }

  @override
  void dispose() {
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
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Input classfull IPv4 adress:',
              style: TextStyle(fontSize: 16, color: theme.textTheme.bodyMedium?.color),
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
            const SizedBox(height: 16),
            Row(
              children: [
                const SizedBox(width: 8),
                Text('Required Subnets:', style: TextStyle(color: theme.textTheme.bodyMedium?.color)),
                const SizedBox(width: 8),
                SizedBox(
                  width: 80,
                  child: TextField(
                    controller: numSubnetsCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => _updateHostsList(),
                    style: TextStyle(color: theme.textTheme.bodyMedium?.color),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      counterText: '',
                      fillColor: theme.inputDecorationTheme.fillColor,
                      filled: true,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Column(
              children: List.generate(hostsCtrls.length, (i) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6.0),
                  child: Row(
                    children: [
                      const SizedBox(width: 8),
                      Text('Subnet ${i + 1} - required hosts:',
                          style: TextStyle(color: theme.textTheme.bodyMedium?.color)),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 120,
                        child: TextField(
                          controller: hostsCtrls[i],
                          keyboardType: TextInputType.number,
                          style: TextStyle(color: theme.textTheme.bodyMedium?.color),
                          decoration: InputDecoration(
                            border: OutlineInputBorder(),
                            counterText: '',
                            fillColor: theme.inputDecorationTheme.fillColor,
                            filled: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
            const SizedBox(height: 12),
            //make this 100% width
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _computeSubnets,
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.primaryColor,
                  foregroundColor: theme.colorScheme.onPrimary,
                ),
                child: const Text('Calculate'),
              ),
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
            const SizedBox(height: 18),
            if (_summary.isNotEmpty)
              Text(_summary, style: TextStyle(fontSize: 14, color: theme.textTheme.bodyMedium?.color)),
            const SizedBox(height: 12),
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
                          Text('Subnet ${idx + 1} (required: ${s.requestedHosts})',
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          Text('Net-ID: ${s.network}/${s.prefix}', style: TextStyle(color: theme.textTheme.bodyMedium?.color)),
                          Text('Subnet mask: ${s.mask}', style: TextStyle(color: theme.textTheme.bodyMedium?.color)),
                          Text('Gateway: ${s.gateway}', style: TextStyle(color: theme.textTheme.bodyMedium?.color)),
                          Text('First host: ${s.firstHost}', style: TextStyle(color: theme.textTheme.bodyMedium?.color)),
                          Text('Last host: ${s.lastHost}', style: TextStyle(color: theme.textTheme.bodyMedium?.color)),
                          Text('Broadcast Address: ${s.broadcast}', style: TextStyle(color: theme.textTheme.bodyMedium?.color)),
                          Text('Available hosts for this network: ${s.usableHosts}',
                              style: TextStyle(color: theme.textTheme.bodyMedium?.color)),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

/*
proprio non ho la minima idea di cosa io abbia prodotto però è stato divertente
*/

class _HostRequest {
  final int index;
  final int hosts;
  _HostRequest({required this.index, required this.hosts});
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
