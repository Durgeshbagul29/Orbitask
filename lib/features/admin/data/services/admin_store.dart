import 'package:flutter/material.dart';
import 'package:sarachat/shared/models/user.dart';
import 'package:sarachat/features/admin/data/models/admin_models.dart';
import 'package:sarachat/dev/mock_data.dart';

class AdminStore extends ChangeNotifier {
  AdminStore._() {
    _initializeData();
  }

  static final AdminStore instance = AdminStore._();

  final List<AdminUser> _users = [];
  final List<AdminPermission> _permissions = [];
  final List<AdminActivityLog> _activityLogs = [];

  List<AdminUser> get users => List.unmodifiable(_users);
  List<AdminPermission> get permissions => List.unmodifiable(_permissions);
  List<AdminActivityLog> get activityLogs => List.unmodifiable(_activityLogs);

  final List<String> departments = const [
    'Engineering',
    'Product & Design',
    'Quality Assurance (QA)',
    'DevOps & Infrastructure',
    'Human Resources',
    'Marketing & Growth',
    'Sales & Accounts',
    'Operations & Support',
  ];

  final List<String> branches = const [
    'Headquarters - Pune',
    'Mumbai Tech Hub',
    'Bangalore Innovation Center',
    'Delhi NCR Regional Office',
    'Remote / Hybrid Global',
  ];

  final List<String> modules = const [
    'Dashboard',
    'Users',
    'Roles',
    'Permissions',
    'Projects & Tasks',
    'Files & Storage',
    'Reports & Analytics',
    'System Settings',
  ];

