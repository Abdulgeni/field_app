import 'package:field_app/core/ids/id_generator.dart';

final class SequentialIdGenerator implements IdGenerator {
  SequentialIdGenerator({this.prefix = 'id'});
  final String prefix;
  int _next = 1;
  @override
  String newId() => '$prefix-${_next++}';
}

final class ScriptedIdGenerator implements IdGenerator {
  ScriptedIdGenerator(List<String> ids) : _ids = List<String>.of(ids);
  final List<String> _ids;
  int _next = 0;
  @override
  String newId() {
    if (_next >= _ids.length) {
      throw StateError('ScriptedIdGenerator ran out of ids');
    }
    return _ids[_next++];
  }
}
