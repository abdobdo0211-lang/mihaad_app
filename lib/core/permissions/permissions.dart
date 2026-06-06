enum UserRole { owner, manager, supervisor, teacher, accountant, receptionist }

enum AppPermission {
  childrenRead('children.read'),
  childrenWrite('children.write'),
  attendanceManage('attendance.manage'),
  financeManage('finance.manage'),
  employeesManage('employees.manage'),
  subscriptionsManage('subscriptions.manage');

  const AppPermission(this.key);

  final String key;
}

class PermissionPolicy {
  const PermissionPolicy._();

  static const Map<UserRole, Set<AppPermission>> matrix = {
    UserRole.owner: {
      AppPermission.childrenRead,
      AppPermission.childrenWrite,
      AppPermission.attendanceManage,
      AppPermission.financeManage,
      AppPermission.employeesManage,
      AppPermission.subscriptionsManage,
    },
    UserRole.manager: {
      AppPermission.childrenRead,
      AppPermission.childrenWrite,
      AppPermission.attendanceManage,
      AppPermission.financeManage,
      AppPermission.employeesManage,
      AppPermission.subscriptionsManage,
    },
    UserRole.supervisor: {
      AppPermission.childrenRead,
      AppPermission.childrenWrite,
      AppPermission.attendanceManage,
      AppPermission.employeesManage,
      AppPermission.subscriptionsManage,
    },
    UserRole.teacher: {
      AppPermission.childrenRead,
      AppPermission.attendanceManage,
    },
    UserRole.accountant: {
      AppPermission.childrenRead,
      AppPermission.financeManage,
      AppPermission.subscriptionsManage,
    },
    UserRole.receptionist: {
      AppPermission.childrenRead,
      AppPermission.childrenWrite,
      AppPermission.attendanceManage,
      AppPermission.subscriptionsManage,
    },
  };

  static UserRole parseRole(String? value) {
    final normalized = value?.toLowerCase().trim();
    return UserRole.values.firstWhere(
      (role) => role.name == normalized,
      orElse: () => UserRole.manager,
    );
  }

  static bool can(UserRole role, AppPermission permission) {
    return matrix[role]?.contains(permission) ?? false;
  }
}
