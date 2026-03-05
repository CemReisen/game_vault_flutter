import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class RegisterPage extends StatefulWidget {
  @override
  _RegisterPageState createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // 1. Kontrolcüler ve Servis Tanımlama
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final AuthService _authService = AuthService();
  bool _isLoading = false;
  bool _isPasswordVisible = false;

  //Kayıt İşlemi Fonksiyonu
  void _handleRegister() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    //1. Ön Kontroller (İnternete gitmeden önce)
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Hacı alanları boş bırakma!")));
      return;
    }

    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Hacı geçerli bir email adresi gir!")),
      );
      return;
    }

    if (password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Hacı şifren en az 6 karakter olmalı!")),
      );
      return;
    }

    //2.Her şey tamamsa yükleme durumuna geç ve backend'e istek at
    setState(() {
      _isLoading = true;
    });

    try {
      //3. Backend'e istek atarken oluşabilecek hataları yakalamak için try-catch bloğu kullanıyoruz. Örneğin, internet bağlantısı yoksa veya sunucuya erişilemiyorsa
      bool success = await _authService.register(email, password);

      if (success) {
        // Kayıt başarılıysa kullanıcıyı bilgilendir ve Login'e geri at
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Kayıt Başarılı! Şimdi giriş yapabilirsin."),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context); // Geldiği sayfaya (Login) geri gönderir
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Kayıt başarısız! Bu email zaten kullanılıyor olabilir.",
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      //4.Ağ hatası veya beklenmeyen bir durum oluşursa kullanıcıyı bilgilendir
      print("Bağlantı hatası: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Sunucuya ulaşılamadı. IP veya Portu kontrol et!"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      //5.İstek tamamlandığında (başarılı veya başarısız) yükleme durumunu kapat
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF121212), // Monster Laptop Siyahı
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.greenAccent),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              children: [
                Icon(Icons.person_add, size: 80, color: Colors.greenAccent),
                SizedBox(height: 20),
                Text(
                  "YENİ ÜYELİK",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 40),

                // Email Girişi
                TextField(
                  controller: _emailController,
                  style: TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: "Email Adresin",
                    labelStyle: TextStyle(color: Colors.grey),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.grey),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.greenAccent),
                    ),
                  ),
                ),
                SizedBox(height: 20),

                // Şifre Girişi
                TextField(
                  controller: _passwordController,
                  obscureText: !_isPasswordVisible,
                  style: TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: "Şifren",
                    labelStyle: TextStyle(color: Colors.grey),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.grey),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.greenAccent),
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isPasswordVisible
                            ? Icons.visibility
                            : Icons.visibility_off,
                        color: Colors.grey,
                      ),
                      onPressed: () => setState(
                        () => _isPasswordVisible = !_isPasswordVisible,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 30),

                // Kayıt Butonu
                _isLoading
                    ? CircularProgressIndicator(color: Colors.greenAccent)
                    : ElevatedButton(
                        onPressed: _handleRegister,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.greenAccent,
                          foregroundColor: Colors.black,
                          minimumSize: Size(double.infinity, 50),
                        ),
                        child: Text(
                          "KASAYA KAYDOL",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
