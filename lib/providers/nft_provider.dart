import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class NFTProvider with ChangeNotifier {
  List<dynamic> _myNfts = [];
  List<dynamic> _allNfts = [];
  bool _isLoading = false;

  List<dynamic> get myNfts => _myNfts;
  List<dynamic> get allNfts => _allNfts;
  bool get isLoading => _isLoading;

  Future<void> fetchMyNfts(String token) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/nft/my-nfts'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      final data = json.decode(response.body);
      if (response.statusCode == 200 && data['success']) {
        _myNfts = data['data']['nfts'];
      }
    } catch (e) {
      print('Fetch NFTs error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAllNfts(String token, {String? status}) async {
    _isLoading = true;
    notifyListeners();

    try {
      String url = '${ApiConfig.baseUrl}/nft/all';
      if (status != null) url += '?status=$status';
      
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      final data = json.decode(response.body);
      if (response.statusCode == 200 && data['success']) {
        _allNfts = data['data']['nfts'];
      }
    } catch (e) {
      print('Fetch all NFTs error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> verifyNFT(String tokenId) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/nft/verify'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'tokenId': tokenId}),
      );

      return json.decode(response.body);
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> redeemNFT(String tokenId, String token) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/nft/redeem'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({'tokenId': tokenId}),
      );

      return json.decode(response.body);
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> mintNFT(Map<String, dynamic> nftData, String token) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/nft/mint'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(nftData),
      );

      return json.decode(response.body);
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> linkTag(String tokenId, String nfcUid, String token) async {
    try {
      final response = await http.patch(
        Uri.parse('${ApiConfig.baseUrl}/nft/link-tag'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({'tokenId': tokenId, 'nfcUid': nfcUid}),
      );

      return json.decode(response.body);
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> fetchStats(String token) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/admin/stats'),
        headers: {'Authorization': 'Bearer $token'},
      );
      return json.decode(response.body);
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }
}
