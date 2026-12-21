import 'package:flutter/material.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';

/// The round filter button beside a search bar, as on the Orders & Deliveries (product
/// performance) page. While filters are applied its ring and icon turn brand blue and a dot shows
/// in its corner. Always solid white, so it reads on the dashboard's blue header too.
class SearchFilterButton extends StatelessWidget {
  /// Whether any filter is applied.
  final bool active;
  final VoidCallback? onTap;

  /// The button's diameter; the search field beside it is as tall (`SearchFieldWidget.height`).
  final double size;

  /// What a screen reader calls it; the platform's "Search" label when null.
  final String? label;

  const SearchFilterButton({
    super.key,
    this.active = false,
    this.onTap,
    this.size = UISpace.space12,
    this.label,
  });

  static const double _dot = UISpace.space2;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: active,
      label: label ?? MaterialLocalizations.of(context).searchFieldLabel,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: active ? AppColors.primarySoft : AppColors.bgDefault,
            shape: BoxShape.circle,
            border: Border.all(color: active ? AppColors.primary : AppColors.borderDefault, width: active ? 1.5 : 1),
            boxShadow: const [BoxShadow(color: Color(0x0D0F172A), blurRadius: 14, offset: Offset(0, 4))],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(Icons.tune_rounded, color: active ? AppColors.primary : AppColors.fgDefault),
              if (active)
                const Positioned(
                  top: UISpace.space2Half,
                  right: UISpace.space2Half,
                  child: SizedBox.square(
                    dimension: _dot,
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
