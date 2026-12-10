import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/routing/app_back.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/depth.dart';
import '../../../../core/widgets/image_header.dart';
import '../../domain/models/owner_vehicle_details.dart';
import '../../state/claim_flow_provider.dart';

const _indianStates = [
  'Andhra Pradesh', 'Arunachal Pradesh', 'Assam', 'Bihar', 'Chhattisgarh',
  'Goa', 'Gujarat', 'Haryana', 'Himachal Pradesh', 'Jharkhand',
  'Karnataka', 'Kerala', 'Madhya Pradesh', 'Maharashtra', 'Manipur',
  'Meghalaya', 'Mizoram', 'Nagaland', 'Odisha', 'Punjab',
  'Rajasthan', 'Sikkim', 'Tamil Nadu', 'Telangana', 'Tripura',
  'Uttar Pradesh', 'Uttarakhand', 'West Bengal',
  'Andaman and Nicobar Islands', 'Chandigarh', 'Dadra and Nagar Haveli and Daman and Diu',
  'Delhi', 'Jammu and Kashmir', 'Ladakh', 'Lakshadweep', 'Puducherry',
];

/// Port of `OwnerVehicleDetailsPage.jsx`.
class OwnerVehicleDetailsPage extends ConsumerStatefulWidget {
  const OwnerVehicleDetailsPage({super.key});

  @override
  ConsumerState<OwnerVehicleDetailsPage> createState() => _OwnerVehicleDetailsPageState();
}

class _OwnerVehicleDetailsPageState extends ConsumerState<OwnerVehicleDetailsPage> {
  final _ownerNameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();
  final _odometerController = TextEditingController();
  final _regNoController = TextEditingController();

  String? _state;
  DateTime? _registrationDate;

  final Map<String, String?> _errors = {};

  @override
  void dispose() {
    _ownerNameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _odometerController.dispose();
    _regNoController.dispose();
    super.dispose();
  }

