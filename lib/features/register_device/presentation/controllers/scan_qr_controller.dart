import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart';
import 'package:permission_handler/permission_handler.dart';

class ScanQrController extends GetxController {
  final RxBool isProcessing = false.obs;

  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  QRViewController? qrController;
  final RxString scanned = ''.obs;

  @override
  void onInit() {
    super.onInit();
    // Proactively request camera permission as soon as screen opens
    _forceCameraPermission();
  }

  void onQRViewCreated(QRViewController controller) {
    qrController = controller;
    qrController?.resumeCamera();
    controller.scannedDataStream.listen((scanData) {
      scanned.value = scanData.code ?? '';
    });
  }

  void onPermissionSet(BuildContext context, QRViewController ctrl, bool p) {
    if (!p) {
      _forceCameraPermission();
    }
  }

  void onContinue() {
    if (isProcessing.value) return;
    isProcessing.value = true;
    try {
      // Return the scanned value when navigating back
      Get.back(result: scanned.value);
    } finally {
      isProcessing.value = false;
    }
  }

  @override
  void onClose() {
    qrController?.dispose();
    super.onClose();
  }

  Future<void> _forceCameraPermission() async {
    final status = await Permission.camera.status;
    if (status.isGranted) {
      qrController?.resumeCamera();
      return;
    }

    final result = await Permission.camera.request();
    if (result.isGranted) {
      qrController?.resumeCamera();
      return;
    }

    if (result.isPermanentlyDenied) {
      await openAppSettings();
    }
  }
}


