import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/project_model.dart';
import '../../../config/app_colors.dart';

class ProjectDetailView extends StatelessWidget {
  const ProjectDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final project = Get.arguments as ProjectModel;

    return Scaffold(
      appBar: AppBar(title: Text(project.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (project.imagePath != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(project.imagePath!,
                  height: 200, fit: BoxFit.cover,
                  errorBuilder: (e, s, t) => Container(
                        height: 200,
                        color: AppColors.divider,
                        child: const Icon(Icons.image_not_supported,
                            size: 48, color: AppColors.textHint),
                      )),
            ),
          const SizedBox(height: 16),
          _InfoRow(label: 'Status', value: project.status.name.capitalizeFirst ?? ''),
          _InfoRow(
              label: 'Location',
              value: '${project.latitude.toStringAsFixed(5)}, '
                  '${project.longitude.toStringAsFixed(5)}'),
          if (project.address != null)
            _InfoRow(label: 'Address', value: project.address!),
          if (project.description != null)
            _InfoRow(label: 'Description', value: project.description!),
          _InfoRow(
              label: 'High Value',
              value: project.isHighValue ? 'Yes (Geofence active)' : 'No'),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label,
                style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
