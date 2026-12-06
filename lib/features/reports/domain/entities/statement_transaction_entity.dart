/// Money moving in the rider's account: cash collected from a customer, or handed over in a settlement.
class const StatementTransactionEntity({
  required final double amount,
  /// In local time.
  required final DateTime? date,
  /// The order it was collected for.
  required final String? orderNumber,
  required final String? note
});
