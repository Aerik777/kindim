import 'dart:convert';

import 'package:drift/drift.dart';

import 'enums.dart';

/// Stores the health conditions list as a JSON array of names, e.g. ["diabetes"].
class ConditionsConverter extends TypeConverter<List<HealthCondition>, String> {
  const ConditionsConverter();

  @override
  List<HealthCondition> fromSql(String fromDb) => (jsonDecode(fromDb) as List)
      .map((name) => HealthCondition.values.byName(name as String))
      .toList();

  @override
  String toSql(List<HealthCondition> value) =>
      jsonEncode(value.map((c) => c.name).toList());
}
