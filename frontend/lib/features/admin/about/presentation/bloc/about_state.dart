import '../../../../../imports.dart';
import '../../data/models/about_model.dart';

part 'about_state.freezed.dart';

@freezed
abstract class AboutState with _$AboutState {
  const factory AboutState({
    @Default(false) bool isLoading,
    @Default(false) bool isUpdateSuccess,
    AboutData? data,
    String? errorMessage,
  }) = _AboutState;

  static AboutState initial() => const AboutState();
}
