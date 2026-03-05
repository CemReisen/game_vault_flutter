import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/game_model.dart';

class GameService {
  static const String baseUrl = "http://localhost:3000";

  Future<List<Game>> getMyGames() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('jwt_token');

    final response = await http.get(
      Uri.parse("$baseUrl/games"),
      headers: {
        "Content-Type": "application/json",
        // İŞTE O KRİTİK SATIR: Anahtarı burada gösteriyoruz
        "Authorization": "Bearer $token",
      },
    );

    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      // JSON listesini, daha önce yazdığımız Game modeline çeviriyoruz
      return body.map((dynamic item) => Game.fromJson(item)).toList();
    } else {
      throw Exception("Oyunlar yüklenemedi, belki de token süresi doldu?");
    }
  }
}
