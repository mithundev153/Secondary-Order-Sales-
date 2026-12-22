import 'package:equatable/equatable.dart';

/// The reports sheet: which report is downloading, and where the ones fetched while it has been
/// open were saved.
class DocumentReportsState extends Equatable {
  /// The `type` of the report downloading now. One downloads at a time.
  final String? downloadingType;

  /// Saved PDFs by report `type`, so opening one again needs no second download.
  final Map<String, String> savedPaths;

  const DocumentReportsState({this.downloadingType, this.savedPaths = const {}});

  bool get isBusy => downloadingType != null;

  DocumentReportsState copyWith({
    String? Function()? downloadingType,
    Map<String, String>? savedPaths,
  }) {
    return DocumentReportsState(
      downloadingType: downloadingType != null ? downloadingType() : this.downloadingType,
      savedPaths: savedPaths ?? this.savedPaths,
    );
  }

  @override
  List<Object?> get props => [downloadingType, savedPaths];
}
