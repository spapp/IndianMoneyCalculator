/// An input an engine can't use. [field] is the input's key.
class InvalidInput implements Exception {
  const InvalidInput(this.field, this.message);

  final String field;
  final String message;

  @override
  String toString() => 'InvalidInput($field: $message)';
}
