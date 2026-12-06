// The backend's `/account` response isn't confirmed yet, so its fields are read by the likely names
// (ASP.NET's camelCase of the DTO), and every one is optional.

/// The first of the [keys] that [json] has a value for.
dynamic firstOf(dynamic json, List<String> keys){
  for(final String key in keys)
    if(json[key] case final Object value)
      return value;
  return null;
}

/// The backend's decimals, which may come as strings, null when missing.
double? jsonToNullableDouble(dynamic value) => switch(value){
  final num number => number.toDouble(),
  final String text => double.tryParse(text),
  _ => null
};

/// The backend's UTC times in local time. ASP.NET may drop the "Z", they're UTC anyway.
DateTime? jsonToLocalDate(dynamic value){
  if(value is! String)
    return null;
  final DateTime? date = DateTime.tryParse(value);
  if(date == null)
    return null;
  return (date.isUtc
    ? date
    : DateTime.utc(date.year, date.month, date.day, date.hour, date.minute, date.second, date.millisecond)
  ).toLocal();
}

String? jsonToNonEmptyString(dynamic value){
  final String? text = value?.toString().trim();
  return text == null || text.isEmpty ? null : text;
}

/// The rows of a list field, empty when it's missing.
List<T> jsonToList<T>(dynamic value, T Function(dynamic json) fromJson)
=> value is List ? value.map<T>(fromJson).toList() : <T>[];
