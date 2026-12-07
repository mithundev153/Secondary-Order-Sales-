import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/app_bar/primary_app_bar_widget.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';

/// A v2 detail page's loading, error and empty states, under a plain app bar since there is no
/// header to show yet. The error state's body is usually a `DetailErrorView`.
class DetailPlainScaffold extends StatelessWidget {
  final String title;
  final Widget body;

  /// Keys the [Scaffold] like the loaded page's, so tests find the screen whatever state it is in.
  final Key? scaffoldKey;

  const DetailPlainScaffold({super.key, required this.title, required this.body, this.scaffoldKey});

  /// A spinner while the page loads.
  const DetailPlainScaffold.loading({super.key, required this.title, this.scaffoldKey})
    : body = const Center(child: CircularProgressIndicator());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      backgroundColor: AppColors.bg,
      appBar: PrimaryAppBarWidget(title: title, showBackButton: true),
      body: SafeArea(child: body),
    );
  }
}
