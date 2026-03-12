import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/delivery_address.dart';

const _kKey = 'saved_delivery_address';

class SavedAddressNotifier extends AsyncNotifier<DeliveryAddress?> {
  @override
  Future<DeliveryAddress?> build() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kKey);
    if (raw == null) return null;
    try {
      return DeliveryAddress.fromJson(
          jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> save(DeliveryAddress address) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kKey, jsonEncode(address.toJson()));
    state = AsyncData(address);
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kKey);
    state = const AsyncData(null);
  }
}

final savedAddressProvider =
    AsyncNotifierProvider<SavedAddressNotifier, DeliveryAddress?>(
  SavedAddressNotifier.new,
);
