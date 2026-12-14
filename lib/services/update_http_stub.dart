enum UpdateHttpErrorType { none, socket, timeout, other }

class UpdateHttpResponse {
  final int? statusCode;
  final String? body;
  final UpdateHttpErrorType errorType;

  const UpdateHttpResponse({
    this.statusCode,
    this.body,
    this.errorType = UpdateHttpErrorType.none,
  });
}

Future<UpdateHttpResponse> fetchUpdateUrl(
  Uri uri, {
  required Map<String, String> headers,
}) async {
  return const UpdateHttpResponse(errorType: UpdateHttpErrorType.other);
}
