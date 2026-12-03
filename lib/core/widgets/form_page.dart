import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/config/app_environment.dart';
import 'package:sga_bojanini/core/config/app_environment_provider.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/utils/submission_notifier.dart';
import 'package:sga_bojanini/core/widgets/alert_banner.dart';
import 'package:sga_bojanini/core/widgets/api_error_message.dart';
import 'package:sga_bojanini/core/widgets/bojani_button.dart';
import 'package:sga_bojanini/core/widgets/error_state.dart';
import 'package:sga_bojanini/core/widgets/offline_banner.dart';
import 'package:sga_bojanini/core/widgets/skeleton.dart';
import 'package:sga_bojanini/core/widgets/status_chip.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Pantalla de un formulario que necesita datos antes de mostrarse: espera,
/// ofrece reintentar y, una vez construido, se queda con el último valor de
/// cada fuente para que una recarga no borre lo escrito.
class FormPage extends StatelessWidget {
  const FormPage({
    required this.title,
    required this.builder,
    super.key,
    this.sources = const [],
    this.onRetry = _noRetry,
  });

  final String title;

  /// Datos que deben haber llegado antes de llamar a [builder].
  final List<AsyncValue<Object?>> sources;
  final WidgetBuilder builder;
  final VoidCallback onRetry;

  static void _noRetry() {}

  @override
  Widget build(BuildContext context) {
    final ready = sources.every((source) => source.hasValue);
    final error = sources.map((source) => source.error).nonNulls.firstOrNull;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Column(
          children: [
            const OfflineBanner(),
            Expanded(
              child: ready
                  ? Builder(builder: builder)
                  : error != null
                  ? ErrorState(error: error, onRetry: onRetry)
                  : const SkeletonList(),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cuerpo de un formulario que guarda en el servidor: valida todos los
/// campos, explica el error de la escritura y bloquea el botón mientras se
/// envía o sin conexión.
class WriteForm extends ConsumerStatefulWidget {
  const WriteForm({
    required this.children,
    required this.submission,
    required this.submitLabel,
    required this.timeoutWarning,
    required this.onSubmit,
    super.key,
  });

  /// Campos, que se separan entre sí.
  final List<Widget> children;
  final SubmissionState submission;
  final String submitLabel;
  final String timeoutWarning;

  /// Se llama solo si todos los campos son válidos.
  final Future<void> Function() onSubmit;

  @override
  ConsumerState<WriteForm> createState() => _WriteFormState();
}

class _WriteFormState extends ConsumerState<WriteForm> {
  final _formKey = GlobalKey<FormState>();

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() ?? false) await widget.onSubmit();
  }

  @override
  Widget build(BuildContext context) {
    final canWrite = ref.watch(canWriteProvider);
    final isProd = ref.watch(appEnvironmentProvider).env == AppEnv.prod;
    final error = widget.submission.error;

    // Columna y no lista perezosa: todos los campos deben validarse.
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            ...widget.children,
            if (error != null)
              AlertBanner(
                message: ApiErrorMessage.ofWrite(
                  AppLocalizations.of(context),
                  error,
                  isProd: isProd,
                  timeoutWarning: widget.timeoutWarning,
                ),
                kind: StatusKind.error,
                icon: Icons.error_outline,
              ),
            BojaniButton(
              label: widget.submitLabel,
              isLoading: widget.submission.isSubmitting,
              onPressed: canWrite ? _submit : null,
            ),
          ],
        ),
      ),
    );
  }
}
