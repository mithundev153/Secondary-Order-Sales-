import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:primary_order/core/di/service_locator.dart';
import 'package:primary_order/core/error/error_text.dart';
import 'package:primary_order/core/presentation/smart/smart.dart';
import 'package:primary_order/core/routes/app_routes.dart';
import 'package:primary_order/core/theme/app_colors.dart';
import 'package:primary_order/core/utils/ui_spacing.dart';
import 'package:primary_order/features/secondary_order/domain/entities/secondary_order_entities.dart';
import 'package:primary_order/features/secondary_order/presentation/cubit/outlets_cubit.dart';
import 'package:primary_order/features/secondary_order/presentation/widgets/so_widgets.dart';
import 'package:primary_order/l10n/app_localizations.dart';

/// New order, step 1: which outlet it is for. Search by name, code, owner or market.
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

  /// The products page replaces this one, so back from products returns to where the order began.
  void _pick(Outlet outlet) => Navigator.of(context).pushReplacementNamed(AppRoutes.soProducts, arguments: outlet);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: SmartAppBar(title: l.soNewTitle, subtitle: l.soStepOutlet),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(UISpace.paddingM, UISpace.space3, UISpace.paddingM, UISpace.space2),
            child: SmartTextField(
              controller: _search,
              hint: l.soOutletSearchHint,
              prefixIcon: Icons.search_rounded,
              textInputAction: TextInputAction.search,
              onChanged: _onSearch,
              onSubmitted: _cubit.searchFor,
            ),
          ),
          Expanded(
            child: BlocBuilder<OutletsCubit, OutletsState>(
              bloc: _cubit,
              builder: (context, state) {
                if (state.loading && state.outlets.isEmpty) return const Center(child: CircularProgressIndicator());
                if (state.failure != null && state.outlets.isEmpty) {
                  return SmartErrorState(message: ErrorText.ofFailure(l, state.failure!), onRetry: _cubit.load);
                }
                if (state.outlets.isEmpty) {
                  return SmartEmptyState(icon: Icons.storefront_outlined, title: l.soNoOutlets, message: l.soNoOutletsBody);
                }
                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: _cubit.load,
                  child: AnimatedOpacity(
                    opacity: state.loading ? 0.55 : 1,
                    duration: const Duration(milliseconds: 180),
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        UISpace.paddingM,
                        UISpace.space2,
                        UISpace.paddingM,
                        MediaQuery.paddingOf(context).bottom + UISpace.space8,
                      ),
                      itemCount: state.outlets.length,
                      separatorBuilder: (_, _) => const SizedBox(height: UISpace.space3),
                      itemBuilder: (context, index) {
                        final outlet = state.outlets[index];
                        return SoOutletCard(outlet: outlet, onTap: () => _pick(outlet));
                      },
                    ),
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

/// An outlet: initials, name, code and market, owner and phone, and what it owes.
class SoOutletCard extends StatelessWidget {
  final Outlet outlet;
  final VoidCallback? onTap;

  /// Shown as a header on later steps ("Order for …"), with [onChange] instead of the chevron.
  final VoidCallback? onChange;

  const SoOutletCard({super.key, required this.outlet, this.onTap, this.onChange});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;

    return SmartCard(
      onTap: onTap,
      depth: onTap == null ? SmartDepth.low : SmartDepth.mid,
      padding: const EdgeInsets.all(UISpace.space3Half),
      child: Row(
        children: [
          SoProductBadge(name: outlet.name, categoryId: outlet.id),
          const SizedBox(width: UISpace.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  outlet.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800, color: AppColors.fgDefault),
                ),
                Text(
                  [outlet.code, if (outlet.market.isNotEmpty) outlet.market].join(' · '),
                  style: text.bodySmall?.copyWith(color: AppColors.fgMuted),
                ),
                if (outlet.owner.isNotEmpty || outlet.phone.isNotEmpty)
                  Text(
                    [outlet.owner, outlet.phone].where((s) => s.isNotEmpty).join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(color: AppColors.fgMuted),
                  ),
              ],
            ),
          ),
          const SizedBox(width: UISpace.space2),
          if (outlet.due > 0)
            SmartStatusChip(label: l.soDue(money(outlet.due)), tone: SmartTone.danger)
          else if (onTap != null)
            const Icon(Icons.chevron_right_rounded, color: AppColors.fgMuted),
          if (onChange != null) SmartButton.ghost(label: l.soChange, size: SmartButtonSize.sm, onPressed: onChange),
        ],
      ),
    );
  }
}
