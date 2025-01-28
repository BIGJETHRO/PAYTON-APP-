
import 'package:payton/screens/onboarding/authen_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


/// A `StateNotifier` to manage bank details.
class BankDetailsNotifier extends StateNotifier<BankResponseModel?> {
  BankDetailsNotifier() : super(null);

  /// Update bank details.
  void updateBankDetails(BankResponseModel details) {
    print("Updating bank details: ${details.toString()}");
    state = details;
  }

  /// Clear bank details.
  void clearBankDetails() {
    state = null;
  }
}

/// Create a `StateNotifierProvider` for `BankDetailsNotifier`.
final bankDetailsProvider =
StateNotifierProvider<BankDetailsNotifier, BankResponseModel?>((ref) {
  return BankDetailsNotifier();
});

