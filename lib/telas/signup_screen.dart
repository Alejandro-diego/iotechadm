import 'package:iotechadm/constants.dart';

import 'package:iotechadm/telas/components/signup_form.dart';
import 'package:iotechadm/theme.dart';
import 'package:material_ui/material_ui.dart';

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: AppCores.fundo,
        child: Center(
          child: Column(
               
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(width: 450, child: SignUpForm()),
                  SizedBox(height: defaultPadding / 2),
                 
             
            ],
          ),
        ),
      ),
    );
  }
}
