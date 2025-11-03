import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/device_model.dart';

class DeviceViewModel extends ChangeNotifier {
  List<DeviceModel> _devices = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<DeviceModel> get devices => _devices;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  static const String apiUrl = 'https://api.restful-api.dev/objects';

  final Map<String, String> _headers = {
    'Content-Type': 'application/json; charset=UTF-8',
  };

  Future<void> fetchDevices() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        _devices = jsonData.map((json) => DeviceModel.fromJson(json)).toList();
        _errorMessage = null;
      } else {
        _errorMessage =
        'Failed to load devices. Status code: ${response.statusCode}';
        _devices = [];
      }
    } catch (e) {
      _errorMessage = 'Error fetching devices: $e';
      _devices = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshDevices() async {
    await fetchDevices();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> addDevice(String name, Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final body = json.encode({
        'name': name,
        'data': data,
      });

      final response = await http.post(
        Uri.parse(apiUrl),
        headers: _headers,
        body: body,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final newDevice = DeviceModel.fromJson(json.decode(response.body));
        _devices.add(newDevice);
        _errorMessage = null;
        return true;
      } else {
        _errorMessage =
        'Failed to add device. Status code: ${response.statusCode}';
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error adding device: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateDevice(
      String id, String name, Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final body = json.encode({
        'name': name,
        'data': data,
      });

      final response = await http.put(
        Uri.parse('$apiUrl/$id'),
        headers: _headers,
        body: body,
      );

      if (response.statusCode == 200) {
        final updatedDevice = DeviceModel.fromJson(json.decode(response.body));

        final index = _devices.indexWhere((device) => device.id == id);
        if (index != -1) {
          _devices[index] = updatedDevice;
        }
        _errorMessage = null;
        return true;
      } else {
        _errorMessage =
        'Failed to update device. Status code: ${response.statusCode}';
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error updating device: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteDevice(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.delete(Uri.parse('$apiUrl/$id'));

      if (response.statusCode == 200) {
        _devices.removeWhere((device) => device.id == id);
        _errorMessage = null;
        return true;
      } else {
        _errorMessage =
        'Failed to delete device. Status code: ${response.statusCode}';
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error deleting device: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}