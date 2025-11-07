import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/menu_model.dart';

class ApiService {
  Future<List<Menu>> fetchMenus() async {
    final url = Uri.parse("${ApiConfig.baseUrl}/menus");
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((e) => Menu.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load menus");
    }
  }
}
