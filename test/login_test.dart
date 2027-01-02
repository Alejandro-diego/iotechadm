import 'dart:async';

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
    expect(find.text('Informe o nome do atendente'), findsOneWidget);
  });

  testWidgets('lembra o nome do atendente', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await salvarAtendente('João');
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: LoginForm())),
    );
    await tester.pumpAndSettle();
    expect(find.text('João'), findsOneWidget);
  });

  testWidgets('entrar guarda o nome digitado, sem espaços sobrando', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: LoginForm())),
    );
    await tester.pumpAndSettle();
    final campos = find.byType(TextFormField);
    await tester.enterText(campos.at(0), ' Maria ');
    await tester.enterText(campos.at(1), 'teste@exemplo.com');
    await tester.enterText(campos.at(2), 'senha-de-teste');
    // O Firebase não existe no teste; só interessa o que foi guardado.
    final erros = <Object>[];
    runZonedGuarded(
      tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed!,
      (erro, _) => erros.add(erro),
    );
    await tester.pump();
    expect('${erros.single}', contains('no-app'));
    expect(await lerAtendente(), 'Maria');
  });
}