  void _initializeData() {
    // 1. Initialize Default Permissions
    _permissions.addAll([
      // Dashboard
      const AdminPermission(
        id: 'p_dash_view',
        name: 'View Dashboard',
        code: 'dashboard.view',
        module: 'Dashboard',
        action: 'View',
        description:
            'View executive metrics, team productivity stats, and activity charts.',
        isSystem: true,
        defaultRoles: [UserRole.admin, UserRole.manager, UserRole.employee],
      ),
      const AdminPermission(
        id: 'p_dash_export',
        name: 'Export Dashboard Reports',
        code: 'dashboard.export',
        module: 'Dashboard',
        action: 'Manage',
        description:
            'Export system dashboard data and KPI summaries as PDF/CSV.',
        isSystem: false,
        defaultRoles: [UserRole.admin, UserRole.manager],
      ),

      // Users
      const AdminPermission(
        id: 'p_usr_view',
        name: 'View Users List',
        code: 'users.view',
        module: 'Users',
        action: 'View',
        description:
            'Browse workspace member directory, profiles, and contact details.',
        isSystem: true,
        defaultRoles: [UserRole.admin, UserRole.manager, UserRole.employee],
      ),
      const AdminPermission(
        id: 'p_usr_create',
        name: 'Create New User',
        code: 'users.create',
        module: 'Users',
        action: 'Create',
        description: 'Invite and register new team members into the workspace.',
        isSystem: true,
        defaultRoles: [UserRole.admin],
      ),
      const AdminPermission(
        id: 'p_usr_edit',
        name: 'Edit User Profile & Role',
        code: 'users.edit',
        module: 'Users',
        action: 'Edit',
        description:
            'Update user designation, department, branch, and role classification.',
        isSystem: true,
        defaultRoles: [UserRole.admin],
      ),
      const AdminPermission(
        id: 'p_usr_delete',
        name: 'Deactivate & Delete Users',
        code: 'users.delete',
        module: 'Users',
        action: 'Delete',
        description:
            'Suspend workspace access or remove user profiles permanently.',
        isSystem: true,
        defaultRoles: [UserRole.admin],
      ),

      // Roles & Permissions
      const AdminPermission(
        id: 'p_role_manage',
        name: 'Manage System Roles',
        code: 'roles.manage',
        module: 'Roles',
        action: 'Manage',
        description:
            'Configure and assign workspace roles (Admin, Manager, Staff).',
        isSystem: true,
        defaultRoles: [UserRole.admin],
      ),
      const AdminPermission(
        id: 'p_perm_assign',
        name: 'Assign User Permissions',
        code: 'permissions.assign',
        module: 'Permissions',
        action: 'Manage',
        description:
            'Grant or revoke granular module access permissions per user.',
        isSystem: true,
        defaultRoles: [UserRole.admin],
      ),
      const AdminPermission(
        id: 'p_perm_create',
        name: 'Create Custom Permissions',
        code: 'permissions.create',
        module: 'Permissions',
        action: 'Create',
        description: 'Define new permission policies and custom access keys.',
        isSystem: false,
        defaultRoles: [UserRole.admin],
      ),

      // Projects & Tasks
      const AdminPermission(
        id: 'p_proj_view',
        name: 'View Projects & Tasks',
        code: 'projects.view',
        module: 'Projects & Tasks',
        action: 'View',
        description:
            'Access assigned team channels, task boards, and timelines.',
        isSystem: true,
        defaultRoles: [UserRole.admin, UserRole.manager, UserRole.employee],
      ),
      const AdminPermission(
        id: 'p_proj_create',
        name: 'Create Projects & Channels',
        code: 'projects.create',
        module: 'Projects & Tasks',
        action: 'Create',
        description:
            'Initialize new project spaces, assign team leads, and create channels.',
        isSystem: true,
        defaultRoles: [UserRole.admin, UserRole.manager],
      ),
      const AdminPermission(
        id: 'p_proj_edit',
        name: 'Edit Task Status & Assignees',
        code: 'projects.edit',
        module: 'Projects & Tasks',
        action: 'Edit',
        description:
            'Modify task deadlines, priority levels, and member assignments.',
        isSystem: true,
        defaultRoles: [UserRole.admin, UserRole.manager, UserRole.employee],
      ),
      const AdminPermission(
        id: 'p_proj_delete',
        name: 'Archive & Delete Projects',
        code: 'projects.delete',
        module: 'Projects & Tasks',
        action: 'Delete',
        description:
            'Remove deprecated project spaces or delete completed task records.',
        isSystem: false,
        defaultRoles: [UserRole.admin],
      ),

      // Files & Storage
      const AdminPermission(
        id: 'p_file_upload',
        name: 'Upload Documents & Media',
        code: 'files.upload',
        module: 'Files & Storage',
        action: 'Create',
        description:
            'Share documents, code snippets, photos, and project assets.',
        isSystem: true,
        defaultRoles: [UserRole.admin, UserRole.manager, UserRole.employee],
      ),
      const AdminPermission(
        id: 'p_file_delete',
        name: 'Delete Workspace Files',
        code: 'files.delete',
        module: 'Files & Storage',
        action: 'Delete',
        description: 'Remove uploaded shared files and project attachments.',
        isSystem: false,
        defaultRoles: [UserRole.admin, UserRole.manager],
      ),

      // Reports & Analytics
      const AdminPermission(
        id: 'p_rep_view',
        name: 'View Team Analytics',
        code: 'reports.view',
        module: 'Reports & Analytics',
        action: 'View',
        description:
            'Access sprint velocity, issue resolution time, and workload summaries.',
        isSystem: false,
        defaultRoles: [UserRole.admin, UserRole.manager],
      ),
      const AdminPermission(
        id: 'p_rep_export',
        name: 'Export Audit & Compliance Logs',
        code: 'reports.export',
        module: 'Reports & Analytics',
        action: 'Manage',
        description:
            'Download compliance audit logs, user login history, and security trails.',
        isSystem: false,
        defaultRoles: [UserRole.admin],
      ),

      // System Settings
      const AdminPermission(
        id: 'p_set_manage',
        name: 'Workspace Global Settings',
        code: 'settings.manage',
        module: 'System Settings',
        action: 'Manage',
        description:
            'Configure organization name, authentication policies, and integrations.',
        isSystem: true,
        defaultRoles: [UserRole.admin],
      ),
    ]);

    final allPermIds = _permissions.map((p) => p.id).toSet();
    final managerPermIds = _permissions
        .where((p) => p.defaultRoles.contains(UserRole.manager))
        .map((p) => p.id)
        .toSet();
    final employeePermIds = _permissions
        .where((p) => p.defaultRoles.contains(UserRole.employee))
        .map((p) => p.id)
        .toSet();

    // 2. Initialize Seed Users from MockData with rich fields
    final mockUsers = MockData.instance.users;
    final deptList = [
      'Product & Design',
      'Engineering',
      'Engineering',
      'Engineering',
      'Product & Design',
      'Quality Assurance (QA)',
      'Human Resources',
      'Operations & Support',
    ];
    final branchList = [
      'Headquarters - Pune',
      'Mumbai Tech Hub',
      'Headquarters - Pune',
      'Bangalore Innovation Center',
      'Remote / Hybrid Global',
      'Headquarters - Pune',
      'Mumbai Tech Hub',
      'Delhi NCR Regional Office',
    ];

    for (int i = 0; i < mockUsers.length; i++) {
      final u = mockUsers[i];
      Set<String> perms;
      if (u.role == UserRole.admin) {
        perms = Set.from(allPermIds);
      } else if (u.role == UserRole.manager) {
        perms = Set.from(managerPermIds);
      } else {
        perms = Set.from(employeePermIds);
      }

      _users.add(
        AdminUser(
          id: u.id,
          name: u.name,
          email: u.email,
          phone: u.phone,
          role: u.role,
          title: u.title,
          department: deptList[i % deptList.length],
          branch: branchList[i % branchList.length],
          isActive: i !=
              5, // make Ravi Kulkarni or someone inactive for demonstration
          permissions: perms,
          createdAt: DateTime.now().subtract(Duration(days: 30 + (i * 12))),
          lastActive: i == 0 ? 'Active Now' : '${(i * 3) + 2}m ago',
        ),
      );
    }

    // 3. Initialize Realistic Activity Logs
    final now = DateTime.now();
    _activityLogs.addAll([
      AdminActivityLog(
        id: 'act_1',
        userId: 'u1',
        userName: 'Durgesh Bagul',
        userRole: UserRole.admin,
        action: 'Updated workspace security policy & 2FA enforcement',
        module: 'System Settings',
        timestamp: now.subtract(const Duration(minutes: 8)),
        timeFormatted: '8m ago',
        status: ActivityStatus.success,
        details:
            'Enabled mandatory two-factor authentication for all manager and admin accounts.',
        ipAddress: '192.168.1.104',
      ),
      AdminActivityLog(
        id: 'act_2',
        userId: 'u1',
        userName: 'Durgesh Bagul',
        userRole: UserRole.admin,
        action: 'Assigned permissions to Sara Iqbal',
        module: 'Permissions',
        timestamp: now.subtract(const Duration(minutes: 32)),
        timeFormatted: '32m ago',
        status: ActivityStatus.info,
        details:
            'Granted permissions: files.upload, projects.edit, dashboard.view.',
        ipAddress: '192.168.1.104',
      ),
      AdminActivityLog(
        id: 'act_3',
        userId: 'u2',
        userName: 'Arjun Mehta',
        userRole: UserRole.manager,
        action: 'Created new project channel #apollo-frontend',
        module: 'Projects & Tasks',
        timestamp: now.subtract(const Duration(hours: 2, minutes: 15)),
        timeFormatted: '2h ago',
        status: ActivityStatus.success,
        details:
            'Initialized project repository and assigned 4 developers from Engineering.',
        ipAddress: '192.168.1.118',
      ),
      AdminActivityLog(
        id: 'act_4',
        userId: 'u1',
        userName: 'Durgesh Bagul',
        userRole: UserRole.admin,
        action: 'Deactivated user profile for Ravi Kulkarni',
        module: 'Users',
        timestamp: now.subtract(const Duration(hours: 5)),
        timeFormatted: '5h ago',
        status: ActivityStatus.warning,
        details:
            'Account temporarily suspended pending security credential audit.',
        ipAddress: '192.168.1.104',
      ),
      AdminActivityLog(
        id: 'act_5',
        userId: 'u5',
        userName: 'Naomi Chen',
        userRole: UserRole.manager,
        action: 'Exported quarterly sprint design report',
        module: 'Reports & Analytics',
        timestamp: now.subtract(const Duration(days: 1, hours: 3)),
        timeFormatted: 'Yesterday, 3:45 PM',
        status: ActivityStatus.info,
        details:
            'Generated Figma-SaraChat design sprint velocity analytics report (PDF).',
        ipAddress: '192.168.1.142',
      ),
      AdminActivityLog(
        id: 'act_6',
        userId: 'u1',
        userName: 'Durgesh Bagul',
        userRole: UserRole.admin,
        action: 'Created new custom permission: reports.export',
        module: 'Permissions',
        timestamp: now.subtract(const Duration(days: 2)),
        timeFormatted: '2 days ago',
        status: ActivityStatus.success,
        details:
            'Created granular policy to allow managers to export compliance trails.',
        ipAddress: '192.168.1.104',
      ),
      AdminActivityLog(
        id: 'act_7',
        userId: 'u1',
        userName: 'Durgesh Bagul',
        userRole: UserRole.admin,
        action: 'Added new user Devon Clarke (Backend Developer)',
        module: 'Users',
        timestamp: now.subtract(const Duration(days: 4)),
        timeFormatted: '4 days ago',
        status: ActivityStatus.success,
        details:
            'Registered user with default employee access matrix for Pune branch.',
        ipAddress: '192.168.1.104',
      ),
    ]);
  }

