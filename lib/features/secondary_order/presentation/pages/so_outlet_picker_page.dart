import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:secondary_sales/core/di/service_locator.dart';
import 'package:secondary_sales/core/error/error_text.dart';
import 'package:secondary_sales/core/presentation/smart/smart.dart';
import 'package:secondary_sales/core/routes/app_routes.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/features/secondary_order/domain/entities/secondary_order_entities.dart';
import 'package:secondary_sales/features/secondary_order/presentation/cubit/outlets_cubit.dart';
import 'package:secondary_sales/features/secondary_order/presentation/widgets/so_catalogue_widgets.dart';
import 'package:secondary_sales/features/secondary_order/presentation/widgets/so_widgets.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// Secondary order, first: which outlet it is for. The search pill (name, code, owner or market),
/// then the outlets as one grouped card — name, code and market, owner, and what it owes. A tap
/// opens the catalogue for it.
class SoOutletPickerPage extends StatefulWidget {
  const SoOutletPickerPage({super.key});

  @override
  State<SoOutletPickerPage> createState() => _SoOutletPickerPageState();
}

class _SoOutletPickerPageState extends State<SoOutletPickerPage> {
  late final OutletsCubit _cubit = sl<OutletsCubit>()..load();
  final _search = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    _cubit.close();
    super.dispose();
  }

  void _onSearch(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () => _cubit.searchFor(text));
  }

  void _clearSearch() {
    _debounce?.cancel();
    _search.clear();
    FocusScope.of(context).unfocus();
    _cubit.searchFor('');
  }

  /// The products page replaces this one, so back from products returns to where the order began.
  void _pick(Outlet outlet) => Navigator.of(context).pushReplacementNamed(AppRoutes.soProducts, arguments: outlet);

  BorderRadius _radius(int index, int count) {
    const corner = Radius.circular(UIRadius.radiusLg);
    if (count == 1) return UIRadius.lg;
    if (index == 0) return const BorderRadius.vertical(top: corner);
    if (index == count - 1) return const BorderRadius.vertical(bottom: corner);
    return BorderRadius.zero;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: PrimaryAppBarWidget(title: l.soNewTitle, subtitle: l.soPickOutlet),
      body: Column(
        children: [
          SearchFieldWidget<void>(
            controller: _search,
            hintText: l.soOutletSearchHint,
            onChanged: _onSearch,
            onSubmitted: _cubit.searchFor,
            onClear: _clearSearch,
          ),
          Expanded(
            child: BlocBuilder<OutletsCubit, OutletsState>(
              bloc: _cubit,
              builder: (context, state) {
                if (state.loading && state.outlets.isEmpty) return const SkeletonList();
                if (state.failure != null && state.outlets.isEmpty) {
                  return SoMessageView(
                    message: ErrorText.ofFailure(l, state.failure!),
                    icon: Icons.error_outline_rounded,
                    action: GhostButtonWidget(text: l.retry, size: ButtonSize.sm, onPressed: _cubit.load),
                  );
                }
                if (state.outlets.isEmpty) {
                  return SoMessageView(message: l.soNoOutlets, icon: Icons.storefront_outlined);
                }
                final outlets = state.outlets;
                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: _cubit.load,
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: EdgeInsets.fromLTRB(
                      UISpace.paddingM,
                      UISpace.space2,
                      UISpace.paddingM,
                      MediaQuery.paddingOf(context).bottom + UISpace.space8,
                    ),
                    itemCount: outlets.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 2),
                    itemBuilder: (context, index) {
                      final outlet = outlets[index];
                      return OrderListCardWidget(
                        groupedRadius: _radius(index, outlets.length),
                        leadingIcon: Icons.storefront_outlined,
                        leadingColor: AppColors.success,
                        title: outlet.name,
                        subtitle: [outlet.code, outlet.market].where((part) => part.isNotEmpty).join(' · '),
                        metaText: outlet.owner.isEmpty ? null : outlet.owner,
                        amountText: outlet.due > 0 ? money(outlet.due) : null,
                        statusLabel: outlet.due > 0 ? l.soDueLabel : null,
                        statusColor: outlet.due > 0 ? AppColors.warning : null,
                        onTap: () => _pick(outlet),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
