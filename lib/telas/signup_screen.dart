import 'package:iotechadm/constants.dart';

import 'package:iotechadm/telas/components/signup_form.dart';
import 'package:material_ui/material_ui.dart';

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: const Color.fromARGB(255, 17, 37, 68),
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
