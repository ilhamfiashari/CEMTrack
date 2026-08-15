class BaseResponse<T> {
  final StatusResponse status;
  final T? result; // Ubah menjadi nullable

  BaseResponse({required this.status, this.result});

  factory BaseResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) {
    return BaseResponse(
      status: StatusResponse.fromJson(json['status']),
      // Tambahkan pengecekan null sebelum memanggil fromJsonT
      result: json['result'] != null ? fromJsonT(json['result']) : null,
    );
  }
}

class StatusResponse {
  final String responseCode;
  final String responseDesc;

  StatusResponse({required this.responseCode, required this.responseDesc});

  factory StatusResponse.fromJson(Map<String, dynamic> json) {
    return StatusResponse(
      responseCode: json['responseCode'] ?? '',
      responseDesc: json['responseDesc'] ?? '',
    );
  }
}
