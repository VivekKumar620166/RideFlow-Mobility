import '../repositories/earnings_repository.dart';

class WithdrawEarningsUseCase {
  final EarningsRepository _repository;

  const WithdrawEarningsUseCase(this._repository);

  Future<double> call(double availableAmountInr) {
    if (availableAmountInr <= 0) return Future.value(0.0);
    return _repository.withdrawAllAvailable(availableAmountInr);
  }
}
