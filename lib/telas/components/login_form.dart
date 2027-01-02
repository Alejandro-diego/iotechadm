import 'package:firebase_auth/firebase_auth.dart';
import 'package:iotechadm/constants.dart';
import 'package:iotechadm/credenciais.dart';

import 'package:material_ui/material_ui.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final atendente = TextEditingController();
  final email = TextEditingController();
  final senha = TextEditingController();
  final valid = GlobalKey<FormState>();

  @override
  void initState() {
    _lembrarDados();
    super.initState();
  }

  @override
  void dispose() {
    atendente.dispose();
    email.dispose();
    senha.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: valid,
      child: AutofillGroup(
        child: Column(
          children: [
            TextFormField(
              keyboardType: TextInputType.name,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              controller: atendente,
              decoration: const InputDecoration(
                labelText: "Nome do atendente",
                prefixIcon: Padding(
                  padding: EdgeInsets.all(defaultPadding),
                  child: Icon(Icons.badge),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Informe o nome do atendente';
                }
                return null;
              },
            ),
            const SizedBox(height: defaultPadding),
            TextFormField(
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              controller: email,
              autofillHints: const [AutofillHints.username],
              decoration: const InputDecoration(
                labelText: "E-mail",
                prefixIcon: Padding(
                  padding: EdgeInsets.all(defaultPadding),
                  child: Icon(Icons.person),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Ingresar e-mail';
                }
                return null;
              },
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: defaultPadding),
              child: TextFormField(
                controller: senha,
                textInputAction: TextInputAction.done,
                obscureText: true,
                autofillHints: const [AutofillHints.password],
                onFieldSubmitted: (_) => _entrar(),
                decoration: const InputDecoration(
                  labelText: "Senha",
                  prefixIcon: Padding(
                    padding: EdgeInsets.all(defaultPadding),
                    child: Icon(Icons.lock),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ingresar Senha';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(height: defaultPadding),
            Hero(
              tag: "login_btn",
              child: ElevatedButton(
                onPressed: _entrar,
                child: Text("Login".toUpperCase()),
              ),
            ),
            const SizedBox(height: defaultPadding),
          ],
        ),
      ),
    );
  }

  Future<void> _lembrarDados() async {
    final emailSalvo = await lerEmailSalvo();
    final nomeSalvo = await lerAtendente();
    if (!mounted) return;
    if (email.text.isEmpty) email.text = emailSalvo;
    if (atendente.text.isEmpty) atendente.text = nomeSalvo;
  }

  void _entrar() {
    if (!valid.currentState!.validate()) return;
    salvarEmail(email.text.trim()).ignore();
    salvarAtendente(atendente.text.trim()).ignore();
    sigIN();
  }

  Future sigIN() async {
    late String error = "erro";
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.text.trim(),
        password: senha.text.trim(),
      );
    } on FirebaseAuthException catch (e) {
      debugPrint(e.code);
      if (e.code == 'user-not-found') {
        error = "E-mail não registrado";
      } else if (e.code == 'wrong-password') {
        error = "Senha invalida";
      } else if (e.code == 'invalid-credential') {
        error = "E-mail ou senha incorretos";
      } else if (e.code == 'too-many-requests') {
        error = "Sua conta foi bloqueda temporariaramente";
      }
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.black,
          content: Text(error, style: const TextStyle(color: Colors.white)),
        ),
      );
    }
  }
}
