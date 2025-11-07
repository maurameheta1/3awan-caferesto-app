import 'package:flutter/foundation.dart';
import '../models/menu_model.dart';

class CartProvider extends ChangeNotifier {
  final Map<int, int> _items = {}; // id menu => qty
  List<Menu> _menus = [];

  Map<int, int> get items => _items;

  void setMenus(List<Menu> menus) {
    _menus = menus;
  }

  void addItem(Menu menu) {
    _items.update(menu.id, (qty) => qty + 1, ifAbsent: () => 1);
    notifyListeners();
  }

  void removeItem(Menu menu) {
    if (!_items.containsKey(menu.id)) return;
    if (_items[menu.id]! > 1) {
      _items[menu.id] = _items[menu.id]! - 1;
    } else {
      _items.remove(menu.id);
    }
    notifyListeners();
  }

  void setQuantity(Menu menu, int qty) {
    if (qty <= 0) {
      _items.remove(menu.id);
    } else {
      _items[menu.id] = qty;
    }
    notifyListeners();
  }

  int getQuantity(int id) => _items[id] ?? 0;

  Menu? getMenuById(int id) {
    try {
      return _menus.firstWhere((m) => m.id == id);
    } catch (_) {
      return null;
    }
  }

  double getTotalPrice() {
    double total = 0;
    for (var entry in _items.entries) {
      final menu = getMenuById(entry.key);
      if (menu != null) total += menu.price * entry.value;
    }
    return total;
  }

  int getTotalItems() {
    return _items.values.fold(0, (sum, q) => sum + q);
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