  Future<void> _pickRegistrationDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _registrationDate ?? DateTime.now(),
      firstDate: DateTime(1990),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _registrationDate = picked;
        _errors['registrationDate'] = null;
      });
    }
  }

  bool _validate() {
    final email = _emailController.text.trim();
    final errors = <String, String?>{
      'ownerName': _ownerNameController.text.trim().isEmpty ? 'Owner name is required' : null,
      'mobile': !RegExp(r'^\d{10}$').hasMatch(_mobileController.text.trim()) ? 'Enter a valid 10-digit mobile' : null,
      // Email is optional (no asterisk in the design); validate only if filled.
      'email': email.isNotEmpty && !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email) ? 'Enter a valid email' : null,
      'odometer': _odometerController.text.trim().isEmpty ? 'Odometer reading is required' : null,
      'registrationNumber': _regNoController.text.trim().isEmpty ? 'Registration number is required' : null,
      'state': _state == null ? 'Select a state' : null,
      'registrationDate': _registrationDate == null ? 'Select registration date' : null,
    }..removeWhere((key, value) => value == null);

    setState(() {
      _errors
        ..clear()
        ..addAll(errors);
    });
    return errors.isEmpty;
  }

  void _submit() {
    if (!_validate()) return;

    final details = OwnerVehicleDetails(
      ownerName: _ownerNameController.text.trim(),
      mobile: _mobileController.text.trim(),
      email: _emailController.text.trim(),
      odometer: _odometerController.text.trim(),
      registrationNumber: _regNoController.text.trim().toUpperCase(),
      state: _state!,
      registrationDate: DateFormat('dd-MM-yyyy').format(_registrationDate!),
      product: 'Private Car',
      make: '',
      model: '',
      variant: '',
      manufacturingYear: '',
    );

    ref.read(claimFlowProvider.notifier).setOwnerVehicleDetails(details);
    context.go(AppRoutes.documentUpload);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF071A3C),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF123E86), // vivid blue, blends with header image bottom
              Color(0xFF0C2C60),
              Color(0xFF071A3C),
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: Column(
        children: [
          ImageHeader(
            asset: 'assets/images/hero/hdr_owner.png',
            onBack: () => appBack(context, AppRoutes.claimStart),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Entrance(
                child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1A52A6), Color(0xFF0C2E66)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFF3D9BF5), width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF2CB7FF).withValues(alpha: 0.55),
                      blurRadius: 28,
                      offset: const Offset(0, 8),
                      spreadRadius: -2,
                    ),
                  ],
                ),
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Field(
                    label: 'Owner Name',
                    placeholder: 'Enter owner name',
                    controller: _ownerNameController,
                    icon: Icons.person_outline,
                    error: _errors['ownerName'],
                    inputFormatterAllowed: Validators.isLettersOnly,
                  ),
                  _Field(
                    label: 'Mobile Number',
                    placeholder: 'Enter mobile number',
                    controller: _mobileController,
                    icon: Icons.phone_outlined,
                    error: _errors['mobile'],
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    prefixText: '+91',
                    inputFormatterAllowed: Validators.isDigitsOnly,
                  ),
                  _Field(
                    label: 'Email ID',
                    required: false,
                    placeholder: 'Enter email address',
                    controller: _emailController,
                    icon: Icons.mail_outline,
                    error: _errors['email'],
                    keyboardType: TextInputType.emailAddress,
                  ),
                  _Field(
                    label: 'Odometer Reading ( KM )',
                    placeholder: 'Enter odometer reading',
                    controller: _odometerController,
                    icon: Icons.speed_outlined,
                    suffixIcon: Icons.speed,
                    error: _errors['odometer'],
                    keyboardType: TextInputType.number,
                    inputFormatterAllowed: Validators.isDigitsOnly,
                  ),
                  _Field(
                    label: 'Registration Number',
                    placeholder: 'Enter registration number',
                    controller: _regNoController,
                    icon: Icons.description_outlined,
                    suffixIcon: Icons.directions_car,
                    error: _errors['registrationNumber'],
                    inputFormatterAllowed: Validators.isPlateChar,
                    textCapitalization: TextCapitalization.characters,
                  ),
                  _DropdownField(
                    label: 'Select State',
                    placeholder: 'Select state',
                    value: _state,
                    items: _indianStates,
                    icon: Icons.event_note_outlined,
                    error: _errors['state'],
                    onChanged: (v) => setState(() {
                      _state = v;
                      _errors['state'] = null;
                    }),
                  ),
                  _DateField(
                    label: 'Registration Date',
                    value: _registrationDate,
                    error: _errors['registrationDate'],
                    format: 'dd-MM-yyyy',
                    icon: Icons.event_outlined,
                    onTap: _pickRegistrationDate,
                  ),
                  const SizedBox(height: 12),
                  _ContinueButton(onTap: _submit),
                ],
              ),
              ),
              ),
            ),
          ),
          // Footer wave + shield (baked from reference design).
          Image.asset(
            'assets/images/hero/owner_footer.png',
            width: double.infinity,
            fit: BoxFit.fitWidth,
          ),
        ],
        ),
      ),
    );
  }
}

/// Circular gradient icon shown to the left of each field (design mockups).
class _CircleIcon extends StatelessWidget {
  const _CircleIcon(this.icon);
  final IconData icon;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2CB7FF), Color(0xFF0183FE)],
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: const Color(0xFF0183FE).withValues(alpha: 0.5), blurRadius: 12, offset: const Offset(0, 4), spreadRadius: -2),
        ],
      ),
      child: Icon(icon, color: Colors.white, size: 20),
    );
  }
}

/// Field label with a red asterisk for required fields.
Widget _fieldLabel(String label, {bool req = true}) => Text.rich(
      TextSpan(
        text: label,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white),
        children: req ? const [TextSpan(text: ' *', style: TextStyle(color: Color(0xFFFF5C5C)))] : const [],
      ),
    );

