import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/company_model.dart';
import '../../controllers/company_controller.dart';

class CompanyFormView extends GetView<CompanyController> {
  const CompanyFormView({super.key});

  @override
  Widget build(BuildContext context) {
    final existing = Get.arguments as CompanyModel?;
    final isEditing = existing != null;

    final nameCtrl = TextEditingController(text: existing?.name);
    final phoneCtrl = TextEditingController(text: existing?.phone);
    final emailCtrl = TextEditingController(text: existing?.email);
    final websiteCtrl = TextEditingController(text: existing?.website);
    final notesCtrl = TextEditingController(text: existing?.notes);
    final formKey = GlobalKey<FormState>();

    final category = (existing?.category ?? CompanyCategory.construction).obs;
    final status = (existing?.leadStatus ?? LeadStatus.newLead).obs;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Company' : 'Add Company'),
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Company Name *'),
              validator: (v) => Validators.required(v, 'Company Name'),
            ),
            const SizedBox(height: 16),
            Obx(() => DropdownButtonFormField<CompanyCategory>(
                  initialValue: category.value,
                  decoration: const InputDecoration(labelText: 'Category *'),
                  items: CompanyCategory.values
                      .map((c) => DropdownMenuItem(
                            value: c,
                            child: Text(_categoryLabel(c)),
                          ))
                      .toList(),
                  onChanged: (v) => category.value = v!,
                )),
            const SizedBox(height: 16),
            Obx(() => DropdownButtonFormField<LeadStatus>(
                  initialValue: status.value,
                  decoration: const InputDecoration(labelText: 'Lead Status'),
                  items: LeadStatus.values
                      .map((s) => DropdownMenuItem(
                            value: s,
                            child: Text(_statusLabel(s)),
                          ))
                      .toList(),
                  onChanged: (v) => status.value = v!,
                )),
            const SizedBox(height: 16),
            TextFormField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone'),
              validator: Validators.phone,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
              validator: Validators.email,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: websiteCtrl,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(labelText: 'Website'),
              validator: Validators.url,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: notesCtrl,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Notes'),
            ),
            const SizedBox(height: 32),
            Obx(() => ElevatedButton(
                  onPressed: controller.isLoading.value
                      ? null
                      : () {
                          if (!formKey.currentState!.validate()) return;
                          final draft = (existing ?? CompanyModel())
                              .copyWith(
                                name: nameCtrl.text.trim(),
                                category: category.value,
                                leadStatus: status.value,
                                phone: phoneCtrl.text.trim(),
                                email: emailCtrl.text.trim(),
                                website: websiteCtrl.text.trim(),
                                notes: notesCtrl.text.trim(),
                              );
                          if (!isEditing) {
                            draft.createdAt = DateTime.now();
                          }
                          controller.saveCompany(draft);
                        },
                  child: controller.isLoading.value
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(isEditing ? 'Update' : 'Save Company'),
                )),
          ],
        ),
      ),
    );
  }

  String _categoryLabel(CompanyCategory c) => switch (c) {
        CompanyCategory.construction => 'Construction Company',
        CompanyCategory.engineering => 'Engineering Company',
        CompanyCategory.interior => 'Interior Company',
      };

  String _statusLabel(LeadStatus s) => switch (s) {
        LeadStatus.newLead => 'New Lead',
        LeadStatus.contacted => 'Contacted',
        LeadStatus.inNegotiation => 'In Negotiation',
        LeadStatus.closedWon => 'Closed / Won',
        LeadStatus.lost => 'Lost',
      };
}
