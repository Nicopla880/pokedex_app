/// Transport-agnostic HTTP client used by the data sources.
///
/// Implementations are responsible for translating transport errors into
/// `AppException` subtypes, so callers never see Dio (or any other HTTP
/// package) exceptions.
abstract interface class ApiClient {
  /// Performs a GET and returns the decoded JSON object.
  ///
  /// Throws an `AppException` on any failure.
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  });
}