class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.placeholder,
    required this.controller,
    required this.icon,
    this.required = true,
    this.suffixIcon,
    this.error,
    this.keyboardType,
    this.maxLength,
    this.prefixText,
    this.inputFormatterAllowed,
    this.textCapitalization = TextCapitalization.none,
  });

  final String label;
  final String placeholder;
  final TextEditingController controller;
  final IconData icon;
  final bool required;
  final IconData? suffixIcon;
  final String? error;
  final TextInputType? keyboardType;
  final int? maxLength;
  final String? prefixText;
  final bool Function(String)? inputFormatterAllowed;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: const EdgeInsets.only(top: 2), child: _CircleIcon(icon)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _fieldLabel(label, req: required),
          const SizedBox(height: 5),
          TextField(
            controller: controller,
            keyboardType: keyboardType,
            maxLength: maxLength,
            textCapitalization: textCapitalization,
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 15),
            cursorColor: const Color(0xFF2CB7FF),
            inputFormatters: inputFormatterAllowed == null
                ? null
                : [
                    TextInputFormatter.withFunction((oldValue, newValue) {
                      if (newValue.text.isEmpty || inputFormatterAllowed!(newValue.text)) {
                        return newValue;
                      }
                      return oldValue;
                    }),
                  ],
            decoration: InputDecoration(
              hintText: placeholder,
              hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.55), fontSize: 14),
              // A plain `prefixText` stays hidden until the field is focused,
              // so an empty Mobile Number box showed no "+91" at all. A prefix
              // widget renders unconditionally.
              prefixIcon: prefixText == null
                  ? null
                  : Padding(
                      padding: const EdgeInsets.only(left: 14, right: 10),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            prefixText!,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const Icon(Icons.keyboard_arrow_down, size: 18, color: Color(0xFF8FB4D6)),
                          Container(width: 1, height: 20, margin: const EdgeInsets.only(left: 8), color: const Color(0x332CB7FF)),
                        ],
                      ),
                    ),
              prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
              suffixIcon: suffixIcon == null
                  ? null
                  : Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: Icon(suffixIcon, color: const Color(0xFF2CB7FF), size: 24),
                    ),
              suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
              counterText: '',
              filled: true,
              fillColor: const Color(0xFF071A33),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: error != null ? AppColors.statusPending : const Color(0x552CB7FF)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: error != null ? AppColors.statusPending : const Color(0x442CB7FF)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFF2CB7FF), width: 1.5),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(error!, style: const TextStyle(color: AppColors.statusPending, fontSize: 13)),
            ),
        ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DropdownField extends StatelessWidget {
  const _DropdownField({
    required this.label,
    required this.placeholder,
    required this.value,
    required this.items,
    required this.onChanged,
    required this.icon,
    this.error,
  });

  final String label;
  final String placeholder;
  final String? value;
  final List<String> items;
  final ValueChanged<String?> onChanged;
  final IconData icon;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: const EdgeInsets.only(top: 2), child: _CircleIcon(icon)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _fieldLabel(label),
          const SizedBox(height: 4),
          DropdownButtonFormField<String>(
            initialValue: value,
            isExpanded: true,
            dropdownColor: const Color(0xFF0C1F38),
            iconEnabledColor: const Color(0xFF8FB4D6),
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
            hint: Text(placeholder, style: TextStyle(color: Colors.white.withValues(alpha: 0.55), fontSize: 14)),
            icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF8FB4D6)),
            items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: onChanged,
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFF071A33),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: error != null ? AppColors.statusPending : const Color(0x442CB7FF)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: error != null ? AppColors.statusPending : const Color(0x442CB7FF)),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            ),
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(error!, style: const TextStyle(color: AppColors.statusPending, fontSize: 14)),
            ),
        ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onTap,
    required this.format,
    required this.icon,
    this.error,
  });

  final String label;
  final DateTime? value;
  final VoidCallback onTap;
  final String format;
  final IconData icon;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final text = value == null ? '' : DateFormat(format).format(value!);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: const EdgeInsets.only(top: 2), child: _CircleIcon(icon)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _fieldLabel(label),
          const SizedBox(height: 4),
          InkWell(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(
                color: const Color(0xFF071A33),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: error != null ? AppColors.statusPending : const Color(0x442CB7FF)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(text.isEmpty ? 'Select date' : text,
                      style: TextStyle(fontSize: 14, color: text.isEmpty ? Colors.white.withValues(alpha: 0.55) : AppColors.textPrimary)),
                  const Icon(Icons.calendar_month, size: 18, color: Color(0xFF2CB7FF)),
                ],
              ),
            ),
          ),
          if (text.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text('Selected: $text', style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
            ),
          if (error != null && text.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(error!, style: const TextStyle(color: AppColors.statusPending, fontSize: 14)),
            ),
        ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Continue" button matching the design: a wide blue-gradient pill with a
/// circular arrow badge and a trailing chevron.
class _ContinueButton extends StatelessWidget {
  const _ContinueButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 52,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFF0057FF), Color(0xFF0095FF), Color(0xFF00C2FF)],
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0095FF).withValues(alpha: 0.5),
              blurRadius: 18,
              offset: const Offset(0, 6),
              spreadRadius: -2,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.6),
              ),
              child: const Icon(Icons.arrow_forward, color: Colors.white, size: 16),
            ),
            const SizedBox(width: 10),
            const Text(
              'Continue',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right, color: Colors.white, size: 20),
          ],
        ),
      ),
    );
  }
}
