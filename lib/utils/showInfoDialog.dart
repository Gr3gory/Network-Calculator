import 'package:flutter/material.dart';

enum DialogType { page1, page2, page3, page4 }

class InfoDialog {
  static void show(BuildContext context, DialogType type) {
    final (title, msg) = switch (type) {
      DialogType.page1  => ('IP Type',  'This functionality gives some information about a given IPv4 Address such as:\nClass\nPrivate/Public Status\n'),
      DialogType.page2 => ('IP Relationship', 'This functionality tells you if two IP Address given a subnet are part of the same network'),
      DialogType.page3 => ('FLSM Subnetting',  'This functionality given a classfull ip and a number of subnets returns the network configuration of every created subnet using a Fixed Lenght Subnet Mask'),
      DialogType.page4 => ('VLSM Subnetting',  'This functionality given a classfull ip, a number of subnets to calculate and their relative needed host returns the network configuration of every created subnet using a Variable Lenght Subnet Mask'),
    };

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(msg),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }
}