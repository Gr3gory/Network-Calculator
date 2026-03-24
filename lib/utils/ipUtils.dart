// import 'package:flutter/material.dart';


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


/* from page 4
int ipToInt(int a, int b, int c, int d) =>
      ((a & 0xFF) << 24) | ((b & 0xFF) << 16) | ((c & 0xFF) << 8) | (d & 0xFF);

  String intToIp(int ip) {
    int a = (ip >> 24) & 0xFF;
    int b = (ip >> 16) & 0xFF;
    int c = (ip >> 8) & 0xFF;
    int d = ip & 0xFF;
    return '$a.$b.$c.$d';
  }

  String maskFromPrefix(int prefix) {
    int mask = prefix == 0 ? 0 : (0xFFFFFFFF << (32 - prefix)) & 0xFFFFFFFF;
    return intToIp(mask);
  }

  int classfulPrefix(int firstOctet) {
    if (firstOctet >= 1 && firstOctet <= 126) return 8;
    if (firstOctet >= 128 && firstOctet <= 191) return 16;
    if (firstOctet >= 192 && firstOctet <= 223) return 24;
    return 24;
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
*/