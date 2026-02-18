class DataSourceException implements Exception {
  final String message;
  final Object? cause;

  const DataSourceException(this.message, {this.cause});

  @override
  String toString() => 'DataSourceException(message: $message, cause: $cause)';
}
