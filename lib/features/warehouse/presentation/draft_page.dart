import 'package:flutter/material.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/bojani_button.dart';

/// Pantalla para describir un elemento que todavía no se envía al servidor:
/// valida sus campos y lo devuelve a la pantalla que la abrió.
class DraftPage<T extends Object> extends StatefulWidget {
  const DraftPage({
    required this.title,
    required this.submitLabel,
    required this.children,
    required this.result,
    super.key,
  });

  final String title;
  final String submitLabel;
  final List<Widget> children;

  /// Se llama solo si todos los campos son válidos.
  final T Function() result;

  /// Abre [page]; devuelve `null` si se cierra sin aceptar.
  static Future<T?> open<T extends Object>(BuildContext context, Widget page) =>
      Navigator.of(context).push<T>(
        MaterialPageRoute(fullscreenDialog: true, builder: (_) => page),
      );

  @override
  State<DraftPage<T>> createState() => _DraftPageState<T>();
}

class _DraftPageState<T extends Object> extends State<DraftPage<T>> {
  final _formKey = GlobalKey<FormState>();

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      Navigator.of(context).pop(widget.result());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SafeArea(
        // Columna y no lista perezosa: todos los campos deben validarse.
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                ...widget.children,
                BojaniButton(label: widget.submitLabel, onPressed: _submit),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
