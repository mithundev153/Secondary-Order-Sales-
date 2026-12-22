import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:gbserp/core/di/service_locator.dart';
import 'package:gbserp/core/error/error_text.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/features/customer_request/domain/entities/customer_request.dart';
import 'package:gbserp/features/customer_request/presentation/cubit/customer_request_cubits.dart';
import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';
import 'package:gbserp/features/sales_order/presentation/widgets/order_attachments_card.dart';
import 'package:gbserp/l10n/app_localizations.dart';

/// "New customer": a salesperson asks for a customer that isn't in Odoo yet — the shop's name,
/// mobile, address, functional units and customer type, a photo of the shop and its documents.
/// It goes to Odoo waiting for an admin's approval (offline, when the phone is online). Pops with
/// true once sent.
class CustomerRequestFormPage extends StatefulWidget {
  const CustomerRequestFormPage({super.key});

  @override
  State<CustomerRequestFormPage> createState() => _CustomerRequestFormPageState();
}

class _CustomerRequestFormPageState extends State<CustomerRequestFormPage> {
  late final CustomerRequestFormCubit _cubit = sl<CustomerRequestFormCubit>()..start();
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _contact = TextEditingController();
  final _mobile = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _street = TextEditingController();
  final _city = TextEditingController();
  final _note = TextEditingController();
  final Set<int> _units = {};
  int? _type;
  OrderAttachment? _photo;
  final List<OrderAttachment> _documents = [];

  /// Looking for the same customer in Odoo, before sending.
  bool _checking = false;

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _phoneChars = RegExp(r'^\+?[0-9 ().-]+$');

  /// A Bangladesh mobile once spaces and dashes are gone: 01XXXXXXXXX, with +880 / 880 optional.
  static final _bdMobile = RegExp(r'^(?:\+?88)?(01[3-9]\d{8})$');

  static String _compact(String value) => value.replaceAll(RegExp(r'[\s().-]'), '');

  /// "01712-345678" → "+8801712345678".
  static String _mobileForOdoo(String value) {
    final match = _bdMobile.firstMatch(_compact(value.trim()));
    return match == null ? value.trim() : '+88${match.group(1)}';
  }

  @override
  void dispose() {
    for (final c in [_name, _contact, _mobile, _phone, _email, _street, _city, _note]) {
      c.dispose();
    }
    _cubit.close();
    super.dispose();
  }

  Future<void> _takePhoto(ImageSource source) async {
    final photo = await ImagePicker().pickImage(source: source, imageQuality: 70, maxWidth: 1600);
    if (photo == null || !mounted) return;
    final size = await photo.length();
    setState(() => _photo = OrderAttachment(path: photo.path, name: photo.name, size: size));
  }

  CustomerRequest get _request => CustomerRequest(
    name: _name.text.trim(),
    contactPerson: _contact.text.trim(),
    mobile: _mobileForOdoo(_mobile.text),
    phone: _phone.text.trim(),
    email: _email.text.trim(),
    street: _street.text.trim(),
    city: _city.text.trim(),
    functionalUnitIds: [..._units],
    customerTypeId: _type,
    note: _note.text.trim(),
    photo: _photo,
    documents: [..._documents],
  );

