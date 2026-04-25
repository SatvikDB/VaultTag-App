import 'package:flutter/material.dart';

class CartProvider with ChangeNotifier {
  final List<dynamic> _items = [];

  List<dynamic> get items => _items;

  void addItem(dynamic nft) {
    if (!_items.any((item) => item['tokenId'] == nft['tokenId'])) {
      _items.add(nft);
      notifyListeners();
    }
  }

  void removeItem(String tokenId) {
    _items.removeWhere((item) => item['tokenId'].toString() == tokenId);
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  double get total => _items.fold(0, (sum, item) => sum + (item['price'] ?? 0).toDouble());

  int get count => _items.length;
}
