class Game {
  // 1. Alanlar (Properties)
  final int id;
  final String name;
  final String genre;
  final int userId;

  // 2. Yapıcı Metot (Constructor)
  Game({
    required this.id,
    required this.name,
    required this.genre,
    required this.userId,
  });

  // 3. Fabrika Metodu (Factory Method) - JSON'dan Dart'a Dönüşüm
  factory Game.fromJson(Map<String, dynamic> json) {
    return Game(
      id: json['id'],
      name: json['name'],
      genre: json['genre'],
      userId: json['userId'],
    );
  }
}
