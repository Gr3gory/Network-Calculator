import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers.dart';

void showError({
  required WidgetRef ref,
  required BuildContext context,
  required String message,
}) {
  // Reset state via Riverpod
  ref.read(resultProvider.notifier).state = "";

  // Show dialog via service
  ref.read(dialogServiceProvider).showError(
    context: context,
    message: message,
  );
}