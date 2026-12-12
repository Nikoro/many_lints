const driftWidgets = r'''
class Variable<T> {
  const Variable(this.value);
  final T value;
}

abstract class DatabaseConnectionUser {
  Object customSelect(String query, {List<Object> variables = const []});
  Future<int> customUpdate(String query, {List<Object> variables = const []});
  Future<int> customInsert(String query, {List<Object> variables = const []});
  Future<void> customStatement(String statement, [List<Object?>? args]);
}
''';
