import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../config/app_colors.dart';
import '../../../data/models/company_model.dart';
import '../../controllers/company_controller.dart';
import '../../controllers/map_controller.dart';

class CompanyMapView extends StatelessWidget {
  const CompanyMapView({super.key});

  @override
  Widget build(BuildContext context) {
    final companyCtrl = Get.find<CompanyController>();
    final mapCtrl = Get.find<MapController>();
    final company = Get.arguments as CompanyModel?;

    return Scaffold(
      appBar: AppBar(
        title: Text(company?.name ?? 'Project Route'),
        actions: [
          Obx(
            () => mapCtrl.isPolylineLoading.value
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
      body: Stack(
        children: [
          if (companyCtrl.companyProjects.isNotEmpty)
            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: _ProjectCountCard(
                count: companyCtrl.companyProjects.length,
                company: company,
              ),
            ),
        ],
      ),
    );
  }
}

class _ProjectCountCard extends StatelessWidget {
  final int count;
  final CompanyModel? company;
  const _ProjectCountCard({required this.count, this.company});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.route, color: AppColors.primary),
            const SizedBox(width: 12),
            Text(
              '$count active project${count == 1 ? '' : 's'} on route',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
