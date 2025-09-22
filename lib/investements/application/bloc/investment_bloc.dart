import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:rb_jewellers/app/domain/core/app_failures.dart';
import 'package:rb_jewellers/app/domain/core/constants.dart';
import 'package:rb_jewellers/app/presentation/widgets/app_button_widget.dart';
import 'package:rb_jewellers/app/presentation/widgets/app_dialogs.dart';
import 'package:rb_jewellers/authentication/domain/user.dart';
import 'package:rb_jewellers/investements/domain/easy_gold_savings_plan.dart';
import 'package:rb_jewellers/investements/domain/pay_offline.dart';
import 'package:rb_jewellers/investements/domain/transaction_history.dart';

import '../../domain/future_gold_savings_plan.dart';
import '../../domain/gold_booking_history.dart';
import '../../domain/i_investment_repository.dart';
import '../../domain/payment_button.dart';

part 'investment_bloc.freezed.dart';

part 'investment_event.dart';

part 'investment_state.dart';

// class InvestmentBloc extends Bloc<InvestmentEvent, InvestmentState> {
//   final IInvestmentRepository investmentRepository;
//   InvestmentBloc(this.investmentRepository) : super(InvestmentState.initial()) {
//     on<_GetMyInvestments>((event, emit) async {
//       emit(
//         state.copyWith(
//           isLoading: true,
//           responseFailureOrSuccessOption: none(),
//           futureGoldSavingsPlanResponseFailureOrSuccessOption: none(),
//           easyGoldSavingsPlanResponseFailureOrSuccessOption: none(),
//         ),
//       );
//
//       Either<AppFailures, List<EasyGoldSavingsPlan>>
//           failureOrSuccessEasyGoldSavingsPlan;
//       Either<AppFailures, List<FutureGoldSavingsPlan>>
//           failureOrSuccessFutureGoldSavingsPlan;
//       failureOrSuccessFutureGoldSavingsPlan =
//           await investmentRepository.getFutureGoldSavingsPlans();
//       failureOrSuccessEasyGoldSavingsPlan =
//           await investmentRepository.getEasyGoldSavingsPlans();
//
//       failureOrSuccessEasyGoldSavingsPlan.fold(
//         (l) {},
//         (r) {
//           List<EasyGoldSavingsPlan> planList = r;
//
//           for (var plan in planList) {
//             if ((plan.status == 'Active') &&
//                 DateTime.now().isAfter(
//                     plan.nextInstallmentDate!.add(const Duration(days: 5)))) {
//               add(_PayInstallmentOfEasyGoldSavingsPlan(plan));
//             }
//           }
//         },
//       );
//
//       failureOrSuccessFutureGoldSavingsPlan.fold(
//         (l) {},
//         (r) {
//           List<FutureGoldSavingsPlan> planList = r;
//
//           for (var plan in planList) {
//             if ((plan.status == 'Active') &&
//                 DateTime.now().isAfter(
//                   plan.endDate,
//                 )) {
//               add(_PayInstallmentOfFutureGoldSavingsPlan(plan, '0'));
//             }
//           }
//         },
//       );
//
//       emit(
//         state.copyWith(
//           isLoading: false,
//           futureGoldSavingsPlanResponseFailureOrSuccessOption:
//               optionOf(failureOrSuccessFutureGoldSavingsPlan),
//           easyGoldSavingsPlanResponseFailureOrSuccessOption:
//               optionOf(failureOrSuccessEasyGoldSavingsPlan),
//         ),
//       );
//     });
//
//     on<_EasyGoldSavingsPlan>((event, emit) {
//       emit(
//         state.copyWith(easyGoldSavingsPlan: event.plan),
//       );
//     });
//
//     on<_CreateEasyGoldSavingsPlan>((event, emit) async {
//       emit(
//         state.copyWith(
//           showErrorMessages: true,
//           isLoading: true,
//           responseFailureOrSuccessOption: none(),
//         ),
//       );
//       // Print all values of the EasyGoldSavingsPlan for debugging
//       final plan = state.easyGoldSavingsPlan.copyWith(
//         balanceAmount: state.easyGoldSavingsPlan.amount -
//             (state.easyGoldSavingsPlan.amount / 12),
//         startDate: DateTime.now(),
//         endDate: DateTime(
//             DateTime.now().year, DateTime.now().month + 11, DateTime.now().day),
//         createdAt: DateTime.now(),
//         nextInstallmentDate: DateTime(
//             DateTime.now().year, DateTime.now().month + 1, DateTime.now().day),
//         status: 'Active',
//       );
//
//       if (!plan.isValid()) {
//         AppDialogs.closeDialog();
//         return;
//       }
//
//       PaymentStatus? paymentStatus;
//       var options;
//       String paymentMode = '';
//
//       // Show Bottom Sheet for Payment Method Selection
//       await showPaymentSelectionBottomSheet(
//         onPayOnline: () async {
//           paymentMode = 'Online';
//           var options = {
//             'key': PaymentHandler.keyId,
//             'amount': (plan.amount / 12 * 100).toInt(),
//             'name': 'RB Jewellers Customer App.',
//             'description': 'Create Easy Gold Savings Plan',
//             'retry': {'enabled': true, 'max_count': 1},
//             'send_sms_hash': true,
//             'prefill': {
//               'contact': AppUser.phoneNumber.getOrCrash(),
//               'email': AppUser.uniqueId.getOrCrash()
//             },
//             'external': {
//               'wallets': ['paytm']
//             }
//           };
//
//           /// **Start Payment and Await the Result**
//           await PaymentHandler.startPayment(options);
//         },
//         onPayOnStore: () async {
//           // Fetch the latest planId
//           final CollectionReference easyGoldSavingsPlan =
//               FirebaseFirestore.instance.collection('easy_gold_savings_plan');
//
//           final querySnapshot = await easyGoldSavingsPlan
//               .orderBy('planId', descending: true)
//               .limit(1)
//               .get();
//
//           // Determine the next sequential planId
//           String newPlanId;
//           if (querySnapshot.docs.isNotEmpty) {
//             final latestPlanId = querySnapshot.docs.first['planId'] as String;
//             final latestNumber = int.parse(latestPlanId.split('-').last);
//             final nextNumber = latestNumber + 1;
//             newPlanId = 'INVRBEGSP-${nextNumber.toString().padLeft(4, '0')}';
//           } else {
//             // Start from 'INVRBEGSP-0001' if no existing plans are found
//             newPlanId = 'INVRBEGSP-0001';
//           }
//           paymentMode = 'Offline';
//           add(
//             InvestmentEvent.payOnStore(PayOffline(
//               id: '',
//               planName: 'Easy Gold Savings Plan',
//               amount: (plan.amount / 12).toDouble(),
//               planId: newPlanId,
//               userId: AppUser.uniqueId.getOrCrash(),
//               createdAt: DateTime.now().toIso8601String(),
//               status: false,
//             )),
//           );
//           // FocusScope.of(context).unfocus();
//
//           String planName = plan.name.toString();
//           String planNameResult = planName
//               .replaceAll("Value(Right(", "")
//               .replaceAll("))", "");
//           String planContactNumber = plan.contactNumber.toString();
//           String planContactNumberResult = planContactNumber
//               .replaceAll("Value(Right(", "")
//               .replaceAll("))", "");
//
//           final notificationData = {
//             'read': false,
//             'time_stamp': FieldValue.serverTimestamp(),
//             'title': 'New Easy Gold Savings Plan has been created',
//             'description': 'New Easy Gold Savings Plan has been created. Plan ID- ${newPlanId}, Customer Name: ${planNameResult}, Customer Phone Number: ${planContactNumberResult},',
//           };
//
//           await FirebaseFirestore.instance
//               .collection('admin_notification')
//               .add(notificationData); // or .doc(pushKey).set(notificationData)
//
//           toastMessage('Please visit the store to make the payment.');
//         },
//       );
//
//       // if(paymentMode != '') {
//         if (paymentMode == 'Online') {
//           paymentStatus = await PaymentHandler.completer?.future;
//
//           if (paymentStatus?.success ?? false) {
//             AppDialogs.setLoadingDialog();
//
//
//             /// **Update Transaction History on Success**
//             final EasyGoldSavingsPlan updatedPlan =
//             plan.copyWith(transactionHistory: [
//               TransactionHistory(
//                 transactionDate: DateTime.now(),
//                 amount: plan.amount / 12,
//                 balanceAmount: plan.balanceAmount,
//                 totalAmount: plan.amount,
//                 installmentPaying: 1,
//                 transactionId: paymentStatus!.paymentId!,
//                 paymentMethod: paymentStatus.paymentMethod ?? 'Unknown',
//                 transactionType: paymentStatus.transactionType ?? 'Unknown',
//                 status: 'Success',
//                 description: 'Create Easy Gold Savings Plan',
//                 userId: AppUser.uniqueId.getOrCrash(),
//                 planId: plan.id,
//               )
//             ]);
//
//             Either<AppFailures, Unit> failureOrSuccess;
//             failureOrSuccess =
//             await investmentRepository.createEasyGoldSavingsPlan(updatedPlan);
//
//             String planName = plan.name.toString();
//             String planNameResult = planName
//                 .replaceAll("Value(Right(", "")
//                 .replaceAll("))", "");
//             String planContactNumber = plan.contactNumber.toString();
//             String planContactNumberResult = planContactNumber
//                 .replaceAll("Value(Right(", "")
//                 .replaceAll("))", "");
//
//             final notificationData1 = {
//               'read': false,
//               'time_stamp': FieldValue.serverTimestamp(),
//               'title': 'Online Payment made for Rs.${(plan.amount / 12 * 100).toInt()}',
//               'description': 'Online Payment made for Rs.${(plan.amount / 12 * 100).toInt()}, Scheme Type: Gold Future Advance Plan, Plan ID- ${plan.id}',
//             };
//
//             await FirebaseFirestore.instance
//                 .collection('admin_notification')
//                 .add(notificationData1);
//
//             final notificationData = {
//               'read': false,
//               'time_stamp': FieldValue.serverTimestamp(),
//               'title': 'New Easy Gold Savings Plan has been created',
//               'description': 'New Easy Gold Savings Plan has been created. Plan ID- ${plan
//                   .id
//                   .toString()}, Customer Name: ${planNameResult}, Customer Phone Number: ${planContactNumberResult},',
//             };
//
//             await FirebaseFirestore.instance
//                 .collection('admin_notification')
//                 .add(
//                 notificationData); // or .doc(pushKey).set(notificationData)
//
//             AppDialogs.closeDialog();
//
//             emit(
//               state.copyWith(
//                 isLoading: false,
//                 responseFailureOrSuccessOption: optionOf(failureOrSuccess),
//               ),
//             );
//             await Future.delayed(const Duration(seconds: 2));
//             add(const InvestmentEvent.getMyInvestments());
//           }
//           else {
//             AppDialogs.setMessageDialog(
//                 "Payment Failed\nError Message: ${paymentStatus
//                     ?.errorMessage}");
//           }
//         }
//         else {
//           AppDialogs.setLoadingDialog();
//
//           /// **Update Transaction History on Success**
//           final EasyGoldSavingsPlan updatedPlan = plan.copyWith(
//               balanceAmount: state.easyGoldSavingsPlan.amount,
//               transactionHistory: [
//                 TransactionHistory(
//                   transactionDate: DateTime.now(),
//                   amount: 0,
//                   // plan.amount / 12,
//                   balanceAmount: plan.amount,
//                   //plan.balanceAmount,
//                   totalAmount: plan.amount,
//                   installmentPaying: 0,
//                   transactionId: 'Offline',
//                   paymentMethod: 'Offline',
//                   transactionType: 'Offline',
//                   status: 'Not Paid',
//                   description: 'Create Easy Gold Savings Plan',
//                   userId: AppUser.uniqueId.getOrCrash(),
//                   planId: plan.id,
//                 )
//               ]);
//
//           Either<AppFailures, Unit> failureOrSuccess;
//           failureOrSuccess =
//           await investmentRepository.createEasyGoldSavingsPlan(updatedPlan);
//
//           AppDialogs.closeDialog();
//
//           emit(
//             state.copyWith(
//               isLoading: false,
//               responseFailureOrSuccessOption: optionOf(failureOrSuccess),
//             ),
//           );
//           await Future.delayed(const Duration(seconds: 2));
//           add(const InvestmentEvent.getMyInvestments());
//         }
//       // }
//     });
//
//     on<_PayInstallmentOfEasyGoldSavingsPlan>((event, emit) async {
//       AppDialogs.setLoadingDialog();
//
//       emit(
//         state.copyWith(
//           isLoading: true,
//           responseFailureOrSuccessOption: none(),
//         ),
//       );
//       // Print all values of the EasyGoldSavingsPlan for debugging
//       final plan = event.plan;
//
//       if (!plan.isValid()) {
//         AppDialogs.closeDialog();
//         return;
//       }
//
//       DateTime? nextInstallmentDate;
//       String? status;
//       if (DateTime.now()
//           .isAfter(plan.nextInstallmentDate!.add(const Duration(days: 5)))) {
//         nextInstallmentDate = null;
//         status = 'Closed';
//       } else if (plan.noOfInstallmentsPaid == 11) {
//         nextInstallmentDate = null;
//         status = 'Completed';
//       } else {
//         status = 'Active';
//         nextInstallmentDate = DateTime(
//             DateTime.now().year, DateTime.now().month + 1, DateTime.now().day);
//       }
//
//       /// create plan first, then payment, if payment success make plan status to active
//       /// along with adding trasaction history
//       final List<TransactionHistory> currentTransactionHistory = [];
//       currentTransactionHistory.addAll(plan.transactionHistory);
//       int installmentsPaid = plan.noOfInstallmentsPaid;
//       if (status != 'Closed') {
//         var options = {
//           'key': PaymentHandler.keyId,
//           'amount': (plan.amount / 12 * 100).toInt(),
//           'name': 'RB Jewellers Customer App.',
//           'description': 'Easy Gold Savings Plan Installment',
//           'retry': {'enabled': true, 'max_count': 1},
//           'send_sms_hash': true,
//           'prefill': {
//             'contact': AppUser.phoneNumber.getOrCrash(),
//             'email': AppUser.uniqueId.getOrCrash()
//           },
//           'external': {
//             'wallets': ['paytm']
//           }
//         };
//
//         /// **Start Payment and Await the Result**
//
//         await PaymentHandler.startPayment(options);
//         final PaymentStatus? paymentStatus =
//             await PaymentHandler.completer?.future;
//         if (paymentStatus?.success ?? false) {
//           AppDialogs.setLoadingDialog();
//
//           /// **Update Transaction History on Success**
//           currentTransactionHistory.add(TransactionHistory(
//             transactionDate: DateTime.now(),
//             amount: plan.amount / 12,
//             balanceAmount: plan.balanceAmount - (plan.amount / 12),
//             totalAmount: plan.amount,
//             installmentPaying:
//                 plan.transactionHistory.last.installmentPaying + 1,
//             transactionId: paymentStatus!.paymentId!,
//             paymentMethod: paymentStatus.paymentMethod ?? 'Unknown',
//             transactionType: paymentStatus.transactionType ?? 'Unknown',
//             status: 'Success',
//             description: options['description'] as String,
//             userId: AppUser.uniqueId.getOrCrash(),
//             planId: plan.id,
//           ));
//
//           installmentsPaid += 1;
//
//           final EasyGoldSavingsPlan updatedPalnData = plan.copyWith(
//               status: status,
//               balanceAmount: plan.balanceAmount - (plan.amount / 12),
//               nextInstallmentDate: nextInstallmentDate,
//               noOfInstallmentsPaid: installmentsPaid,
//               transactionHistory: currentTransactionHistory);
//
//           Either<AppFailures, Unit> failureOrSuccess;
//           failureOrSuccess = await investmentRepository
//               .updateTransactionHistoryForEasyGoldSavingsPlans(updatedPalnData);
//
//           AppDialogs.closeDialog();
//           emit(
//             state.copyWith(
//               isLoading: true,
//               responseFailureOrSuccessOption: optionOf(failureOrSuccess),
//             ),
//           );
//
//           await Future.delayed(const Duration(seconds: 2));
//           add(const InvestmentEvent.getMyInvestments());
//         } else {
//           AppDialogs.closeDialog();
//           AppDialogs.setMessageDialog(
//               "Payment Failed\nError Message: ${paymentStatus?.errorMessage}");
//         }
//       } else {
//         AppDialogs.closeDialog();
//         AppDialogs.setMessageDialog(
//             "Payment Failed\nError Message: Plan closed, please contact support");
//       }
//     });
//
//     ///////////////
//     ///
//     on<_FutureGoldSavingsPlan>((event, emit) {
//       emit(
//         state.copyWith(futureGoldSavingsPlan: event.plan),
//       );
//     });
//
//     on<_CreateFutureGoldSavingsPlan>((event, emit) async {
//       emit(
//         state.copyWith(
//           showErrorMessages: true,
//           isLoading: true,
//           responseFailureOrSuccessOption: none(),
//         ),
//       );
//       // Print all values of the EasyGoldSavingsPlan for debugging
//       final plan = state.futureGoldSavingsPlan.copyWith(
//         startDate: DateTime.now(),
//         endDate: DateTime(
//             DateTime.now().year, DateTime.now().month + 11, DateTime.now().day),
//         createdAt: DateTime.now(),
//         status: 'Active',
//       );
//
//       if (!plan.isValid()) {
//         AppDialogs.closeDialog();
//         return;
//       }
//
//       PaymentStatus? paymentStatus;
//       var options;
//       String paymentMode = '';
//
//       // Show Bottom Sheet for Payment Method Selection
//       await showPaymentSelectionBottomSheet(
//         onPayOnline: () async {
//           paymentMode = 'Online';
//           options = {
//             'key': PaymentHandler.keyId,
//             'amount': (plan.amountPaid * 100).toInt(),
//             'name': 'RB Jewellers Customer App.',
//             'description': 'Create Gold Future Advance Plan',
//             'retry': {'enabled': true, 'max_count': 1},
//             'send_sms_hash': true,
//             'prefill': {
//               'contact': AppUser.phoneNumber.getOrCrash(),
//               'email': AppUser.uniqueId.getOrCrash()
//             },
//             'external': {
//               'wallets': ['paytm']
//             }
//           };
//
//           /// **Start Payment and Await the Result**
//           await PaymentHandler.startPayment(options);
//         },
//         onPayOnStore: () async {
//           // Fetch the latest planId
//           final CollectionReference futureGoldSavingsPlan =
//               FirebaseFirestore.instance.collection('future_gold_savings_plan');
//           // Determine the next sequential planId
//
//           final querySnapshot = await futureGoldSavingsPlan
//               .orderBy('planId', descending: true)
//               .limit(1)
//               .get();
//
//           String newPlanId;
//           if (querySnapshot.docs.isNotEmpty) {
//             final latestPlanId = querySnapshot.docs.first['planId'] as String;
//             final latestNumber = int.parse(latestPlanId.split('-').last);
//             final nextNumber = latestNumber + 1;
//             newPlanId = 'INVRBGFAP-${nextNumber.toString().padLeft(4, '0')}';
//           } else {
//             // Start from 'INVRBFUTURE-0001' if no existing plans are found
//             newPlanId = 'INVRBGFAP-0001';
//           }
//           paymentMode = 'Offline';
//           add(
//             InvestmentEvent.payOnStore(PayOffline(
//               id: '',
//               planName: 'Gold Future Advance Plan',
//               amount: (plan.amountPaid).toDouble(),
//               planId: newPlanId,
//               userId: AppUser.uniqueId.getOrCrash(),
//               createdAt: DateTime.now().toIso8601String(),
//               status: false,
//             )),
//           );
//           // FocusScope.of(context).unfocus();
//
//           String planName = plan.name.toString();
//           String planNameResult = planName
//               .replaceAll("Value(Right(", "")
//               .replaceAll("))", "");
//           String planContactNumber = plan.contactNumber.toString();
//           String planContactNumberResult = planContactNumber
//               .replaceAll("Value(Right(", "")
//               .replaceAll("))", "");
//           final notificationData = {
//             'read': false,
//             'time_stamp': FieldValue.serverTimestamp(),
//             'title': 'New Gold Future Advance Plan has been created',
//             'description': 'New Gold Future Advance Plan has been created. Plan ID- ${newPlanId}, Customer Name: ${planNameResult}, Customer Phone Number: ${planContactNumberResult},',
//           };
//
//           await FirebaseFirestore.instance
//               .collection('admin_notification')
//               .add(notificationData); // or .doc(pushKey).set(notificationData)
//           toastMessage('Please visit the store to make the payment.');
//         },
//       );
//
//       /// create plan first, then payment, if payment success make plan status to active
//       /// along with adding trasaction history
//
//       if(paymentMode != '') {
//         if (paymentMode == 'Online') {
//           paymentStatus = await PaymentHandler.completer?.future;
//
//           if (paymentStatus?.success ?? false) {
//             AppDialogs.setLoadingDialog();
//
//             /// **Update Transaction History on Success**
//             final FutureGoldSavingsPlan updatedPlan =
//             plan.copyWith(transactionHistory: [
//               TransactionHistory(
//                 transactionDate: DateTime.now(),
//                 amount: plan.amountPaid,
//                 balanceAmount: 0,
//                 totalAmount: plan.amountPaid,
//                 installmentPaying: 1,
//                 transactionId: paymentStatus!.paymentId!,
//                 paymentMethod: paymentStatus.paymentMethod ?? 'Unknown',
//                 transactionType: paymentStatus.transactionType ?? 'Unknown',
//                 status: 'Success',
//                 description: options['description'] as String,
//                 userId: AppUser.uniqueId.getOrCrash(),
//                 planId: plan.id,
//               )
//             ]);
//
//             Either<AppFailures, Unit> failureOrSuccess;
//             failureOrSuccess = await investmentRepository
//                 .createFutureGoldSavingsPlan(updatedPlan);
//
//             String planName = plan.name.toString();
//             String planNameResult = planName
//                 .replaceAll("Value(Right(", "")
//                 .replaceAll("))", "");
//             String planContactNumber = plan.contactNumber.toString();
//             String planContactNumberResult = planContactNumber
//                 .replaceAll("Value(Right(", "")
//                 .replaceAll("))", "");
//
//             final notificationData1 = {
//               'read': false,
//               'time_stamp': FieldValue.serverTimestamp(),
//               'title': 'Online Payment made for Rs.${(plan.amountPaid * 100).toInt()}',
//               'description': 'Online Payment made for Rs.${(plan.amountPaid * 100).toInt()}, Scheme Type: Gold Future Advance Plan, Plan ID- ${plan.id}',
//             };
//
//             await FirebaseFirestore.instance
//                 .collection('admin_notification')
//                 .add(notificationData1);
//
//             final notificationData = {
//               'read': false,
//               'time_stamp': FieldValue.serverTimestamp(),
//               'title': 'New Gold Future Advance Plan has been created',
//               'description': 'New Gold Future Advance Plan has been created. Plan ID- ${plan
//                   .id
//                   .toString()}, Customer Name: ${planNameResult}, Customer Phone Number: ${planContactNumberResult},',
//             };
//
//             await FirebaseFirestore.instance
//                 .collection('admin_notification')
//                 .add(
//                 notificationData); // or .doc(pushKey).set(notificationData)
//
//             AppDialogs.closeDialog();
//
//             emit(
//               state.copyWith(
//                 isLoading: false,
//                 responseFailureOrSuccessOption: optionOf(failureOrSuccess),
//               ),
//             );
//             await Future.delayed(const Duration(seconds: 2));
//             add(const InvestmentEvent.getMyInvestments());
//           }
//           else {
//             // AppDialogs.closeDialog();
//             AppDialogs.setMessageDialog(
//                 "Payment Failed\nError Message: ${paymentStatus
//                     ?.errorMessage}");
//           }
//         }
//         else {
//           AppDialogs.setLoadingDialog();
//
//           /// **Update Transaction History on Success**
//           final FutureGoldSavingsPlan updatedPlan =
//           plan.copyWith(amountPaid: 0, transactionHistory: [
//             TransactionHistory(
//               transactionDate: DateTime.now(),
//               amount: 0,
//               // plan.amountPaid,
//               balanceAmount: 0,
//               totalAmount: 0,
//               installmentPaying: 0,
//               transactionId: 'Offline',
//               paymentMethod: 'Offline',
//               transactionType: 'Offline',
//               status: 'Not Paid',
//               description: 'Create Gold Future Advance Plan',
//               userId: AppUser.uniqueId.getOrCrash(),
//               planId: plan.id,
//             )
//           ]);
//
//           Either<AppFailures, Unit> failureOrSuccess;
//           failureOrSuccess =
//           await investmentRepository.createFutureGoldSavingsPlan(updatedPlan);
//
//           AppDialogs.closeDialog();
//
//           emit(
//             state.copyWith(
//               isLoading: false,
//               responseFailureOrSuccessOption: optionOf(failureOrSuccess),
//             ),
//           );
//           await Future.delayed(const Duration(seconds: 2));
//           add(const InvestmentEvent.getMyInvestments());
//         }
//       }
//     });
//
//     on<_PayInstallmentOfFutureGoldSavingsPlan>((event, emit) async {
//       AppDialogs.setLoadingDialog();
//
//       emit(
//         state.copyWith(
//           isLoading: true,
//           responseFailureOrSuccessOption: none(),
//         ),
//       );
//       // Print all values of the EasyGoldSavingsPlan for debugging
//       final plan = event.plan;
//
//       if (!plan.isValid()) {
//         AppDialogs.closeDialog();
//         return;
//       }
//
//       String? status;
//       bool planDateThreshold = false;
//
//       if (DateTime.now().isAfter(
//         plan.endDate,
//       )) {
//         planDateThreshold = true;
//         status = 'Completed';
//       } else if ((plan.balanceAmount - double.parse(event.amount)) <= 0 &&
//           plan.isGoldPriceBooked) {
//         status = 'Completed';
//       } else {
//         status = 'Active';
//       }
//
//       var options = {
//         'key': PaymentHandler.keyId,
//         'amount': (double.parse(event.amount) * 100).toInt(),
//         'name': 'RB Jewellers Customer App.',
//         'description': 'Gold Future Advance Plan Installment',
//         'retry': {'enabled': true, 'max_count': 1},
//         'send_sms_hash': true,
//         'prefill': {
//           'contact': AppUser.phoneNumber.getOrCrash(),
//           'email': AppUser.uniqueId.getOrCrash()
//         },
//         'external': {
//           'wallets': ['paytm']
//         }
//       };
//
//       /// create plan first, then payment, if payment success make plan status to active
//       /// along with adding trasaction history
//
//       /// **Start Payment and Await the Result**
//
//       await PaymentHandler.startPayment(options);
//       final PaymentStatus? paymentStatus =
//           await PaymentHandler.completer?.future;
//       if (paymentStatus?.success ?? false) {
//         AppDialogs.setLoadingDialog();
//
//         /// **Update Transaction History on Success**
//         final List<TransactionHistory> currentTransactionHistory = [];
//         currentTransactionHistory.addAll(plan.transactionHistory);
//         if (!planDateThreshold) {
//           // PaymentButton.startPayment();
//           currentTransactionHistory.add(TransactionHistory(
//             // transactionId: '${event.plan.transactionHistory.last.transactionId}1',
//             transactionDate: DateTime.now(),
//             amount: double.parse(event.amount),
//             balanceAmount: !plan.isGoldPriceBooked
//                 ? 0
//                 : plan.totalPriceForBookedQty -
//                     (plan.amountPaid + double.parse(event.amount)),
//             totalAmount: plan.totalPriceForBookedQty,
//             installmentPaying:
//                 plan.transactionHistory.last.installmentPaying + 1,
//             paymentMethod: paymentStatus?.paymentMethod ?? 'Unknown',
//             transactionType: paymentStatus?.transactionType ?? 'Unknown',
//             status: 'Success',
//             transactionId: paymentStatus!.paymentId!,
//             description: options['description'] as String,
//             userId: AppUser.uniqueId.getOrCrash(),
//             planId: plan.id,
//           ));
//         }
//
//         final FutureGoldSavingsPlan updatedPalnData = plan.copyWith(
//             status: status,
//             amountPaid: planDateThreshold
//                 ? plan.amountPaid
//                 : plan.amountPaid + double.parse(event.amount),
//             balanceAmount: planDateThreshold
//                 ? plan.balanceAmount
//                 : !plan.isGoldPriceBooked
//                     ? 0
//                     : plan.totalPriceForBookedQty -
//                         (plan.amountPaid + double.parse(event.amount)),
//             noOfInstallmentsPaid: planDateThreshold
//                 ? plan.noOfInstallmentsPaid
//                 : plan.noOfInstallmentsPaid + 1,
//             transactionHistory: currentTransactionHistory);
//
//         Either<AppFailures, Unit> failureOrSuccess;
//         failureOrSuccess = await investmentRepository
//             .updateTransactionHistoryForFutureGoldSavingsPlans(updatedPalnData);
//
//         final notificationData = {
//           'read': false,
//           'time_stamp': FieldValue.serverTimestamp(),
//           'title': 'Online Payment made for Rs.${event.amount}',
//           'description': 'Online Payment made for Rs.${event.amount}, Scheme Type: Gold Future Advance Plan, Plan ID- ${plan.id}',
//         };
//
//         await FirebaseFirestore.instance
//             .collection('admin_notification')
//             .add(notificationData); // or .doc(pushKey).set(notificationData)
//
//         AppDialogs.closeDialog();
//         emit(
//           state.copyWith(
//             isLoading: true,
//             responseFailureOrSuccessOption: optionOf(failureOrSuccess),
//           ),
//         );
//         await Future.delayed(const Duration(seconds: 2));
//         add(const InvestmentEvent.getMyInvestments());
//       } else {
//
//         AppDialogs.closeDialog();
//         AppDialogs.setMessageDialog(
//             "Payment Failed\nError Message: ${paymentStatus?.errorMessage}");
//       }
//     });
//
//     on<_BookGoldPriceForFutureGold>((event, emit) async {
//       AppDialogs.setLoadingDialog();
//
//       emit(
//         state.copyWith(
//           isLoading: true,
//           responseFailureOrSuccessOption: none(),
//         ),
//       );
//       // Print all values of the EasyGoldSavingsPlan for debugging
//       final plan = event.plan;
//
//       if (!plan.isValid()) {
//         AppDialogs.closeDialog();
//         return;
//       }
//
//
//       final List<GoldBookingHistory> goldBookingHistory = [];
//       goldBookingHistory.addAll(plan.goldBookingHistory);
//       goldBookingHistory.add(GoldBookingHistory(
//           // transactionId: '${event.plan.transactionHistory.last.transactionId}1',
//           transactionDate: DateTime.now(),
//           bookedQty: double.parse(plan.goldQuantityBooked.toString()),
//           goldRate: double.parse(plan.goldPrice.price22.toString())/*!plan.isGoldPriceBooked
//               ? 0
//               : plan.totalPriceForBookedQty -
//               (plan.amountPaid + double.parse("12.0"*//*event.amount*//*))*/,
//           totalAmount: plan.totalPriceForBookedQty,
//           status: 'pending',
//         ));
//
//       final FutureGoldSavingsPlan updatedPalnData = plan.copyWith(
//         balanceAmount: plan.totalPriceForBookedQty - plan.amountPaid,
//         goldBookingHistory: goldBookingHistory
//       );
//
//       Either<AppFailures, Unit> failureOrSuccess;
//       failureOrSuccess = await investmentRepository.bookGoldPricrForFutureGoldSavingsPlans(updatedPalnData);
//
//       AppDialogs.closeDialog();
//       emit(
//         state.copyWith(
//           isLoading: true,
//           responseFailureOrSuccessOption: optionOf(failureOrSuccess),
//         ),
//       );
//
//       await Future.delayed(const Duration(seconds: 2));
//       add(const InvestmentEvent.getMyInvestments());
//     });
//
// /////
// //////
//     on<_PayOnStore>((event, emit) async {
//       await investmentRepository.payOffline(event.data);
//     });
//   }
//   Future<void> showPaymentSelectionBottomSheet(
//       {required Function onPayOnline, required Function onPayOnStore}) async {
//     await Get.bottomSheet(
//       Container(
//         padding: const EdgeInsets.all(16),
//         decoration: const BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             const Text(
//               "Choose Payment Method",
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 16),
//             Column(
//               children: [
//                 AppButtonWidget(
//                   onTap: () {
//                     onPayOnline();
//                     Get.back(); // Close bottom sheet
//                   },
//                   buttonText: "Pay Online",
//                 ),
//                 thickSpace,
//                 AppButtonWidget(
//                   onTap: () {
//                     onPayOnStore();
//                     Get.back(); // Close bottom sheet
//                   },
//                   color: Colors.red,
//                   buttonText: "Pay at Counter",
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//       isDismissible: true,
//       enableDrag: true,
//     );
//   }
// }
class InvestmentBloc extends Bloc<InvestmentEvent, InvestmentState> {
  final IInvestmentRepository investmentRepository;

