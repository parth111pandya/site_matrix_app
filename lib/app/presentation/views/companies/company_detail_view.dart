import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../config/app_colors.dart';
import '../../../data/models/company_model.dart';
import '../../../data/models/contact_model.dart';
import '../../controllers/company_controller.dart';
import '../../../routes/app_routes.dart';

class CompanyDetailView extends GetView<CompanyController> {
  const CompanyDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final company = controller.selectedCompany.value;
      if (company == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

      return Scaffold(
        appBar: AppBar(
          title: Text(company.name),
          actions: [
            IconButton(
              icon: const Icon(Icons.map_outlined),
              tooltip: 'View Route',
              onPressed: () => controller.goToCompanyMap(company),
            ),
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => Get.toNamed(AppRoutes.companyForm, arguments: company),
            ),
          ],
        ),
        body: controller.isDetailLoading.value
            ? const Center(child: CircularProgressIndicator())
            : _DetailBody(company: company, controller: controller),
      );
    });
  }
}

class _DetailBody extends StatelessWidget {
  final CompanyModel company;
  final CompanyController controller;
  const _DetailBody({required this.company, required this.controller});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          _CompanyHeader(company: company),
          const TabBar(
            tabs: [
              Tab(text: 'Projects'),
              Tab(text: 'Contacts'),
              Tab(text: 'Activity'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _ProjectsTab(controller: controller),
                _ContactsTab(controller: controller),
                const _ActivityTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CompanyHeader extends StatelessWidget {
  final CompanyModel company;
  const _CompanyHeader({required this.company});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: AppColors.surface,
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: AppColors.primary,
            child: Text(
              company.name[0].toUpperCase(),
              style: const TextStyle(color: Colors.white, fontSize: 22),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  company.name,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                if (company.phone != null)
                  Text(company.phone!,
                      style:
                          const TextStyle(color: AppColors.textSecondary)),
                if (company.email != null)
                  Text(company.email!,
                      style:
                          const TextStyle(color: AppColors.textSecondary)),
              ],
            ),
          ),
          _StatusBadge(status: company.leadStatus),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final LeadStatus status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _statusColor(status).withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _statusColor(status)),
      ),
      child: Text(
        _statusLabel(status),
        style: TextStyle(
          color: _statusColor(status),
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }

  Color _statusColor(LeadStatus s) => switch (s) {
        LeadStatus.newLead => AppColors.statusNew,
        LeadStatus.contacted => AppColors.statusContacted,
        LeadStatus.inNegotiation => AppColors.statusNegotiation,
        LeadStatus.closedWon => AppColors.statusWon,
        LeadStatus.lost => AppColors.statusLost,
      };

  String _statusLabel(LeadStatus s) => switch (s) {
        LeadStatus.newLead => 'New',
        LeadStatus.contacted => 'Contacted',
        LeadStatus.inNegotiation => 'Negotiating',
        LeadStatus.closedWon => 'Won ✓',
        LeadStatus.lost => 'Lost',
      };
}

class _ProjectsTab extends StatelessWidget {
  final CompanyController controller;
  const _ProjectsTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.companyProjects.isEmpty) {
        return const Center(child: Text('No projects yet'));
      }
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: controller.companyProjects.length,
        itemBuilder: (_, i) {
          final p = controller.companyProjects[i];
          return Card(
            child: ListTile(
              leading: Icon(
                Icons.location_on_outlined,
                color: p.isHighValue ? AppColors.accent : AppColors.primary,
              ),
              title: Text(p.name),
              subtitle: Text(p.address ?? '${p.latitude.toStringAsFixed(4)}, ${p.longitude.toStringAsFixed(4)}'),
              trailing: p.isHighValue
                  ? const Chip(
                      label: Text('High Value'),
                      backgroundColor: Color(0xFFFFE0B2),
                    )
                  : null,
              onTap: () =>
                  Get.toNamed(AppRoutes.projectDetail, arguments: p),
            ),
          );
        },
      );
    });
  }
}

class _ContactsTab extends StatelessWidget {
  final CompanyController controller;
  const _ContactsTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.companyContacts.isEmpty) {
        return const Center(child: Text('No contacts yet'));
      }
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: controller.companyContacts.length,
        itemBuilder: (_, i) {
          final c = controller.companyContacts[i];
          return Card(
            child: ListTile(
              leading: CircleAvatar(child: Text(c.name[0].toUpperCase())),
              title: Text(c.name),
              subtitle: Text(_roleLabel(c.role)),
              trailing: c.phone != null
                  ? IconButton(
                      icon: const Icon(Icons.phone_outlined),
                      onPressed: () {},
                    )
                  : null,
            ),
          );
        },
      );
    });
  }

  String _roleLabel(ContactRole r) => switch (r) {
        ContactRole.siteEngineer => 'Site Engineer',
        ContactRole.procurementHead => 'Procurement Head',
        ContactRole.projectManager => 'Project Manager',
        ContactRole.architect => 'Architect',
        ContactRole.owner => 'Owner',
        ContactRole.other => 'Contact',
      };
}

class _ActivityTab extends StatelessWidget {
  const _ActivityTab();

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Interaction logs coming soon'));
  }
}
