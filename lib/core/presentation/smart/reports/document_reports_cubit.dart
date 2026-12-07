import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:secondary_sales/core/common/domain/entities/document_report.dart';
import 'package:secondary_sales/core/error/failures.dart';
import 'package:secondary_sales/core/presentation/smart/reports/document_reports_state.dart';

/// Downloads [report] to the device and gives the saved PDF's path — a feature's own download use
/// case, bound to the record the reports belong to.
typedef DocumentReportDownload = Future<Either<Failure, String>> Function(DocumentReportEntity report);

/// Fetches the reports sheet's reports one at a time, through the feature's [download].
class DocumentReportsCubit extends Cubit<DocumentReportsState> {
  final DocumentReportDownload download;

  DocumentReportsCubit({required this.download}) : super(const DocumentReportsState());

  /// The saved PDF for [report]: the copy already fetched while the sheet has been open, or a fresh
  /// download. Null, with nothing fetched, while another report is still downloading.
  Future<Either<Failure, String>?> fetch(DocumentReportEntity report) async {
    final saved = state.savedPaths[report.type];
    if (saved != null) return Right(saved);
    if (state.isBusy) return null;

    emit(state.copyWith(downloadingType: () => report.type));
    final result = await download(report);
    if (isClosed) return result;

    emit(
      state.copyWith(
        downloadingType: () => null,
        savedPaths: result.fold((_) => null, (path) => {...state.savedPaths, report.type: path}),
      ),
    );
    return result;
  }
}
