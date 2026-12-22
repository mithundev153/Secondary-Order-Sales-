import 'package:dartz/dartz.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/features/customer_request/domain/entities/customer_request.dart';

abstract class CustomerRequestRepository {
  Future<Either<Failure, CustomerRequestOptions>> getOptions();
  Future<Either<Failure, List<SimilarCustomer>>> findSimilar({required String name, required String mobile});
  Future<Either<Failure, CustomerRequestSent>> send(CustomerRequest request);
  Future<Either<Failure, List<RequestedCustomer>>> myRequests();
}
