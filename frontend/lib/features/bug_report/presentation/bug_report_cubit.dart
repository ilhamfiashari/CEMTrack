import '../../../imports.dart';
import '../../../core/utils/image_file_validator.dart';

/// State sederhana (bukan freezed) - cukup untuk satu aksi "kirim" tanpa
/// data yang perlu disimpan lintas sesi, sama seperti NotificationPrefsCubit/
/// UnitPrefsCubit.
class BugReportState {
  final bool isSubmitting;
  final bool isSuccess;
  final String? errorMessage;

  const BugReportState({
    this.isSubmitting = false,
    this.isSuccess = false,
    this.errorMessage,
  });
}

/// Mengirim form "Lapor Bug & Saran Fitur" (Pengaturan > Bantuan &
/// Informasi) ke POST /bug-reports. Screenshot bersifat opsional dan boleh
/// lebih besar/berformat lebih longgar (5MB, termasuk WEBP) daripada foto
/// profil/kendaraan - lihat ImageFileValidator.allowedExtensionsWithWebp.
class BugReportCubit extends Cubit<BugReportState> {
  BugReportCubit() : super(const BugReportState());

  Future<void> submit({
    required String type,
    required String category,
    required String page,
    required String title,
    required String description,
    required bool allowContact,
    XFile? screenshot,
  }) async {
    emit(const BugReportState(isSubmitting: true));

    try {
      final body = <String, dynamic>{
        'type': type,
        'category': category,
        'page': page,
        'title': title.trim(),
        'description': description.trim(),
        'allow_contact': allowContact,
      };

      if (screenshot != null) {
        body['screenshot'] = await ImageFileValidator.toMultipartFile(
          screenshot,
          maxSizeInBytes: 5 * 1024 * 1024,
          allowedExtensions: ImageFileValidator.allowedExtensionsWithWebp,
        );
      }

      await sl<DioClient>().postMultipartForm(
        endpoint: '/bug-reports',
        body: body,
      );

      emit(const BugReportState(isSuccess: true));
    } catch (e) {
      emit(BugReportState(errorMessage: e.toString()));
    }
  }
}
