import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../config/app_colors.dart';
import '../../../data/models/company_model.dart';
import '../../controllers/lead_pipeline_controller.dart';

class LeadPipelineView extends GetView<LeadPipelineController> {
  const LeadPipelineView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lead Pipeline')),
      body: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(16),
        children: LeadStatus.values
            .map(
              (status) => _KanbanColumn(status: status, controller: controller),
            )
            .toList(),
      ),
    );
  }
}

class _KanbanColumn extends StatelessWidget {
  final LeadStatus status;
  final LeadPipelineController controller;
  const _KanbanColumn({required this.status, required this.controller});

  @override
  Widget build(BuildContext context) {
    return DragTarget<CompanyModel>(
      onAcceptWithDetails: (details) => controller.onDropped(status),
      builder: (context, candidateData, rejectedData) {
        final companies = controller.companiesForStatus(status);
        return Container(
          width: 220,
          margin: const EdgeInsets.only(right: 12),
          decoration: BoxDecoration(
            color: candidateData.isNotEmpty
                ? AppColors.primaryLight
                : AppColors.background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: candidateData.isNotEmpty
                  ? AppColors.primary
                  : AppColors.divider,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ColumnHeader(status: status, count: companies.length),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: companies.length,
                  itemBuilder: (_, i) => _DraggableCard(
                    company: companies[i],
                    controller: controller,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ColumnHeader extends StatelessWidget {
  final LeadStatus status;
  final int count;
  const _ColumnHeader({required this.status, required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: _statusColor(status).withValues(alpha: 0.15),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(11)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            _statusLabel(status),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: _statusColor(status),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: _statusColor(status),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$count',
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ],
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
    LeadStatus.closedWon => 'Won',
    LeadStatus.lost => 'Lost',
  };
}

class _DraggableCard extends StatelessWidget {
  final CompanyModel company;
  final LeadPipelineController controller;
  const _DraggableCard({required this.company, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Draggable<CompanyModel>(
      data: company,
      onDragStarted: () => controller.onDragStart(company),
      onDragEnd: (_) => controller.onDragEnd(),
      feedback: Material(
        elevation: 6,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(width: 200, child: _CompanyCard(company: company)),
      ),
      childWhenDragging: Opacity(
        opacity: 0.3,
        child: _CompanyCard(company: company),
      ),
      child: _CompanyCard(company: company),
    );
  }
}

class _CompanyCard extends StatelessWidget {
  final CompanyModel company;
  const _CompanyCard({required this.company});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              company.name,
              style: const TextStyle(fontWeight: FontWeight.w600),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (company.phone != null) ...[
              const SizedBox(height: 4),
              Text(
                company.phone!,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
