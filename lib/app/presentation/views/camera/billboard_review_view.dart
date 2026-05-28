import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../config/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/company_model.dart';
import '../../controllers/camera_controller.dart';

/// Pre-filled review screen shown after AI extraction.
/// User can correct any field before confirming save.
class BillboardReviewView extends GetView<CaptureController> {
  const BillboardReviewView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final company = controller.draftCompany.value;
      final project = controller.draftProject.value;
      if (company == null || project == null) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }

      final nameCtrl = TextEditingController(text: company.name);
      final phoneCtrl = TextEditingController(text: company.phone);
      final emailCtrl = TextEditingController(text: company.email);
      final websiteCtrl = TextEditingController(text: company.website);
      final projectNameCtrl = TextEditingController(text: project.name);
      final formKey = GlobalKey<FormState>();
      final category = company.category.obs;

      return Scaffold(
        appBar: AppBar(
          title: const Text('Review Captured Data'),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () {
              controller.resetCapture();
              Get.back();
            },
          ),
        ),
        body: Form(
          key: formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (controller.capturedImage.value != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    File(controller.capturedImage.value!.path),
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              const SizedBox(height: 16),
              const _SectionHeader(title: 'AI Extracted — Please Verify'),
              const SizedBox(height: 12),
              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Company Name *',
                  prefixIcon: Icon(Icons.business),
                ),
                onChanged: (v) => company.name = v,
                validator: (v) => Validators.required(v, 'Company Name'),
              ),
              const SizedBox(height: 12),
              Obx(() => DropdownButtonFormField<CompanyCategory>(
                    initialValue: category.value,
                    decoration: const InputDecoration(labelText: 'Category *'),
                    items: CompanyCategory.values
                        .map((c) => DropdownMenuItem(
                              value: c,
                              child: Text(_categoryLabel(c)),
                            ))
                        .toList(),
                    onChanged: (v) {
                      category.value = v!;
                      company.category = v;
                    },
                  )),
              const SizedBox(height: 12),
              TextFormField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                onChanged: (v) => company.phone = v,
                validator: Validators.phone,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                onChanged: (v) => company.email = v,
                validator: Validators.email,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: websiteCtrl,
                decoration: const InputDecoration(
                  labelText: 'Website',
                  prefixIcon: Icon(Icons.language_outlined),
                ),
                onChanged: (v) => company.website = v,
                validator: Validators.url,
              ),
              const SizedBox(height: 20),
              const _SectionHeader(title: 'Project Details'),
              const SizedBox(height: 12),
              TextFormField(
                controller: projectNameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Project Name *',
                  prefixIcon: Icon(Icons.construction_outlined),
                ),
                onChanged: (v) => project.name = v,
                validator: (v) => Validators.required(v, 'Project Name'),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.location_on_outlined,
                      color: AppColors.primary, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    '${project.latitude.toStringAsFixed(5)}, ${project.longitude.toStringAsFixed(5)}',
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 13),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Obx(() => ElevatedButton.icon(
                    onPressed:
                        controller.state.value == CameraState.saving
                            ? null
                            : () {
                                if (!formKey.currentState!.validate()) return;
                                controller.confirmAndSave();
                              },
                    icon: controller.state.value == CameraState.saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2),
                          )
                        : const Icon(Icons.save_outlined),
                    label: const Text('Confirm & Save Lead'),
                  )),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () {
                  controller.resetCapture();
                  Get.back();
                },
                child: const Text('Discard'),
              ),
            ],
          ),
        ),
      );
    });
  }

  String _categoryLabel(CompanyCategory c) => switch (c) {
        CompanyCategory.construction => 'Construction Company',
        CompanyCategory.engineering => 'Engineering Company',
        CompanyCategory.interior => 'Interior Company',
      };
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontWeight: FontWeight.w700,
        fontSize: 13,
        color: AppColors.textSecondary,
        letterSpacing: 0.5,
      ),
    );
  }
}
