import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../models/task.dart';
import '../../models/product.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/status_badge.dart';
import '../../routing/app_router.dart';

class ProductDetailPage extends StatelessWidget {
  final InspectionTask task;

  const ProductDetailPage({
    super.key,
    required this.task,
  });

  @override
  Widget build(BuildContext context) {
    final product = task.product ?? Product(
      id: task.productId.isNotEmpty ? task.productId : 'prod-unassigned',
      gtin: 'GTIN-PENDING',
      productName: 'Assigned Commodity',
      genericName: 'Packaged Retail Commodity',
      sku: 'SKU-PENDING',
      category: 'Retail FMCG',
      declaredNetQuantityValue: 1.0,
      declaredNetQuantityUnit: 'kg',
      nominalPdpAreaCm2: 180.0,
      mrpInr: 0.0,
      manufacturerName: 'Declared on Package',
      manufacturerAddress: 'Declared on Package',
      pinCode: '000000',
    );

    return Scaffold(
      backgroundColor: AppColors.canvasLight,
      appBar: AppBar(
        title: const Text('Product Details'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Header Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceVariantLight,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                product.category.toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primaryNavy,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (product.hasPreviousViolations)
                          const StatusBadge(
                            label: 'PRIOR VIOLATIONS',
                            backgroundColor: AppColors.failContainer,
                            textColor: AppColors.failText,
                            borderColor: AppColors.failRed,
                            icon: Icons.warning_amber_rounded,
                          )
                        else
                          const StatusBadge(
                            label: 'CLEAN HISTORY',
                            backgroundColor: AppColors.passContainer,
                            textColor: AppColors.passText,
                            borderColor: AppColors.passGreen,
                            icon: Icons.verified_outlined,
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      product.productName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      product.genericName,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Specifications Table Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'COMMODITY SPECIFICATIONS',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: AppColors.primaryNavy,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _buildRow('Global Trade Item Number (GTIN)', product.gtin),
                    _buildRow('SKU Reference', product.sku),
                    _buildRow('Declared Net Quantity', '${product.declaredNetQuantityValue.toStringAsFixed(1)} ${product.declaredNetQuantityUnit}'),
                    _buildRow('Nominal PDP Surface Area', '${product.nominalPdpAreaCm2.toStringAsFixed(1)} cm²'),
                    _buildRow('Declared Retail Price (MRP)', '₹${product.mrpInr.toStringAsFixed(2)}'),
                    _buildRow('Manufacturer Name', product.manufacturerName),
                    _buildRow('Manufacturer Address', product.manufacturerAddress),
                    _buildRow('Registered PIN Code', product.pinCode),
                    _buildRow('Country of Origin', product.countryOfOrigin ?? 'India'),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Task Assignment Details Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ASSIGNMENT DIRECTIVE',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: AppColors.primaryNavy,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _buildRow('Task Number', task.taskNumber),
                    _buildRow('Assigned By Authority', task.assignedBy),
                    _buildRow('Inspection Location', task.locationName),
                    _buildRow('Location Address', task.locationAddress),
                    _buildRow('Due Date', '${task.dueDate.day}/${task.dueDate.month}/${task.dueDate.year}'),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Start Inspection Button
              InstitutionalButton(
                label: 'START INSPECTION',
                icon: Icons.camera_alt_outlined,
                width: double.infinity,
                onPressed: () {
                  Navigator.of(context).pushNamed(
                    AppRouter.inspection,
                    arguments: {
                      'task': task,
                      'product': product,
                      'created_from': 'ASSIGNED_TASK',
                    },
                  );
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 5,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
