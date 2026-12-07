import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:secondary_sales/core/common/connectivity/connectivity_cubit.dart';
import 'package:secondary_sales/core/common/connectivity/connectivity_state.dart';
import 'package:secondary_sales/core/di/service_locator.dart';
import 'package:secondary_sales/core/error/error_text.dart';
import 'package:secondary_sales/core/offline/presentation/widgets/offline_status_banner.dart';
import 'package:secondary_sales/core/presentation/smart/smart.dart';
import 'package:secondary_sales/core/routes/app_routes.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/features/leave/domain/entities/leave_application.dart';
import 'package:secondary_sales/features/leave/domain/entities/leave_type.dart';
import 'package:secondary_sales/features/leave/presentation/cubit/apply_leave_cubit.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// The leave application form. Online it is sent at once (and the server's "no" shows here);
/// offline it is saved on the phone and sent by itself later.
class ApplyLeavePage extends StatefulWidget {
  const ApplyLeavePage({super.key});

  @override
  State<ApplyLeavePage> createState() => _ApplyLeavePageState();
}

class _ApplyLeavePageState extends State<ApplyLeavePage> {
  late final ApplyLeaveCubit _cubit = sl<ApplyLeaveCubit>()..loadTypes();

  final _form = GlobalKey<FormState>();
  final _dates = TextEditingController();
  final _typeId = TextEditingController();
  final _reason = TextEditingController();
  final _notes = TextEditingController();
  final _emergency = TextEditingController();

  LeaveType? _type;
  DateTimeRange? _range;

  @override
  void dispose() {
    _cubit.close();
    for (final c in [_dates, _typeId, _reason, _notes, _emergency]) {
      c.dispose();
    }
    super.dispose();
  }

  int get _days => _range == null ? 0 : LeaveApplication.daysBetween(_range!.start, _range!.end);

  Future<void> _pickDates() async {
    final l = AppLocalizations.of(context)!;
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDateRangePicker(
      context: context,
      firstDate: today.subtract(const Duration(days: 30)),
      lastDate: today.add(const Duration(days: 365)),
      initialDateRange: _range,
      locale: Localizations.localeOf(context),
    );
    if (picked == null || !mounted) return;

    final format = DateFormat.yMMMd(l.localeName);
    setState(() {
      _range = picked;
      _dates.text = '${format.format(picked.start)} – ${format.format(picked.end)}';
    });
  }

  void _submit(ApplyLeaveState state) {
    final l = AppLocalizations.of(context)!;
    if (!(_form.currentState?.validate() ?? false)) return;

    final range = _range!;
    final manualType = state.types.isEmpty;
    _cubit.submit(
      LeaveApplication(
        leaveTypeId: manualType ? int.parse(_typeId.text.trim()) : _type!.id,
        leaveTypeName: manualType ? '${l.leaveTypeLabel} #${_typeId.text.trim()}' : _type!.name,
        fromDate: range.start,
        toDate: range.end,
        numberOfDays: _days,
        reason: _reason.text,
        notes: _notes.text,
        emergencyContact: _emergency.text,
      ),
    );
  }

