import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'update_http_stub.dart';

Future<UpdateHttpResponse> fetchUpdateUrl(
  Uri uri, {
  required Map<String, String> headers,
}) async {
  HttpClient? client;
  try {
    client = HttpClient();
    client.connectionTimeout = const Duration(seconds: 10);

    final request =
        await client.getUrl(uri).timeout(const Duration(seconds: 10));
    headers.forEach(request.headers.set);

    final response =
        await request.close().timeout(const Duration(seconds: 10));
    final body = await response
        .transform(utf8.decoder)
        .join()
        .timeout(const Duration(seconds: 10));

    return UpdateHttpResponse(
      statusCode: response.statusCode,
      body: body,
    );
  } on SocketException {
    return const UpdateHttpResponse(errorType: UpdateHttpErrorType.socket);
  } on TimeoutException {
    return const UpdateHttpResponse(errorType: UpdateHttpErrorType.timeout);
  } catch (_) {
    return const UpdateHttpResponse(errorType: UpdateHttpErrorType.other);
  } finally {
    client?.close(force: true);
  }
}
