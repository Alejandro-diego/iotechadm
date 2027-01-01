import 'package:shared_preferences/shared_preferences.dart';

/// Só o e-mail é lembrado. A sessão fica a cargo do Firebase, e a senha, do
/// gerenciador de senhas do navegador.
const _chaveEmail = 'email';

Future<String> lerEmailSalvo() async {
  final preferences = await SharedPreferences.getInstance();
  return preferences.getString(_chaveEmail) ?? '';
}

Future<void> salvarEmail(String email) async {
  final preferences = await SharedPreferences.getInstance();
  await preferences.setString(_chaveEmail, email);
}

/// Versões antigas gravavam a senha em texto puro no navegador.
Future<void> apagarSenhaAntiga() async {
  final preferences = await SharedPreferences.getInstance();
  await preferences.remove('password');
}
