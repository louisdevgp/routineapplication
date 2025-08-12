import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:Gp_Routing/consts/env.const.dart';
// import 'package:Gp_Routing/screens/dashboard.screen.dart'; // si tu utilises pushNamed, pas besoin

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _storage = const FlutterSecureStorage();

  String _username = '';
  String _password = '';
  bool _isLoading = false;
  bool _obscure = true;

  Future<void> _updateUserFcm(
      {required int userId, required String? token}) async {
    final prefs = await SharedPreferences.getInstance();
    final fcmToken = prefs.getString('fcmUserToken');

    if (userId == 0 || fcmToken == null || fcmToken.isEmpty) {
      debugPrint('FCM: userId ou fcmToken manquant');
      return;
    }

    try {
      final res = await http
          .put(
            Uri.parse('$baseLocalUrl/updateFcmUserToken'),
            headers: {
              'Content-Type': 'application/json',
              if (token != null) 'Authorization': 'Bearer $token',
            },
            body: jsonEncode({'userId': userId, 'fcmToken': fcmToken}),
          )
          .timeout(const Duration(seconds: 10));

      if (res.statusCode == 200) {
        debugPrint('FCM token mis à jour');
      } else {
        debugPrint('FCM update échoué (${res.statusCode}) : ${res.body}');
      }
    } catch (e) {
      debugPrint('FCM update error: $e');
    }
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _isLoading = true);
    FocusScope.of(context).unfocus();

    try {
      final res = await http
          .post(
            Uri.parse('$baseLocalUrl/login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(
                {'username': _username.trim(), 'password': _password}),
          )
          .timeout(const Duration(seconds: 30));

      setState(() => _isLoading = false);

      if (res.statusCode == 200) {
        print("LA REPONSE EST :");
        print(res);
        final data = jsonDecode(res.body);

        // structure supposée: { user: { id, agent_user_id, username_user, token } }
        final user = data['user'] ?? {};
        final String token = (user['token'] ?? '') as String;
        final int userId = (user['id'] ?? 0) as int;
        final int agentId = (user['agent_user_id'] ?? 0) as int;

        if (token.isEmpty) {
          _snack('Réponse invalide: token manquant');
          return;
        }

        // ✅ Sécurisé
        await _storage.write(key: 'token', value: token);

        // Non sensible OK dans SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(
            'username', (user['username_user'] ?? '') as String);
        await prefs.setInt('agentId', agentId);
        await prefs.setInt('userAgentId', userId);

        // Mettre à jour FCM après login (avec Bearer)
        await _updateUserFcm(userId: userId, token: token);

        _snack('Connexion réussie');
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/dashboard');
      } else if (res.statusCode == 401) {
        _snack("Nom d'utilisateur ou mot de passe incorrect");
      } else {
        _snack('Erreur serveur (${res.statusCode})');
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _snack('Vérifie ta connexion internet');
    }
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Connexion'),
        // color via thème (on ajustera la palette Green‑Pay)
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      decoration: const InputDecoration(
                        labelText: "Nom d'utilisateur",
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Veuillez entrer votre nom d’utilisateur'
                          : null,
                      onSaved: (v) => _username = v!.trim(),
                      enabled: !_isLoading,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      decoration: InputDecoration(
                        labelText: 'Mot de passe',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          onPressed: () => setState(() => _obscure = !_obscure),
                          icon: Icon(_obscure
                              ? Icons.visibility
                              : Icons.visibility_off),
                        ),
                      ),
                      obscureText: _obscure,
                      validator: (v) => (v == null || v.isEmpty)
                          ? 'Veuillez entrer votre mot de passe'
                          : null,
                      onSaved: (v) => _password = v!,
                      onFieldSubmitted: (_) => _login(),
                      enabled: !_isLoading,
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _isLoading ? null : _login,
                        child: _isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2))
                            : const Text('Connexion'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _isLoading
                          ? null
                          : () => Navigator.pushNamed(context, '/reset'),
                      child: const Text('Mot de passe oublié ?'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
