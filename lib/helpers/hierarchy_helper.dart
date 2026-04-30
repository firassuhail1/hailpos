import 'package:flutter/material.dart';

/// Helper class for Hierarchy & Permission logic
/// SIMPLIFIED: User has ONE global role, not per-outlet
class HierarchyHelper {
  // Role constants
  static const String ROLE_OWNER = 'owner';
  static const String ROLE_FINANCE = 'finance';
  static const String ROLE_MANAGER = 'manager';
  static const String ROLE_SUPERVISOR = 'supervisor';
  static const String ROLE_KASIR = 'kasir';
  static const String ROLE_CASHIER = 'cashier';
  static const String ROLE_EMPLOYEE = 'employee';

  /// Get role display name in Indonesian
  static String getRoleDisplayName(String role) {
    switch (role.toLowerCase()) {
      case ROLE_OWNER:
        return 'Owner';
      case ROLE_FINANCE:
        return 'Finance';
      case ROLE_MANAGER:
        return 'Manager';
      case ROLE_SUPERVISOR:
        return 'Supervisor';
      case ROLE_KASIR:
      case ROLE_CASHIER:
        return 'Kasir';
      case ROLE_EMPLOYEE:
        return 'Karyawan';
      default:
        return role;
    }
  }

  /// Get role color
  static Color getRoleColor(String role) {
    switch (role.toLowerCase()) {
      case ROLE_OWNER:
        return Colors.purple;
      case ROLE_FINANCE:
        return Colors.green;
      case ROLE_MANAGER:
        return Colors.blue;
      case ROLE_SUPERVISOR:
        return Colors.indigo;
      case ROLE_KASIR:
      case ROLE_CASHIER:
        return Colors.orange;
      case ROLE_EMPLOYEE:
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  /// Get role icon
  static IconData getRoleIcon(String role) {
    switch (role.toLowerCase()) {
      case ROLE_OWNER:
        return Icons.business;
      case ROLE_FINANCE:
        return Icons.account_balance;
      case ROLE_MANAGER:
        return Icons.admin_panel_settings;
      case ROLE_SUPERVISOR:
        return Icons.supervisor_account;
      case ROLE_KASIR:
      case ROLE_CASHIER:
        return Icons.point_of_sale;
      case ROLE_EMPLOYEE:
        return Icons.person;
      default:
        return Icons.help_outline;
    }
  }

  /// Check if role is employee level
  static bool isEmployeeLevel(String role) {
    return [
      ROLE_KASIR,
      ROLE_CASHIER,
      ROLE_EMPLOYEE,
    ].contains(role.toLowerCase());
  }

  /// Check if role is manager level
  static bool isManagerLevel(String role) {
    return [ROLE_MANAGER, ROLE_SUPERVISOR].contains(role.toLowerCase());
  }

  /// Check if role is top management
  static bool isTopManagement(String role) {
    return [ROLE_OWNER, ROLE_FINANCE].contains(role.toLowerCase());
  }

  /// Check if user can approve overtime (SIMPLIFIED - MATCH BACKEND)
  ///
  /// Hierarchy:
  /// - Employee (kasir/employee) → Manager/Supervisor approve (SAME outlet)
  /// - Manager/Supervisor → Owner/Finance approve (ANY outlet)
  /// - Owner/Finance → Owner/Finance approve (ANY outlet)
  ///
  /// Returns: {canApprove: bool, reason: String}
  static Map<String, dynamic> canApproveOvertime({
    required String approverRole,
    required String requesterRole,
    required int? approverOutletId,
    required int requesterOutletId,
  }) {
    final result = {'canApprove': false, 'reason': ''};

    final approverLower = approverRole.toLowerCase();
    final requesterLower = requesterRole.toLowerCase();

    // Define role groups
    final employeeRoles = [ROLE_KASIR, ROLE_CASHIER, ROLE_EMPLOYEE];
    final managerRoles = [ROLE_MANAGER, ROLE_SUPERVISOR];
    final topRoles = [ROLE_OWNER, ROLE_FINANCE];

    // Case 1: Employee requests overtime
    if (employeeRoles.contains(requesterLower)) {
      // Only Manager/Supervisor from SAME outlet can approve
      if (managerRoles.contains(approverLower)) {
        // Check same outlet
        if (approverOutletId == requesterOutletId) {
          result['canApprove'] = true;
        } else {
          result['reason'] =
              'Anda hanya bisa approve overtime karyawan di outlet yang sama';
        }
      } else {
        result['reason'] =
            'Hanya Manager atau Supervisor yang bisa approve overtime karyawan';
      }
    }
    // Case 2: Manager/Supervisor requests overtime
    else if (managerRoles.contains(requesterLower)) {
      // Only Owner/Finance can approve (ANY outlet)
      if (topRoles.contains(approverLower)) {
        result['canApprove'] = true;
      } else {
        result['reason'] =
            'Hanya Owner atau Finance yang bisa approve overtime Manager/Supervisor';
      }
    }
    // Case 3: Owner/Finance requests overtime
    else if (topRoles.contains(requesterLower)) {
      // Owner/Finance can approve each other (ANY outlet)
      if (topRoles.contains(approverLower)) {
        result['canApprove'] = true;
      } else {
        result['reason'] =
            'Hanya Owner atau Finance yang bisa approve overtime Owner/Finance';
      }
    } else {
      result['reason'] = 'Role tidak dikenali untuk approval overtime';
    }

    return result;
  }

  /// Filter overtimes that current user can approve
  static List<Map<String, dynamic>> filterApprovableOvertimes({
    required List<Map<String, dynamic>> overtimes,
    required String currentUserRole,
    required int? currentUserOutletId,
  }) {
    return overtimes.where((overtime) {
      // Only pending overtimes can be approved
      if (overtime['status'] != 'pending') return false;

      final requesterRole = overtime['user']?['role'] as String? ?? '';
      final requesterOutletId = overtime['outlet_id'] as int? ?? 0;

      final approval = canApproveOvertime(
        approverRole: currentUserRole,
        requesterRole: requesterRole,
        approverOutletId: currentUserOutletId,
        requesterOutletId: requesterOutletId,
      );

      return approval['canApprove'] == true;
    }).toList();
  }

  /// Check if user should see approval page
  static bool shouldShowApprovalPage(String role) {
    // Manager, Supervisor, Owner, Finance can see approval page
    return isManagerLevel(role) || isTopManagement(role);
  }

  /// Get approval hierarchy description for display
  static String getApprovalHierarchyDescription(String requesterRole) {
    if (isEmployeeLevel(requesterRole)) {
      return 'Overtime Anda akan disetujui oleh Manager/Supervisor di outlet yang sama';
    } else if (isManagerLevel(requesterRole)) {
      return 'Overtime Anda akan disetujui oleh Owner atau Finance';
    } else if (isTopManagement(requesterRole)) {
      return 'Overtime Anda akan disetujui oleh Owner atau Finance lainnya';
    }
    return 'Overtime akan diajukan untuk persetujuan';
  }

  /// Get who can approve message
  static String getWhoCanApproveMessage(String requesterRole) {
    if (isEmployeeLevel(requesterRole)) {
      return 'Manager atau Supervisor (outlet yang sama)';
    } else if (isManagerLevel(requesterRole)) {
      return 'Owner atau Finance (semua outlet)';
    } else if (isTopManagement(requesterRole)) {
      return 'Owner atau Finance lainnya';
    }
    return 'Atasan Anda';
  }

  /// Build role badge widget
  static Widget buildRoleBadge(String role) {
    final color = getRoleColor(role);
    final label = getRoleDisplayName(role);
    final icon = getRoleIcon(role);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  /// Check permission for specific action
  static bool hasPermission({required String role, required String action}) {
    // Define permissions matrix
    final permissions = {
      'create_overtime': [
        ROLE_EMPLOYEE,
        ROLE_KASIR,
        ROLE_CASHIER,
        ROLE_MANAGER,
        ROLE_SUPERVISOR,
        ROLE_OWNER,
        ROLE_FINANCE,
      ],
      'approve_overtime': [
        ROLE_MANAGER,
        ROLE_SUPERVISOR,
        ROLE_OWNER,
        ROLE_FINANCE,
      ],
      'view_all_overtimes': [
        ROLE_MANAGER,
        ROLE_SUPERVISOR,
        ROLE_OWNER,
        ROLE_FINANCE,
      ],
      'manage_salary_components': [
        ROLE_MANAGER,
        ROLE_SUPERVISOR,
        ROLE_OWNER,
        ROLE_FINANCE,
      ],
      'view_own_salary_components': [
        ROLE_EMPLOYEE,
        ROLE_KASIR,
        ROLE_CASHIER,
        ROLE_MANAGER,
        ROLE_SUPERVISOR,
        ROLE_OWNER,
        ROLE_FINANCE,
      ],
      'generate_payroll': [
        ROLE_MANAGER,
        ROLE_SUPERVISOR,
        ROLE_OWNER,
        ROLE_FINANCE,
      ],
      'approve_payroll': [ROLE_OWNER, ROLE_FINANCE],
      'view_own_payroll': [
        ROLE_EMPLOYEE,
        ROLE_KASIR,
        ROLE_CASHIER,
        ROLE_MANAGER,
        ROLE_SUPERVISOR,
        ROLE_OWNER,
        ROLE_FINANCE,
      ],
    };

    final allowedRoles = permissions[action] ?? [];
    return allowedRoles.contains(role.toLowerCase());
  }

  /// Get hierarchy level (higher = more authority)
  static int getHierarchyLevel(String role) {
    switch (role.toLowerCase()) {
      case ROLE_OWNER:
        return 5;
      case ROLE_FINANCE:
        return 5;
      case ROLE_MANAGER:
        return 4;
      case ROLE_SUPERVISOR:
        return 3;
      case ROLE_KASIR:
      case ROLE_CASHIER:
        return 2;
      case ROLE_EMPLOYEE:
        return 1;
      default:
        return 0;
    }
  }

  /// Check if approver has higher authority than requester
  static bool hasHigherAuthority(String approverRole, String requesterRole) {
    return getHierarchyLevel(approverRole) > getHierarchyLevel(requesterRole);
  }

  /// Get approval flow description
  static List<String> getApprovalFlow(String requesterRole) {
    final List<String> flow = [];

    if (isEmployeeLevel(requesterRole)) {
      flow.add('1. Karyawan mengajukan overtime');
      flow.add('2. Manager/Supervisor (outlet sama) menyetujui');
      flow.add('3. Masuk ke payroll');
    } else if (isManagerLevel(requesterRole)) {
      flow.add('1. Manager/Supervisor mengajukan overtime');
      flow.add('2. Owner/Finance menyetujui');
      flow.add('3. Masuk ke payroll');
    } else if (isTopManagement(requesterRole)) {
      flow.add('1. Owner/Finance mengajukan overtime');
      flow.add('2. Owner/Finance lain menyetujui');
      flow.add('3. Masuk ke payroll');
    }

    return flow;
  }

  /// Build hierarchy info card
  static Widget buildHierarchyInfoCard({
    required String currentUserRole,
    required BuildContext context,
  }) {
    final description = getApprovalHierarchyDescription(currentUserRole);
    final whoCanApprove = getWhoCanApproveMessage(currentUserRole);

    return Card(
      color: Colors.blue[50],
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue[700], size: 20),
                const SizedBox(width: 8),
                const Text(
                  'Alur Persetujuan',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              description,
              style: TextStyle(fontSize: 13, color: Colors.blue[900]),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.person, color: Colors.blue[700], size: 16),
                const SizedBox(width: 6),
                Text(
                  'Disetujui oleh: ',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.blue[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Expanded(
                  child: Text(
                    whoCanApprove,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blue[900],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Get explanation for why overtime can't be approved
  static String getCannotApproveExplanation({
    required String approverRole,
    required String requesterRole,
  }) {
    final approval = canApproveOvertime(
      approverRole: approverRole,
      requesterRole: requesterRole,
      approverOutletId: 1, // Dummy, just to get reason
      requesterOutletId: 1,
    );

    if (approval['canApprove'] == true) {
      return 'Anda dapat approve overtime ini';
    }

    return approval['reason'] as String? ?? 'Tidak dapat approve';
  }
}
