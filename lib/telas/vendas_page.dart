import 'package:iotechadm/theme.dart';
import 'package:material_ui/material_ui.dart';

/// Tela provisória, até o funcionamento das vendas ser definido.
class VendasPage extends StatelessWidget {
  const VendasPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Vendas')),
      body: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            Icon(Icons.point_of_sale, size: 64, color: AppCores.icone),
            Text('Em breve', style: TextStyle(fontSize: 20)),
          ],
        ),
      ),
    );
  }
}
