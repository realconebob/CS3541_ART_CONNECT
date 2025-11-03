class InvalidArgumentException implements Exception {
  final dynamic message;
  InvalidArgumentException([this.message]);

  @override
  String toString() {
    Object? message = this.message;
    return (message == null)
        ? "Given invalid argument"
        : "Given invalid argument: $message";
  }
}

T? castOrNull<T>(dynamic val) => (val is T) ? val : null;
T castOrExcept<T>(dynamic val, [String? msg]) {
  T? tmp = castOrNull<T>(val);
  if (tmp == null) throw InvalidArgumentException(msg);
  return tmp;
}
