import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'utils/services/dialog_service.dart';

final resultProvider = StateProvider<String>((ref) => "");

final dialogServiceProvider = Provider<DialogService>((ref) {
  return DialogService();
});