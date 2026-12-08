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
      body: Container(
        color: const Color.fromARGB(255, 17, 37, 68),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.all(40.0),
                child: Text("Sign In", style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold),),
              ),
              SizedBox(width: 450, child: LoginForm()),
              SizedBox(height: defaultPadding / 2),
            ],
          ),
        ),
      ),
    );
  }
}
