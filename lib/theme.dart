import 'package:material_ui/material_ui.dart';

/// Paleta do app: Ciano tech (60/30/10). Para mudar as cores, altere somente aqui.
class AppCores {
  // 60% - azul-noite: fundo, barra e janelas.
  static const fundo = Color(0xFF0B1622);
  static const barra = Color(0xFF0F1E2E);
  static const superficie = Color(0xFF1C3349);
  static const texto = Color(0xFFE8F1F8);
  static const textoSuave = Color(0xFF9DB4C7);
  static const erro = Color(0xFFFF7B7B);

  // 30% - azul-aço: cartões e botões da grade.
  static const cartao = Color(0xFF16293C);
  static const borda = Color(0xFF27415A);
  static const noCartao = Color(0xFFE8F1F8);
  static const noCartaoSuave = Color(0xFF9DB4C7);
  static const perigoNoCartao = Color(0xFFFF7B7B);

  // Ciano: ícones da grade.
  static const icone = Color(0xFF22C7E0);

  // 10% - ciano: ações e destaques.
  static const primaria = Color(0xFF22C7E0);
  static const sobrePrimaria = Color(0xFF04222A);
}

class AppTheme {
  static ThemeData get escuro {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme:
          ColorScheme.fromSeed(
            seedColor: AppCores.fundo,
            brightness: Brightness.dark,
          ).copyWith(
            primary: AppCores.primaria,
            onPrimary: AppCores.sobrePrimaria,
            surface: AppCores.superficie,
            surfaceContainer: AppCores.superficie,
            surfaceContainerHigh: AppCores.superficie,
            onSurface: AppCores.texto,
            onSurfaceVariant: AppCores.textoSuave,
            error: AppCores.erro,
          ),
    );
    final textos = base.textTheme;

    return base.copyWith(
      scaffoldBackgroundColor: AppCores.fundo,
      canvasColor: AppCores.superficie,
      appBarTheme: const AppBarThemeData(
        backgroundColor: AppCores.barra,
        foregroundColor: AppCores.texto,
        surfaceTintColor: Colors.transparent,
        actionsIconTheme: IconThemeData(color: AppCores.primaria),
      ),
      cardTheme: CardThemeData(
        color: AppCores.cartao,
        elevation: 0,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: AppCores.borda),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      // As listas do app ficam sempre sobre a cor de cartão.
      listTileTheme: ListTileThemeData(
        titleTextStyle: textos.bodyLarge!.copyWith(
          fontSize: 16,
          color: AppCores.noCartao,
        ),
        subtitleTextStyle: textos.bodyMedium!.copyWith(
          fontSize: 14,
          color: AppCores.noCartaoSuave,
        ),
        leadingAndTrailingTextStyle: textos.labelMedium!.copyWith(
          fontSize: 12,
          color: AppCores.noCartao,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppCores.primaria,
          foregroundColor: AppCores.sobrePrimaria,
        ),
      ),
    );
  }

  /// Campo de busca que fica dentro da barra superior.
  static const estiloBusca = TextStyle(color: AppCores.texto);

  static InputDecoration decoracaoBusca(String dica) => InputDecoration(
    hintText: dica,
    hintStyle: const TextStyle(color: AppCores.textoSuave),
    suffixIcon: const Icon(Icons.search, color: AppCores.primaria),
    enabledBorder: const UnderlineInputBorder(
      borderSide: BorderSide(color: AppCores.textoSuave),
    ),
    focusedBorder: const UnderlineInputBorder(
      borderSide: BorderSide(width: 2, color: AppCores.primaria),
    ),
  );
}
