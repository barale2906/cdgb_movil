import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/my_signature.dart';
import 'package:sga_bojanini/core/signing/signoff.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/alert_banner.dart';
import 'package:sga_bojanini/core/widgets/bojani_text_field.dart';
import 'package:sga_bojanini/core/widgets/signature_pad.dart';
import 'package:sga_bojanini/core/widgets/status_chip.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

enum _DeliveredMode { registered, onScreen }

enum _ReceiverMode { pin, external }

/// Datos de una persona que firma en pantalla (nombre, documento, firma).
class _SignerFields {
  final name = TextEditingController();
  final document = TextEditingController();
  final pad = SignaturePadController();
  bool padError = false;

  void dispose() {
    name.dispose();
    document.dispose();
    pad.dispose();
  }

  Future<ExternalSigner?> read() async {
    padError = pad.isEmpty;
    if (pad.isEmpty) return null;
    final png = await pad.toDataUrl();
    if (png == null) return null;
    return ExternalSigner(
      name: name.text.trim(),
      document: document.text.trim(),
      signature: png,
    );
  }
}

/// Estado del formulario de firmas: quién entrega (firma registrada o en
/// pantalla) y quién recibe (PIN de 3 dígitos o persona externa con firma).
/// Lo crea la pantalla (como un `TextEditingController`) y lo libera.
class SignoffController extends ChangeNotifier {
  final formKey = GlobalKey<FormState>();
  final _pin = TextEditingController();
  final _delivered = _SignerFields();
  final _received = _SignerFields();
  _DeliveredMode? _deliveredMode;
  _ReceiverMode _receiverMode = _ReceiverMode.pin;
  bool _isDeferred = false;

  /// Quien recibe firmará después, desde su usuario.
  bool get isDeferred => _isDeferred;

  _DeliveredMode _effectiveDelivered({required bool hasRegisteredSignature}) =>
      // Sin firma registrada que usar solo queda firmar en pantalla, aunque
      // antes se hubiera elegido la registrada.
      (hasRegisteredSignature
      ? _deliveredMode ?? _DeliveredMode.registered
      : _DeliveredMode.onScreen);

  /// Valida y arma la confirmación; `null` si falta algo (el formulario
  /// muestra qué). Con [deliveryStored] la entrega ya está firmada.
  Future<ConfirmRequest?> collect({
    required bool hasRegisteredSignature,
    bool deliveryStored = false,
  }) async {
    final deliveredMode = _effectiveDelivered(
      hasRegisteredSignature: hasRegisteredSignature,
    );
    final needsPad =
        !deliveryStored && deliveredMode == _DeliveredMode.onScreen;
    final valid = formKey.currentState?.validate() ?? false;

    ExternalSigner? delivered;
    if (needsPad) {
      delivered = await _delivered.read();
    }
    Receiver? receiver;
    if (_receiverMode == _ReceiverMode.pin) {
      receiver = PinReceiver(_pin.text.trim());
    } else {
      final signer = await _received.read();
      if (signer != null) receiver = ExternalReceiver(signer);
    }
    notifyListeners();
    final deliveredOk = !needsPad || delivered != null;
    if (!valid || !deliveredOk || receiver == null) return null;
    return ConfirmRequest(receivedBy: receiver, deliveredBy: delivered);
  }

  /// Solo la entrega, para dejar la recepción pendiente. `deliveredBy` nulo
  /// significa usar la firma registrada (o la que ya tiene el comprobante).
  Future<({ExternalSigner? deliveredBy})?> collectDelivery({
    required bool hasRegisteredSignature,
    bool deliveryStored = false,
  }) async {
    final needsPad =
        !deliveryStored &&
        _effectiveDelivered(hasRegisteredSignature: hasRegisteredSignature) ==
            _DeliveredMode.onScreen;
    final valid = formKey.currentState?.validate() ?? false;
    final delivered = needsPad ? await _delivered.read() : null;
    notifyListeners();
    if (!valid || (needsPad && delivered == null)) return null;
    return (deliveredBy: delivered);
  }

  void _setDeferred({required bool value}) {
    _isDeferred = value;
    notifyListeners();
  }

  void _setDelivered(_DeliveredMode mode) {
    _deliveredMode = mode;
    notifyListeners();
  }

  void _setReceiver(_ReceiverMode mode) {
    _receiverMode = mode;
    notifyListeners();
  }

  @override
  void dispose() {
    _pin.dispose();
    _delivered.dispose();
    _received.dispose();
    super.dispose();
  }
}

/// Formulario de quién entrega y quién recibe. [pinError] es el error del
/// servidor sobre el PIN (p. ej. PIN incorrecto).
class SignoffForm extends ConsumerWidget {
  const SignoffForm({
    required this.controller,
    super.key,
    this.pinError,
    this.deliveredSignerName,
    this.deferred,
    this.allowRegisteredSignature = true,
  });

  final SignoffController controller;

  /// En falso, quien entrega es otra persona (p. ej. un técnico externo) y
  /// firma en pantalla. Pasar lo mismo a `collect`.
  final bool allowRegisteredSignature;
  final String? pinError;

  /// Quien ya firmó la entrega; no se vuelve a pedir.
  final String? deliveredSignerName;