  // User Actions
  void addUser(AdminUser user) {
    _users.insert(0, user);
    _logAction(
      action: 'Created new user "${user.name}" (${user.role.label})',
      module: 'Users',
      status: ActivityStatus.success,
      details:
          'Registered ${user.email} in ${user.department}, ${user.branch} with ${user.permissions.length} permissions.',
    );
    notifyListeners();
  }

  void updateUser(AdminUser updatedUser) {
    final idx = _users.indexWhere((u) => u.id == updatedUser.id);
    if (idx != -1) {
      _users[idx] = updatedUser;
      _logAction(
        action: 'Updated profile & permissions for "${updatedUser.name}"',
        module: 'Users',
        status: ActivityStatus.info,
        details:
            'Role: ${updatedUser.role.label} | Department: ${updatedUser.department} | Permissions: ${updatedUser.permissions.length}.',
      );
      notifyListeners();
    }
  }

  bool toggleUserStatus(String userId) {
    final idx = _users.indexWhere((u) => u.id == userId);
    if (idx != -1) {
      final current = _users[idx];
      final newStatus = !current.isActive;
      _users[idx] = current.copyWith(isActive: newStatus);
      _logAction(
        action: newStatus
            ? 'Activated user account for "${current.name}"'
            : 'Deactivated user account for "${current.name}"',
        module: 'Users',
        status: newStatus ? ActivityStatus.success : ActivityStatus.warning,
        details: 'Status changed to ${newStatus ? "Active" : "Inactive"}.',
      );
      notifyListeners();
      return newStatus;
    }
    return false;
  }

