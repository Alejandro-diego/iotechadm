




import 'package:iotechadm/theme.dart';
import 'package:material_ui/material_ui.dart';

class AlreadyHaveAnAccountCheck extends StatelessWidget {
  final bool login;
  final Function? press;
  const AlreadyHaveAnAccountCheck({
    super.key,
    this.login = true,
    required this.press,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Text(
          login ? "Não tem uma conta ? " : "Já tem uma conta ? ",
          style: const TextStyle(color: AppCores.primaria),
        ),
        GestureDetector(
          onTap: press as void Function()?,
          child: Text(
            login ? "Sign Up" : "Sign In",
            style: const TextStyle(
              color: AppCores.primaria,
              fontWeight: FontWeight.bold,
            ),
          ),
        )
      ],
    );
  }
}
