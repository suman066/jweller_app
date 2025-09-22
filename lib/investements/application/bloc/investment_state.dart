part of 'investment_bloc.dart';

@freezed
class InvestmentState with _$InvestmentState {
  const factory InvestmentState({
    required bool isLoading,
    required bool showErrorMessages,
    required EasyGoldSavingsPlan easyGoldSavingsPlan,
    required FutureGoldSavingsPlan futureGoldSavingsPlan,
    required Option<Either<AppFailures, Unit>> responseFailureOrSuccessOption,
    required Option<Either<AppFailures, List<EasyGoldSavingsPlan>>>
        easyGoldSavingsPlanResponseFailureOrSuccessOption,
    required Option<Either<AppFailures, List<FutureGoldSavingsPlan>>>
        futureGoldSavingsPlanResponseFailureOrSuccessOption,
  }) = _InvestmentState;

  factory InvestmentState.initial() => InvestmentState(
        isLoading: false,
        showErrorMessages: false,
        easyGoldSavingsPlan: EasyGoldSavingsPlan.empty(),
        futureGoldSavingsPlan: FutureGoldSavingsPlan.empty(),
        easyGoldSavingsPlanResponseFailureOrSuccessOption: none(),
        futureGoldSavingsPlanResponseFailureOrSuccessOption: none(),
        responseFailureOrSuccessOption: none(),
      );
}
