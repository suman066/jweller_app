import 'dart:ui';

import 'package:another_flushbar/flushbar_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:rb_jewellers/app/domain/core/constants.dart';
import 'package:rb_jewellers/app/presentation/widgets/app_button_widget.dart';
import 'package:rb_jewellers/app/presentation/widgets/common_result_empty_widget.dart';
import 'package:rb_jewellers/calculator/application/bloc/calculator_bloc.dart';
import 'package:rb_jewellers/investements/application/bloc/investment_bloc.dart';
import 'package:rb_jewellers/investements/domain/easy_gold_savings_plan.dart';
import 'package:rb_jewellers/investements/domain/future_gold_savings_plan.dart';
import 'package:rb_jewellers/investements/infrastructure/investment_repository.dart';
import 'package:rb_jewellers/investements/presentation/create_easy_gold_savings_plan_screen.dart';

import '../../app/presentation/widgets/common_server_error_widget.dart';
import 'create_future_gold_savings_plan_screen.dart';
import 'easy_gold_savings_plan_card.dart';
import 'future_gold_savings_plan_card.dart';

class InvestmentScreen extends StatelessWidget {
  const InvestmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => InvestmentBloc(InvestmentRepository())
        ..add(const InvestmentEvent.getMyInvestments()),
      child: DefaultTabController(
        length: 2, // Number of tabs
        child: Column(
          children: [
            Container(
              color: primaryColor,
              child: TabBar(
                labelColor: secondaryColor, // Color for the selected tab label
                unselectedLabelColor:
                    primaryAccentColor, // Color for the unselected tab label
                indicatorColor:
                    secondaryColor, // Color for the bottom line indicator
                labelStyle: largeTextBold,
                tabs: const [
                  Tab(text: 'Swarna Samriddhi'),
                  Tab(text: 'My Plans',),

                ],
              ),
            ),
            const Expanded(
              child: TabBarView(
                children: [
                  InvestmentPlansTab(),
                  MyInvestmentsTab(),

                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MyInvestmentsTab extends StatelessWidget {
  const MyInvestmentsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<InvestmentBloc, InvestmentState>(
        listener: (context, state) {
      state.responseFailureOrSuccessOption.fold(
        () {}, // const Center(child: ThreeDotLoader()),
        (either) {
          either.fold((failure) {
            FlushbarHelper.createError(
                message: failure.map(
              failureWithMessage: (value) => value.message,
              unexpected: (value) => 'Unexpected Error Contact Support',
              firestoreFailure: (value) => 'firestoreFailure',
              insufficientPermission: (value) => 'insufficientPermission',
              networkFailure: (value) => 'Network Failure',
            )).show(context);
          }, (unit) {
            FlushbarHelper.createSuccess(message: 'Action Success')
                .show(context);
          });
        },
      );
    }, builder: (context, state) {
      final calcBloc = BlocProvider.of<CalculatorBloc>(context);

      return RefreshIndicator(
        onRefresh: () async {
          context.read<InvestmentBloc>().add(
                const InvestmentEvent.getMyInvestments(),
              );
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              state.easyGoldSavingsPlanResponseFailureOrSuccessOption.fold(
                  () => Container(
                      margin: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                          color: primaryAccentColor.shade200,
                          borderRadius: BorderRadius.circular(12)),
                      height: screenHeight / 3.5,
                      child: const Center(child: CircularProgressIndicator())),
                  (either) {
                return either.fold(
                  (failure) => SizedBox(
                    height: screenHeight / 4,
                    width: screenWidth,
                    child: CommonServerErrorWidget(
                      'Failure',
                      () => context.read<InvestmentBloc>().add(
                            const InvestmentEvent.getMyInvestments(),
                          ),
                    ),
                  ),
                  (List<EasyGoldSavingsPlan> plan) {
                    return plan.isEmpty
                        ? SizedBox(
                            height: screenHeight / 3,
                            child: const CommonResultsEmptyWidget(
                              msg: 'No Easy Gold Savings Plan Created',
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: plan.length,
                            itemBuilder: (context, index) {
                              return EasyGoldSavingsPlanCard(
                                myInvestment: plan[index],
                              );
                            },
                          );
                  },
                );
              }),
              state.futureGoldSavingsPlanResponseFailureOrSuccessOption.fold(
                  () => Container(
                      margin: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                          color: primaryAccentColor.shade200,
                          borderRadius: BorderRadius.circular(12)),
                      height: screenHeight / 3.5,
                      child: const Center(child: CircularProgressIndicator())),
                  (either) {
                return either.fold(
                  (failure) => SizedBox(
                    height: screenHeight / 4,
                    width: screenWidth,
                    child: CommonServerErrorWidget(
                      'Failure',
                      () => context.read<InvestmentBloc>().add(
                            const InvestmentEvent.getMyInvestments(),
                          ),
                    ),
                  ),
                  (List<FutureGoldSavingsPlan> plan) {
                    return plan.isEmpty
                        ? SizedBox(
                            height: screenHeight / 3,
                            child: const CommonResultsEmptyWidget(
                              msg: 'No Gold Future Advance Plan Created',
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: plan.length,
                            itemBuilder: (context, index) {
                              return FutureGoldSavingsPlanCard(
                                myInvestment: plan[index],
                                calculatorBloc: calcBloc,
                              );
                            },
                          );
                  },
                );
              }),
            ],
          ),
        ),
      );
    });
  }
}

class InvestmentPlansTab extends StatelessWidget {
  const InvestmentPlansTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.all(16),
          // padding: const EdgeInsets.all(12),
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color:
                    Colors.black.withOpacity(0.2), // Shadow color with opacity
                offset: const Offset(0, 4), // Horizontal and vertical offset
                blurRadius: 10, // Softness of the shadow
                spreadRadius: 2, // Size of the shadow
              ),
            ],
          ),
          child: Stack(
            children: [
              Image.asset(
                'assets/images/Easy-gold-compressed.png',
                fit: BoxFit.contain,
                frameBuilder: (BuildContext context, Widget child, int? frame,
                    bool wasSynchronouslyLoaded) {
                  if (wasSynchronouslyLoaded || frame != null) {
                    return child; // Image is loaded
                  } else {
                    return const AspectRatio(
                      aspectRatio: 2 / 1,
                      child: Center(
                        child:
                            CircularProgressIndicator(), // Show loader while loading
                      ),
                    );
                  }
                },
                errorBuilder: (context, error, stackTrace) {
                  return const AspectRatio(
                    aspectRatio: 2 / 1,
                    child: Center(
                      child: Icon(Icons.error,
                          color:
                              Colors.red), // Show error icon if loading fails
                    ),
                  );
                },
              ),
              Positioned(
                right: 26,
                bottom: 16,
                child: AppButtonWidget(
                  onTap: () =>
                      Get.to(() => const CreateEasyGoldSavingsPlanScreen(
                            planName: 'Easy Gold Savings Plan',
                          )),
                  buttonText: 'Create Account',
                  color: primaryColor,
                  borderRadius: 0,
                  textStyle: largeTextDarkBold.copyWith(
                    color: secondaryColor,
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(
          margin: const EdgeInsets.all(16),
          // padding: const EdgeInsets.all(12),
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(0),
            boxShadow: [
              BoxShadow(
                color:
                    Colors.black.withOpacity(0.2), // Shadow color with opacity
                offset: const Offset(0, 4), // Horizontal and vertical offset
                blurRadius: 10, // Softness of the shadow
                spreadRadius: 2, // Size of the shadow
              ),
            ],
          ),
          child: Stack(
            children: [
              Image.asset(
                'assets/images/Gold-Future-Compressed.png',
                fit: BoxFit.contain,
                frameBuilder: (BuildContext context, Widget child, int? frame,
                    bool wasSynchronouslyLoaded) {
                  if (wasSynchronouslyLoaded || frame != null) {
                    return child; // Image is loaded
                  } else {
                    return const AspectRatio(
                      aspectRatio: 2 / 1,
                      child: Center(
                        child:
                            CircularProgressIndicator(), // Show loader while loading
                      ),
                    );
                  }
                },
                errorBuilder: (context, error, stackTrace) {
                  return const AspectRatio(
                    aspectRatio: 2 / 1,
                    child: Center(
                      child: Icon(Icons.error,
                          color:
                              Colors.red), // Show error icon if loading fails
                    ),
                  );
                },
              ),
              Positioned(
                right: 26,
                bottom: 16,
                child: AppButtonWidget(
                  onTap: () =>
                      Get.to(() => const CreateFutureGoldSavingsPlanScreen(
                            planName: 'Gold Future Advance Plan',
                          )),
                  buttonText: 'Create Account',
                  color: primaryColor,
                  borderRadius: 0,
                  textStyle: largeTextDarkBold.copyWith(
                    color: secondaryColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
