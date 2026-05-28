import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../config/app_colors.dart';
import '../../../data/models/company_model.dart';
import '../../../services/sync_service.dart';
import '../../controllers/company_controller.dart';
import '../../../routes/app_routes.dart';

class HomeView extends GetView<CompanyController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SiteMatrix'),
        actions: [
          Obx(() => Get.find<SyncService>().isSyncing.value
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : const SizedBox.shrink()),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Get.toNamed(AppRoutes.settings),
          ),
        ],
      ),
      body: Column(
        children: [
          _SearchBar(controller: controller),
          _CategoryFilter(controller: controller),
          Expanded(child: _CompanyList(controller: controller)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed(AppRoutes.camera),
        icon: const Icon(Icons.camera_alt),
        label: const Text('Capture'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      bottomNavigationBar: _BottomNav(),
    );
  }
}

class _SearchBar extends StatelessWidget {
  final CompanyController controller;
  const _SearchBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: TextField(
        onChanged: controller.setSearchQuery,
        decoration: const InputDecoration(
          hintText: 'Search companies, phones…',
          prefixIcon: Icon(Icons.search),
        ),
      ),
    );
  }
}

class _CategoryFilter extends StatelessWidget {
  final CompanyController controller;
  const _CategoryFilter({required this.controller});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Obx(() => Row(
            children: [
              _FilterChip(
                label: 'All',
                selected: controller.activeCategory.value == null,
                onSelected: (_) => controller.setCategoryFilter(null),
              ),
              const SizedBox(width: 8),
              _FilterChip(
                label: 'Construction',
                selected: controller.activeCategory.value == CompanyCategory.construction,
                color: AppColors.construction,
                onSelected: (_) =>
                    controller.setCategoryFilter(CompanyCategory.construction),
              ),
              const SizedBox(width: 8),
              _FilterChip(
                label: 'Engineering',
                selected: controller.activeCategory.value == CompanyCategory.engineering,
                color: AppColors.engineering,
                onSelected: (_) =>
                    controller.setCategoryFilter(CompanyCategory.engineering),
              ),
              const SizedBox(width: 8),
              _FilterChip(
                label: 'Interior',
                selected: controller.activeCategory.value == CompanyCategory.interior,
                color: AppColors.interior,
                onSelected: (_) =>
                    controller.setCategoryFilter(CompanyCategory.interior),
              ),
            ],
          )),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color? color;
  final ValueChanged<bool> onSelected;
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      selectedColor: (color ?? AppColors.primary).withValues(alpha: 0.2),
      checkmarkColor: color ?? AppColors.primary,
      onSelected: onSelected,
    );
  }
}

class _CompanyList extends StatelessWidget {
  final CompanyController controller;
  const _CompanyList({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      if (controller.filteredCompanies.isEmpty) {
        return const Center(
          child: Text(
            'No companies found.\nTap Capture to add your first lead.',
            textAlign: TextAlign.center,
          ),
        );
      }
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: controller.filteredCompanies.length,
        itemBuilder: (_, i) {
          final company = controller.filteredCompanies[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: CircleAvatar(
                backgroundColor: _categoryColor(company.category),
                child: Text(
                  company.name.isNotEmpty
                      ? company.name[0].toUpperCase()
                      : '?',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              title: Text(
                company.name,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                '${_categoryLabel(company.category)} • ${_statusLabel(company.leadStatus)}',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => controller.goToCompanyDetail(company),
            ),
          );
        },
      );
    });
  }

  Color _categoryColor(CompanyCategory c) => switch (c) {
        CompanyCategory.construction => AppColors.construction,
        CompanyCategory.engineering => AppColors.engineering,
        CompanyCategory.interior => AppColors.interior,
      };

  String _categoryLabel(CompanyCategory c) => switch (c) {
        CompanyCategory.construction => 'Construction',
        CompanyCategory.engineering => 'Engineering',
        CompanyCategory.interior => 'Interior',
      };

  String _statusLabel(LeadStatus s) => switch (s) {
        LeadStatus.newLead => 'New',
        LeadStatus.contacted => 'Contacted',
        LeadStatus.inNegotiation => 'Negotiating',
        LeadStatus.closedWon => 'Won',
        LeadStatus.lost => 'Lost',
      };
}

class _BottomNav extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textSecondary,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Home'),
        BottomNavigationBarItem(
            icon: Icon(Icons.view_kanban_outlined), label: 'Pipeline'),
        BottomNavigationBarItem(icon: Icon(Icons.map_outlined), label: 'Map'),
        BottomNavigationBarItem(
            icon: Icon(Icons.analytics_outlined), label: 'Analytics'),
      ],
      onTap: (i) {
        switch (i) {
          case 1:
            Get.toNamed(AppRoutes.pipeline);
          case 2:
            Get.toNamed(AppRoutes.companyMap);
          default:
        }
      },
    );
  }
}

