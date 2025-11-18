class InvalidArgumentException implements Exception {
  final dynamic message;
  static const String _template = "Given invalid argument";
  InvalidArgumentException([this.message]);

  @override
  String toString() {
    Object? message = this.message;
    return (message == null)
        ? _template
        : "$_template: $message";
  }
}

class InvalidArgumentError extends InvalidArgumentException {
  InvalidArgumentError([super.message]);
}

class IllegalStateException implements Exception {
  final dynamic message;
  static const String _template = "Entered illegal state";
  IllegalStateException([this.message]);

  @override
  String toString() {
    Object? message = this.message;
    return (message == null)
        ? _template
        : "$_template: $message";
  }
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

class Task<R, T> {
  final R Function(T) _callback;
  final T _data;

  Task(this._data, this._callback);
  R fire(T data) {
    return _callback(_data);
  }
}