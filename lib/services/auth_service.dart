import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  //Kendi IP adresim ve portum
  static const String baseUrl = "http://localhost:3000";

  //Kayıt olma fonksiyonu
  Future<bool> register(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    return response.statusCode == 201;
  }

  //Giriş yapma fonksiyonu ve Token saklama
  Future<String?> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return data['token'];
    } else {
      // Backend'den gelen 'message'ı fırlatıyoruz
      // Eğer 'message' yoksa (api patladıysa) fallback olarak status code'u veriyoruz
      throw Exception(data['message'] ?? "Hata Kodu: ${response.statusCode}");
    }
  }

  // Hafızadaki Token'ı Sil (Çıkış Yap)
  Future<void> logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
  }
}
