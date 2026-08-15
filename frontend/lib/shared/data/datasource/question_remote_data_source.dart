import 'package:smart_emission_tracker/imports.dart';

abstract class QuestionRemoteDataSource {
  Future<dynamic> getQuestionData();
  Future<dynamic> changeOrder({required List<int> ids});
  Future<dynamic> addQuestion({
    required String title,
    required String description,
  });
  Future<dynamic> editQuestion({
    required int id,
    required String title,
    required String description,
  });
  Future<dynamic> deleteQuestion({required int id});
}

class QuestionRemoteDataSourceImpl implements QuestionRemoteDataSource {
  final DioClient _dioClient;

  QuestionRemoteDataSourceImpl(this._dioClient);

  @override
  Future<dynamic> getQuestionData() async {
    final response = await _dioClient.get(endpoint: '/question');
    return response;
  }

  @override
  Future<dynamic> changeOrder({required List<int> ids}) async {
    final response = await _dioClient.post(
        endpoint: '/admin/question/edit-position', body: {'positions': ids});
    return response;
  }

  @override
  Future<dynamic> addQuestion(
      {required String title, required String description}) async {
    final response = await _dioClient.post(endpoint: '/admin/question', body: {
      'title': title,
      'description': description,
    });
    return response;
  }

  @override
  Future<dynamic> editQuestion({
    required int id,
    required String title,
    required String description,
  }) async {
    final response = await _dioClient.post(
      endpoint: '/question',
      body: {
        'id': id,
        'title': title,
        'description': description,
      },
    );
    return response;
  }

  @override
  Future<dynamic> deleteQuestion({required int id}) async {
    // id dikirim baik lewat query param maupun body: request DELETE
    // dengan body tidak selalu diteruskan secara konsisten oleh semua
    // layer HTTP client/server, sementara query param untuk DELETE
    // selalu didukung dan tetap terbaca oleh Laravel lewat $request->id.
    final response = await _dioClient.delete(
      endpoint: '/question',
      queryParameters: {'id': id},
      body: {'id': id},
    );
    return response;
  }
}
