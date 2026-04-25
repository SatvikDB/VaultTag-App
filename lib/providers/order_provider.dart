import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class OrderProvider with ChangeNotifier {
  List<dynamic> _myOrders = [];
  List<dynamic> _allOrders = [];
  bool _isLoading = false;

  List<dynamic> get myOrders => _myOrders;
  List<dynamic> get allOrders => _allOrders;
  bool get isLoading => _isLoading;

  Future<void> fetchMyOrders(String token) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/orders/my'),
        headers: {'Authorization': 'Bearer $token'},
      );

      final data = json.decode(response.body);
      if (response.statusCode == 200 && data['success']) {
        _myOrders = data['data']['orders'];
      }
    } catch (e) {
      print('Fetch my orders error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAllOrders(String token) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/orders/all'),
        headers: {'Authorization': 'Bearer $token'},
      );

      final data = json.decode(response.body);
      if (response.statusCode == 200 && data['success']) {
        _allOrders = data['data']['orders'];
      }
    } catch (e) {
      print('Fetch all orders error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> createOrder(Map<String, dynamic> orderData, String token) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/orders'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(orderData),
      );

      return json.decode(response.body);
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> updateOrderStatus(String orderId, String status, String token) async {
    try {
      final endpoint = status == 'accepted' ? 'accept' : 'reject';
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/orders/$orderId/$endpoint'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({'adminNote': 'Processed via Mobile App'}),
      );

      return json.decode(response.body);
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> transferOrder(String orderId, String token) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/orders/$orderId/transfer'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      return json.decode(response.body);
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }
}
