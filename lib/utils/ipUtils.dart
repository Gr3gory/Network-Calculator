
// Returns a dotted binary IP String given a dotted ip as a String
  String ipToBinary(String ip) {
  return ip
      .split('.')
      .map((e) => int.parse(e).toRadixString(2).padLeft(8, '0'))
      .join('.');
  }

  // Returns an int number given a dotted ip as a string
  int ipToInt(String ip) {
    final parts = ip.split('.').map(int.parse).toList();
    return (parts[0] << 24) | (parts[1] << 16) | (parts[2] << 8) | parts[3];
  }

  // Returns the String of the ip given an int number as ip without dots
  String intToIp(int ip) {
    int a = (ip >> 24) & 0xFF;
    int b = (ip >> 16) & 0xFF;
    int c = (ip >> 8) & 0xFF;
    int d = ip & 0xFF;
    return '$a.$b.$c.$d';
  }

  // Calculates the subnet mask given a CIDR prefix
  int maskFromPrefix(int prefix) {

    // if prefix is 0 then the mask is 0, else calculate the CIDR prefix
        // 255.255.255.255 << 32-prefix AND 255.255.255.255
            // bit shifting - bit masking
    int mask = (prefix == 0) ? 0 : (0xffffffff << (32 - prefix)) & 0xffffffff;
    return mask;
  }

  // Returns the default CIDR prefix given an IP as a String and by considering its class
  int classfulPrefix(String ip) {
    final firstOctet = int.parse(ip.split('.')[0]);
    
    if (firstOctet >= 1 && firstOctet <= 126) return 8;
    if (firstOctet >= 128 && firstOctet <= 191) return 16;
    if (firstOctet >= 192 && firstOctet <= 223) return 24;
    return 24;
  }

bool isValidIp(String ip) {
  final parts = ip.split('.');
  
  return parts.length == 4 &&
      parts.every((p) {
        final v = int.tryParse(p);
        return v != null && v >= 0 && v <= 255;
      });
}