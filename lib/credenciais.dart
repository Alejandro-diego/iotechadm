import 'package:shared_preferences/shared_preferences.dart';

/// Só o e-mail e o nome do atendente são lembrados. A sessão fica a cargo do Firebase, e a senha, do
/// gerenciador de senhas do navegador.
const _chaveEmail = 'email';
const _chaveAtendente = 'nome';

/// Usado quando quem está logado ainda não informou o nome.
const kSemAtendente = 'Sem Nome';

Future<String> lerEmailSalvo() async {
  final preferences = await SharedPreferences.getInstance();
  return preferences.getString(_chaveEmail) ?? '';
}

Future<void> salvarEmail(String email) async {
  final preferences = await SharedPreferences.getInstance();
  await preferences.setString(_chaveEmail, email);
}

/// Vazio se o atendente ainda não informou o nome.
Future<String> lerAtendente() async {
  final preferences = await SharedPreferences.getInstance();
  return preferences.getString(_chaveAtendente) ?? '';
}

Future<void> salvarAtendente(String nome) async {
  final preferences = await SharedPreferences.getInstance();
  await preferences.setString(_chaveAtendente, nome);
}

/// Versões antigas gravavam a senha em texto puro no navegador.
Future<void> apagarSenhaAntiga() async {
  final preferences = await SharedPreferences.getInstance();
  await preferences.remove('password');
}
