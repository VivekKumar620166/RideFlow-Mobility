import '../models/payout_entry_model.dart';

abstract class EarningsLocalDataSource {
  List<PayoutEntryModel> readEntries();
  void appendEntry(PayoutEntryModel model);
  double readWithdrawnInr();
  void addWithdrawnInr(double amountInr);
}

class InMemoryEarningsLocalDataSource implements EarningsLocalDataSource {
  final List<PayoutEntryModel> _entries = [];
  double _withdrawnInr = 0.0;

  @override
  List<PayoutEntryModel> readEntries() => List.unmodifiable(_entries);

  @override
  void appendEntry(PayoutEntryModel model) {
    _entries.insert(0, model);
  }

  @override
  double readWithdrawnInr() => _withdrawnInr;

  @override
  void addWithdrawnInr(double amountInr) {
    _withdrawnInr += amountInr;
  }
}