  InvestmentBloc(this.investmentRepository) : super(InvestmentState.initial()) {
    on<_GetMyInvestments>((event, emit) async {
      emit(
        state.copyWith(
          isLoading: true,
          responseFailureOrSuccessOption: none(),
          futureGoldSavingsPlanResponseFailureOrSuccessOption: none(),
          easyGoldSavingsPlanResponseFailureOrSuccessOption: none(),
        ),
      );

      Either<AppFailures, List<EasyGoldSavingsPlan>>
          failureOrSuccessEasyGoldSavingsPlan;
      Either<AppFailures, List<FutureGoldSavingsPlan>>
          failureOrSuccessFutureGoldSavingsPlan;
      failureOrSuccessFutureGoldSavingsPlan =
          await investmentRepository.getFutureGoldSavingsPlans();
      failureOrSuccessEasyGoldSavingsPlan =
          await investmentRepository.getEasyGoldSavingsPlans();

      failureOrSuccessEasyGoldSavingsPlan.fold(
        (l) {},
        (r) {
          List<EasyGoldSavingsPlan> planList = r;

          for (var plan in planList) {
            if ((plan.status == 'Active') &&
                DateTime.now().isAfter(
                    plan.nextInstallmentDate!.add(const Duration(days: 5)))) {
              add(_PayInstallmentOfEasyGoldSavingsPlan(plan));
            }
          }
        },
      );

      failureOrSuccessFutureGoldSavingsPlan.fold(
        (l) {},
        (r) {
          List<FutureGoldSavingsPlan> planList = r;

          for (var plan in planList) {
            if ((plan.status == 'Active') &&
                DateTime.now().isAfter(
                  plan.endDate,
                )) {
              add(_PayInstallmentOfFutureGoldSavingsPlan(plan, '0'));
            }
          }
        },
      );

      emit(
        state.copyWith(
          isLoading: false,
          futureGoldSavingsPlanResponseFailureOrSuccessOption:
              optionOf(failureOrSuccessFutureGoldSavingsPlan),
          easyGoldSavingsPlanResponseFailureOrSuccessOption:
              optionOf(failureOrSuccessEasyGoldSavingsPlan),
        ),
      );
    });

    on<_EasyGoldSavingsPlan>((event, emit) {
      emit(
        state.copyWith(easyGoldSavingsPlan: event.plan),
      );
    });

    on<_CreateEasyGoldSavingsPlan>((event, emit) async {
      emit(
        state.copyWith(
          showErrorMessages: true,
          isLoading: true,
          responseFailureOrSuccessOption: none(),
        ),
      );
      // Print all values of the EasyGoldSavingsPlan for debugging
      final plan = state.easyGoldSavingsPlan.copyWith(
        balanceAmount: state.easyGoldSavingsPlan.amount -
            (state.easyGoldSavingsPlan.amount / 12),
        startDate: DateTime.now(),
        endDate: DateTime(
            DateTime.now().year, DateTime.now().month + 11, DateTime.now().day),
        createdAt: DateTime.now(),
        nextInstallmentDate: DateTime(
            DateTime.now().year, DateTime.now().month + 1, DateTime.now().day),
        status: 'Active',
      );

      if (!plan.isValid()) {
        AppDialogs.closeDialog();
        return;
      }

      PaymentStatus? paymentStatus;
      var options;
      String paymentMode = '';

      final result = await Get.bottomSheet(
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Choose Payment Method",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Column(
                children: [
                  AppButtonWidget(
                    onTap: () async {
                      String orderId =
                      await createOrderInRazorpay((plan.amount / 12).toInt());
                      // if (orderId != 'null' || orderId != '' || orderId != 'error') {
                      paymentMode = 'Online';
                      var options = {
                        'order_id': orderId,
                        'key': PaymentHandler.keyId,
                        'currency': "INR",
                        'amount': (plan.amount / 12 * 1).toInt(),
                        'name': 'RB Jewellers Customer App.',
                        'description': 'Create Easy Gold Savings Plan',
                        'retry': {'enabled': true, 'max_count': 1},
                        'send_sms_hash': true,
                        'prefill': {
                          'contact': AppUser.phoneNumber.getOrCrash(),
                          'email': AppUser.uniqueId.getOrCrash()
                        },
                        'external': {
                          'wallets': ['paytm']
                        }
                      };

                      /// **Start Payment and Await the Result**
                      await PaymentHandler.startPayment(options);
                      // }

                      Get.back(result: {
                        'paymentMode': 'Online',
                      });
                    },
                    buttonText: "Pay Online",
                  ),
                  thickSpace,
                  AppButtonWidget(
                    onTap: () async {

                      // Fetch the latest planId
                      final CollectionReference easyGoldSavingsPlan =
                      FirebaseFirestore.instance.collection('easy_gold_savings_plan');

                      final querySnapshot = await easyGoldSavingsPlan
                          .orderBy('planId', descending: true)
                          .limit(1)
                          .get();

                      // Determine the next sequential planId
                      String newPlanId;
                      if (querySnapshot.docs.isNotEmpty) {
                        final latestPlanId = querySnapshot.docs.first['planId'] as String;
                        final latestNumber = int.parse(latestPlanId.split('-').last);
                        final nextNumber = latestNumber + 1;
                        newPlanId = 'INVRBEGSP-${nextNumber.toString().padLeft(4, '0')}';
                      } else {
                        // Start from 'INVRBEGSP-0001' if no existing plans are found
                        newPlanId = 'INVRBEGSP-0001';
                      }

                      print('plan.amount ${plan.amount}');
                      print('plan.id ${plan.id}');
                      print('newPlanId ${newPlanId}');
                      paymentMode = 'Offline';
                      add(
                        InvestmentEvent.payOnStore(PayOffline(
                          id: '',
                          planName: 'Easy Gold Savings Plan',
                          amount: (plan.amount / 12).toDouble(),
                          planId: newPlanId,
                          userId: AppUser.uniqueId.getOrCrash(),
                          createdAt: DateTime.now().toIso8601String(),
                          status: false,
                        )),
                      );
                      // FocusScope.of(context).unfocus();

                      String planName = plan.name.toString();
                      String planNameResult =
                      planName.replaceAll("Value(Right(", "").replaceAll("))", "");
                      String planContactNumber = plan.contactNumber.toString();
                      String planContactNumberResult = planContactNumber
                          .replaceAll("Value(Right(", "")
                          .replaceAll("))", "");

                      final notificationData = {
                        'read': false,
                        'time_stamp': FieldValue.serverTimestamp(),
                        'title': 'New Easy Gold Savings Plan has been created',
                        'description':
                        'New Easy Gold Savings Plan has been created. Plan ID- ${newPlanId}, Customer Name: ${planNameResult}, Customer Phone Number: ${planContactNumberResult},',
                      };

                      await FirebaseFirestore.instance
                          .collection('admin_notification')
                          .add(notificationData); // or .doc(pushKey).set(notificationData)

                      final notificationData1 = {
                        'read': false,
                        'time_stamp': FieldValue.serverTimestamp(),
                        'title':
                        'Pay at counter request made for Rs.${(plan.amount / 12 * 100).toInt()}',
                        'description':
                        'Pay at counter request made for Rs.${(plan.amount / 12 * 100).toInt()}, Scheme Type: Easy Gold Savings Plan, Plan ID- ${newPlanId}',
                      };

                      await FirebaseFirestore.instance
                          .collection('admin_notification')
                          .add(notificationData1);

                      toastMessage('Please visit the store to make the payment.');
                      Get.back(result: {
                        'paymentMode': 'Offline',
                      });
                    },
                    color: Colors.red,
                    buttonText: "Pay at Counter",
                  ),
                ],
              ),
            ],
          ),
        ),
        isDismissible: true,
        enableDrag: true,
      );

      // Show Bottom Sheet for Payment Method Selection
     /* await showPaymentSelectionBottomSheet(
        onPayOnline: () async {
          String orderId =
              await createOrderInRazorpay((plan.amount / 12).toInt());
          // if (orderId != 'null' || orderId != '' || orderId != 'error') {
          paymentMode = 'Online';
          var options = {
            'order_id': orderId,
            'key': PaymentHandler.keyId,
            'currency': "INR",
            'amount': (plan.amount / 12 * 1).toInt(),
            'name': 'RB Jewellers Customer App.',
            'description': 'Create Easy Gold Savings Plan',
            'retry': {'enabled': true, 'max_count': 1},
            'send_sms_hash': true,
            'prefill': {
              'contact': AppUser.phoneNumber.getOrCrash(),
              'email': AppUser.uniqueId.getOrCrash()
            },
            'external': {
              'wallets': ['paytm']
            }
          };

          /// **Start Payment and Await the Result**
          await PaymentHandler.startPayment(options);
          // }
        },
        onPayOnStore: () async {
          // Fetch the latest planId
          final CollectionReference easyGoldSavingsPlan =
              FirebaseFirestore.instance.collection('easy_gold_savings_plan');

          final querySnapshot = await easyGoldSavingsPlan
              .orderBy('planId', descending: true)
              .limit(1)
              .get();

          // Determine the next sequential planId
          String newPlanId;
          if (querySnapshot.docs.isNotEmpty) {
            final latestPlanId = querySnapshot.docs.first['planId'] as String;
            final latestNumber = int.parse(latestPlanId.split('-').last);
            final nextNumber = latestNumber + 1;
            newPlanId = 'INVRBEGSP-${nextNumber.toString().padLeft(4, '0')}';
          } else {
            // Start from 'INVRBEGSP-0001' if no existing plans are found
            newPlanId = 'INVRBEGSP-0001';
          }
          paymentMode = 'Offline';
          add(
            InvestmentEvent.payOnStore(PayOffline(
              id: '',
              planName: 'Easy Gold Savings Plan',
              amount: (plan.amount / 12).toDouble(),
              planId: newPlanId,
              userId: AppUser.uniqueId.getOrCrash(),
              createdAt: DateTime.now().toIso8601String(),
              status: false,
            )),
          );
          // FocusScope.of(context).unfocus();

          String planName = plan.name.toString();
          String planNameResult =
              planName.replaceAll("Value(Right(", "").replaceAll("))", "");
          String planContactNumber = plan.contactNumber.toString();
          String planContactNumberResult = planContactNumber
              .replaceAll("Value(Right(", "")
              .replaceAll("))", "");

          final notificationData = {
            'read': false,
            'time_stamp': FieldValue.serverTimestamp(),
            'title': 'New Easy Gold Savings Plan has been created',
            'description':
                'New Easy Gold Savings Plan has been created. Plan ID- ${newPlanId}, Customer Name: ${planNameResult}, Customer Phone Number: ${planContactNumberResult},',
          };

          await FirebaseFirestore.instance
              .collection('admin_notification')
              .add(notificationData); // or .doc(pushKey).set(notificationData)

          final notificationData1 = {
            'read': false,
            'time_stamp': FieldValue.serverTimestamp(),
            'title':
                'Pay at counter request made for Rs.${(plan.amount / 12 * 100).toInt()}',
            'description':
                'Pay at counter request made for Rs.${(plan.amount / 12 * 100).toInt()}, Scheme Type: Easy Gold Savings Plan, Plan ID- ${newPlanId}',
          };

          await FirebaseFirestore.instance
              .collection('admin_notification')
              .add(notificationData1);

          toastMessage('Please visit the store to make the payment.');
        },
      );*/
      if (result != null) {
        paymentMode = result['paymentMode'];
      }

      print('result $result');

      print('paymentMode yehi h >>  $paymentMode');

      if (paymentMode == 'Online') {

        paymentStatus = await PaymentHandler.completer?.future;

        if (paymentStatus?.success ?? false) {
          AppDialogs.setLoadingDialog();
          final CollectionReference easyGoldSavingsPlan =
          FirebaseFirestore.instance.collection('easy_gold_savings_plan');

          final querySnapshot = await easyGoldSavingsPlan
              .orderBy('planId', descending: true)
              .limit(1)
              .get();

          // Determine the next sequential planId
          String newPlanId;
          if (querySnapshot.docs.isNotEmpty) {
            final latestPlanId = querySnapshot.docs.first['planId'] as String;
            final latestNumber = int.parse(latestPlanId.split('-').last);
            final nextNumber = latestNumber + 1;
            newPlanId = 'INVRBEGSP-${nextNumber.toString().padLeft(4, '0')}';
          } else {
            // Start from 'INVRBEGSP-0001' if no existing plans are found
            newPlanId = 'INVRBEGSP-0001';
          }
          /// **Update Transaction History on Success**
          final EasyGoldSavingsPlan updatedPlan =
              plan.copyWith(transactionHistory: [
            TransactionHistory(
              transactionDate: DateTime.now(),
              amount: plan.amount / 12,
              balanceAmount: plan.balanceAmount,
              totalAmount: plan.amount,
              installmentPaying: 1,
              transactionId: paymentStatus!.paymentId!,
              paymentMethod: paymentStatus.paymentMethod ?? 'Unknown',
              transactionType: paymentStatus.transactionType ?? 'Unknown',
              status: 'Success',
              description: 'Create Easy Gold Savings Plan',
              userId: AppUser.uniqueId.getOrCrash(),
              planId: newPlanId,
            )
          ]);

          Either<AppFailures, Unit> failureOrSuccess;
          failureOrSuccess =
              await investmentRepository.createEasyGoldSavingsPlan(updatedPlan);

          String planName = plan.name.toString();
          String planNameResult =
              planName.replaceAll("Value(Right(", "").replaceAll("))", "");
          String planContactNumber = plan.contactNumber.toString();
          String planContactNumberResult = planContactNumber
              .replaceAll("Value(Right(", "")
              .replaceAll("))", "");

          final notificationData1 = {
            'read': false,
            'time_stamp': FieldValue.serverTimestamp(),
            'title':
                'Online Payment made for Rs.${(plan.amount / 12 * 100).toInt()}',
            'description':
                'Online Payment made for Rs.${(plan.amount / 12 * 100).toInt()}, Scheme Type: Easy Gold Savings Plan, Plan ID- ${newPlanId}',
          };

          await FirebaseFirestore.instance
              .collection('admin_notification')
              .add(notificationData1);

          final notificationData = {
            'read': false,
            'time_stamp': FieldValue.serverTimestamp(),
            'title': 'New Easy Gold Savings Plan has been created',
            'description':
                'New Easy Gold Savings Plan has been created. Plan ID- ${newPlanId}, Customer Name: ${planNameResult}, Customer Phone Number: ${planContactNumberResult},',
          };

          await FirebaseFirestore.instance
              .collection('admin_notification')
              .add(notificationData); // or .doc(pushKey).set(notificationData)

          AppDialogs.closeDialog();

          emit(
            state.copyWith(
              isLoading: false,
              responseFailureOrSuccessOption: optionOf(failureOrSuccess),
            ),
          );
          await Future.delayed(const Duration(seconds: 2));
          add(const InvestmentEvent.getMyInvestments());
        } else {
          AppDialogs.setMessageDialog(
              "Payment Failed\nError Message: ${paymentStatus?.errorMessage}");
        }
      } else if(paymentMode == 'Offline') {
        AppDialogs.setLoadingDialog();

        /// **Update Transaction History on Success**
        final EasyGoldSavingsPlan updatedPlan = plan.copyWith(
            balanceAmount: state.easyGoldSavingsPlan.amount,
            transactionHistory: [
              TransactionHistory(
                transactionDate: DateTime.now(),
                amount: 0,
                // plan.amount / 12,
                balanceAmount: plan.amount,
                //plan.balanceAmount,
                totalAmount: plan.amount,
                installmentPaying: 0,
                transactionId: 'Offline',
                paymentMethod: 'Offline',
                transactionType: 'Offline',
                status: 'Not Paid',
                description: 'Create Easy Gold Savings Plan',
                userId: AppUser.uniqueId.getOrCrash(),
                planId: plan.id,
              )
            ]);

        Either<AppFailures, Unit> failureOrSuccess;
        failureOrSuccess =
            await investmentRepository.createEasyGoldSavingsPlan(updatedPlan);

        AppDialogs.closeDialog();

        emit(
          state.copyWith(
            isLoading: false,
            responseFailureOrSuccessOption: optionOf(failureOrSuccess),
          ),
        );
        await Future.delayed(const Duration(seconds: 2));
        add(const InvestmentEvent.getMyInvestments());
      }
    });

    on<_PayInstallmentOfEasyGoldSavingsPlan>((event, emit) async {
      AppDialogs.setLoadingDialog();

      emit(
        state.copyWith(
          isLoading: true,
          responseFailureOrSuccessOption: none(),
        ),
      );
      // Print all values of the EasyGoldSavingsPlan for debugging
      final plan = event.plan;

      if (!plan.isValid()) {
        AppDialogs.closeDialog();
        return;
      }

      DateTime? nextInstallmentDate;
      String? status;
      if (DateTime.now()
          .isAfter(plan.nextInstallmentDate!.add(const Duration(days: 5)))) {
        nextInstallmentDate = null;
        status = 'Closed';
      } else if (plan.noOfInstallmentsPaid == 11) {
        nextInstallmentDate = null;
        status = 'Completed';
      } else {
        status = 'Active';
        nextInstallmentDate = DateTime(
            DateTime.now().year, DateTime.now().month + 1, DateTime.now().day);
      }

      /// create plan first, then payment, if payment success make plan status to active
      /// along with adding trasaction history
      final List<TransactionHistory> currentTransactionHistory = [];
      currentTransactionHistory.addAll(plan.transactionHistory);
      int installmentsPaid = plan.noOfInstallmentsPaid;
      if (status != 'Closed') {
        String orderId =
            await createOrderInRazorpay((plan.amount / 12).toInt());
        // if (orderId != 'null' || orderId != '' || orderId != 'error') {
        var options = {
          'order_id': orderId,
          'key': PaymentHandler.keyId,
          'currency': "INR",
          'amount': (plan.amount / 12 * 1).toInt(),
          'name': 'RB Jewellers Customer App.',
          'description': 'Easy Gold Savings Plan Installment',
          'retry': {'enabled': true, 'max_count': 1},
          'send_sms_hash': true,
          'prefill': {
            'contact': AppUser.phoneNumber.getOrCrash(),
            'email': AppUser.uniqueId.getOrCrash()
          },
          'external': {
            'wallets': ['paytm']
          }
        };

        /// **Start Payment and Await the Result**

        await PaymentHandler.startPayment(options);
        final PaymentStatus? paymentStatus =
            await PaymentHandler.completer?.future;
        if (paymentStatus?.success ?? false) {
          AppDialogs.setLoadingDialog();

          /// **Update Transaction History on Success**
          currentTransactionHistory.add(TransactionHistory(
            transactionDate: DateTime.now(),
            amount: plan.amount / 12,
            balanceAmount: plan.balanceAmount - (plan.amount / 12),
            totalAmount: plan.amount,
            installmentPaying:
                plan.transactionHistory.last.installmentPaying + 1,
            transactionId: paymentStatus!.paymentId!,
            paymentMethod: paymentStatus.paymentMethod ?? 'Unknown',
            transactionType: paymentStatus.transactionType ?? 'Unknown',
            status: 'Success',
            description: options['description'] as String,
            userId: AppUser.uniqueId.getOrCrash(),
            planId: plan.id,
          ));

          installmentsPaid += 1;

          final EasyGoldSavingsPlan updatedPalnData = plan.copyWith(
              status: status,
              balanceAmount: plan.balanceAmount - (plan.amount / 12),
              nextInstallmentDate: nextInstallmentDate,
              noOfInstallmentsPaid: installmentsPaid,
              transactionHistory: currentTransactionHistory);

          Either<AppFailures, Unit> failureOrSuccess;
          failureOrSuccess = await investmentRepository
              .updateTransactionHistoryForEasyGoldSavingsPlans(updatedPalnData);

          AppDialogs.closeDialog();
          emit(
            state.copyWith(
              isLoading: true,
              responseFailureOrSuccessOption: optionOf(failureOrSuccess),
            ),
          );

          await Future.delayed(const Duration(seconds: 2));
          add(const InvestmentEvent.getMyInvestments());
        } else {
          AppDialogs.closeDialog();
          AppDialogs.setMessageDialog(
              "Payment Failed\nError Message: ${paymentStatus?.errorMessage}");
        }
        // }
      } else {
        AppDialogs.closeDialog();
        AppDialogs.setMessageDialog(
            "Payment Failed\nError Message: Plan closed, please contact support");
      }
    });

    ///////////////
    ///
    on<_FutureGoldSavingsPlan>((event, emit) {
      emit(
        state.copyWith(futureGoldSavingsPlan: event.plan),
      );
    });

    on<_CreateFutureGoldSavingsPlan>((event, emit) async {
      emit(
        state.copyWith(
          showErrorMessages: true,
          isLoading: true,
          responseFailureOrSuccessOption: none(),
        ),
      );
      // Print all values of the EasyGoldSavingsPlan for debugging
      final plan = state.futureGoldSavingsPlan.copyWith(
        startDate: DateTime.now(),
        endDate: DateTime(
            DateTime.now().year, DateTime.now().month + 11, DateTime.now().day),
        createdAt: DateTime.now(),
        status: 'Active',
      );

      if (!plan.isValid()) {
        AppDialogs.closeDialog();
        return;
      }

      PaymentStatus? paymentStatus;
      var options;
      String paymentMode1 = '';

      final result = await Get.bottomSheet(
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Choose Payment Method",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Column(
                children: [
                  AppButtonWidget(
                    onTap: () async {
                      String orderId = await createOrderInRazorpay(
                          (plan.amountPaid).toInt());
                      // if (orderId != 'null' || orderId != '' || orderId != 'error') {
                      paymentMode1 = 'Online';
                      options = {
                        'order_id': orderId,
                        'key': PaymentHandler.keyId,
                        'currency': "INR",
                        'amount': (plan.amountPaid * 1).toInt(),
                        'name': 'RB Jewellers Customer App.',
                        'description': 'Create Gold Future Advance Plan',
                        'retry': {'enabled': true, 'max_count': 1},
                        'send_sms_hash': true,
                        'prefill': {
                          'contact': '8962164658'/*AppUser.phoneNumber.getOrCrash()*/,
                          'email': AppUser.uniqueId.getOrCrash()
                        },
                        'external': {
                          'wallets': ['paytm']
                        }
                      };

                      print('paymentMode1 in check $paymentMode1');

                      /// **Start Payment and Await the Result**
                      paymentStatus = await PaymentHandler.startPayment(options);
                      // } // Close bottom sheet

                      Get.back(result: {
                        'paymentMode': 'Online',
                      });
                    },
                    buttonText: "Pay Online",
                  ),
                  thickSpace,
                  AppButtonWidget(
                    onTap: () async {
                      // onPayOnStore();
                      // Get.back(); // Close bottom sheet
                      final CollectionReference futureGoldSavingsPlan =
                          FirebaseFirestore.instance
                              .collection('future_gold_savings_plan');
                      // Determine the next sequential planId

                      final querySnapshot = await futureGoldSavingsPlan
                          .orderBy('planId', descending: true)
                          .limit(1)
                          .get();

                      String newPlanId;
                      if (querySnapshot.docs.isNotEmpty) {
                        final latestPlanId =
                            querySnapshot.docs.first['planId'] as String;
                        final latestNumber =
                            int.parse(latestPlanId.split('-').last);
                        final nextNumber = latestNumber + 1;
                        newPlanId =
                            'INVRBGFAP-${nextNumber.toString().padLeft(4, '0')}';
                      } else {
                        // Start from 'INVRBFUTURE-0001' if no existing plans are found
                        newPlanId = 'INVRBGFAP-0001';
                      }
                      paymentMode1 = 'Offline';
                      print('paymentMode1 in check $paymentMode1');
                      add(
                        InvestmentEvent.payOnStore(PayOffline(
                          id: '',
                          planName: 'Gold Future Advance Plan',
                          amount: (plan.amountPaid).toDouble(),
                          planId: newPlanId,
                          userId: AppUser.uniqueId.getOrCrash(),
                          createdAt: DateTime.now().toIso8601String(),
                          status: false,
                        )),
                      );
                      // FocusScope.of(context).unfocus();

                      String planName = plan.name.toString();
                      String planNameResult = planName
                          .replaceAll("Value(Right(", "")
                          .replaceAll("))", "");
                      String planContactNumber = plan.contactNumber.toString();
                      String planContactNumberResult = planContactNumber
                          .replaceAll("Value(Right(", "")
                          .replaceAll("))", "");
                      final notificationData = {
                        'read': false,
                        'time_stamp': FieldValue.serverTimestamp(),
                        'title':
                            'New Gold Future Advance Plan has been created',
                        'description':
                            'New Gold Future Advance Plan has been created. Plan ID- ${newPlanId}, Customer Name: ${planNameResult}, Customer Phone Number: ${planContactNumberResult},',
                      };

                      await FirebaseFirestore.instance
                          .collection('admin_notification')
                          .add(
                              notificationData); // or .doc(pushKey).set(notificationData)
                      toastMessage(
                          'Please visit the store to make the payment.');

                      final notificationData1 = {
                        'read': false,
                        'time_stamp': FieldValue.serverTimestamp(),
                        'title':
                            'Pay at counter request made for Rs.${(plan.amountPaid).toDouble()}',
                        'description':
                            'Pay at counter request made for Rs.${(plan.amountPaid).toDouble()}, Scheme Type: Gold Future Advance Plan, Plan ID- ${newPlanId}',
                      };

                      await FirebaseFirestore.instance
                          .collection('admin_notification')
                          .add(notificationData1);
                      Get.back(result: {
                        'paymentMode': 'Offline',
                      });
                    },
                    color: Colors.red,
                    buttonText: "Pay at Counter",
                  ),
                ],
              ),
            ],
          ),
        ),
        isDismissible: true,
        enableDrag: true,
      );
      // // Show Bottom Sheet for Payment Method Selection
      // await showPaymentSelectionBottomSheet(
      //   onPayOnline: () async {
      //     String orderId = await createOrderInRazorpay((plan.amountPaid).toInt());
      //     // if (orderId != 'null' || orderId != '' || orderId != 'error') {
      //       paymentMode1 = 'Online';
      //       options = {
      //         'order_id': orderId,
      //         'key': PaymentHandler.keyId,
      //         'currency': "INR",
      //         'amount': (plan.amountPaid * 1).toInt(),
      //         'name': 'RB Jewellers Customer App.',
      //         'description': 'Create Gold Future Advance Plan',
      //         'retry': {'enabled': true, 'max_count': 1},
      //         'send_sms_hash': true,
      //         'prefill': {
      //           'contact': AppUser.phoneNumber.getOrCrash(),
      //           'email': AppUser.uniqueId.getOrCrash()
      //         },
      //         'external': {
      //           'wallets': ['paytm']
      //         }
      //       };
      //
      //       print('paymentMode1 in check $paymentMode1');
      //       /// **Start Payment and Await the Result**
      //       await PaymentHandler.startPayment(options);
      //     // }
      //   },
      //   onPayOnStore: () async {
      //     // Fetch the latest planId
      //     final CollectionReference futureGoldSavingsPlan =
      //         FirebaseFirestore.instance.collection('future_gold_savings_plan');
      //     // Determine the next sequential planId
      //
      //     final querySnapshot = await futureGoldSavingsPlan
      //         .orderBy('planId', descending: true)
      //         .limit(1)
      //         .get();
      //
      //     String newPlanId;
      //     if (querySnapshot.docs.isNotEmpty) {
      //       final latestPlanId = querySnapshot.docs.first['planId'] as String;
      //       final latestNumber = int.parse(latestPlanId.split('-').last);
      //       final nextNumber = latestNumber + 1;
      //       newPlanId = 'INVRBGFAP-${nextNumber.toString().padLeft(4, '0')}';
      //     } else {
      //       // Start from 'INVRBFUTURE-0001' if no existing plans are found
      //       newPlanId = 'INVRBGFAP-0001';
      //     }
      //     paymentMode1 = 'Offline';
      //     print('paymentMode1 in check $paymentMode1');
      //     add(
      //       InvestmentEvent.payOnStore(PayOffline(
      //         id: '',
      //         planName: 'Gold Future Advance Plan',
      //         amount: (plan.amountPaid).toDouble(),
      //         planId: newPlanId,
      //         userId: AppUser.uniqueId.getOrCrash(),
      //         createdAt: DateTime.now().toIso8601String(),
      //         status: false,
      //       )),
      //     );
      //     // FocusScope.of(context).unfocus();
      //
      //     String planName = plan.name.toString();
      //     String planNameResult =
      //         planName.replaceAll("Value(Right(", "").replaceAll("))", "");
      //     String planContactNumber = plan.contactNumber.toString();
      //     String planContactNumberResult = planContactNumber
      //         .replaceAll("Value(Right(", "")
      //         .replaceAll("))", "");
      //     final notificationData = {
      //       'read': false,
      //       'time_stamp': FieldValue.serverTimestamp(),
      //       'title': 'New Gold Future Advance Plan has been created',
      //       'description':
      //           'New Gold Future Advance Plan has been created. Plan ID- ${newPlanId}, Customer Name: ${planNameResult}, Customer Phone Number: ${planContactNumberResult},',
      //     };
      //
      //     await FirebaseFirestore.instance
      //         .collection('admin_notification')
      //         .add(notificationData); // or .doc(pushKey).set(notificationData)
      //     toastMessage('Please visit the store to make the payment.');
      //
      //     final notificationData1 = {
      //       'read': false,
      //       'time_stamp': FieldValue.serverTimestamp(),
      //       'title':
      //           'Pay at counter request made for Rs.${(plan.amountPaid).toDouble()}',
      //       'description':
      //           'Pay at counter request made for Rs.${(plan.amountPaid).toDouble()}, Scheme Type: Gold Future Advance Plan, Plan ID- ${newPlanId}',
      //     };
      //
      //     await FirebaseFirestore.instance
      //         .collection('admin_notification')
      //         .add(notificationData1);
      //   },
      // );

      /// create plan first, then payment, if payment success make plan status to active
      /// along with adding trasaction history

      if (result != null) {
        paymentMode1 = result['paymentMode'];
      }

      print('result $result');
      print('paymentMode yehi h >>  $paymentMode1');
      if (paymentMode1 == 'Online') {
        // paymentStatus = await PaymentHandler.completer?.future;

        if (paymentStatus?.success ?? false) {
          print('paymentStatus if');
          AppDialogs.setLoadingDialog();
          final CollectionReference futureGoldSavingsPlan =
          FirebaseFirestore.instance
              .collection('future_gold_savings_plan');
          // Determine the next sequential planId

          final querySnapshot = await futureGoldSavingsPlan
              .orderBy('planId', descending: true)
              .limit(1)
              .get();

          String newPlanId;
          if (querySnapshot.docs.isNotEmpty) {
            final latestPlanId =
            querySnapshot.docs.first['planId'] as String;
            final latestNumber =
            int.parse(latestPlanId.split('-').last);
            final nextNumber = latestNumber + 1;
            newPlanId =
            'INVRBGFAP-${nextNumber.toString().padLeft(4, '0')}';
          } else {
            // Start from 'INVRBFUTURE-0001' if no existing plans are found
            newPlanId = 'INVRBGFAP-0001';
          }
          /// **Update Transaction History on Success**
          final FutureGoldSavingsPlan updatedPlan =
              plan.copyWith(transactionHistory: [
            TransactionHistory(
              transactionDate: DateTime.now(),
              amount: plan.amountPaid,
              balanceAmount: 0,
              totalAmount: plan.amountPaid,
              installmentPaying: 1,
              transactionId: paymentStatus!.paymentId!,
              paymentMethod: paymentStatus!.paymentMethod ?? 'Unknown',
              transactionType: paymentStatus!.transactionType ?? 'Unknown',
              status: 'Success',
              description: options['description'] as String,
              userId: AppUser.uniqueId.getOrCrash(),
              planId: newPlanId,
            )
          ]);

          Either<AppFailures, Unit> failureOrSuccess;
          failureOrSuccess = await investmentRepository
              .createFutureGoldSavingsPlan(updatedPlan);
          String planName = plan.name.toString();
          String planNameResult =
              planName.replaceAll("Value(Right(", "").replaceAll("))", "");
          String planContactNumber = plan.contactNumber.toString();
          String planContactNumberResult = planContactNumber
              .replaceAll("Value(Right(", "")
              .replaceAll("))", "");

          final notificationData1 = {
            'read': false,
            'time_stamp': FieldValue.serverTimestamp(),
            'title':
                'Online Payment made for Rs.${(plan.amountPaid * 100).toInt()}',
            'description':
                'Online Payment made for Rs.${(plan.amountPaid * 100).toInt()}, Scheme Type: Gold Future Advance Plan, Plan ID- ${newPlanId}',
          };

          await FirebaseFirestore.instance
              .collection('admin_notification')
              .add(notificationData1);

          final notificationData = {
            'read': false,
            'time_stamp': FieldValue.serverTimestamp(),
            'title': 'New Gold Future Advance Plan has been created',
            'description':
                'New Gold Future Advance Plan has been created. Plan ID- ${newPlanId}, Customer Name: ${planNameResult}, Customer Phone Number: ${planContactNumberResult},',
          };

          await FirebaseFirestore.instance
              .collection('admin_notification')
              .add(notificationData); // or .doc(pushKey).set(notificationData)
          AppDialogs.closeDialog();

          emit(
            state.copyWith(
              isLoading: false,
              responseFailureOrSuccessOption: optionOf(failureOrSuccess),
            ),
          );
          await Future.delayed(const Duration(seconds: 2));
          add(const InvestmentEvent.getMyInvestments());
        }
        else {
          print('paymentStatus else');
          // AppDialogs.closeDialog();
          AppDialogs.setMessageDialog("Payment Failed\nError Message: ${paymentStatus?.errorMessage}");
        }
      } else if (paymentMode1 == 'Offline') {
        print('else if $paymentMode1');
        AppDialogs.setLoadingDialog();

        /// **Update Transaction History on Success**
        final FutureGoldSavingsPlan updatedPlan =
            plan.copyWith(amountPaid: 0, transactionHistory: [
          TransactionHistory(
            transactionDate: DateTime.now(),
            amount: 0,
            // plan.amountPaid,
            balanceAmount: 0,
            totalAmount: 0,
            installmentPaying: 0,
            transactionId: 'Offline',
            paymentMethod: 'Offline',
            transactionType: 'Offline',
            status: 'Not Paid',
            description: 'Create Gold Future Advance Plan',
            userId: AppUser.uniqueId.getOrCrash(),
            planId: plan.id,
          )
        ]);

        Either<AppFailures, Unit> failureOrSuccess;
        failureOrSuccess =
            await investmentRepository.createFutureGoldSavingsPlan(updatedPlan);

        AppDialogs.closeDialog();

        emit(
          state.copyWith(
            isLoading: false,
            responseFailureOrSuccessOption: optionOf(failureOrSuccess),
          ),
        );
        await Future.delayed(const Duration(seconds: 2));
        add(const InvestmentEvent.getMyInvestments());
      }
    });

    on<_PayInstallmentOfFutureGoldSavingsPlan>((event, emit) async {
      AppDialogs.setLoadingDialog();

      emit(
        state.copyWith(
          isLoading: true,
          responseFailureOrSuccessOption: none(),
        ),
      );
      // Print all values of the EasyGoldSavingsPlan for debugging
      final plan = event.plan;

      if (!plan.isValid()) {
        AppDialogs.closeDialog();
        return;
      }

      String? status;
      bool planDateThreshold = false;

      if (DateTime.now().isAfter(
        plan.endDate,
      )) {
        planDateThreshold = true;
        status = 'Completed';
      } else if ((plan.balanceAmount - double.parse(event.amount)) <= 0 &&
          plan.isGoldPriceBooked) {
        status = 'Completed';
      } else {
        status = 'Active';
      }

      String orderId =
          await createOrderInRazorpay((double.parse(event.amount)).toInt());
      // if (orderId != 'null' || orderId != '' || orderId != 'error') {
      var options = {
        'order_id': orderId,
        'key': PaymentHandler.keyId,
        'currency': "INR",
        'amount': (double.parse(event.amount) * 1).toInt(),
        'name': 'RB Jewellers Customer App.',
        'description': 'Gold Future Advance Plan Installment',
        'retry': {'enabled': true, 'max_count': 1},
        'send_sms_hash': true,
        'prefill': {
          'contact': AppUser.phoneNumber.getOrCrash(),
          'email': AppUser.uniqueId.getOrCrash()
        },
        'external': {
          'wallets': ['paytm']
        }
      };

      /// create plan first, then payment, if payment success make plan status to active
      /// along with adding trasaction history

      /// **Start Payment and Await the Result**

      await PaymentHandler.startPayment(options);
      final PaymentStatus? paymentStatus =
          await PaymentHandler.completer?.future;
      if (paymentStatus?.success ?? false) {
        AppDialogs.setLoadingDialog();

        /// **Update Transaction History on Success**
        final List<TransactionHistory> currentTransactionHistory = [];
        currentTransactionHistory.addAll(plan.transactionHistory);
        if (!planDateThreshold) {
          // PaymentButton.startPayment();
          currentTransactionHistory.add(TransactionHistory(
            // transactionId: '${event.plan.transactionHistory.last.transactionId}1',
            transactionDate: DateTime.now(),
            amount: double.parse(event.amount),
            balanceAmount: !plan.isGoldPriceBooked
                ? 0
                : plan.totalPriceForBookedQty -
                    (plan.amountPaid + double.parse(event.amount)),
            totalAmount: plan.totalPriceForBookedQty,
            installmentPaying:
                plan.transactionHistory.last.installmentPaying + 1,
            paymentMethod: paymentStatus?.paymentMethod ?? 'Unknown',
            transactionType: paymentStatus?.transactionType ?? 'Unknown',
            status: 'Success',
            transactionId: paymentStatus!.paymentId!,
            description: options['description'] as String,
            userId: AppUser.uniqueId.getOrCrash(),
            planId: plan.id,
          ));
        }

        final FutureGoldSavingsPlan updatedPalnData = plan.copyWith(
            status: status,
            amountPaid: planDateThreshold
                ? plan.amountPaid
                : plan.amountPaid + double.parse(event.amount),
            balanceAmount: planDateThreshold
                ? plan.balanceAmount
                : !plan.isGoldPriceBooked
                    ? 0
                    : plan.totalPriceForBookedQty -
                        (plan.amountPaid + double.parse(event.amount)),
            noOfInstallmentsPaid: planDateThreshold
                ? plan.noOfInstallmentsPaid
                : plan.noOfInstallmentsPaid + 1,
            transactionHistory: currentTransactionHistory);

        Either<AppFailures, Unit> failureOrSuccess;
        failureOrSuccess = await investmentRepository
            .updateTransactionHistoryForFutureGoldSavingsPlans(updatedPalnData);

        final notificationData = {
          'read': false,
          'time_stamp': FieldValue.serverTimestamp(),
          'title': 'Online Payment made for Rs.${event.amount}',
          'description':
              'Online Payment made for Rs.${event.amount}, Scheme Type: Gold Future Advance Plan, Plan ID- ${plan.id}',
        };

        await FirebaseFirestore.instance
            .collection('admin_notification')
            .add(notificationData); // or .doc(pushKey).set(notificationData)

        AppDialogs.closeDialog();
        emit(
          state.copyWith(
            isLoading: true,
            responseFailureOrSuccessOption: optionOf(failureOrSuccess),
          ),
        );
        await Future.delayed(const Duration(seconds: 2));
        add(const InvestmentEvent.getMyInvestments());
      }
      else {
        AppDialogs.closeDialog();
        AppDialogs.setMessageDialog(
            "Payment Failed\nError Message: ${paymentStatus?.errorMessage}");
      }
      // }
    });

    on<_BookGoldPriceForFutureGold>((event, emit) async {
      AppDialogs.setLoadingDialog();

      emit(
        state.copyWith(
          isLoading: true,
          responseFailureOrSuccessOption: none(),
        ),
      );
      // Print all values of the EasyGoldSavingsPlan for debugging
      final plan = event.plan;

      if (!plan.isValid()) {
        AppDialogs.closeDialog();
        return;
      }

      final List<GoldBookingHistory> goldBookingHistory = [];
      goldBookingHistory.addAll(plan.goldBookingHistory);
      goldBookingHistory.add(GoldBookingHistory(
        transactionDate: DateTime.now(),
        bookedQty: double.parse(plan.goldQuantityBooked.toString()),
        goldRate: double.parse(plan.goldPrice.price22.toString()),
        totalAmount: plan.totalPriceForBookedQty,
        status: 'pending',
      ));

      final FutureGoldSavingsPlan updatedPalnData = plan.copyWith(
          goldBookingStatus: true,
          // balanceAmount: plan.totalPriceForBookedQty - plan.amountPaid,
          goldBookingHistory: goldBookingHistory);

      Either<AppFailures, Unit> failureOrSuccess;
      failureOrSuccess = await investmentRepository
          .bookGoldPricrForFutureGoldSavingsPlans(updatedPalnData);

      await Future.delayed(const Duration(seconds: 2));
      Either<AppFailures, Unit> failureOrSuccess1;
      failureOrSuccess1 = await investmentRepository
          .bookGoldPricrForFutureGoldSavingsPlans1(updatedPalnData);

      AppDialogs.closeDialog();
      emit(
        state.copyWith(
          isLoading: true,
          responseFailureOrSuccessOption: optionOf(failureOrSuccess),
        ),
      );

      await Future.delayed(const Duration(seconds: 2));
      add(const InvestmentEvent.getMyInvestments());
    });

