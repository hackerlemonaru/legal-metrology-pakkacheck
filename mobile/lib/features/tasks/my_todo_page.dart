import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../models/task.dart';
import '../../services/supabase_service.dart';
import '../../routing/app_router.dart';
import '../../widgets/custom_button.dart';

class MyTodoPage extends StatefulWidget {
  const MyTodoPage({super.key});

  @override
  State<MyTodoPage> createState() => _MyTodoPageState();
}

class _MyTodoPageState extends State<MyTodoPage> {
  List<InspectionTask> _tasks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchTasks();
  }

  Future<void> _fetchTasks() async {
    setState(() => _isLoading = true);
    final tasks = await SupabaseService().fetchAssignedTasks();
    if (mounted) {
      setState(() {
        _tasks = tasks;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasLight,
      appBar: AppBar(
        title: const Text('My To-Do Inspections'),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _fetchTasks,
          color: AppColors.primaryNavy,
          child: _isLoading
              ? const Center(child: CircularProgressIndicator(color: AppColors.primaryNavy))
              : _tasks.isEmpty
                  ? const Center(
                      child: Text(
                        'No assigned inspection tasks found.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      itemCount: _tasks.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final task = _tasks[index];
                        return _buildTaskItem(task);
                      },
                    ),
        ),
      ),
    );
  }

  Widget _buildTaskItem(InspectionTask task) {
    return Container(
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                task.taskNumber,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryNavy,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: AppColors.borderlineBlue, width: 0.8),
                ),
                child: Text(
                  task.priority.label.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppColors.borderlineBlue,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            task.product?.productName ?? 'Assigned Commodity',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            task.product != null
                ? '${task.product!.genericName} (${task.product!.declaredNetQuantityValue.toStringAsFixed(0)} ${task.product!.declaredNetQuantityUnit})'
                : 'Product details not provided by server',
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 14, color: AppColors.textTertiary),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  task.locationAddress,
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: InstitutionalButton(
                  label: 'DETAILS',
                  variant: ButtonVariant.outlined,
                  onPressed: () {
                    Navigator.of(context).pushNamed(
                      AppRouter.productDetail,
                      arguments: task,
                    );
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: InstitutionalButton(
                  label: 'INSPECT',
                  variant: ButtonVariant.primary,
                  onPressed: () {
                    Navigator.of(context).pushNamed(
                      AppRouter.inspection,
                      arguments: {
                        'task': task,
                        'product': task.product,
                        'created_from': 'ASSIGNED_TASK',
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
