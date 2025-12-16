import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sparkle/core/constants/app_images.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/translation_helper.dart';
import '../../../../core/utils/status_bar_util.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/models/complaint_model.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/clarity_service.dart';
import '../controllers/support_controller.dart';

class SupportView extends GetView<SupportController> {
  const SupportView({super.key});

  @override
  Widget build(BuildContext context) {
    StatusBarUtil.setStatusBarStyle();
    
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.defaultPadding,
            vertical: AppConstants.defaultPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    Tr.support,
                    style: const TextStyle(
                      fontSize: AppConstants.titleHomeSize,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      AnalyticsService.to.logEvent('add_ticket_header_clicked');
                      ClarityService.to.trackEvent('add_ticket_header_clicked');
                      Get.toNamed('/support-second');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.defaultPadding,
                        vertical: AppConstants.smallPadding,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
                      ),
                      elevation: 0
                    ),
                    child: Text(
                      Tr.addTicket,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.defaultPadding),
                Expanded(
                  child: Obx(() => _buildContent(context)),
                ),
            ],
          ),
        ),
      ),
    );
  }


  Widget _buildContent(BuildContext context) {
    if (controller.complaints.isEmpty) {
      return _buildEmptyState(context);
    } else {
      return _buildComplaintsList(context);
    }
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppConstants.largeRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildImage(),
            const SizedBox(height: AppConstants.largePadding),
            _buildEmptyStateText(),
            const SizedBox(height: AppConstants.extraLargePadding),
            _buildRaiseTicketButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildComplaintsList(BuildContext context) {
    return ListView.builder(
      itemCount: controller.complaints.length,
      itemBuilder: (context, index) {
        final complaint = controller.complaints[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: AppConstants.defaultPadding),
          child: _buildComplaintCard(complaint),
        );
      },
    );
  }

  Widget _buildComplaintCard(ComplaintModel complaint) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppConstants.extraLargeRadius),
        border: Border.all(color: AppColors.border.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: AppColors.border.withOpacity(0.1),
            spreadRadius: 0,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    complaint.productName,
                    style: const TextStyle(
                      fontSize: AppConstants.mediumFontSize,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.smallPadding,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: complaint.isActive 
                        ? AppColors.success.withOpacity(0.1)
                        : AppColors.grey.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppConstants.smallRadius),
                  ),
                  child: Text(
                    complaint.status,
                    style: TextStyle(
                      fontSize: AppConstants.defaultFontSize,
                      fontWeight: FontWeight.w500,
                      color: complaint.isActive 
                          ? AppColors.success
                          : AppColors.greyDark,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.smallPadding),
            
            // Problem Section
            Text(
              Tr.problem,
              style: const TextStyle(
                fontSize: AppConstants.smallFontSize,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              complaint.problem,
              style: const TextStyle(
                fontSize: AppConstants.defaultFontSize,
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: AppConstants.smallPadding),
            
            // Service Type Section
            Text(
              Tr.serviceType,
              style: const TextStyle(
                fontSize: AppConstants.smallFontSize,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              complaint.serviceType,
              style: const TextStyle(
                fontSize: AppConstants.defaultFontSize,
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: AppConstants.smallPadding),

            // Separator
            Container(
              height: 1,
              color: AppColors.borderLight,
            ),
            const SizedBox(height: AppConstants.smallPadding),
            
            // Footer Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  complaint.date,
                  style: const TextStyle(
                    fontSize: AppConstants.smallFontSize,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 4,
                      height: 4,
                      decoration: const BoxDecoration(
                        color: AppColors.textSecondary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '#${complaint.id}',
                      style: const TextStyle(
                        fontSize: AppConstants.smallFontSize,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImage(){
    return Image.asset(AppImages.ticket,scale: 4,);
  }
  Widget _buildEmptyStateText() {
    return Column(
      children: [
        Text(
          Tr.noComplaintsFound,
          style: const TextStyle(
            fontSize: AppConstants.largeFontSize,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppConstants.smallPadding),
        Text(
          Tr.noComplaintsDescription,
          style: const TextStyle(
            fontSize: AppConstants.defaultFontSize,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w400
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildRaiseTicketButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          AnalyticsService.to.logEvent('raise_ticket_clicked');
          ClarityService.to.trackEvent('raise_ticket_clicked');
          _showRaiseTicketBottomSheet(context);
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          padding: const EdgeInsets.symmetric(
            vertical: AppConstants.defaultPadding,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
          ),
        ),
        child: Text(
          Tr.raiseTicket,
          style: const TextStyle(
            fontSize: AppConstants.mediumFontSize,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  void _showRaiseTicketBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppConstants.extraLargeRadius),
          ),
        ),
        child: SafeArea(
          child: _buildRaiseTicketForm(context),
        ),
      ),
    );
  }

  Widget _buildRaiseTicketForm(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildBottomSheetHeader(context),
          const SizedBox(height: AppConstants.largePadding),
          _buildDeviceDropdown(),
          const SizedBox(height: AppConstants.defaultPadding),
          _buildProblemDropdown(),
          const SizedBox(height: AppConstants.defaultPadding),
          _buildCommentField(),
          const Spacer(),
          _buildActionButtons(context),
        ],
      ),
    );
  }

  Widget _buildBottomSheetHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          Tr.raiseTicket,
          style: const TextStyle(
            fontSize: AppConstants.largeFontSize,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        GestureDetector(
          onTap: () {
            AnalyticsService.to.logEvent('raise_ticket_dialog_closed');
            ClarityService.to.trackEvent('raise_ticket_dialog_closed');
            Navigator.pop(context);
          },
          child: const Icon(
            Icons.close,
            color: AppColors.textPrimary,
            size: AppConstants.defaultIconSize,
          ),
        ),
      ],
    );
  }

  Widget _buildDeviceDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          Tr.device,
          style: const TextStyle(
            fontSize: AppConstants.defaultFontSize,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppConstants.smallPadding),
        Container(
          width: double.infinity,
          height: 48,
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.defaultPadding,
          ),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: controller.selectedDevice.value.isEmpty ? null : controller.selectedDevice.value,
              hint: Text(
                Tr.selectDevice,
                style: const TextStyle(
                  color: AppColors.textHint,
                  fontSize: AppConstants.defaultFontSize,
                ),
              ),
              isExpanded: true,
              items: controller.deviceList.map((String device) {
                return DropdownMenuItem<String>(
                  value: device,
                  child: Text(
                    device,
                    style: const TextStyle(
                      fontSize: AppConstants.defaultFontSize,
                      color: AppColors.textPrimary,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (String? newValue) {
                controller.selectedDevice.value = newValue ?? '';
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProblemDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          Tr.problem,
          style: const TextStyle(
            fontSize: AppConstants.defaultFontSize,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppConstants.smallPadding),
        Container(
          width: double.infinity,
          height: 48,
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.defaultPadding,
          ),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: controller.selectedProblem.value.isEmpty ? null : controller.selectedProblem.value,
              hint: Text(
                Tr.selectProblem,
                style: const TextStyle(
                  color: AppColors.textHint,
                  fontSize: AppConstants.defaultFontSize,
                ),
              ),
              isExpanded: true,
              items: controller.problemList.map((String problem) {
                return DropdownMenuItem<String>(
                  value: problem,
                  child: Text(
                    problem,
                    style: const TextStyle(
                      fontSize: AppConstants.defaultFontSize,
                      color: AppColors.textPrimary,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (String? newValue) {
                controller.selectedProblem.value = newValue ?? '';
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCommentField() {
    return CustomTextField(
      controller: controller.commentController,
      labelText: Tr.comment,
      hintText: Tr.enterComment,
      maxLines: 4,
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: () {
              AnalyticsService.to.logEvent('raise_ticket_cancel_clicked');
              ClarityService.to.trackEvent('raise_ticket_cancel_clicked');
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.greyLight,
              foregroundColor: AppColors.textPrimary,
              padding: const EdgeInsets.symmetric(
                vertical: AppConstants.defaultPadding,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
              ),
              elevation: 0
            ),
            child: Text(
              Tr.cancel,
              style: const TextStyle(
                fontSize: AppConstants.defaultFontSize,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(width: AppConstants.defaultPadding),
        Expanded(
          child: ElevatedButton(
            onPressed: () {
              AnalyticsService.to.logEvent('submit_ticket_clicked', parameters: {
                'device': controller.selectedDevice.value,
                'problem': controller.selectedProblem.value,
              });
              ClarityService.to.trackEvent('submit_ticket_clicked', properties: {
                'device': controller.selectedDevice.value,
                'problem': controller.selectedProblem.value,
              });
              controller.submitTicket();
            },
            style: ElevatedButton.styleFrom(
              elevation: 0,
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              padding: const EdgeInsets.symmetric(
                vertical: AppConstants.defaultPadding,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
              ),
            ),
            child: Text(
              Tr.submit,
              style: const TextStyle(
                fontSize: AppConstants.defaultFontSize,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
