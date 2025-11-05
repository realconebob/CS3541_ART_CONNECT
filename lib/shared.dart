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

class InvalidArgumentError extends InvalidArgumentException {
  InvalidArgumentError([super.message]);
}

T? castOrNull<T>(dynamic val) => (val is T) ? val : null;
T castOrExcept<T>(dynamic val, [String? msg]) {
  T? tmp = castOrNull<T>(val);
  if (tmp == null) throw InvalidArgumentException(msg);
  return tmp;
}

bool checkNulls(List<dynamic> toTest) {
  for (dynamic cur in toTest) {
    if (cur == null) return false;
  }
  return true;
}
