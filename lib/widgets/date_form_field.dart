import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/theme/ocean_theme.dart';
import 'package:myportofolio_mobile/widgets/labeled_field.dart';

// date picker 1990 sampai 10 tahun ke depan, null kalau dibatalkan
Future<DateTime?> pickDate(
  BuildContext context, {
  DateTime? initial,
  String? helpText,
}) {
  final now = DateTime.now();
  return showDatePicker(
    context: context,
    initialDate: initial ?? now,
    firstDate: DateTime(1990),
    lastDate: DateTime(now.year + 10),
    helpText: helpText,
  );
}

class DateFormField extends StatelessWidget {
  const DateFormField({
    super.key,
    required this.controller,
    required this.label,
    required this.onTap,
    required this.validator,
    this.isRequired = false,
    this.trailingIcon = false,
    this.onClear,
    this.clearTooltip = 'Hapus tanggal',
  });

  final TextEditingController controller;
  final String label;
  final VoidCallback onTap;
  final String? Function(String?) validator;
  final bool isRequired;

  final bool trailingIcon;
  final VoidCallback? onClear;
  final String clearTooltip;

  @override
  Widget build(BuildContext context) {
    final clear = onClear;
    return LabeledField(
      label: label,
      isRequired: isRequired,
      child: TextFormField(
        controller: controller,
        readOnly: true,
        onTap: onTap,
        decoration: oceanInputDecoration(
          radius: trailingIcon ? 22 : 16,
          hint: 'Pilih tanggal',
          prefixIcon: trailingIcon
              ? null
              : const Icon(Icons.calendar_today_outlined),
          suffixIcon: clear != null
              ? IconButton(
                  tooltip: clearTooltip,
                  icon: const Icon(Icons.clear),
                  onPressed: clear,
                )
              : (trailingIcon
                    ? const Icon(Icons.calendar_today_outlined)
                    : null),
        ),
        validator: validator,
      ),
    );
  }
}
