import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorage {
  SecureStorage._();

  static final SecureStorage instance = SecureStorage._();

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  static const String userKey = 'user_data';

  // Save complete result object from login response
  Future<void> saveUserData(Map<String, dynamic> data) async {
    await _storage.write(key: userKey, value: jsonEncode(data));
  }

  // Get complete saved farmer data
  Future<Map<String, dynamic>?> getUserData() async {
    final data = await _storage.read(key: userKey);

    if (data == null || data.isEmpty) {
      return null;
    }

    final decoded = jsonDecode(data);

    if (decoded is Map) {
      return Map<String, dynamic>.from(decoded);
    }

    return null;
  }

  // Common method to get individual user value
  Future<String> _getUserValue(String key) async {
    final userData = await getUserData();
    return userData?[key]?.toString() ?? '';
  }

  // Get farmer ID
  Future<String> getFarmerId() async {
    return _getUserValue('fld_farmer_id');
  }

  // Get farmer name
  Future<String> getFarmerName() async {
    return _getUserValue('fld_farmer_name');
  }

  // Get farmer mobile number
  Future<String> getFarmerMobileNo() async {
    return _getUserValue('fld_mobile_no');
  }

  // Get farmer address
  Future<String> getFarmerAddress() async {
    return _getUserValue('fld_address');
  }

  // Get taluka ID
  Future<String> getTalukaId() async {
    return _getUserValue('fld_taluka_id');
  }

  // Get district ID
  Future<String> getDistrictId() async {
    return _getUserValue('fld_dist_id');
  }

  // Get state ID
  Future<String> getStateId() async {
    return _getUserValue('fld_state_id');
  }

  // Get taluka name
  Future<String> getTalukaName() async {
    return _getUserValue('taluka_name');
  }

  // Get district name
  Future<String> getDistrictName() async {
    return _getUserValue('dist_name');
  }

  // Get state name
  Future<String> getStateName() async {
    return _getUserValue('state_name');
  }

  // Update existing farmer data without removing other fields
  Future<void> updateUserData(Map<String, dynamic> newData) async {
    final existingData = await getUserData() ?? {};

    final updatedData = {...existingData, ...newData};

    await saveUserData(updatedData);
  }

  // Check login status
  Future<bool> isLoggedIn() async {
    final farmerId = await getFarmerId();

    return farmerId.isNotEmpty && farmerId != '0';
  }

  // Logout: remove stored user data
  Future<void> clearUserData() async {
    await _storage.delete(key: userKey);
  }
}
