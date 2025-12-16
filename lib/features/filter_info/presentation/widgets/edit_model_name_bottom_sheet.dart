import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/translation_helper.dart';
import '../../../../core/widgets/custom_text_field.dart';

class EditModelNameBottomSheet extends StatefulWidget {
  final String initialName;
  final ValueChanged<String> onUpdate;

  const EditModelNameBottomSheet({
    super.key,
    required this.initialName,
    required this.onUpdate,
  });

  @override
  State<EditModelNameBottomSheet> createState() => _EditModelNameBottomSheetState();
}

class _EditModelNameBottomSheetState extends State<EditModelNameBottomSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(AppConstants.titleFontSize),
              topRight: Radius.circular(AppConstants.titleFontSize),
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                 Text(
                  Tr.editModelName,
                  style: const TextStyle(
                    fontSize: AppConstants.titleHomeSize,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: AppColors.textPrimary),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Divider(color: AppColors.border.withOpacity(0.5), height: 1),
            const SizedBox(height: AppConstants.defaultPadding),
             Text(
              Tr.name,
              style: const TextStyle(
                fontSize: AppConstants.defaultFontSize,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppConstants.smallPadding),
            CustomTextField(
              controller: _controller,
              hintText: widget.initialName,
              borderRadius: 12,
              fillColor: AppColors.white,
              focusedBorderColor: AppColors.primary,
              borderColor: AppColors.border.withOpacity(0.5),
              contentPadding: const EdgeInsets.symmetric(
                vertical: 14,
                horizontal: AppConstants.defaultPadding,
              ),
            ),
            const SizedBox(height: AppConstants.defaultPadding),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AppColors.border.withOpacity(0.5)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
                      ),
                      backgroundColor: const Color(0xFFF6F8FB),
                      foregroundColor: AppColors.textPrimary,
                    ),
                    child: Text(Tr.cancel),
                  ),
                ),
                const SizedBox(width: AppConstants.defaultPadding),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      final value = _controller.text.trim();
                      if (value.isNotEmpty) {
                        widget.onUpdate(value);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: AppColors.primary,
                      disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.5),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(Tr.update),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.defaultPadding),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


