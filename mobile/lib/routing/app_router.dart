import 'package:flutter/material.dart';
import '../models/task.dart';
import '../models/product.dart';
import '../models/audit_record.dart';
import '../models/scan_result.dart';
import '../features/onboarding/permission_onboarding_page.dart';
import '../features/auth/login_page.dart';
import '../features/unscheduled_check/barcode_scanner_page.dart';
import '../features/auth/register_inspector_page.dart';
import '../features/home/inspector_home_page.dart';
import '../features/tasks/my_todo_page.dart';
import '../features/tasks/product_detail_page.dart';
import '../features/unscheduled_check/unscheduled_check_page.dart';
import '../features/inspection/inspection_page.dart';
import '../features/inspection/officer_review_page.dart';
import '../features/audit_report/audit_report_page.dart';
import '../features/history/audit_history_page.dart';
import '../features/drafts/saved_drafts_page.dart';
import '../features/settings/settings_page.dart';
import '../features/image_mode/image_mode_page.dart';
import '../features/label_mode/label_mode_page.dart';
import '../features/dashboard/admin_dashboard_page.dart';

class AppRouter {
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String tasks = '/tasks';
  static const String productDetail = '/product-detail';
  static const String unscheduledCheck = '/unscheduled-check';
  static const String barcodeScanner = '/barcode-scanner';
  static const String inspection = '/inspection';
  static const String officerReview = '/officer-review';
  static const String auditReport = '/audit-report';
  static const String history = '/history';
  static const String drafts = '/drafts';
  static const String settings = '/settings';
  static const String imageMode = '/image-mode';
  static const String labelMode = '/label-mode';
  static const String dashboard = '/dashboard';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case onboarding:
        return _buildRoute(const PermissionOnboardingPage());
      case login:
        return _buildRoute(const LoginPage());
      case register:
        return _buildRoute(const RegisterInspectorPage());
      case home:
        return _buildRoute(const InspectorHomePage());
      case tasks:
        return _buildRoute(const MyTodoPage());
      case productDetail:
        final task = settings.arguments as InspectionTask;
        return _buildRoute(ProductDetailPage(task: task));
      case unscheduledCheck:
        return _buildRoute(const UnscheduledCheckPage());
      case barcodeScanner:
        final args = settings.arguments;
        final isConsumer = args is Map<String, dynamic> ? args['is_consumer_scan'] as bool? ?? false : false;
        return _buildRoute(BarcodeScannerPage(isConsumerScan: isConsumer));
      case inspection:
        final args = settings.arguments as Map<String, dynamic>;
        return _buildRoute(
          InspectionPage(
            task: args['task'] as InspectionTask?,
            product: args['product'] as Product?, // nullable — unscheduled checks resolve product from barcode
            createdFrom: args['created_from'] as String? ?? 'ASSIGNED_TASK',
            location: args['location'] as String?,
          ),
        );
      case officerReview:
        final args = settings.arguments as Map<String, dynamic>;
        return _buildRoute(
          OfficerReviewPage(
            scanResult: args['scan_result'] as ScanResult,
            product: args['product'] as Product,
            task: args['task'] as InspectionTask?,
            createdFrom: args['created_from'] as String? ?? 'ASSIGNED_TASK',
            photoPaths: (args['photo_paths'] as List).cast<String>(),
            inspectorId: args['inspector_id'] as String? ?? 'demo-inspector-001',
            location: args['location'] as String?,
          ),
        );
      case auditReport:
        final record = settings.arguments as AuditRecord;
        return _buildRoute(AuditReportPage(auditRecord: record));
      case history:
        return _buildRoute(const AuditHistoryPage());
      case drafts:
        return _buildRoute(const SavedDraftsPage());
      case AppRouter.settings:
        return _buildRoute(const SettingsPage());
      case imageMode:
        return _buildRoute(const ImageModePage());
      case labelMode:
        return _buildRoute(const LabelModePage());
      case dashboard:
        return _buildRoute(const AdminDashboardPage());
      default:
        return _buildRoute(const LoginPage());
    }
  }

  static PageRouteBuilder _buildRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const curve = Curves.easeOutCubic;
        final curvedAnimation = CurvedAnimation(parent: animation, curve: curve);
        return FadeTransition(
          opacity: curvedAnimation,
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 200),
    );
  }
}
