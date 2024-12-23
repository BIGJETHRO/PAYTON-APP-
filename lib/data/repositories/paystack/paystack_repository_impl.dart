import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:payton/constants/error_strings.dart';
import 'package:payton/core/failures/failures.dart';
import 'package:payton/core/network/network_info.dart';
import 'package:payton/core/runner/service.dart';
import 'package:payton/data/repositories/paystack/paystack_repository_abstract.dart';
import 'package:payton/data/sources/paystack/paystack_remote_abstract.dart';
import 'package:payton/models/paystack/items/paystack_initialize_item.dart';
import 'package:payton/models/paystack/paystack_auth_response.dart';
import 'package:payton/providers/network_provider.dart';
import 'package:payton/providers/source_provider.dart';

class PaystackRepositoryImpl implements PaystackRepository {
  final NetworkInfo _networkInfo;
  final PaystackRemoteDataSource _paystackRemoteSource;

  PaystackRepositoryImpl({required Ref ref})
      : _paystackRemoteSource = ref.read(paystackSourceProvider),
        _networkInfo = ref.read(networkInfoProvider);

//********** Initialize Paystaack **********************/
  @override
  Future<Either<Failure, PaystackAuthResponse>> initializePaystack(
      {required PaystackIntializeItem data}) async {
    ServiceRunner<Failure, PaystackAuthResponse> sR =
        ServiceRunner(_networkInfo);

    return sR.tryRemoteandCatch(
      call: _paystackRemoteSource
          .initializePaystack(payStackIntializeItem: data)
          .then((value) async {
        return value;
      }),
      errorTitle: ErrorStrings.REGISTER_ERROR,
    );
  }
}
