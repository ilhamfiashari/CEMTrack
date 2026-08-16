import '../../../../../imports.dart';

part 'about_event.freezed.dart';

@freezed
class AboutEvent with _$AboutEvent {
  const factory AboutEvent.initial() = _Initial;
  const factory AboutEvent.updateData(
      {required String appName,
      required String version,
      required String description}) = _UpdateData;
}
