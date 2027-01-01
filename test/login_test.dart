import 'package:flutter_test/flutter_test.dart';
import 'package:iotechadm/credenciais.dart';
import 'package:iotechadm/telas/components/login_form.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('apaga a senha antiga e mantém o e-mail', () async {
    SharedPreferences.setMockInitialValues({
      'email': 'teste@exemplo.com',
      'password': 'senha-de-teste',
    });
    await apagarSenhaAntiga();
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.containsKey('password'), isFalse);
    expect(await lerEmailSalvo(), 'teste@exemplo.com');
  });

  testWidgets('lembra o e-mail, nunca a senha, e exige os dois campos', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'email': 'teste@exemplo.com',
      'password': 'senha-de-teste',
    });
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: LoginForm())),
    );
    await tester.pumpAndSettle();
    expect(find.text('teste@exemplo.com'), findsOneWidget);
    expect(find.text('senha-de-teste'), findsNothing);

    await tester.tap(find.text('LOGIN'));
    await tester.pump();
    expect(find.text('Ingresar Senha'), findsOneWidget);
  });
}