  Future<void> _send() async {
    FocusScope.of(context).unfocus();
    final l = AppLocalizations.of(context)!;
    final options = _cubit.state.options;
    if (!(_form.currentState?.validate() ?? false)) {
      SmartToast.warning(context, l.customerRequestFix);
      return;
    }
    if (options.functionalUnits.isNotEmpty && _units.isEmpty) {
      SmartToast.warning(context, l.customerRequestPickUnit);
      return;
    }
    if (options.customerTypes.isNotEmpty && _type == null) {
      SmartToast.warning(context, l.customerRequestPickType);
      return;
    }
    final request = _request;

    // Already in Odoo? Say so before a second record is made. One spinner, on the button, from
    // here until sent.
    setState(() => _checking = true);
    final similar = await _cubit.similar(request);
    if (!mounted) return;
    if (similar.isNotEmpty) {
      setState(() => _checking = false);
      final list = [
        for (final c in similar.take(3))
          '• ${c.name}${c.code.isEmpty ? '' : ' [${c.code}]'}'
              '${c.mobile.isEmpty ? '' : ' · ${c.mobile}'}'
              '${c.salesperson.isEmpty ? '' : ' · ${c.salesperson}'}'
              '${c.archived ? ' (${l.customerRequestWaiting})' : ''}',
      ].join('\n');
      final go = await SmartDialog.confirm(
        context: context,
        icon: Icons.people_alt_outlined,
        tone: SmartTone.warning,
        title: l.customerRequestSimilarTitle,
        message: l.customerRequestSimilarMessage(list),
        confirmText: l.customerRequestSendAnyway,
        cancelText: l.cancel,
      );
      if (!(go ?? false) || !mounted) return;
    }
    await _cubit.send(request);
    if (mounted) setState(() => _checking = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return BlocConsumer<CustomerRequestFormCubit, CustomerRequestFormState>(
      bloc: _cubit,
      listenWhen: (a, b) => a.failure != b.failure || a.sent != b.sent,
      listener: (context, state) {
        if (state.failure case final failure?) SmartToast.error(context, ErrorText.ofFailure(l, failure));
        switch (state.sent) {
          case CustomerRequestSent.sent:
            SmartToast.success(context, l.customerRequestSent);
            Navigator.of(context).pop(true);
          case CustomerRequestSent.onPhone:
            SmartToast.info(context, l.customerRequestOnPhone);
            Navigator.of(context).pop(true);
          case null:
            break;
        }
      },
      builder: (context, state) {
        final options = state.options;
        final busy = state.sending || _checking;
        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: PrimaryAppBarWidget(title: l.customerRequestTitle),
          body: SafeArea(
            top: false,
            child: Form(
              key: _form,
              child: ListView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(UISpace.paddingM, UISpace.space4, UISpace.paddingM, UISpace.space8),
                children: [
                  // How it works, in one line.
                  Container(
                    padding: const EdgeInsets.all(UISpace.space3),
                    decoration: BoxDecoration(color: SmartTone.info.soft, borderRadius: UIRadius.lg),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.verified_user_outlined, color: SmartTone.info.ink, size: 20),
                        const SizedBox(width: UISpace.space2),
                        Expanded(child: BodySmall(l.customerRequestHowItWorks, color: SmartTone.info.ink)),
                      ],
                    ),
                  ),
                  const SizedBox(height: UISpace.space4),

                  // --- The customer
                  DashboardSectionCard(
                    title: l.customerRequestAbout,
                    spacing: UISpace.space3,
                    children: [
                      SmartTextField(
                        controller: _name,
                        label: l.customerRequestName,
                        hint: l.customerRequestNameHint,
                        prefixIcon: Icons.storefront_outlined,
                        isRequired: true,
                        enabled: !busy,
                        textInputAction: TextInputAction.next,
                        validator: (v) => (v ?? '').trim().length < 3 ? l.customerRequestNameRequired : null,
                      ),
                      SmartTextField(
                        controller: _contact,
                        label: l.customerRequestContact,
                        prefixIcon: Icons.person_outline_rounded,
                        enabled: !busy,
                        textInputAction: TextInputAction.next,
                      ),
                      if (options.customerTypes.isNotEmpty) ...[
                        Caption(l.customerRequestType, color: AppColors.fgMuted),
                        Wrap(
                          spacing: UISpace.space2,
                          runSpacing: UISpace.space2,
                          children: [
                            for (final t in options.customerTypes)
                              ChoiceChip(
                                label: Text(t.name),
                                selected: _type == t.id,
                                onSelected: busy ? null : (on) => setState(() => _type = on ? t.id : null),
                              ),
                          ],
                        ),
                      ],
                      if (options.functionalUnits.isNotEmpty) ...[
                        Caption(l.customerRequestUnits, color: AppColors.fgMuted),
                        Wrap(
                          spacing: UISpace.space2,
                          runSpacing: UISpace.space2,
                          children: [
                            for (final u in options.functionalUnits)
                              FilterChip(
                                label: Text(u.name),
                                selected: _units.contains(u.id),
                                onSelected: busy
                                    ? null
                                    : (on) => setState(() => on ? _units.add(u.id) : _units.remove(u.id)),
                              ),
                          ],
                        ),
                      ],
                      if (state.loading) const LinearProgressIndicator(minHeight: 2),
                    ],
                  ),
                  const SizedBox(height: UISpace.space4),

                  // --- Contact
                  DashboardSectionCard(
                    title: l.customerRequestContactCard,
                    spacing: UISpace.space3,
                    children: [
                      SmartTextField(
                        controller: _mobile,
                        label: l.profileMobile,
                        hint: '01712345678',
                        helper: l.profileMobileHelper,
                        prefixIcon: Icons.phone_iphone_rounded,
                        keyboardType: TextInputType.phone,
                        maxLength: 17,
                        isRequired: true,
                        enabled: !busy,
                        textInputAction: TextInputAction.next,
                        validator: (v) {
                          final value = (v ?? '').trim();
                          if (value.isEmpty) return l.customerRequestMobileRequired;
                          return _bdMobile.hasMatch(_compact(value)) ? null : l.profileMobileInvalid;
                        },
                      ),
                      SmartTextField(
                        controller: _phone,
                        label: l.dashboardAccountPhone,
                        hint: '02-9123456',
                        prefixIcon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        enabled: !busy,
                        textInputAction: TextInputAction.next,
                        validator: (v) {
                          final value = (v ?? '').trim();
                          if (value.isEmpty) return null;
                          final digits = value.replaceAll(RegExp(r'\D'), '').length;
                          return _phoneChars.hasMatch(value) && digits >= 6 && digits <= 15 ? null : l.profilePhoneInvalid;
                        },
                      ),
                      SmartTextField(
                        controller: _email,
                        label: l.profileEmail,
                        prefixIcon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        enabled: !busy,
                        textInputAction: TextInputAction.next,
                        validator: (v) {
                          final value = (v ?? '').trim();
                          return value.isEmpty || _emailPattern.hasMatch(value) ? null : l.profileEmailInvalid;
                        },
                      ),
                      SmartTextField(
                        controller: _street,
                        label: l.customerRequestStreet,
                        hint: l.customerRequestStreetHint,
                        prefixIcon: Icons.location_on_outlined,
                        isRequired: true,
                        enabled: !busy,
                        maxLines: 2,
                        textInputAction: TextInputAction.next,
                        validator: (v) => (v ?? '').trim().isEmpty ? l.customerRequestStreetRequired : null,
                      ),
                      SmartTextField(
                        controller: _city,
                        label: l.customerRequestCity,
                        hint: l.customerRequestCityHint,
                        prefixIcon: Icons.location_city_outlined,
                        isRequired: true,
                        enabled: !busy,
                        textInputAction: TextInputAction.next,
                        validator: (v) => (v ?? '').trim().isEmpty ? l.customerRequestCityRequired : null,
                      ),
                    ],
                  ),
                  const SizedBox(height: UISpace.space4),

                  // --- Shop photo
                  DashboardSectionCard(
                    title: l.customerRequestPhoto,
                    spacing: UISpace.space3,
                    children: [
                      Caption(l.customerRequestPhotoHint, color: AppColors.fgMuted),
                      if (_photo case final photo?)
                        Stack(
                          children: [
                            ClipRRect(
                              borderRadius: UIRadius.lg,
                              child: Image.file(
                                File(photo.path),
                                height: 180,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                cacheWidth: 900,
                              ),
                            ),
                            Positioned(
                              top: UISpace.space2,
                              right: UISpace.space2,
                              child: IconButton.filledTonal(
                                tooltip: l.salesRemove,
                                icon: const Icon(Icons.close_rounded),
                                onPressed: busy ? null : () => setState(() => _photo = null),
                              ),
                            ),
                          ],
                        ),
                      Row(
                        children: [
                          Expanded(
                            child: SmartButton.outline(
                              label: l.salesTakePhoto,
                              icon: Icons.photo_camera_outlined,
                              onPressed: busy ? null : () => _takePhoto(ImageSource.camera),
                            ),
                          ),
                          const SizedBox(width: UISpace.space2),
                          Expanded(
                            child: SmartButton.outline(
                              label: l.customerRequestGallery,
                              icon: Icons.photo_library_outlined,
                              onPressed: busy ? null : () => _takePhoto(ImageSource.gallery),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: UISpace.space4),

                  // --- Documents
                  OrderAttachmentsCard(
                    title: l.customerRequestDocuments,
                    hint: l.customerRequestDocumentsHint,
                    files: _documents,
                    onAdd: (f) => setState(() => _documents.add(f)),
                    onRemove: (f) => setState(() => _documents.remove(f)),
                  ),
                  const SizedBox(height: UISpace.space4),

                  // --- Note
                  DashboardSectionCard(
                    title: l.customerRequestNote,
                    spacing: UISpace.space3,
                    children: [
                      SmartTextField(
                        controller: _note,
                        hint: l.customerRequestNoteHint,
                        prefixIcon: Icons.notes_rounded,
                        enabled: !busy,
                        maxLines: 3,
                      ),
                    ],
                  ),
                  const SizedBox(height: UISpace.space5),
                  SmartButton.primary(
                    label: l.customerRequestSend,
                    icon: Icons.send_rounded,
                    loading: busy,
                    onPressed: busy ? null : _send,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