  void _onState(BuildContext context, ApplyLeaveState state) {
    final l = AppLocalizations.of(context)!;
    switch (state.status) {
      case ApplyLeaveStatus.sent:
        SmartToast.success(context, l.leaveSent);
        Navigator.of(context).pop(true);
      case ApplyLeaveStatus.queued:
        SmartToast.info(context, l.leaveQueued);
        Navigator.of(context).pop(true);
      case ApplyLeaveStatus.failed:
        SmartToast.error(context, ErrorText.ofFailure(l, state.failure!));
      case ApplyLeaveStatus.editing:
      case ApplyLeaveStatus.submitting:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final offline = context.select<ConnectivityCubit, bool>((c) => c.state is ConnectivityOffline);

    return BlocConsumer<ApplyLeaveCubit, ApplyLeaveState>(
      bloc: _cubit,
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onState,
      builder: (context, state) {
        final submitting = state.status == ApplyLeaveStatus.submitting;

        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: SmartAppBar(
            title: l.leaveApplyTitle,
            actions: [
              SmartIconButton(
                icon: Icons.history_rounded,
                tooltip: l.leaveMyTitle,
                onPressed: () => Navigator.of(context).pushNamed(AppRoutes.leaveRequests),
              ),
              const SizedBox(width: UISpace.space3),
            ],
          ),
          body: Form(
            key: _form,
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                UISpace.paddingM,
                UISpace.space4,
                UISpace.paddingM,
                MediaQuery.paddingOf(context).bottom + UISpace.space8,
              ),
              children: [
                const OfflineStatusBanner(padding: EdgeInsets.only(bottom: UISpace.space4)),
                SmartCard(
                  icon: Icons.event_available_rounded,
                  title: l.leaveApplyTitle,
                  subtitle: offline ? l.leaveOfflineHint : l.leaveOnlineHint,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (state.types.isNotEmpty)
                        CompactDropdownWidget<LeaveType>(
                          labelText: l.leaveTypeLabel,
                          hintText: l.leaveTypeHint,
                          prefixIcon: Icons.category_outlined,
                          isRequired: true,
                          value: _type,
                          items: [
                            for (final type in state.types) DropdownMenuItem(value: type, child: Text(type.name)),
                          ],
                          onChanged: (type) => setState(() => _type = type),
                          validator: (type) => type == null ? l.leaveTypeRequired : null,
                        )
                      else if (state.typesLoading)
                        const LinearProgressIndicator(minHeight: 3)
                      else ...[
                        // No list (yet): the type's id, until ApiEndpoints.leaveTypes is the real path.
                        SmartTextField(
                          controller: _typeId,
                          label: l.leaveTypeIdLabel,
                          hint: '1',
                          prefixIcon: Icons.category_outlined,
                          isRequired: true,
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          validator: (value) => (value ?? '').trim().isEmpty ? l.leaveTypeRequired : null,
                        ),
                        const SizedBox(height: UISpace.space1),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                l.leaveTypesFailed,
                                style: text.bodySmall?.copyWith(color: AppColors.fgMuted),
                              ),
                            ),
                            SmartButton.ghost(label: l.retry, onPressed: _cubit.loadTypes),
                          ],
                        ),
                      ],
                      const SizedBox(height: UISpace.space4),
                      SmartTextField(
                        controller: _dates,
                        label: l.leaveDatesLabel,
                        hint: l.leaveDatesHint,
                        prefixIcon: Icons.date_range_rounded,
                        isRequired: true,
                        readOnly: true,
                        clearable: false,
                        onTap: _pickDates,
                        validator: (_) => _range == null ? l.leaveDatesRequired : null,
                      ),
                      if (_range != null) ...[
                        const SizedBox(height: UISpace.space2),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: SmartStatusChip(label: l.leaveDaysValue(_days), tone: SmartTone.brand),
                        ),
                      ],
                      const SizedBox(height: UISpace.space4),
                      SmartTextField(
                        controller: _reason,
                        label: l.leaveReasonLabel,
                        hint: l.leaveReasonHint,
                        prefixIcon: Icons.edit_note_rounded,
                        isRequired: true,
                        maxLines: 3,
                        maxLength: 500,
                        textInputAction: TextInputAction.newline,
                        validator: (value) => (value ?? '').trim().isEmpty ? l.leaveReasonRequired : null,
                      ),
                      const SizedBox(height: UISpace.space4),
                      SmartTextField(
                        controller: _notes,
                        label: l.leaveNotesLabel,
                        prefixIcon: Icons.sticky_note_2_outlined,
                        maxLines: 2,
                      ),
                      const SizedBox(height: UISpace.space4),
                      SmartTextField(
                        controller: _emergency,
                        label: l.leaveEmergencyLabel,
                        hint: l.leaveEmergencyHint,
                        prefixIcon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: UISpace.space6),
                SmartButton.primary(
                  label: offline ? l.leaveSaveOffline : l.leaveSubmit,
                  icon: offline ? Icons.save_alt_rounded : Icons.send_rounded,
                  loading: submitting,
                  onPressed: submitting ? null : () => _submit(state),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