/////
//////
    on<_PayOnStore>((event, emit) async {
      await investmentRepository.payOffline(event.data);

      final notificationData = {
        'read': false,
        'time_stamp': FieldValue.serverTimestamp(),
        'title': 'Pay at counter request made for Rs.${event.data.amount}',
        'description':
        'Pay at counter request made for Rs.${event.data.amount}, Scheme Type: ${event.data.planName}, Plan ID- ${event.data.planId}',
      };

      await FirebaseFirestore.instance
          .collection('admin_notification')
          .add(notificationData); // or .doc(pushKey).set(notificationData)
    });
  }

  Future<void> showPaymentSelectionBottomSheet(
      {required Function onPayOnline, required Function onPayOnStore}) async {
    await Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Choose Payment Method",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Column(
              children: [
                AppButtonWidget(
                  onTap: () {
                    onPayOnline();
                    Get.back(); // Close bottom sheet
                  },
                  buttonText: "Pay Online",
                ),
                thickSpace,
                AppButtonWidget(
                  onTap: () {
                    onPayOnStore();
                    Get.back(); // Close bottom sheet
                  },
                  color: Colors.red,
                  buttonText: "Pay at Counter",
                ),
              ],
            ),
          ],
        ),
      ),
      isDismissible: true,
      enableDrag: true,
    );
  }
}

Future<String> createOrderInRazorpay(int amount1) async {
  print('its working $amount1');
  try {
    final response = await http.post(
      Uri.parse("https://rbjewellers.vercel.app/api/create-order"),
      body: json.encode({"amount": int.parse(amount1.toString())}),
    );
    var data = jsonDecode(response.body.toString());

    print('response.statusCode>> ${response.statusCode}');
    print('data >> ${data}');
    if (response.statusCode == 200) {
      return data['orderId'];
    } else {
      return 'error';
    }
  } catch (e) {
    print('exception 123>> $e');
    return 'error';
  }
}
