import 'package:firebase_auth/firebase_auth.dart';
import 'package:iotechadm/credenciais.dart';
import 'package:iotechadm/models/data_client_provider.dart';
import 'package:iotechadm/models/data_produto_provider.dart';
import 'package:iotechadm/models/data_servicos_provider.dart';
import 'package:iotechadm/models/total.dart';
import 'package:iotechadm/telas/home_page.dart';
import 'package:iotechadm/telas/login_page.dart';
import 'package:iotechadm/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await apagarSenhaAntiga();
  } catch (e) {
    debugPrint('Não foi possível apagar a senha antiga: $e');
  }
  await Firebase.initializeApp(
    options: const FirebaseOptions(
        apiKey: "AIzaSyDqf3U28O24RuC9MD624cOtKHBM7NigBck",
        authDomain: "iotechdevbr.firebaseapp.com",
        projectId: "iotechdevbr",
        storageBucket: "iotechdevbr.firebasestorage.app",
        messagingSenderId: "986203960142",
        appId: "1:986203960142:web:0ba782693ef5807e3aa41f",
        measurementId: "G-P7PLG9CR3L"),
  );
  // await Firebase.initializeApp();
  runApp(MultiProvider(providers: [
     ChangeNotifierProvider(create: (_) => DataClienteProvider()),
        ChangeNotifierProvider(create: (_) => DataServicosProvider()),
        ChangeNotifierProvider(create: (_) => DataProdutoProvider()),
        ChangeNotifierProvider(create: (_) => TotalPrice()),


  ] ,child: const MyApp(),));
  
    
    
    
    
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'IotechADM',
      theme: AppTheme.escuro,
      home: const MainPage(),
    );
  }
}

class MainPage extends StatelessWidget {
  const MainPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator.adaptive(),
            );
          } else if (snapshot.hasError) {
            const Center(
              child: Text('Error'),
            );
          } else if (snapshot.hasData) {
            return const HomePage();
          }
          return const LoginScreen();
        },
      ),
    );
  }
}