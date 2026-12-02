/// Why an order couldn't be delivered, e.g. the customer didn't answer. The backend sends them translated.
class const NotDeliveredReasonEntity({
  required final int id,
  required final String name,
  /// Whether the rider has to explain it in a note, e.g. for "other".
  required final bool isNoteRequired
});
