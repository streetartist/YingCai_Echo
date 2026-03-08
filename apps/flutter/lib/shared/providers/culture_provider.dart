import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_service.dart';

/// Provider for class culture
final cultureProvider = FutureProvider.autoDispose<Map<String, dynamic>?>((ref) {
  return ref.read(apiServiceProvider).getCulture();
});
