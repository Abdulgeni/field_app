import 'dart:convert';

import 'package:field_app/data/db/enums.dart';
import 'package:field_app/domain/form_definition.dart';

String displayValue(String json) {
  try {
    final Object? value = jsonDecode(json);
    if (value == null) return '(empty)';
    return value is String ? value : value.toString();
  } on FormatException {
    return json;
  }
}

String shortId(String id) => id.length <= 8 ? id : id.substring(0, 8);

String labelForKey(List<FormFieldSpec> specs, String key) {
  for (final FormFieldSpec spec in specs) {
    if (spec.key == key) return spec.label;
  }
  return key;
}

String describeParty({
  required String deviceId,
  required String userId,
  required String thisDeviceId,
}) {
  if (deviceId == thisDeviceId) return 'This device';
  return 'Device ${shortId(deviceId)}, user ${shortId(userId)}';
}

String outcomeText(ConflictOutcome outcome) {
  switch (outcome) {
    case ConflictOutcome.lostByServerTimestamp:
      return 'Replaced by a newer change';
    case ConflictOutcome.discardedByReviewer:
      return 'Discarded in review';
    case ConflictOutcome.lostToDelete:
      return 'Lost to a delete';
  }
}
