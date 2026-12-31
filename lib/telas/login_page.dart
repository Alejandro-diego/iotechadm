import 'package:iotechadm/constants.dart';
import 'package:iotechadm/telas/components/login_form.dart';

import 'package:material_ui/material_ui.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Image.asset(
                  'assets/logo.png',
                  semanticLabel: 'IoTech.dev Soluções Tecnológicas',
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Text(
                  "Sign In",
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 450, child: LoginForm()),
              const SizedBox(height: defaultPadding / 2),
            ],
          ),
        ),
      ),
    );
  }
}
