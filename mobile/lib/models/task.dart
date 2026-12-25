import 'product.dart';

enum TaskPriority {
  low,
  routine,
  high,
  urgent;

  static TaskPriority fromString(String val) {
    switch (val.toUpperCase()) {
      case 'URGENT':
        return TaskPriority.urgent;
      case 'HIGH':
        return TaskPriority.high;
      case 'LOW':
        return TaskPriority.low;
      case 'ROUTINE':
      default:
        return TaskPriority.routine;
    }
  }

  String get label {
    switch (this) {
      case TaskPriority.urgent:
        return 'Urgent';
      case TaskPriority.high:
        return 'High';
      case TaskPriority.low:
        return 'Low';
      case TaskPriority.routine:
        return 'Routine';
    }
  }
}

enum TaskStatus {
  pending,
  inProgress,
  completed,
  cancelled;

  static TaskStatus fromString(String val) {
    switch (val.toUpperCase()) {
      case 'IN_PROGRESS':
        return TaskStatus.inProgress;
      case 'COMPLETED':
        return TaskStatus.completed;
      case 'CANCELLED':
        return TaskStatus.cancelled;
      case 'PENDING':
      default:
        return TaskStatus.pending;
    }
  }
}

/// Inspection Assignment Entity
class InspectionTask {
  final String id;
  final String taskNumber;
  final String productId;
  final Product? product;
  final String? assignedTo;
  final String locationName;
  final String locationAddress;
  final String district;
  final String state;
  final TaskPriority priority;
  final DateTime dueDate;
  final TaskStatus status;
  final String assignedBy;
  final DateTime createdAt;

  const InspectionTask({
    required this.id,
    required this.taskNumber,
    required this.productId,
    this.product,
    this.assignedTo,
    required this.locationName,
    required this.locationAddress,
    required this.district,
    required this.state,
    required this.priority,
    required this.dueDate,
    required this.status,
    required this.assignedBy,
    required this.createdAt,
  });

  factory InspectionTask.fromJson(Map<String, dynamic> json) {
    return InspectionTask(
      id: json['id'] as String,
      taskNumber: json['task_number'] as String,
      productId: json['product_id'] as String,
      product: json['product'] != null
          ? Product.fromJson(json['product'] as Map<String, dynamic>)
          : null,
      assignedTo: json['assigned_to'] as String?,
      locationName: json['location_name'] as String? ?? 'Field Location',
      locationAddress: json['location_address'] as String? ?? '',
      district: json['district'] as String? ?? '',
      state: json['state'] as String? ?? '',
      priority: TaskPriority.fromString(json['priority'] as String? ?? 'ROUTINE'),
      dueDate: json['due_date'] != null
          ? DateTime.parse(json['due_date'] as String)
          : DateTime.now().add(const Duration(days: 3)),
      status: TaskStatus.fromString(json['status'] as String? ?? 'PENDING'),
      assignedBy: json['assigned_by'] as String? ?? 'Controller of Legal Metrology',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  /// Demo Task 1: Aashirvaad Iodized Salt 1kg (Clean Routine Inspection)
  factory InspectionTask.demoAashirvaadSaltTask() {
    return InspectionTask(
      id: 'b2c3d4e5-0001-4000-8000-000000000001',
      taskNumber: 'TASK-2026-DEL-SALT01',
      productId: 'a1b2c3d4-0001-4000-8000-000000000001',
      product: Product.demoAashirvaadSalt(),
      assignedTo: 'demo-inspector-001',
      locationName: 'Apex Hypermarket',
      locationAddress: 'Sector 14, Commercial Hub, New Delhi',
      district: 'New Delhi',
      state: 'Delhi',
      priority: TaskPriority.routine,
      dueDate: DateTime.now().add(const Duration(days: 3)),
      status: TaskStatus.pending,
      assignedBy: 'Controller of Legal Metrology',
      createdAt: DateTime.now(),
    );
  }

  /// Demo Task 2: Uttam Sulphurfree Sugar 1kg (Missing MRP Field Audit)
  factory InspectionTask.demoSugarTask() {
    return InspectionTask(
      id: 'b2c3d4e5-0002-4000-8000-000000000002',
      taskNumber: 'TASK-2026-DEL-SUG02',
      productId: 'a1b2c3d4-0002-4000-8000-000000000002',
      product: Product.demoUttamSugar(),
      assignedTo: 'demo-inspector-001',
      locationName: 'City Mart Wholesale',
      locationAddress: 'Plot 42, Industrial Area, New Delhi',
      district: 'New Delhi',
      state: 'Delhi',
      priority: TaskPriority.high,
      dueDate: DateTime.now().add(const Duration(days: 1)),
      status: TaskStatus.pending,
      assignedBy: 'Assistant Controller of Legal Metrology',
      createdAt: DateTime.now(),
    );
  }

  /// Default demo task (Tata Salt)
  factory InspectionTask.demoTask() => InspectionTask.demoAashirvaadSaltTask();
}