  void deleteUser(String userId) {
    final user =
        _users.firstWhere((u) => u.id == userId, orElse: () => _users.first);
    _users.removeWhere((u) => u.id == userId);
    _logAction(
      action: 'Deleted user "${user.name}" from workspace',
      module: 'Users',
      status: ActivityStatus.warning,
      details: 'Removed ${user.email} and all associated access privileges.',
    );
    notifyListeners();
  }

  // Permission Actions
  void addPermission(AdminPermission permission) {
    _permissions.insert(0, permission);
    _logAction(
      action:
          'Created new permission "${permission.name}" (${permission.code})',
      module: 'Permissions',
      status: ActivityStatus.success,
      details:
          'Module: ${permission.module} | Action: ${permission.action} | Description: ${permission.description}',
    );
    notifyListeners();
  }

  void updatePermission(AdminPermission updated) {
    final idx = _permissions.indexWhere((p) => p.id == updated.id);
    if (idx != -1) {
      _permissions[idx] = updated;
      _logAction(
        action: 'Modified permission "${updated.name}"',
        module: 'Permissions',
        status: ActivityStatus.info,
        details: 'Code: ${updated.code} | Module: ${updated.module}',
      );
      notifyListeners();
    }
  }

  void deletePermission(String permissionId) {
    final p = _permissions.firstWhere((item) => item.id == permissionId,
        orElse: () => _permissions.first);
    _permissions.removeWhere((item) => item.id == permissionId);
    // Also remove from all users
    for (int i = 0; i < _users.length; i++) {
      if (_users[i].permissions.contains(permissionId)) {
        final newSet = Set<String>.from(_users[i].permissions)
          ..remove(permissionId);
        _users[i] = _users[i].copyWith(permissions: newSet);
      }
    }
    _logAction(
      action: 'Deleted permission "${p.name}" (${p.code})',
      module: 'Permissions',
      status: ActivityStatus.warning,
      details: 'Revoked permission globally from all assigned user profiles.',
    );
    notifyListeners();
  }

  void _logAction({
    required String action,
    required String module,
    required ActivityStatus status,
    required String details,
  }) {
    _activityLogs.insert(
      0,
      AdminActivityLog(
        id: 'act_${DateTime.now().millisecondsSinceEpoch}',
        userId: 'u1',
        userName: 'Durgesh Bagul',
        userRole: UserRole.admin,
        action: action,
        module: module,
        timestamp: DateTime.now(),
        timeFormatted: 'Just now',
        status: status,
        details: details,
        ipAddress: '192.168.1.104',
      ),
    );
  }

  Set<String> getPresetPermissions(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return _permissions.map((p) => p.id).toSet();
      case UserRole.manager:
        return _permissions
            .where((p) =>
                p.defaultRoles.contains(UserRole.manager) ||
                p.defaultRoles.contains(UserRole.employee))
            .map((p) => p.id)
            .toSet();
      case UserRole.employee:
        return _permissions
            .where((p) => p.defaultRoles.contains(UserRole.employee))
            .map((p) => p.id)
            .toSet();
    }
  }
}
