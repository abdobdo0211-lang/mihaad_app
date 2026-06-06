import '../errors/app_exception.dart';
import '../permissions/permissions.dart';

class AppRouteGuard {
  const AppRouteGuard({required this.role});

  final UserRole role;

  void require(AppPermission permission) {
    if (!PermissionPolicy.can(role, permission)) {
      throw const PermissionException('ليس لديك صلاحية للوصول لهذه الصفحة');
    }
  }
}
