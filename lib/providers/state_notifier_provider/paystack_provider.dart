import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:payton/state/paystack/paystack_notifier.dart';
import 'package:payton/state/paystack/paystack_state.dart';

//**************** CREATE PIN NOTIFIER PROVIDER  **********************//
final payStackNotifierProvider =
    StateNotifierProvider<PaystackStateNotifier, PaystackState>(
  (ref) => PaystackStateNotifier(ref),
);