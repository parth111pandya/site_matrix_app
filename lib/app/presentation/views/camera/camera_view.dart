import 'package:camera/camera.dart' as cam;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../config/app_colors.dart';
import '../../controllers/camera_controller.dart';

class CameraView extends GetView<CaptureController> {
  const CameraView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Capture Billboard'),
      ),
      body: GetBuilder<CaptureController>(
        builder: (ctrl) {
          if (ctrl.cameraPluginController == null ||
              !ctrl.cameraPluginController!.value.isInitialized) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          }
          return Stack(
            children: [
              cam.CameraPreview(ctrl.cameraPluginController!),
              _CaptureOverlay(controller: ctrl),
            ],
          );
        },
      ),
    );
  }
}

class _CaptureOverlay extends StatelessWidget {
  final CaptureController controller;
  const _CaptureOverlay({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 40,
      left: 0,
      right: 0,
      child: Obx(() {
        final state = controller.state.value;
        final isProcessing = state == CameraState.capturing ||
            state == CameraState.extracting;

        return Column(
          children: [
            if (controller.errorMessage.value.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
                child: Text(
                  controller.errorMessage.value,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ),
            if (isProcessing)
              Column(
                children: [
                  const CircularProgressIndicator(color: Colors.white),
                  const SizedBox(height: 12),
                  Text(
                    state == CameraState.capturing
                        ? 'Capturing…'
                        : 'Extracting data with AI…',
                    style: const TextStyle(color: Colors.white),
                  ),
                ],
              )
            else
              GestureDetector(
                onTap: controller.captureAndExtract,
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 4),
                    color: AppColors.primary,
                  ),
                  child: const Icon(Icons.camera_alt,
                      color: Colors.white, size: 32),
                ),
              ),
          ],
        );
      }),
    );
  }
}
