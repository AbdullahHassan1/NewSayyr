extension IterableExtension<T> on Iterable<T> {
  /// Returns the first element that satisfies the given predicate [test].
  /// If no element satisfies [test], returns null.
  T? get firstOrNull => isEmpty ? null : first;
  
  /// Returns the first element that satisfies the given predicate [test].
  /// If no element satisfies [test], returns null.
  T? firstWhereOrNull(bool Function(T element) test) {
    for (var element in this) {
      if (test(element)) return element;
    }
    return null;
  }
}