  /// Si se indica, permite dejar la recepción para después y muestra este
  /// contenido (la elección de quién recibe).
  final Widget? deferred;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signature = ref.watch(mySignatureProvider);
    final hasSignature = allowRegisteredSignature && signature.value != null;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final l10n = AppLocalizations.of(context);
        final textTheme = Theme.of(context).textTheme;
        final deliveredMode = controller._effectiveDelivered(
          hasRegisteredSignature: hasSignature,
        );
        return Form(
          key: controller.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.confirmDelivered, style: textTheme.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              if (deliveredSignerName case final signer?)
                AlertBanner(
                  message: l10n.confirmDeliveryAlreadySigned(signer),
                  kind: StatusKind.success,
                  icon: Icons.check_circle_outline,
                )
              else ...[
                SegmentedButton<_DeliveredMode>(
                  segments: [
                    ButtonSegment(
                      value: _DeliveredMode.registered,
                      label: Text(l10n.confirmUseMySignature),
                      enabled: hasSignature,
                    ),
                    ButtonSegment(
                      value: _DeliveredMode.onScreen,
                      label: Text(l10n.signHere),
                    ),
                  ],
                  selected: {deliveredMode},
                  onSelectionChanged: (s) => controller._setDelivered(s.first),
                ),
                if (allowRegisteredSignature &&
                    !hasSignature &&
                    !signature.isLoading) ...[
                  const SizedBox(height: AppSpacing.sm),
                  AlertBanner(
                    message: l10n.confirmNoSignature,
                    kind: StatusKind.info,
                    actionLabel: l10n.confirmRegisterSignature,
                    onAction: () =>
                        unawaited(context.push('/profile/signature')),
                  ),
                ],
                if (deliveredMode == _DeliveredMode.onScreen) ...[
                  const SizedBox(height: AppSpacing.md),
                  _SignerForm(fields: controller._delivered),
                ],
              ],
              const SizedBox(height: AppSpacing.lg),
              Text(l10n.confirmReceived, style: textTheme.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              if (deferred != null)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.confirmSignLater),
                  subtitle: Text(l10n.confirmSignLaterHelp),
                  value: controller.isDeferred,
                  onChanged: (value) => controller._setDeferred(value: value),
                ),
              if (deferred != null && controller.isDeferred)
                deferred!
              else ...[
                SegmentedButton<_ReceiverMode>(
                  segments: [
                    ButtonSegment(
                      value: _ReceiverMode.pin,
                      label: Text(l10n.confirmModePin),
                    ),
                    ButtonSegment(
                      value: _ReceiverMode.external,
                      label: Text(l10n.confirmModeExternal),
                    ),
                  ],
                  selected: {controller._receiverMode},
                  onSelectionChanged: (s) => controller._setReceiver(s.first),
                ),
                const SizedBox(height: AppSpacing.md),
                if (controller._receiverMode == _ReceiverMode.pin)
                  BojaniTextField(
                    label: l10n.fieldPin,
                    controller: controller._pin,
                    isPassword: true,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(3),
                    ],
                    errorText: pinError,
                    validator: (v) =>
                        (v ?? '').length == 3 ? null : l10n.validationPin,
                  )
                else
                  _SignerForm(fields: controller._received),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _SignerForm extends StatelessWidget {
  const _SignerForm({required this.fields});

  final _SignerFields fields;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String? required(String? v) =>
        (v ?? '').trim().isEmpty ? l10n.validationRequired : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BojaniTextField(
          label: l10n.fieldSignerName,
          controller: fields.name,
          textInputAction: TextInputAction.next,
          validator: required,
        ),
        const SizedBox(height: AppSpacing.md),
        BojaniTextField(
          label: l10n.fieldSignerDocument,
          controller: fields.document,
          validator: required,
        ),
        const SizedBox(height: AppSpacing.md),
        SignaturePad(
          controller: fields.pad,
          errorText: fields.padError ? l10n.signatureRequired : null,
        ),
      ],
    );
  }
}

/// Firma propia de quien recibe desde su usuario: la registrada o una en
/// pantalla. Lo crea la pantalla y lo libera.
class OwnSignatureController extends ChangeNotifier {
  final formKey = GlobalKey<FormState>();
  final _fields = _SignerFields();
  bool? _useRegistered;

  bool _registered({required bool hasRegisteredSignature}) =>
      hasRegisteredSignature && (_useRegistered ?? true);

  /// Nombre sugerido para la firma en pantalla.
  void suggestName(String name) {
    if (_fields.name.text.isEmpty) _fields.name.text = name;
  }

  /// `null` si falta algo; `signer` nulo significa la firma registrada.
  Future<({ExternalSigner? signer})?> collect({
    required bool hasRegisteredSignature,
  }) async {
    if (_registered(hasRegisteredSignature: hasRegisteredSignature)) {
      return (signer: null);
    }
    final valid = formKey.currentState?.validate() ?? false;
    final signer = await _fields.read();
    notifyListeners();
    return !valid || signer == null ? null : (signer: signer);
  }

  void _setRegistered({required bool value}) {
    _useRegistered = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }
}

class OwnSignatureForm extends ConsumerWidget {
  const OwnSignatureForm({required this.controller, super.key});

  final OwnSignatureController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasSignature = ref.watch(mySignatureProvider).value != null;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final l10n = AppLocalizations.of(context);
        final registered = controller._registered(
          hasRegisteredSignature: hasSignature,
        );
        return Form(
          key: controller.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.receptionYourSignature,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(
                    value: true,
                    label: Text(l10n.confirmUseMySignature),
                    enabled: hasSignature,
                  ),
                  ButtonSegment(value: false, label: Text(l10n.signHere)),
                ],
                selected: {registered},
                onSelectionChanged: (s) =>
                    controller._setRegistered(value: s.first),
              ),
              if (!registered) ...[
                const SizedBox(height: AppSpacing.md),
                _SignerForm(fields: controller._fields),
              ],
            ],
          ),
        );
      },
    );
  }
}
