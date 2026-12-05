import 'package:freezed_annotation/freezed_annotation.dart';

part 'receiver_option.freezed.dart';
part 'receiver_option.g.dart';

/// Usuario que puede quedar asignado para firmar la recepción.
@freezed
abstract class ReceiverOption with _$ReceiverOption {
  const factory ReceiverOption({required int id, required String name}) =
      _ReceiverOption;

  factory ReceiverOption.fromJson(Map<String, dynamic> json) =>
      _$ReceiverOptionFromJson(json);
}
