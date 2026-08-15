import 'package:freezed_annotation/freezed_annotation.dart';

part 'question_event.freezed.dart';

@freezed
class FaqEvent with _$FaqEvent {
  const factory FaqEvent.started() = _Started;
}
