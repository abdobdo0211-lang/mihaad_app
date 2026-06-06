import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/app_theme.dart';
import '../../data/api_client.dart';
import '../../data/sample_data.dart';
import '../../widgets/app_widgets.dart';
import '../landing/landing_screen.dart';

class DashboardShell extends StatefulWidget {
  const DashboardShell({super.key, required this.api});

  final ApiClient api;

  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  int _index = 0;
  int _homeRefreshTick = 0;
  int _transitionDirection = 1;

  void _openSidebar() => _scaffoldKey.currentState?.openDrawer();

  void _selectPage(int value) {
    if (value == _index) {
      if (value == 0) {
        setState(() => _homeRefreshTick++);
      }
      return;
    }

    final previous = _index;
    setState(() {
      _transitionDirection = value > previous ? 1 : -1;
      _index = value;
      if (value == 0) _homeRefreshTick++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final destinations = [
      _SidebarDestination(
        label: 'الرئيسية',
        icon: Icons.home_outlined,
        selectedIcon: Icons.home,
        page: HomeDashboard(
          api: widget.api,
          onMenuPressed: _openSidebar,
          refreshTick: _homeRefreshTick,
        ),
      ),
      _SidebarDestination(
        label: 'الأطفال',
        icon: Icons.child_care_outlined,
        selectedIcon: Icons.child_care,
        page: DirectoryScreen(
          api: widget.api,
          kind: DirectoryKind.children,
          onMenuPressed: _openSidebar,
        ),
      ),
      _SidebarDestination(
        label: 'الحضور',
        icon: Icons.fact_check_outlined,
        selectedIcon: Icons.fact_check,
        page: AttendanceScreen(api: widget.api, onMenuPressed: _openSidebar),
      ),
      _SidebarDestination(
        label: 'الاشتراكات',
        icon: Icons.credit_card_outlined,
        selectedIcon: Icons.credit_card,
        page: DirectoryScreen(
          api: widget.api,
          kind: DirectoryKind.subscriptions,
          onMenuPressed: _openSidebar,
        ),
      ),
      _SidebarDestination(
        label: 'المزيد',
        icon: Icons.grid_view_outlined,
        selectedIcon: Icons.grid_view,
        page: MoreScreen(api: widget.api, onMenuPressed: _openSidebar),
      ),
      _SidebarDestination(
        label: 'الفصول',
        icon: Icons.domain_outlined,
        selectedIcon: Icons.domain,
        page: DirectoryScreen(
          api: widget.api,
          kind: DirectoryKind.sections,
          onMenuPressed: _openSidebar,
        ),
      ),
      _SidebarDestination(
        label: 'الموظفين',
        icon: Icons.groups_outlined,
        selectedIcon: Icons.groups,
        page: DirectoryScreen(
          api: widget.api,
          kind: DirectoryKind.employees,
          onMenuPressed: _openSidebar,
        ),
      ),
      _SidebarDestination(
        label: 'المالية',
        icon: Icons.wallet_outlined,
        selectedIcon: Icons.wallet,
        page: DirectoryScreen(
          api: widget.api,
          kind: DirectoryKind.transactions,
          onMenuPressed: _openSidebar,
        ),
      ),
      _SidebarDestination(
        label: 'الملف الشخصي',
        icon: Icons.person_outline,
        selectedIcon: Icons.person,
        page: _ProfileScreen(api: widget.api, onMenuPressed: _openSidebar),
      ),
      _SidebarDestination(
        label: 'منهجية Hadana',
        icon: Icons.insights_outlined,
        selectedIcon: Icons.insights,
        page: _HadanaGuideScreen(onMenuPressed: _openSidebar),
      ),
    ];

    return _DashboardProfileScope(
      api: widget.api,
      onProfilePressed: () => _selectPage(8),
      onProfileChanged: () => setState(() {}),
      child: Scaffold(
        key: _scaffoldKey,
        drawer: _DashboardSidebar(
          api: widget.api,
          destinations: destinations,
          selectedIndex: _index,
          onSelected: (value) {
            Navigator.of(context).pop();
            _selectPage(value);
          },
        ),
        body: TweenAnimationBuilder<double>(
          key: ValueKey<int>(_index),
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOutQuart,
          child: KeyedSubtree(
            key: ValueKey<int>(_index),
            child: destinations[_index].page,
          ),
          builder: (context, value, child) {
            final offset = (1 - value) * 82 * _transitionDirection;
            return Opacity(
              opacity: value.clamp(0.0, 1.0),
              child: Transform.translate(
                offset: Offset(offset, 0),
                child: Transform.scale(
                  scale: .96 + (.04 * value),
                  child: RepaintBoundary(child: child),
                ),
              ),
            );
          },
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index < 5 ? _index : 4,
          onDestinationSelected: _selectPage,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'الرئيسية',
            ),
            NavigationDestination(
              icon: Icon(Icons.child_care_outlined),
              selectedIcon: Icon(Icons.child_care),
              label: 'الأطفال',
            ),
            NavigationDestination(
              icon: Icon(Icons.fact_check_outlined),
              selectedIcon: Icon(Icons.fact_check),
              label: 'الحضور',
            ),
            NavigationDestination(
              icon: Icon(Icons.credit_card_outlined),
              selectedIcon: Icon(Icons.credit_card),
              label: 'اشتراكات',
            ),
            NavigationDestination(
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(Icons.grid_view),
              label: 'المزيد',
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardProfileScope extends InheritedWidget {
  const _DashboardProfileScope({
    required this.api,
    required this.onProfilePressed,
    required this.onProfileChanged,
    required super.child,
  });

  final ApiClient api;
  final VoidCallback onProfilePressed;
  final VoidCallback onProfileChanged;

  static _DashboardProfileScope of(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_DashboardProfileScope>()!;
  }

  @override
  bool updateShouldNotify(_DashboardProfileScope oldWidget) => true;
}

class _ProfileAppBarAction extends StatelessWidget {
  const _ProfileAppBarAction();

  @override
  Widget build(BuildContext context) {
    final scope = _DashboardProfileScope.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 10),
      child: Tooltip(
        message: 'الملف الشخصي',
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: scope.onProfilePressed,
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: _ProfileAvatar(admin: scope.api.admin, size: 36),
          ),
        ),
      ),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.admin, required this.size});

  final Map<String, dynamic>? admin;
  final double size;

  @override
  Widget build(BuildContext context) {
    final photoUrl = readField(admin ?? {}, ['photoUrl']);
    final name = readField(admin ?? {}, ['name'], fallback: 'مدير النظام');
    final fallback = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      color: AppColors.gold,
      child: Text(
        name.isEmpty ? 'م' : name.characters.first,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
          fontSize: size * .42,
        ),
      ),
    );

    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(shape: BoxShape.circle),
      child: photoUrl.isEmpty
          ? fallback
          : photoUrl.startsWith('http')
          ? CachedNetworkImage(
              imageUrl: photoUrl,
              fit: BoxFit.cover,
              placeholder: (_, __) => fallback,
              errorWidget: (_, __, ___) => fallback,
            )
          : Image.file(
              File(photoUrl),
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => fallback,
            ),
    );
  }
}

class _SidebarDestination {
  const _SidebarDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.page,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final Widget page;
}

class _DashboardSidebar extends StatelessWidget {
  const _DashboardSidebar({
    required this.api,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
  });

  final ApiClient api;
  final List<_SidebarDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final adminName = readField(api.admin ?? {}, [
      'name',
      'fullName',
      'username',
    ], fallback: 'مدير النظام');

    return Drawer(
      width: 304,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
              child: Row(
                children: [
                  const MihaadLogo(size: 54),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'مِهاد',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          adminName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                itemCount: destinations.length,
                separatorBuilder: (_, __) => const SizedBox(height: 4),
                itemBuilder: (context, index) {
                  final item = destinations[index];
                  final selected = index == selectedIndex;
                  return NavigationDrawerDestination(
                    icon: Icon(selected ? item.selectedIcon : item.icon),
                    label: Text(item.label),
                    selectedIcon: Icon(item.selectedIcon),
                  ).buildWithSelection(
                    context,
                    selected: selected,
                    onTap: () => onSelected(index),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
              child: OutlinedButton.icon(
                onPressed: () async {
                  await api.logout();
                  if (context.mounted) {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (_) => LandingScreen(api: api),
                      ),
                      (_) => false,
                    );
                  }
                },
                icon: const Icon(Icons.logout),
                label: const Text('تسجيل خروج'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

extension on NavigationDrawerDestination {
  Widget buildWithSelection(
    BuildContext context, {
    required bool selected,
    required VoidCallback onTap,
  }) {
    return ListTile(
      selected: selected,
      selectedTileColor: AppColors.primary.withValues(alpha: .1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      leading: selected ? selectedIcon : icon,
      title: DefaultTextStyle.merge(
        style: TextStyle(
          color: selected ? AppColors.primary : AppColors.ink,
          fontWeight: selected ? FontWeight.w900 : FontWeight.w800,
        ),
        child: label,
      ),
      onTap: onTap,
    );
  }
}

class _MenuButton extends StatelessWidget {
  const _MenuButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    if (onPressed == null) return const SizedBox.shrink();
    return IconButton(
      tooltip: 'القائمة',
      onPressed: onPressed,
      icon: const Icon(Icons.menu),
    );
  }
}

class _ProfileScreen extends StatefulWidget {
  const _ProfileScreen({required this.api, required this.onMenuPressed});

  final ApiClient api;
  final VoidCallback onMenuPressed;

  @override
  State<_ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<_ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _picker = ImagePicker();
  XFile? _selectedPhoto;
  bool _loading = true;
  bool _saving = false;

  ApiClient get api => widget.api;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    setState(() => _loading = true);
    try {
      await api.profile();
    } catch (_) {
      // Keep the last valid session profile available offline.
    } finally {
      if (mounted) {
        _fillControllers();
        setState(() => _loading = false);
      }
    }
  }

  void _fillControllers() {
    final admin = api.admin ?? {};
    _name.text = readField(admin, ['name', 'fullName', 'username']);
    _email.text = readField(admin, ['email']);
    _phone.text = readField(admin, ['phone', 'mobile']);
  }

  Future<void> _choosePhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('اختيار من المعرض'),
                onTap: () => Navigator.pop(context, ImageSource.gallery),
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: const Text('التقاط صورة'),
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
            ],
          ),
        ),
      ),
    );
    if (source == null) return;

    final photo = await _picker.pickImage(
      source: source,
      imageQuality: 82,
      maxWidth: 1400,
    );
    if (photo != null && mounted) setState(() => _selectedPhoto = photo);
  }

  Future<String?> _photoPathForSave() async {
    final selected = _selectedPhoto;
    if (selected == null) return null;
    if (!api.isLocalEmptyAccount) return selected.path;

    final directory = await getApplicationDocumentsDirectory();
    final profileDirectory = Directory('${directory.path}/profile');
    await profileDirectory.create(recursive: true);
    final extension = selected.path.contains('.')
        ? selected.path.substring(selected.path.lastIndexOf('.'))
        : '.jpg';
    final target = '${profileDirectory.path}/avatar$extension';
    await File(selected.path).copy(target);
    return target;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await api.updateProfile(
        name: _name.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),
        photoPath: await _photoPathForSave(),
      );
      _selectedPhoto = null;
      if (!mounted) return;
      _DashboardProfileScope.of(context).onProfileChanged();
      setState(() {});
      messenger.showSnackBar(
        const SnackBar(content: Text('تم تحديث الملف الشخصي بنجاح')),
      );
    } catch (error) {
      if (mounted) messenger.showSnackBar(SnackBar(content: Text('$error')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _deletePhoto() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final currentPhoto = readField(api.admin ?? {}, ['photoUrl']);
      await api.deleteProfilePhoto();
      if (api.isLocalEmptyAccount &&
          currentPhoto.isNotEmpty &&
          !currentPhoto.startsWith('http')) {
        final file = File(currentPhoto);
        if (await file.exists()) await file.delete();
      }
      _selectedPhoto = null;
      if (!mounted) return;
      _DashboardProfileScope.of(context).onProfileChanged();
      setState(() {});
      messenger.showSnackBar(
        const SnackBar(content: Text('تم حذف صورة الملف الشخصي')),
      );
    } catch (error) {
      if (mounted) messenger.showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final admin = api.admin ?? {};
    final name = readField(admin, ['name'], fallback: 'مدير النظام');
    final role = readField(admin, ['role', 'type'], fallback: 'إدارة');
    final adminId = readField(admin, ['id', '_id'], fallback: 'غير متوفر');
    final sessionLabel = api.isLoggedIn ? 'جلسة نشطة' : 'جلسة غير نشطة';
    final photoUrl = readField(admin, ['photoUrl']);
    final createdAt = _dateOnly(readField(admin, ['createdAt']));
    final updatedAt = _dateOnly(readField(admin, ['updatedAt']));

    return Scaffold(
      appBar: AppBar(
        leading: _MenuButton(onPressed: widget.onMenuPressed),
        title: const Text('الملف الشخصي'),
        actions: [
          IconButton(
            tooltip: 'تحديث البيانات',
            onPressed: _loading ? null : _loadProfile,
            icon: const Icon(Icons.refresh),
          ),
          const _ProfileAppBarAction(),
        ],
      ),
      body: _loading
          ? const Center(child: MihaadLoading())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 30),
                children: [
                  Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.line),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.ink.withValues(alpha: .07),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        SizedBox(
                          height: 84,
                          child: ColoredBox(
                            color: AppColors.primary,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                18,
                                14,
                                18,
                                28,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: .12,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(
                                      Icons.badge_outlined,
                                      color: Colors.white,
                                      size: 21,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  const Expanded(
                                    child: Text(
                                      'بيانات المسؤول',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.gold,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      sessionLabel,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Transform.translate(
                          offset: const Offset(0, -24),
                          child: Column(
                            children: [
                              Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  DecoratedBox(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.ink.withValues(
                                            alpha: .16,
                                          ),
                                          blurRadius: 16,
                                          offset: const Offset(0, 5),
                                        ),
                                      ],
                                    ),
                                    child: _selectedPhoto != null
                                        ? ClipOval(
                                            child: SizedBox.square(
                                              dimension: 108,
                                              child: Image.file(
                                                File(_selectedPhoto!.path),
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                          )
                                        : _ProfileAvatar(
                                            admin: admin,
                                            size: 108,
                                          ),
                                  ),
                                  PositionedDirectional(
                                    end: -4,
                                    bottom: 4,
                                    child: IconButton.filled(
                                      tooltip: 'تغيير الصورة',
                                      style: IconButton.styleFrom(
                                        backgroundColor: AppColors.gold,
                                        foregroundColor: Colors.white,
                                        side: const BorderSide(
                                          color: Colors.white,
                                          width: 3,
                                        ),
                                      ),
                                      onPressed: _choosePhoto,
                                      icon: const Icon(
                                        Icons.camera_alt_outlined,
                                        size: 20,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                ),
                                child: Text(
                                  name,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: AppColors.ink,
                                    fontSize: 21,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                role,
                                style: const TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    OutlinedButton.icon(
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: AppColors.primary,
                                        side: const BorderSide(
                                          color: AppColors.line,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 9,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                      ),
                                      onPressed: _choosePhoto,
                                      icon: const Icon(
                                        Icons.photo_camera_outlined,
                                        size: 18,
                                      ),
                                      label: const Text('تغيير الصورة'),
                                    ),
                                    if (photoUrl.isNotEmpty ||
                                        _selectedPhoto != null) ...[
                                      const SizedBox(width: 8),
                                      FilledButton.icon(
                                        style: FilledButton.styleFrom(
                                          backgroundColor: AppColors.rose,
                                          foregroundColor: Colors.white,
                                          minimumSize: const Size(0, 40),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 9,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                        ),
                                        onPressed: _selectedPhoto != null
                                            ? () => setState(
                                                () => _selectedPhoto = null,
                                              )
                                            : _deletePhoto,
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          size: 18,
                                        ),
                                        label: const Text('إزالة'),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 2),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'بيانات الحساب',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _name,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'الاسم',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (value) =>
                        (value?.trim().length ?? 0) < 2 ? 'الاسم مطلوب' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'البريد الإلكتروني',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (value) {
                      final email = value?.trim() ?? '';
                      return !email.contains('@')
                          ? 'اكتب بريدًا إلكترونيًا صحيحًا'
                          : null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'رقم الهاتف',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _saving ? null : _save,
                      icon: _saving
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.save_outlined),
                      label: Text(_saving ? 'جاري الحفظ...' : 'حفظ التعديلات'),
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'معلومات الحساب',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 10),
                  DataTile(
                    title: 'حالة الجلسة',
                    subtitle: sessionLabel,
                    icon: Icons.shield_outlined,
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: 10),
                  DataTile(
                    title: 'معرف الحساب',
                    subtitle: adminId,
                    icon: Icons.badge_outlined,
                    color: AppColors.blue,
                  ),
                  const SizedBox(height: 10),
                  DataTile(
                    title: 'تاريخ إنشاء الحساب',
                    subtitle: createdAt,
                    icon: Icons.event_outlined,
                    color: AppColors.gold,
                  ),
                  const SizedBox(height: 10),
                  DataTile(
                    title: 'آخر تحديث',
                    subtitle: updatedAt,
                    icon: Icons.update_outlined,
                    color: AppColors.rose,
                  ),
                ],
              ),
            ),
    );
  }
}

class _HadanaGuideScreen extends StatelessWidget {
  const _HadanaGuideScreen({required this.onMenuPressed});

  final VoidCallback onMenuPressed;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: _MenuButton(onPressed: onMenuPressed),
        title: const Text('منهجية Hadana'),
        actions: const [_ProfileAppBarAction()],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
        children: const [
          Text(
            'النظام مصمم لتقليل الفوضى وربط الطفل بالحضور والتحصيل والقرار الإداري.',
            style: TextStyle(color: AppColors.textMuted, height: 1.7),
          ),
          SizedBox(height: 18),
          _GuideBlock(
            title: 'مؤشرات يجب مراقبتها',
            icon: Icons.speed_outlined,
            lines: [
              'نسبة حضور الأطفال اليومية.',
              'الاشتراكات القريبة والمتأخرة.',
              'صافي الشهر ونسبة المصروفات إلى الإيرادات.',
              'حضور الموظفين والإجراءات المالية المرتبطة بهم.',
            ],
          ),
          SizedBox(height: 12),
          _GuideBlock(
            title: 'دورة التشغيل المتكاملة',
            icon: Icons.sync_alt_outlined,
            lines: [
              'تسجيل الطفل وربطه بالفصل.',
              'تسجيل الحضور والانصراف وتوثيق المستلم.',
              'إدارة الاشتراك والتجديد والتحصيل.',
              'انعكاس كل ذلك في لوحة الإدارة.',
            ],
          ),
          SizedBox(height: 12),
          _GuideBlock(
            title: 'خطة تطبيق مختصرة',
            icon: Icons.route_outlined,
            lines: [
              'الأسبوع 1: تجهيز البيانات والمسؤوليات.',
              'الأسبوع 2-3: تشغيل الأطفال والفصول والحضور.',
              'الأسبوع 4-5: تفعيل الاشتراكات والمالية.',
              'الأسبوع 6-8: مراجعة الالتزام والتحسين.',
            ],
          ),
        ],
      ),
    );
  }
}

class HomeDashboard extends StatefulWidget {
  const HomeDashboard({
    super.key,
    required this.api,
    this.onMenuPressed,
    this.refreshTick = 0,
  });

  final ApiClient api;
  final VoidCallback? onMenuPressed;
  final int refreshTick;

  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard> {
  Map<String, dynamic>? _stats;
  bool _loading = true;
  bool _offline = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant HomeDashboard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshTick != widget.refreshTick) {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await widget.api.dashboardStats();
      _stats = Map<String, dynamic>.from(res['data'] as Map? ?? res);
      _offline = false;
    } catch (_) {
      _stats = SampleData.stats;
      _offline = true;
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final stats = _stats ?? SampleData.stats;
    final children = Map<String, dynamic>.from(stats['children'] as Map? ?? {});
    final attendance = Map<String, dynamic>.from(
      stats['attendance'] as Map? ?? {},
    );
    final finance = Map<String, dynamic>.from(stats['finance'] as Map? ?? {});
    final subscriptions = Map<String, dynamic>.from(
      stats['subscriptions'] as Map? ?? {},
    );
    final present = _apiNumber(attendance['todayPresent']);
    final absent = _apiNumber(attendance['todayAbsent']);
    final rate = _apiNumber(
      attendance['attendanceRate'] ??
          (present + absent == 0 ? 0 : (present / (present + absent) * 100)),
    );
    final revenue = _apiNumber(finance['monthlyRevenue']);
    final expense = _apiNumber(finance['monthlyExpense']);

    return Scaffold(
      appBar: AppBar(
        leading: _MenuButton(onPressed: widget.onMenuPressed),
        title: const Text('لوحة التشغيل'),
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
          const _ProfileAppBarAction(),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
          children: [
            _HeroSummary(offline: _offline),
            if (_loading) const MihaadLoading(compact: true),
            const SizedBox(height: 14),
            GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: .86,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              children: [
                StatCard(
                  title: 'الأطفال',
                  value: '${children['total'] ?? 0}',
                  caption: '${children['active'] ?? 0} نشط',
                  icon: Icons.child_care_outlined,
                  color: AppColors.primary,
                ),
                StatCard(
                  title: 'حضور اليوم',
                  value: '${arNumber(rate)}%',
                  caption: '$present حاضر / $absent غائب',
                  icon: Icons.fact_check_outlined,
                  color: AppColors.gold,
                ),
                StatCard(
                  title: 'إيرادات الشهر',
                  value: currency(revenue),
                  icon: Icons.trending_up,
                  color: AppColors.blue,
                ),
                StatCard(
                  title: 'اشتراكات قريبة',
                  value: '${subscriptions['expiringSoon'] ?? 0}',
                  caption: 'تحتاج متابعة',
                  icon: Icons.notification_important_outlined,
                  color: AppColors.rose,
                ),
              ],
            ),
            const SizedBox(height: 14),
            _ProgressCard(
              title: 'الوضع المالي',
              value: revenue - expense,
              first: revenue,
              second: expense,
            ),
            const SizedBox(height: 14),
            OperationalFocusCard(
              attendanceRate: rate,
              expiringCount: _apiNumber(subscriptions['expiringSoon']),
              netBalance: revenue - expense,
            ),
            const SizedBox(height: 14),
            const ManagementRhythmCard(),
            const SizedBox(height: 14),
            const DataTile(
              title: 'مهام اليوم',
              subtitle:
                  'راجع الحضور، الاشتراكات القريبة، وأي حركة مالية جديدة.',
              icon: Icons.checklist_rtl_outlined,
              badge: 'تشغيل',
              color: AppColors.amber,
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroSummary extends StatelessWidget {
  const _HeroSummary({required this.offline});

  final bool offline;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [AppColors.primary, Color(0xFF12322D)],
        ),
      ),
      child: Row(
        children: [
          const MihaadLogo(size: 56),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'صورة أوضح للحضانة',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  offline
                      ? 'بيانات نموذجية لحين اتصال الباك اند'
                      : 'متصل بالباك اند وجاهز للعمل',
                  style: const TextStyle(color: Color(0xDDEAF7F0), height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class OperationalFocusCard extends StatelessWidget {
  const OperationalFocusCard({
    super.key,
    required this.attendanceRate,
    required this.expiringCount,
    required this.netBalance,
  });

  final num attendanceRate;
  final num expiringCount;
  final num netBalance;

  @override
  Widget build(BuildContext context) {
    final items = [
      _FocusItem(
        title: 'تحصيل استباقي',
        value: '${arNumber(expiringCount)} اشتراك',
        subtitle: expiringCount > 0
            ? 'ابدأ التواصل قبل انتهاء المدة.'
            : 'لا توجد اشتراكات عاجلة الآن.',
        icon: Icons.credit_score_outlined,
        color: AppColors.gold,
      ),
      _FocusItem(
        title: 'انضباط التشغيل',
        value: '${arNumber(attendanceRate)}%',
        subtitle: attendanceRate >= 85
            ? 'الحضور اليوم في مستوى مطمئن.'
            : 'راجع الغياب والتأخير قبل نهاية اليوم.',
        icon: Icons.fact_check_outlined,
        color: AppColors.primary,
      ),
      _FocusItem(
        title: 'أمان الانصراف',
        value: 'توثيق',
        subtitle: 'ثبّت المستلم المصرح له لكل انصراف.',
        icon: Icons.verified_user_outlined,
        color: AppColors.blue,
      ),
      _FocusItem(
        title: 'صافي الشهر',
        value: currency(netBalance),
        subtitle: netBalance >= 0
            ? 'الإيرادات تغطي الالتزامات الحالية.'
            : 'المصروفات تحتاج مراجعة مبكرة.',
        icon: Icons.account_balance_wallet_outlined,
        color: netBalance >= 0 ? AppColors.primary : AppColors.rose,
      ),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'أولويات الإدارة اليوم',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 4),
            const Text(
              'قراءة سريعة تربط التشغيل بالتحصيل والقرار.',
              style: TextStyle(color: AppColors.textMuted, height: 1.5),
            ),
            const SizedBox(height: 14),
            ...items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _FocusRow(item: item),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ManagementRhythmCard extends StatelessWidget {
  const ManagementRhythmCard({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      (
        'يوميًا',
        'حضور، غياب، تأخير، وحالات تحتاج تدخل سريع.',
        Icons.today_outlined,
      ),
      (
        'أسبوعيًا',
        'الفصول الأكثر انتظامًا والاشتراكات التي تحتاج اتصالًا.',
        Icons.view_week_outlined,
      ),
      (
        'شهريًا',
        'فجوة التحصيل، أعلى المصروفات، وصافي الرصيد.',
        Icons.calendar_month_outlined,
      ),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'إيقاع المتابعة',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 12),
            ...items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppColors.mint,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(item.$3, color: AppColors.primary, size: 20),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.$1,
                            style: const TextStyle(fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.$2,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FocusItem {
  const _FocusItem({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;
}

class _FocusRow extends StatelessWidget {
  const _FocusRow({required this.item});

  final _FocusItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: item.color.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(item.icon, color: item.color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 3),
                Text(
                  item.subtitle,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                item.value,
                style: TextStyle(
                  color: item.color,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.title,
    required this.value,
    required this.first,
    required this.second,
  });

  final String title;
  final num value;
  final num first;
  final num second;

  @override
  Widget build(BuildContext context) {
    final total = (first + second).clamp(1, double.infinity);
    final percent = (first / total).clamp(0, 1).toDouble();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              currency(value),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w900,
                color: value >= 0 ? AppColors.primary : AppColors.rose,
              ),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: percent,
                minHeight: 10,
                color: AppColors.gold,
                backgroundColor: AppColors.line,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'الإيرادات ${currency(first)}',
                    style: const TextStyle(color: AppColors.textMuted),
                  ),
                ),
                Text(
                  'المصروفات ${currency(second)}',
                  style: const TextStyle(color: AppColors.textMuted),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

enum DirectoryKind {
  children,
  sections,
  employees,
  transactions,
  subscriptions,
}

num _apiNumber(Object? value) {
  final text = '${value ?? 0}'.replaceAll('%', '').trim();
  return num.tryParse(text) ?? 0;
}

String _todayIsoDate() => DateTime.now().toIso8601String().split('T').first;

String _dateAfterDaysIsoDate(int days) =>
    DateTime.now().add(Duration(days: days)).toIso8601String().split('T').first;

class DirectoryScreen extends StatefulWidget {
  const DirectoryScreen({
    super.key,
    required this.api,
    required this.kind,
    this.onMenuPressed,
  });

  final ApiClient api;
  final DirectoryKind kind;
  final VoidCallback? onMenuPressed;

  @override
  State<DirectoryScreen> createState() => _DirectoryScreenState();
}

class _DirectoryScreenState extends State<DirectoryScreen> {
  final _search = TextEditingController();
  List<Map<String, dynamic>> _items = [];
  final List<Map<String, dynamic>> _localItems = [];
  bool _loading = true;
  bool _offline = false;

  _DirectoryMeta get meta => _meta(widget.kind);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant DirectoryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.kind != widget.kind) _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _items = await meta.loader(widget.api);
      if (_localItems.isNotEmpty) {
        _items = _dedupeById([..._localItems, ..._items]);
      }
      _offline = false;
    } catch (_) {
      _items = _dedupeById([..._localItems, ...meta.fallback]);
      _offline = true;
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<Map<String, dynamic>> _dedupeById(List<Map<String, dynamic>> items) {
    final seen = <String>{};
    final output = <Map<String, dynamic>>[];
    for (final item in items) {
      final id = item['id']?.toString();
      if (id != null && id.isNotEmpty) {
        if (!seen.add(id)) continue;
      }
      output.add(item);
    }
    return output;
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text.trim();
    final filtered = query.isEmpty
        ? _items
        : _items
              .where((item) => item.values.join(' ').contains(query))
              .toList();
    return Scaffold(
      appBar: AppBar(
        leading: widget.onMenuPressed == null
            ? const BackButton()
            : _MenuButton(onPressed: widget.onMenuPressed),
        title: Text(meta.title),
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
          const _ProfileAppBarAction(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'directory-fab-${widget.kind.name}',
        onPressed: () => _showCreateSheet(context),
        icon: const Icon(Icons.add),
        label: Text(meta.addLabel),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 90),
          children: [
            TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'بحث في ${meta.title}',
              ),
            ),
            if (_offline)
              const Padding(
                padding: EdgeInsets.only(top: 10),
                child: Text(
                  'يتم عرض بيانات نموذجية لحين توفر اتصال الباك اند.',
                  style: TextStyle(color: AppColors.textMuted),
                ),
              ),
            if (_loading) const MihaadLoading(compact: true),
            const SizedBox(height: 12),
            if (filtered.isEmpty)
              const EmptyState(message: 'لا توجد بيانات حاليا')
            else
              ...filtered.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: DataTile(
                    title: meta.titleOf(item),
                    subtitle: meta.subtitleOf(item),
                    icon: meta.icon,
                    badge: meta.badgeOf(item),
                    value: meta.valueOf?.call(item),
                    color: meta.color,
                    onTap: () => _showDetailsSheet(context, item),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showCreateSheet(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final extraOptions = await _optionsForCreate(context);
    if (extraOptions == null || !mounted || !context.mounted) {
      return;
    }
    final profileScope = _DashboardProfileScope.of(context);
    final result = await Navigator.of(context).push<_CreateResult>(
      MaterialPageRoute(
        builder: (routeContext) => _DashboardProfileScope(
          api: profileScope.api,
          onProfileChanged: profileScope.onProfileChanged,
          onProfilePressed: () {
            Navigator.of(routeContext).pop();
            profileScope.onProfilePressed();
          },
          child: _AddDirectoryItemPage(
            api: widget.api,
            meta: meta,
            extraOptions: extraOptions,
          ),
        ),
      ),
    );

    if (result == null || !mounted) {
      return;
    }

    if (result.savedLocally) {
      setState(() {
        _localItems.insert(0, result.item);
        _items = _dedupeById([result.item, ..._items]);
        _offline = true;
      });
    } else {
      await _load();
    }

    messenger.showSnackBar(
      SnackBar(
        content: Text(
          result.savedLocally
              ? 'تمت الإضافة محليًا ويمكن ربطها بالباك اند لاحقًا'
              : 'تم حفظ ${meta.addLabel} بنجاح',
        ),
      ),
    );
  }

  Future<Map<String, List<DropdownMenuItem<String>>>?> _optionsForCreate(
    BuildContext context,
  ) async {
    if (widget.kind != DirectoryKind.children) return const {};

    final messenger = ScaffoldMessenger.of(context);
    try {
      final sections = await widget.api.sections();
      if (sections.isEmpty) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text('لازم تضيف فصل الأول قبل إضافة طفل جديد'),
          ),
        );
        return null;
      }
      return {'sectionId': _sectionOptions(sections)};
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text('تعذر تحميل الفصول: $error')),
      );
      return null;
    }
  }

  // ignore: unused_element
  void _showDetails(BuildContext context, Map<String, dynamic> item) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              meta.titleOf(item),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            Text(
              meta.subtitleOf(item),
              style: const TextStyle(color: AppColors.textMuted, height: 1.7),
            ),
            const SizedBox(height: 16),
            if (widget.kind == DirectoryKind.children) ...[
              FilledButton.icon(
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  _editItem(context, item);
                },
                icon: const Icon(Icons.edit_outlined),
                label: const Text('تعديل بيانات الطفل'),
              ),
              const SizedBox(height: 16),
            ],
            ...item.entries
                .take(8)
                .map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            entry.key,
                            style: const TextStyle(color: AppColors.textMuted),
                          ),
                        ),
                        Flexible(
                          child: Text(
                            '${entry.value}',
                            textAlign: TextAlign.end,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  void _showDetailsSheet(BuildContext context, Map<String, dynamic> item) {
    final detailRows = _detailRows(item);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * .82,
          ),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: meta.color.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(meta.icon, color: meta.color),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          meta.titleOf(item),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          meta.subtitleOf(item),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  _editItem(context, item);
                },
                icon: const Icon(Icons.edit_outlined),
                label: Text('تعديل ${meta.title}'),
              ),
              const SizedBox(height: 14),
              if (detailRows.isEmpty)
                const EmptyState(message: 'لا توجد تفاصيل إضافية')
              else
                ...detailRows.map(
                  (row) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.line),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(row.icon, size: 18, color: meta.color),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              row.label,
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Flexible(
                            flex: 2,
                            child: Text(
                              row.value,
                              textAlign: TextAlign.end,
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                height: 1.45,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  List<_DetailRow> _detailRows(Map<String, dynamic> item) {
    return meta.formFields
        .where((field) => !field.key.startsWith('authorized'))
        .map((field) {
          final value = _detailValue(item, field);
          if (value.isEmpty) return null;
          return _DetailRow(field.label, value, field.icon);
        })
        .whereType<_DetailRow>()
        .toList();
  }

  String _detailValue(Map<String, dynamic> item, _DirectoryFormField field) {
    if (field.switchValue) {
      final value = item[field.key];
      if (value == null) return '';
      return value == true ? 'نعم' : 'لا';
    }
    final value = readField(item, [field.key], fallback: '');
    if (value.isEmpty || value == 'null') return '';
    return value;
  }

  Future<void> _editItem(
    BuildContext context,
    Map<String, dynamic> item,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final extraOptions = await _optionsForCreate(context);
    if (extraOptions == null || !mounted || !context.mounted) {
      return;
    }
    final profileScope = _DashboardProfileScope.of(context);
    final result = await Navigator.of(context).push<_CreateResult>(
      MaterialPageRoute(
        builder: (routeContext) => _DashboardProfileScope(
          api: profileScope.api,
          onProfileChanged: profileScope.onProfileChanged,
          onProfilePressed: () {
            Navigator.of(routeContext).pop();
            profileScope.onProfilePressed();
          },
          child: _AddDirectoryItemPage(
            api: widget.api,
            meta: meta,
            existing: item,
            extraOptions: extraOptions,
          ),
        ),
      ),
    );

    if (result == null || !mounted) {
      return;
    }

    setState(() {
      final currentIndex = _items.indexWhere((entry) => identical(entry, item));
      if (currentIndex >= 0) {
        _items[currentIndex] = result.item;
      }

      final localIndex = _localItems.indexWhere((entry) {
        final entryId = entry['id']?.toString();
        final itemId = item['id']?.toString();
        return identical(entry, item) ||
            (entryId != null && itemId != null && entryId == itemId);
      });

      if (localIndex >= 0) {
        _localItems[localIndex] = result.item;
      } else if (result.savedLocally) {
        _localItems.insert(0, result.item);
      }

      _offline = _offline || result.savedLocally;
    });

    messenger.showSnackBar(
      SnackBar(
        content: Text(
          result.savedLocally
              ? 'تم تعديل بيانات الطفل محليًا'
              : 'تم تعديل بيانات الطفل بنجاح',
        ),
      ),
    );
  }
}

class _DetailRow {
  const _DetailRow(this.label, this.value, this.icon);

  final String label;
  final String value;
  final IconData icon;
}

class _DirectoryFormField {
  const _DirectoryFormField({
    required this.key,
    required this.label,
    this.icon = Icons.edit_note_outlined,
    this.required = false,
    this.multiline = false,
    this.number = false,
    this.switchValue = false,
    this.defaultValue = '',
    this.defaultBool = false,
    this.options,
  });

  final String key;
  final String label;
  final IconData icon;
  final bool required;
  final bool multiline;
  final bool number;
  final bool switchValue;
  final String defaultValue;
  final bool defaultBool;
  final List<DropdownMenuItem<String>>? options;
}

class _AddDirectoryItemPage extends StatefulWidget {
  const _AddDirectoryItemPage({
    required this.api,
    required this.meta,
    this.existing,
    this.extraOptions = const {},
  });

  final ApiClient api;
  final _DirectoryMeta meta;
  final Map<String, dynamic>? existing;
  final Map<String, List<DropdownMenuItem<String>>> extraOptions;

  @override
  State<_AddDirectoryItemPage> createState() => _AddDirectoryItemPageState();
}

class _AddDirectoryItemPageState extends State<_AddDirectoryItemPage> {
  final _formKey = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _controllers;
  late final Map<String, bool> _switches;
  final Map<String, String> _selectedLabels = {};
  bool _saving = false;
  String? _backendNote;
  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _controllers = {};
    _switches = {};
    for (final field in widget.meta.formFields) {
      final existingValue = widget.existing == null
          ? ''
          : readField(widget.existing!, [field.key], fallback: '');
      if (field.switchValue) {
        _switches[field.key] =
            widget.existing?[field.key] == true ||
            existingValue == 'true' ||
            (widget.existing == null && field.defaultBool);
      } else {
        _controllers[field.key] = TextEditingController(
          text: existingValue.isNotEmpty ? existingValue : field.defaultValue,
        );
      }
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Map<String, dynamic> _values() {
    return {
      for (final entry in _controllers.entries)
        entry.key: entry.value.text.trim(),
      for (final entry in _switches.entries) entry.key: entry.value,
      for (final entry in _selectedLabels.entries)
        '${entry.key}Label': entry.value,
    };
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _saving) {
      return;
    }

    final values = _values();
    final body = widget.meta.createBody(values);
    final item = widget.meta.localItem(values, existing: widget.existing);
    var savedLocally = false;

    setState(() {
      _saving = true;
      _backendNote = null;
    });

    try {
      final id = widget.existing?['id']?.toString();
      if (_isEditing && id != null && !id.startsWith('local-')) {
        await widget.api.put('${widget.meta.path}/$id', body);
      } else if (!_isEditing) {
        await widget.api.post(widget.meta.path, body);
      } else {
        await widget.api.put('${widget.meta.path}/$id', body);
        savedLocally = true;
      }
    } catch (error) {
      savedLocally = true;
      _backendNote = error.toString();
      await widget.api.cacheLocal(widget.meta.path, item);
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }

    if (!mounted) {
      return;
    }

    Navigator.of(
      context,
    ).pop(_CreateResult(item: item, savedLocally: savedLocally));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? 'تعديل ${widget.meta.title}' : widget.meta.addLabel,
        ),
        actions: const [_ProfileAppBarAction()],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isEditing
                            ? 'تعديل ${widget.meta.title}'
                            : widget.meta.addLabel,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'املأ البيانات الأساسية، ويمكن استكمال باقي التفاصيل بعد الربط الكامل بالباك اند.',
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ...widget.meta.formFields.map(_buildField),
                      if (_backendNote != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          _backendNote!,
                          style: const TextStyle(
                            color: AppColors.rose,
                            height: 1.5,
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                      FilledButton.icon(
                        onPressed: _saving ? null : _save,
                        icon: _saving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.save_outlined),
                        label: Text(
                          _saving
                              ? 'جاري الحفظ...'
                              : (_isEditing ? 'حفظ التعديل' : 'حفظ'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(_DirectoryFormField field) {
    if (field.switchValue) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: SwitchListTile(
          contentPadding: EdgeInsets.zero,
          secondary: Icon(field.icon),
          title: Text(field.label),
          value: _switches[field.key] ?? field.defaultBool,
          onChanged: (value) => setState(() => _switches[field.key] = value),
        ),
      );
    }

    final controller = _controllers[field.key]!;
    final options = widget.extraOptions[field.key] ?? field.options;
    if (options != null) {
      final values = options
          .map((item) => item.value)
          .whereType<String>()
          .toSet();
      final currentValue = values.contains(controller.text)
          ? controller.text
          : null;
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: DropdownButtonFormField<String>(
          initialValue: currentValue,
          items: options,
          decoration: InputDecoration(
            labelText: field.label,
            prefixIcon: Icon(field.icon),
          ),
          validator: field.required
              ? (value) => value == null || value.trim().isEmpty
                    ? '${field.label} مطلوب'
                    : null
              : null,
          onChanged: (value) {
            controller.text = value ?? '';
            _selectedLabels[field.key] = _labelForOption(options, value);
          },
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        maxLines: field.multiline ? 3 : 1,
        keyboardType: field.multiline
            ? TextInputType.multiline
            : (field.number ? TextInputType.number : TextInputType.text),
        textInputAction: field.multiline
            ? TextInputAction.newline
            : TextInputAction.next,
        decoration: InputDecoration(
          labelText: field.label,
          prefixIcon: Icon(field.icon),
        ),
        validator: field.required
            ? (value) => value == null || value.trim().isEmpty
                  ? '${field.label} مطلوب'
                  : null
            : null,
      ),
    );
  }
}

class _CreateResult {
  const _CreateResult({required this.item, required this.savedLocally});

  final Map<String, dynamic> item;
  final bool savedLocally;
}

class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key, required this.api, this.onMenuPressed});

  final ApiClient api;
  final VoidCallback? onMenuPressed;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          leading: _MenuButton(onPressed: onMenuPressed),
          title: const Text('الحضور والانصراف'),
          actions: const [_ProfileAppBarAction()],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'الأطفال'),
              Tab(text: 'الموظفين'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _AttendanceBoard(api: api, employees: false),
            _AttendanceBoard(api: api, employees: true),
          ],
        ),
      ),
    );
  }
}

// ignore: unused_element
class _AttendanceList extends StatefulWidget {
  const _AttendanceList({required this.api, required this.employees});

  final ApiClient api;
  final bool employees;

  @override
  State<_AttendanceList> createState() => _AttendanceListState();
}

class _AttendanceListState extends State<_AttendanceList> {
  late Future<List<Map<String, dynamic>>> _future = _load();

  Future<List<Map<String, dynamic>>> _load() async {
    try {
      return widget.employees
          ? await widget.api.employeeAttendance()
          : await widget.api.childAttendance();
    } catch (_) {
      return widget.employees ? SampleData.employees : SampleData.children;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _future,
      builder: (context, snapshot) {
        final items = snapshot.data ?? [];
        return ListView(
          padding: const EdgeInsets.all(18),
          children: [
            FilledButton.icon(
              onPressed: () => setState(() => _future = _load()),
              icon: const Icon(Icons.refresh),
              label: const Text('تحديث سجلات الحضور'),
            ),
            const SizedBox(height: 12),
            if (snapshot.connectionState == ConnectionState.waiting)
              const MihaadLoading(compact: true),
            if (items.isEmpty)
              const EmptyState(message: 'لا توجد سجلات حضور حاليا')
            else
              ...items.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: DataTile(
                    title: readField(item, [
                      'child.name',
                      'employee.name',
                      'name',
                    ]),
                    subtitle: widget.employees
                        ? readField(item, [
                            'jobTitle',
                            'status',
                          ], fallback: 'موظف')
                        : readField(item, [
                            'section.name',
                            'status',
                          ], fallback: 'طفل'),
                    icon: widget.employees
                        ? Icons.badge_outlined
                        : Icons.child_care_outlined,
                    badge: readField(item, ['status'], fallback: 'جاهز'),
                    color: AppColors.primary,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _AttendanceBoard extends StatefulWidget {
  const _AttendanceBoard({required this.api, required this.employees});

  final ApiClient api;
  final bool employees;

  @override
  State<_AttendanceBoard> createState() => _AttendanceBoardState();
}

class _AttendanceBoardState extends State<_AttendanceBoard> {
  final _search = TextEditingController();
  List<Map<String, dynamic>> _records = [];
  List<Map<String, dynamic>> _entities = [];
  List<Map<String, dynamic>> _sections = [];
  String? _statusFilter;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _records = widget.employees
          ? await widget.api.employeeAttendance()
          : await widget.api.childAttendance();
      _entities = widget.employees
          ? await widget.api.employees()
          : await widget.api.children();
      _sections = widget.employees ? [] : await widget.api.sections();
    } catch (_) {
      _records = [];
      _entities = widget.employees ? SampleData.employees : SampleData.children;
      _sections = widget.employees ? [] : SampleData.sections;
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredRecords();
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
        children: [
          _AttendanceHeader(
            employees: widget.employees,
            total: filtered.length,
            present: _count(filtered, 'PRESENT'),
            absent: _count(filtered, 'ABSENT'),
            late: _count(filtered, 'LATE'),
            onCheckIn: () => _openAttendanceForm(_AttendanceAction.checkin),
            onLate: () => _openAttendanceForm(_AttendanceAction.late),
            onAbsent: () => _openAttendanceForm(_AttendanceAction.absent),
            onRefresh: _load,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: widget.employees
                  ? 'بحث باسم الموظف'
                  : 'بحث باسم الطفل أو الفصل',
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _statusChip(null, 'الكل'),
              _statusChip('PRESENT', 'حاضر'),
              _statusChip('ABSENT', 'غائب'),
              _statusChip('LATE', 'متأخر'),
            ],
          ),
          const SizedBox(height: 14),
          if (_loading) const MihaadLoading(compact: true),
          if (!_loading && filtered.isEmpty)
            EmptyState(
              message: widget.employees
                  ? 'لا توجد سجلات حضور موظفين'
                  : 'لا توجد سجلات حضور أطفال',
            )
          else
            ...filtered.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _AttendanceRecordCard(
                  record: item,
                  employees: widget.employees,
                  sectionName: _sectionName(
                    readField(item, ['sectionId', 'child.sectionId']),
                  ),
                  onCheckIn: item['_pending'] == true
                      ? () => _openAttendanceForm(
                          _AttendanceAction.checkin,
                          entityId: _entityIdOfRow(item),
                        )
                      : null,
                  onLate: item['_pending'] == true
                      ? () => _openAttendanceForm(
                          _AttendanceAction.late,
                          entityId: _entityIdOfRow(item),
                        )
                      : null,
                  onAbsent: item['_pending'] == true
                      ? () => _openAttendanceForm(
                          _AttendanceAction.absent,
                          entityId: _entityIdOfRow(item),
                        )
                      : null,
                  onCheckout: _canCheckout(item)
                      ? () => _openAttendanceForm(
                          _AttendanceAction.checkout,
                          record: item,
                        )
                      : null,
                  onStatusChange: () => _openStatusSheet(item),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _statusChip(String? value, String label) {
    return ChoiceChip(
      label: Text(label),
      selected: _statusFilter == value,
      onSelected: (_) => setState(() => _statusFilter = value),
    );
  }

  List<Map<String, dynamic>> _filteredRecords() {
    final query = _search.text.trim();
    return _attendanceRows().where((record) {
      if (_statusFilter != null && record['status'] != _statusFilter) {
        return false;
      }
      if (query.isEmpty) return true;
      return [
        readField(record, ['child.name', 'employee.name']),
        readField(record, ['employee.jobTitle']),
        _sectionName(readField(record, ['sectionId', 'child.sectionId'])),
      ].join(' ').contains(query);
    }).toList();
  }

  List<Map<String, dynamic>> _attendanceRows() {
    final today = _todayIsoDate();
    final rows = <Map<String, dynamic>>[];
    final usedEntityIds = <String>{};

    for (final record in _records) {
      final recordDate = readField(record, ['date']).split('T').first;
      final entityId = _entityIdOfRow(record);
      if (recordDate == today && entityId.isNotEmpty) {
        usedEntityIds.add(entityId);
      }
      rows.add(record);
    }

    for (final entity in _entities) {
      final id = readField(entity, ['id', '_id']);
      if (id.isEmpty || usedEntityIds.contains(id)) continue;
      rows.insert(0, _pendingAttendanceRow(entity));
    }

    return rows;
  }

  Map<String, dynamic> _pendingAttendanceRow(Map<String, dynamic> entity) {
    final id = readField(entity, ['id', '_id']);
    if (widget.employees) {
      return {
        'id': 'pending-employee-$id',
        '_pending': true,
        'employeeId': id,
        'date': _todayIsoDate(),
        'status': 'READY',
        'employee': {
          'id': id,
          'name': readField(entity, ['name'], fallback: 'موظف'),
          'jobTitle': readField(entity, ['jobTitle'], fallback: 'موظف'),
        },
      };
    }
    return {
      'id': 'pending-child-$id',
      '_pending': true,
      'childId': id,
      'sectionId': readField(entity, ['sectionId']),
      'date': _todayIsoDate(),
      'status': 'READY',
      'child': {
        'id': id,
        'name': readField(entity, ['name'], fallback: 'طفل'),
        'sectionId': readField(entity, ['sectionId']),
      },
    };
  }

  String _entityIdOfRow(Map<String, dynamic> row) {
    return widget.employees
        ? readField(row, ['employeeId', 'employee.id'])
        : readField(row, ['childId', 'child.id']);
  }

  int _count(List<Map<String, dynamic>> records, String status) =>
      records.where((record) => record['status'] == status).length;

  bool _canCheckout(Map<String, dynamic> record) =>
      record['_pending'] != true &&
      record['status'] != 'READY' &&
      record['status'] != 'ABSENT' &&
      readField(record, ['checkOut'], fallback: '').isEmpty;

  String _sectionName(String id) {
    if (id.isEmpty) return '-';
    for (final section in _sections) {
      if (section['id']?.toString() == id) {
        return readField(section, ['name'], fallback: id);
      }
    }
    return id;
  }

  Future<void> _openAttendanceForm(
    _AttendanceAction action, {
    Map<String, dynamic>? record,
    String? entityId,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    if (action != _AttendanceAction.checkout && _entities.isEmpty) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            widget.employees
                ? 'لازم تضيف موظف الأول قبل تسجيل الحضور'
                : 'لازم تضيف طفل الأول قبل تسجيل الحضور',
          ),
        ),
      );
      return;
    }

    final result = await showModalBottomSheet<_AttendanceFormResult>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _AttendanceFormSheet(
        employees: widget.employees,
        action: action,
        entities: _entities,
        sections: _sections,
        record: record,
        initialEntityId: entityId,
      ),
    );
    if (result == null || !mounted) return;

    try {
      if (widget.employees) {
        await _saveEmployeeAttendance(action, result, record);
      } else {
        await _saveChildAttendance(action, result, record);
      }
      await _load();
      if (mounted) {
        messenger.showSnackBar(
          const SnackBar(content: Text('تم حفظ الحضور بنجاح')),
        );
      }
    } catch (error) {
      if (mounted) messenger.showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  Future<void> _openStatusSheet(Map<String, dynamic> record) async {
    final messenger = ScaffoldMessenger.of(context);
    final result = await showModalBottomSheet<_AttendanceStatusResult>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _AttendanceStatusSheet(
        initialStatus: record['status'] == 'READY'
            ? 'PRESENT'
            : readField(record, ['status'], fallback: 'PRESENT'),
        initialLateMinutes:
            int.tryParse(readField(record, ['lateMinutes'], fallback: '10')) ??
            10,
        initialNotes: readField(record, ['notes']),
      ),
    );
    if (result == null || !mounted) return;

    try {
      await _saveAttendanceStatus(record, result);
      await _load();
      if (mounted) {
        messenger.showSnackBar(
          const SnackBar(content: Text('تم حفظ حالة الحضور بنجاح')),
        );
      }
    } catch (error) {
      if (mounted) messenger.showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  Future<void> _saveAttendanceStatus(
    Map<String, dynamic> record,
    _AttendanceStatusResult result,
  ) async {
    final entityId = _entityIdOfRow(record);
    final isPending = record['_pending'] == true;
    if (entityId.isEmpty) {
      throw Exception(
        widget.employees
            ? 'لا يمكن تحديد الموظف لهذا السجل'
            : 'لا يمكن تحديد الطفل لهذا السجل',
      );
    }

    if (isPending) {
      if (widget.employees) {
        await _createEmployeeStatus(entityId, result);
      } else {
        await _createChildStatus(record, entityId, result);
      }
      return;
    }

    final id = readField(record, ['id', '_id']);
    if (id.isEmpty) {
      throw Exception('لا يمكن تحديد سجل الحضور');
    }
    final payload = {
      'status': result.status,
      'notes': result.notes,
      'lateMinutes': result.status == 'LATE' ? result.lateMinutes : 0,
      if (result.status == 'ABSENT') 'checkOut': null,
      if (result.status != 'ABSENT') 'checkInTime': _timeNow(),
    };
    await widget.api.put(
      widget.employees
          ? '/attendance/employees/$id'
          : '/attendance/children/$id',
      payload,
    );
  }

  Future<void> _createChildStatus(
    Map<String, dynamic> record,
    String childId,
    _AttendanceStatusResult result,
  ) async {
    if (result.status == 'ABSENT') {
      await widget.api.post('/attendance/children/absent', {
        'childId': childId,
        'date': _todayIsoDate(),
        'notes': result.notes,
      });
      return;
    }

    await widget.api.post('/attendance/children/checkin', {
      'childId': childId,
      'sectionId': readField(record, ['sectionId', 'child.sectionId']),
      'notes': result.notes,
      'checkInTime': _timeNow(),
      if (result.status == 'LATE') 'lateMinutes': result.lateMinutes,
    });
  }

  Future<void> _createEmployeeStatus(
    String employeeId,
    _AttendanceStatusResult result,
  ) async {
    if (result.status == 'ABSENT') {
      await widget.api.post('/attendance/employees/absent', {
        'employeeId': employeeId,
        'date': _todayIsoDate(),
        'notes': result.notes,
      });
      return;
    }

    await widget.api.post('/attendance/employees/checkin', {
      'employeeId': employeeId,
      'notes': result.notes,
      'checkInTime': _timeNow(),
      if (result.status == 'LATE') 'lateMinutes': result.lateMinutes,
    });
  }

  Future<void> _saveChildAttendance(
    _AttendanceAction action,
    _AttendanceFormResult result,
    Map<String, dynamic>? record,
  ) async {
    if (action == _AttendanceAction.checkin ||
        action == _AttendanceAction.late) {
      await widget.api.post('/attendance/children/checkin', {
        'childId': result.entityId,
        'sectionId': result.sectionId,
        'notes': result.notes,
        if (result.isLate) 'checkInTime': result.checkInTime,
        if (result.isLate) 'lateMinutes': result.lateMinutes,
      });
    } else if (action == _AttendanceAction.absent) {
      await widget.api.post('/attendance/children/absent', {
        'childId': result.entityId,
        'date': result.date,
        'notes': result.notes,
      });
    } else {
      await widget.api.put('/attendance/children/${record?['id']}/checkout', {
        'receivedBy': result.receivedBy,
        'notes': result.notes,
      });
    }
  }

  Future<void> _saveEmployeeAttendance(
    _AttendanceAction action,
    _AttendanceFormResult result,
    Map<String, dynamic>? record,
  ) async {
    if (action == _AttendanceAction.checkin ||
        action == _AttendanceAction.late) {
      await widget.api.post('/attendance/employees/checkin', {
        'employeeId': result.entityId,
        'notes': result.notes,
        if (result.isLate) 'checkInTime': result.checkInTime,
        if (result.isLate) 'lateMinutes': result.lateMinutes,
        if (result.isLate) 'deductionAmount': result.deductionAmount,
      });
    } else if (action == _AttendanceAction.absent) {
      await widget.api.post('/attendance/employees/absent', {
        'employeeId': result.entityId,
        'date': result.date,
        'notes': result.notes,
      });
    } else {
      await widget.api.put('/attendance/employees/${record?['id']}/checkout', {
        'notes': result.notes,
      });
    }
  }
}

enum _AttendanceAction { checkin, late, absent, checkout }

class _AttendanceFormResult {
  const _AttendanceFormResult({
    this.entityId,
    this.sectionId,
    this.date,
    this.isLate = false,
    this.checkInTime,
    this.lateMinutes,
    this.deductionAmount,
    this.receivedBy,
    this.notes,
  });

  final String? entityId;
  final String? sectionId;
  final String? date;
  final bool isLate;
  final String? checkInTime;
  final int? lateMinutes;
  final num? deductionAmount;
  final String? receivedBy;
  final String? notes;
}

class _AttendanceStatusResult {
  const _AttendanceStatusResult({
    required this.status,
    this.lateMinutes,
    this.notes,
  });

  final String status;
  final int? lateMinutes;
  final String? notes;
}

class _AttendanceHeader extends StatelessWidget {
  const _AttendanceHeader({
    required this.employees,
    required this.total,
    required this.present,
    required this.absent,
    required this.late,
    required this.onCheckIn,
    required this.onLate,
    required this.onAbsent,
    required this.onRefresh,
  });

  final bool employees;
  final int total;
  final int present;
  final int absent;
  final int late;
  final VoidCallback onCheckIn;
  final VoidCallback onLate;
  final VoidCallback onAbsent;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  employees ? Icons.badge_outlined : Icons.child_care_outlined,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    employees ? 'حضور الموظفين' : 'حضور الأطفال',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'تحديث',
                  onPressed: onRefresh,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _AttendanceStatChip(label: 'الإجمالي', value: total),
                _AttendanceStatChip(
                  label: 'حاضر',
                  value: present,
                  color: AppColors.primary,
                ),
                _AttendanceStatChip(
                  label: 'غائب',
                  value: absent,
                  color: AppColors.rose,
                ),
                _AttendanceStatChip(
                  label: 'متأخر',
                  value: late,
                  color: AppColors.gold,
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                onPressed: onCheckIn,
                icon: const Icon(Icons.login_outlined),
                label: const Text('تسجيل حضور'),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.gold.withValues(alpha: .18),
                      foregroundColor: AppColors.gold,
                    ),
                    onPressed: onLate,
                    icon: const Icon(Icons.schedule_outlined),
                    label: const Text('تسجيل متأخر'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.rose,
                      side: const BorderSide(color: AppColors.rose),
                    ),
                    onPressed: onAbsent,
                    icon: const Icon(Icons.person_off_outlined),
                    label: const Text('تسجيل غياب'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AttendanceStatChip extends StatelessWidget {
  const _AttendanceStatChip({
    required this.label,
    required this.value,
    this.color = AppColors.blue,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: .18)),
      ),
      child: Text(
        '$label $value',
        style: TextStyle(color: color, fontWeight: FontWeight.w900),
      ),
    );
  }
}

class _AttendanceRecordCard extends StatelessWidget {
  const _AttendanceRecordCard({
    required this.record,
    required this.employees,
    required this.sectionName,
    this.onCheckIn,
    this.onLate,
    this.onAbsent,
    this.onCheckout,
    this.onStatusChange,
  });

  final Map<String, dynamic> record;
  final bool employees;
  final String sectionName;
  final VoidCallback? onCheckIn;
  final VoidCallback? onLate;
  final VoidCallback? onAbsent;
  final VoidCallback? onCheckout;
  final VoidCallback? onStatusChange;

  @override
  Widget build(BuildContext context) {
    final name = readField(record, ['child.name', 'employee.name']);
    final status = readField(record, ['status'], fallback: 'PRESENT');
    final checkIn = _timeOnly(readField(record, ['checkIn']));
    final checkOut = _timeOnly(readField(record, ['checkOut']));
    final lateMinutes = readField(record, ['lateMinutes'], fallback: '0');
    final color = status == 'ABSENT'
        ? AppColors.rose
        : status == 'LATE' || status == 'READY'
        ? AppColors.gold
        : AppColors.primary;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: color.withValues(alpha: .12),
                  foregroundColor: color,
                  child: Text(name.isEmpty ? '?' : name.characters.first),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name.isEmpty ? '-' : name,
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        employees
                            ? readField(record, [
                                'employee.jobTitle',
                              ], fallback: 'موظف')
                            : sectionName,
                        style: const TextStyle(color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ),
                Chip(
                  label: Text(_attendanceLabel(status)),
                  backgroundColor: color.withValues(alpha: .1),
                  side: BorderSide(color: color.withValues(alpha: .18)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _MiniInfo(label: 'التاريخ', value: _dateOnly(record['date'])),
                _MiniInfo(label: 'الحضور', value: checkIn),
                _MiniInfo(label: 'الانصراف', value: checkOut),
                if (status == 'LATE')
                  _MiniInfo(label: 'التأخير', value: '$lateMinutes دقيقة'),
                if (!employees)
                  _MiniInfo(
                    label: 'استلم بواسطة',
                    value: readField(record, ['receivedBy'], fallback: '-'),
                  ),
              ],
            ),
            if (onStatusChange != null) ...[
              const SizedBox(height: 12),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: FilledButton.tonalIcon(
                  onPressed: onStatusChange,
                  icon: const Icon(Icons.tune_outlined),
                  label: Text(
                    record['_pending'] == true
                        ? 'تسجيل الحالة'
                        : 'تغيير الحالة',
                  ),
                ),
              ),
            ],
            if (onCheckout != null) ...[
              const SizedBox(height: 12),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: FilledButton.tonalIcon(
                  onPressed: onCheckout,
                  icon: const Icon(Icons.logout_outlined),
                  label: const Text('انصراف'),
                ),
              ),
            ],
            if (onCheckIn != null) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: onCheckIn,
                  icon: const Icon(Icons.login_outlined),
                  label: const Text('تسجيل حضور'),
                ),
              ),
            ],
            if (onLate != null || onAbsent != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  if (onLate != null)
                    Expanded(
                      child: FilledButton.tonalIcon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.gold.withValues(
                            alpha: .18,
                          ),
                          foregroundColor: AppColors.gold,
                        ),
                        onPressed: onLate,
                        icon: const Icon(Icons.schedule_outlined),
                        label: const Text('تسجيل متأخر'),
                      ),
                    ),
                  if (onLate != null && onAbsent != null)
                    const SizedBox(width: 10),
                  if (onAbsent != null)
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.rose,
                          side: const BorderSide(color: AppColors.rose),
                        ),
                        onPressed: onAbsent,
                        icon: const Icon(Icons.person_off_outlined),
                        label: const Text('تسجيل غياب'),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MiniInfo extends StatelessWidget {
  const _MiniInfo({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.line),
      ),
      child: Text(
        '$label: ${value.isEmpty ? '-' : value}',
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _AttendanceStatusSheet extends StatefulWidget {
  const _AttendanceStatusSheet({
    required this.initialStatus,
    required this.initialLateMinutes,
    this.initialNotes,
  });

  final String initialStatus;
  final int initialLateMinutes;
  final String? initialNotes;

  @override
  State<_AttendanceStatusSheet> createState() => _AttendanceStatusSheetState();
}

class _AttendanceStatusSheetState extends State<_AttendanceStatusSheet> {
  final _formKey = GlobalKey<FormState>();
  late String _status = widget.initialStatus;
  late final TextEditingController _lateMinutes = TextEditingController(
    text: widget.initialLateMinutes.toString(),
  );
  late final TextEditingController _notes = TextEditingController(
    text: widget.initialNotes ?? '',
  );

  @override
  void dispose() {
    _lateMinutes.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          18,
          8,
          18,
          MediaQuery.viewInsetsOf(context).bottom + 18,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'تحديد حالة الحضور',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 14),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                    value: 'PRESENT',
                    icon: Icon(Icons.check_circle_outline),
                    label: Text('حاضر'),
                  ),
                  ButtonSegment(
                    value: 'ABSENT',
                    icon: Icon(Icons.person_off_outlined),
                    label: Text('غائب'),
                  ),
                  ButtonSegment(
                    value: 'LATE',
                    icon: Icon(Icons.schedule_outlined),
                    label: Text('متأخر'),
                  ),
                ],
                selected: {_status},
                onSelectionChanged: (value) =>
                    setState(() => _status = value.first),
              ),
              if (_status == 'LATE') ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _lateMinutes,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'مدة التأخير بالدقائق',
                    prefixIcon: Icon(Icons.timer_outlined),
                  ),
                  validator: (value) {
                    final minutes = int.tryParse(value?.trim() ?? '');
                    if (minutes == null || minutes <= 0) {
                      return 'اكتب مدة التأخير بشكل صحيح';
                    }
                    return null;
                  },
                ),
              ],
              const SizedBox(height: 12),
              TextFormField(
                controller: _notes,
                minLines: 2,
                maxLines: 4,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                decoration: const InputDecoration(
                  labelText: 'ملاحظات',
                  prefixIcon: Icon(Icons.notes_outlined),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    if (!_formKey.currentState!.validate()) return;
                    Navigator.pop(
                      context,
                      _AttendanceStatusResult(
                        status: _status,
                        lateMinutes: _status == 'LATE'
                            ? int.tryParse(_lateMinutes.text.trim())
                            : null,
                        notes: _notes.text.trim(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('حفظ الحالة'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AttendanceFormSheet extends StatefulWidget {
  const _AttendanceFormSheet({
    required this.employees,
    required this.action,
    required this.entities,
    required this.sections,
    this.record,
    this.initialEntityId,
  });

  final bool employees;
  final _AttendanceAction action;
  final List<Map<String, dynamic>> entities;
  final List<Map<String, dynamic>> sections;
  final Map<String, dynamic>? record;
  final String? initialEntityId;

  @override
  State<_AttendanceFormSheet> createState() => _AttendanceFormSheetState();
}

class _AttendanceFormSheetState extends State<_AttendanceFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _notes = TextEditingController();
  final _receivedBy = TextEditingController();
  final _lateMinutes = TextEditingController();
  final _deduction = TextEditingController();
  String? _entityId;
  String? _sectionId;
  String _date = _todayIsoDate();
  String _checkInTime = _timeNow();
  late bool _isLate = widget.action == _AttendanceAction.late;

  @override
  void initState() {
    super.initState();
    _entityId = widget.initialEntityId;
    if (widget.action == _AttendanceAction.late) {
      _lateMinutes.text = '10';
    }
    if (!widget.employees && _entityId != null) {
      _sectionId = _selectedChildSectionId(_entityId);
    }
  }

  @override
  void dispose() {
    _notes.dispose();
    _receivedBy.dispose();
    _lateMinutes.dispose();
    _deduction.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Form(
        key: _formKey,
        child: ListView(
          shrinkWrap: true,
          padding: EdgeInsets.fromLTRB(
            18,
            8,
            18,
            MediaQuery.viewInsetsOf(context).bottom + 18,
          ),
          children: [
            Text(
              _title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 14),
            if (widget.action != _AttendanceAction.checkout) ...[
              DropdownButtonFormField<String>(
                initialValue: _entityId,
                items: widget.entities.map((entity) {
                  final id = readField(entity, ['id', '_id']);
                  final name = readField(entity, ['name'], fallback: id);
                  return DropdownMenuItem(value: id, child: Text(name));
                }).toList(),
                decoration: InputDecoration(
                  labelText: widget.employees ? 'الموظف' : 'الطفل',
                  prefixIcon: Icon(
                    widget.employees
                        ? Icons.badge_outlined
                        : Icons.child_care_outlined,
                  ),
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? 'الاختيار مطلوب' : null,
                onChanged: (value) {
                  setState(() {
                    _entityId = value;
                    if (!widget.employees) {
                      _sectionId = _selectedChildSectionId(value);
                    }
                  });
                },
              ),
              const SizedBox(height: 12),
            ],
            if (!widget.employees &&
                (widget.action == _AttendanceAction.checkin ||
                    widget.action == _AttendanceAction.late)) ...[
              DropdownButtonFormField<String>(
                initialValue: _sectionId,
                items: widget.sections.map((section) {
                  final id = readField(section, ['id', '_id']);
                  final name = readField(section, ['name'], fallback: id);
                  return DropdownMenuItem(value: id, child: Text(name));
                }).toList(),
                decoration: const InputDecoration(
                  labelText: 'الفصل',
                  prefixIcon: Icon(Icons.domain_outlined),
                ),
                onChanged: (value) => setState(() => _sectionId = value),
              ),
              const SizedBox(height: 12),
            ],
            if (widget.action == _AttendanceAction.absent) ...[
              TextFormField(
                initialValue: _date,
                decoration: const InputDecoration(
                  labelText: 'التاريخ',
                  prefixIcon: Icon(Icons.calendar_today_outlined),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'التاريخ مطلوب'
                    : null,
                onChanged: (value) => _date = value.trim(),
              ),
              const SizedBox(height: 12),
            ],
            if (widget.action == _AttendanceAction.checkin ||
                widget.action == _AttendanceAction.late) ...[
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('تسجيل حضور متأخر'),
                value: _isLate,
                onChanged: widget.action == _AttendanceAction.late
                    ? null
                    : (value) => setState(() => _isLate = value),
              ),
              if (_isLate) ...[
                TextFormField(
                  initialValue: _checkInTime,
                  decoration: const InputDecoration(
                    labelText: 'وقت الوصول HH:mm',
                    prefixIcon: Icon(Icons.schedule_outlined),
                  ),
                  validator: (value) =>
                      _isLate && (value == null || value.trim().isEmpty)
                      ? 'وقت الوصول مطلوب'
                      : null,
                  onChanged: (value) => _checkInTime = value.trim(),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _lateMinutes,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'مدة التأخير بالدقيقة',
                    prefixIcon: Icon(Icons.timer_outlined),
                  ),
                  validator: (value) =>
                      _isLate && (int.tryParse(value ?? '') ?? 0) <= 0
                      ? 'مدة التأخير مطلوبة'
                      : null,
                ),
                const SizedBox(height: 12),
                if (widget.employees)
                  TextFormField(
                    controller: _deduction,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'قيمة الخصم',
                      prefixIcon: Icon(Icons.money_off_outlined),
                    ),
                  ),
              ],
            ],
            if (widget.action == _AttendanceAction.checkout &&
                !widget.employees) ...[
              TextFormField(
                controller: _receivedBy,
                decoration: const InputDecoration(
                  labelText: 'استلم بواسطة',
                  prefixIcon: Icon(Icons.person_pin_outlined),
                ),
              ),
              const SizedBox(height: 12),
            ],
            TextFormField(
              controller: _notes,
              minLines: 2,
              maxLines: 4,
              keyboardType: TextInputType.multiline,
              decoration: const InputDecoration(
                labelText: 'ملاحظات',
                prefixIcon: Icon(Icons.notes_outlined),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_outlined),
              label: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }

  String get _title {
    final entity = widget.employees ? 'موظف' : 'طفل';
    return switch (widget.action) {
      _AttendanceAction.checkin => 'تسجيل حضور $entity',
      _AttendanceAction.late => 'تسجيل متأخر $entity',
      _AttendanceAction.absent => 'تسجيل غياب $entity',
      _AttendanceAction.checkout => 'تسجيل انصراف $entity',
    };
  }

  String? _selectedChildSectionId(String? childId) {
    for (final child in widget.entities) {
      if (readField(child, ['id', '_id']) == childId) {
        return readField(child, ['sectionId'], fallback: '');
      }
    }
    return null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      _AttendanceFormResult(
        entityId: _entityId,
        sectionId: _sectionId,
        date: _date,
        isLate: _isLate,
        checkInTime: _checkInTime,
        lateMinutes: int.tryParse(_lateMinutes.text.trim()),
        deductionAmount: num.tryParse(_deduction.text.trim()),
        receivedBy: _receivedBy.text.trim(),
        notes: _notes.text.trim(),
      ),
    );
  }
}

String _attendanceLabel(String status) {
  return switch (status) {
    'READY' => 'غير مسجل',
    'ABSENT' => 'غائب',
    'LATE' => 'متأخر',
    'PRESENT' => 'حاضر',
    'EXCUSED' => 'بعذر',
    _ => status,
  };
}

String _dateOnly(Object? value) {
  final text = value?.toString() ?? '';
  if (text.length >= 10) return text.substring(0, 10);
  return text.isEmpty ? '-' : text;
}

String _timeOnly(Object? value) {
  final text = value?.toString() ?? '';
  final date = DateTime.tryParse(text);
  if (date == null) return text.isEmpty ? '-' : text;
  return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
}

String _timeNow() {
  final now = DateTime.now();
  return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
}

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key, required this.api, this.onMenuPressed});

  final ApiClient api;
  final VoidCallback? onMenuPressed;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: _MenuButton(onPressed: onMenuPressed),
        title: const Text('المزيد'),
        actions: const [_ProfileAppBarAction()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          DataTile(
            title: 'الفصول',
            subtitle: 'إدارة فصول الحضانة والطاقات الاستيعابية',
            icon: Icons.domain_outlined,
            color: AppColors.primary,
            onTap: () => _open(context, DirectoryKind.sections),
          ),
          const SizedBox(height: 10),
          DataTile(
            title: 'الموظفين',
            subtitle: 'بيانات الموظفين والرواتب والتقارير',
            icon: Icons.groups_outlined,
            color: AppColors.blue,
            onTap: () => _open(context, DirectoryKind.employees),
          ),
          const SizedBox(height: 10),
          DataTile(
            title: 'الإيرادات والمصروفات',
            subtitle: 'تسجيل ومراجعة الحركة المالية',
            icon: Icons.wallet_outlined,
            color: AppColors.gold,
            onTap: () => _open(context, DirectoryKind.transactions),
          ),
          const SizedBox(height: 10),
          DataTile(
            title: 'الملف الشخصي',
            subtitle: readField(api.admin ?? {}, [
              'name',
              'fullName',
              'username',
            ], fallback: 'مدير النظام'),
            icon: Icons.person_outline,
            color: AppColors.amber,
          ),
          const SizedBox(height: 10),
          DataTile(
            title: 'منهجية Hadana',
            subtitle: 'خطة التطبيق، مؤشرات الإدارة، ونقاط القرار.',
            icon: Icons.insights_outlined,
            color: AppColors.primary,
            onTap: () => _showHadanaGuide(context),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: () async {
              await api.logout();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => LandingScreen(api: api)),
                  (_) => false,
                );
              }
            },
            icon: const Icon(Icons.logout),
            label: const Text('تسجيل خروج'),
          ),
        ],
      ),
    );
  }

  void _open(BuildContext context, DirectoryKind kind) {
    final profileScope = _DashboardProfileScope.of(context);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (routeContext) => _DashboardProfileScope(
          api: profileScope.api,
          onProfileChanged: profileScope.onProfileChanged,
          onProfilePressed: () {
            Navigator.of(routeContext).pop();
            profileScope.onProfilePressed();
          },
          child: DirectoryScreen(api: api, kind: kind),
        ),
      ),
    );
  }

  void _showHadanaGuide(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: .78,
        minChildSize: .45,
        maxChildSize: .92,
        builder: (context, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 22),
          children: const [
            Text(
              'منهجية Hadana',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
            ),
            SizedBox(height: 8),
            Text(
              'النظام مصمم لتقليل الفوضى وربط الطفل بالحضور والتحصيل والقرار الإداري.',
              style: TextStyle(color: AppColors.textMuted, height: 1.7),
            ),
            SizedBox(height: 18),
            _GuideBlock(
              title: 'مؤشرات يجب مراقبتها',
              icon: Icons.speed_outlined,
              lines: [
                'نسبة حضور الأطفال اليومية.',
                'الاشتراكات القريبة والمتأخرة.',
                'صافي الشهر ونسبة المصروفات إلى الإيرادات.',
                'حضور الموظفين والإجراءات المالية المرتبطة بهم.',
              ],
            ),
            SizedBox(height: 12),
            _GuideBlock(
              title: 'دورة التشغيل المتكاملة',
              icon: Icons.sync_alt_outlined,
              lines: [
                'تسجيل الطفل وربطه بالفصل.',
                'تسجيل الحضور والانصراف وتوثيق المستلم.',
                'إدارة الاشتراك والتجديد والتحصيل.',
                'انعكاس كل ذلك في لوحة الإدارة.',
              ],
            ),
            SizedBox(height: 12),
            _GuideBlock(
              title: 'خطة تطبيق مختصرة',
              icon: Icons.route_outlined,
              lines: [
                'الأسبوع 1: تجهيز البيانات والمسؤوليات.',
                'الأسبوع 2-3: تشغيل الأطفال والفصول والحضور.',
                'الأسبوع 4-5: تفعيل الاشتراكات والمالية.',
                'الأسبوع 6-8: مراجعة الالتزام والتحسين.',
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _GuideBlock extends StatelessWidget {
  const _GuideBlock({
    required this.title,
    required this.icon,
    required this.lines,
  });

  final String title;
  final IconData icon;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.mint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: AppColors.primary, size: 21),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...lines.map(
              (line) => Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 7),
                      child: CircleAvatar(
                        radius: 3,
                        backgroundColor: AppColors.gold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        line,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

typedef ListLoader = Future<List<Map<String, dynamic>>> Function(ApiClient api);

class _DirectoryMeta {
  const _DirectoryMeta({
    required this.title,
    required this.addLabel,
    required this.path,
    required this.icon,
    required this.color,
    required this.loader,
    required this.fallback,
    required this.formFields,
    required this.createBody,
    required this.localItem,
    required this.titleOf,
    required this.subtitleOf,
    required this.badgeOf,
    this.valueOf,
  });

  final String title;
  final String addLabel;
  final String path;
  final IconData icon;
  final Color color;
  final ListLoader loader;
  final List<Map<String, dynamic>> fallback;
  final List<_DirectoryFormField> formFields;
  final Map<String, dynamic> Function(Map<String, dynamic> values) createBody;
  final Map<String, dynamic> Function(
    Map<String, dynamic> values, {
    Map<String, dynamic>? existing,
  })
  localItem;
  final String Function(Map<String, dynamic> item) titleOf;
  final String Function(Map<String, dynamic> item) subtitleOf;
  final String Function(Map<String, dynamic> item) badgeOf;
  final String? Function(Map<String, dynamic> item)? valueOf;
}

List<DropdownMenuItem<String>> _options(Map<String, String> labels) {
  return labels.entries
      .map(
        (entry) => DropdownMenuItem<String>(
          value: entry.key,
          child: Text(entry.value),
        ),
      )
      .toList();
}

List<DropdownMenuItem<String>> _sectionOptions(
  List<Map<String, dynamic>> sections,
) {
  return sections
      .map((section) {
        final id = readField(section, ['id', '_id'], fallback: '');
        final name = readField(section, ['name'], fallback: id);
        return DropdownMenuItem<String>(value: id, child: Text(name));
      })
      .where((item) => item.value?.isNotEmpty == true)
      .toList();
}

String _labelForOption(List<DropdownMenuItem<String>> options, String? value) {
  for (final option in options) {
    if (option.value == value && option.child is Text) {
      return (option.child as Text).data ?? value ?? '';
    }
  }
  return value ?? '';
}

Map<String, dynamic> _dropEmpty(Map<String, dynamic> values) {
  final output = <String, dynamic>{};
  for (final entry in values.entries) {
    final value = entry.value;
    if (value == null) continue;
    if (value is String && value.trim().isEmpty) continue;
    output[entry.key] = value;
  }
  return output;
}

String _value(Map<String, dynamic> values, String key, [String fallback = '']) {
  return values[key]?.toString().trim().isNotEmpty == true
      ? values[key].toString().trim()
      : fallback;
}

num _numberValue(Map<String, dynamic> values, String key) {
  return num.tryParse('${values[key] ?? 0}') ?? 0;
}

_DirectoryMeta _meta(DirectoryKind kind) {
  switch (kind) {
    case DirectoryKind.children:
      return _DirectoryMeta(
        title: 'الأطفال',
        addLabel: 'إضافة طفل',
        path: '/children',
        icon: Icons.child_care_outlined,
        color: AppColors.primary,
        loader: (api) => api.children(),
        fallback: SampleData.children,
        formFields: [
          const _DirectoryFormField(
            key: 'name',
            label: 'اسم الطفل',
            icon: Icons.child_care_outlined,
            required: true,
          ),
          const _DirectoryFormField(
            key: 'fatherName',
            label: 'اسم الأب',
            icon: Icons.person_outline,
            required: true,
          ),
          const _DirectoryFormField(
            key: 'phone',
            label: 'رقم الهاتف',
            icon: Icons.phone_outlined,
            required: true,
          ),
          const _DirectoryFormField(
            key: 'whatsapp',
            label: 'واتساب',
            icon: Icons.chat_outlined,
          ),
          const _DirectoryFormField(
            key: 'sectionId',
            label: 'الفصل',
            icon: Icons.domain_outlined,
            required: true,
          ),
          const _DirectoryFormField(
            key: 'address',
            label: 'العنوان',
            icon: Icons.location_on_outlined,
            multiline: true,
          ),
          const _DirectoryFormField(
            key: 'hasAllergy',
            label: 'هل يعاني من حساسية؟',
            icon: Icons.health_and_safety_outlined,
            switchValue: true,
          ),
          const _DirectoryFormField(
            key: 'allergyDetails',
            label: 'تفاصيل الحساسية',
            icon: Icons.medical_information_outlined,
          ),
          const _DirectoryFormField(
            key: 'hasOtherIllness',
            label: 'هل يعاني من أمراض أخرى؟',
            icon: Icons.monitor_heart_outlined,
            switchValue: true,
          ),
          const _DirectoryFormField(
            key: 'illnessDetails',
            label: 'تفاصيل الحالة الصحية',
            icon: Icons.note_alt_outlined,
          ),
          const _DirectoryFormField(
            key: 'notes',
            label: 'ملاحظات طبية أو تعليمية',
            icon: Icons.notes_outlined,
            multiline: true,
          ),
          const _DirectoryFormField(
            key: 'authorizedName',
            label: 'اسم شخص مصرح له بالاستلام',
            icon: Icons.supervisor_account_outlined,
          ),
          const _DirectoryFormField(
            key: 'authorizedPhone',
            label: 'هاتف الشخص المصرح له',
            icon: Icons.phone_android_outlined,
          ),
          const _DirectoryFormField(
            key: 'authorizedRelation',
            label: 'صلة القرابة',
            icon: Icons.family_restroom_outlined,
          ),
          const _DirectoryFormField(
            key: 'isActive',
            label: 'الطفل نشط',
            icon: Icons.verified_user_outlined,
            switchValue: true,
            defaultBool: true,
          ),
        ],
        createBody: (values) {
          final body = _dropEmpty({
            'name': _value(values, 'name'),
            'fatherName': _value(values, 'fatherName'),
            'phone': _value(values, 'phone'),
            'whatsapp': _value(values, 'whatsapp'),
            'address': _value(values, 'address'),
            'sectionId': _value(values, 'sectionId'),
            'hasAllergy': values['hasAllergy'] == true,
            'allergyDetails': _value(values, 'allergyDetails'),
            'hasOtherIllness': values['hasOtherIllness'] == true,
            'illnessDetails': _value(values, 'illnessDetails'),
            'notes': _value(values, 'notes'),
            'isActive': values['isActive'] != false,
          });
          final authorizedPerson = _dropEmpty({
            'name': _value(values, 'authorizedName'),
            'phone': _value(values, 'authorizedPhone'),
            'relation': _value(values, 'authorizedRelation'),
          });
          if (authorizedPerson.length == 3) {
            body['authorizedPersons'] = [authorizedPerson];
          }
          return body;
        },
        localItem: (values, {existing}) => {
          ...?existing,
          'id':
              existing?['id'] ??
              'local-child-${DateTime.now().millisecondsSinceEpoch}',
          'name': _value(values, 'name'),
          'fatherName': _value(values, 'fatherName'),
          'phone': _value(values, 'phone'),
          'whatsapp': _value(values, 'whatsapp'),
          'address': _value(values, 'address'),
          'sectionId': _value(values, 'sectionId'),
          'hasAllergy': values['hasAllergy'] == true,
          'allergyDetails': _value(values, 'allergyDetails'),
          'hasOtherIllness': values['hasOtherIllness'] == true,
          'illnessDetails': _value(values, 'illnessDetails'),
          'notes': _value(values, 'notes'),
          'isActive': values['isActive'] != false,
          'guardianPhone': _value(values, 'phone'),
          'status': values['isActive'] == false ? 'INACTIVE' : 'ACTIVE',
          'section':
              existing?['section'] ??
              {
                'name': _value(
                  values,
                  'sectionIdLabel',
                  _value(values, 'sectionId', 'بدون فصل'),
                ),
              },
        },
        titleOf: (item) => readField(item, ['name', 'fullName']),
        subtitleOf: (item) => readField(item, [
          'section.name',
          'phone',
          'guardianPhone',
        ], fallback: 'بدون فصل'),
        badgeOf: (item) => readField(item, ['status'], fallback: 'نشط'),
      );
    case DirectoryKind.sections:
      return _DirectoryMeta(
        title: 'الفصول',
        addLabel: 'إضافة فصل',
        path: '/sections',
        icon: Icons.domain_outlined,
        color: AppColors.primary,
        loader: (api) => api.sections(),
        fallback: SampleData.sections,
        formFields: [
          const _DirectoryFormField(
            key: 'name',
            label: 'اسم الفصل',
            icon: Icons.domain_outlined,
            required: true,
          ),
          const _DirectoryFormField(
            key: 'description',
            label: 'الوصف',
            icon: Icons.description_outlined,
            multiline: true,
          ),
          const _DirectoryFormField(
            key: 'notes',
            label: 'ملاحظات',
            icon: Icons.notes_outlined,
            multiline: true,
          ),
          const _DirectoryFormField(
            key: 'isActive',
            label: 'الفصل نشط',
            icon: Icons.verified_outlined,
            switchValue: true,
            defaultBool: true,
          ),
        ],
        createBody: (values) => _dropEmpty({
          'name': _value(values, 'name'),
          'description': _value(values, 'description'),
          'notes': _value(values, 'notes'),
          'isActive': values['isActive'] != false,
        }),
        localItem: (values, {existing}) => {
          ...?existing,
          'id':
              existing?['id'] ??
              'local-section-${DateTime.now().millisecondsSinceEpoch}',
          'name': _value(values, 'name'),
          'description': _value(values, 'description'),
          'notes': _value(values, 'notes'),
          'isActive': values['isActive'] != false,
          '_count': existing?['_count'] ?? {'children': 0, 'teachers': 0},
          'teacher': existing?['teacher'] ?? {'name': 'غير محدد'},
        },
        titleOf: (item) => readField(item, ['name']),
        subtitleOf: (item) => readField(
          item,
          ['notes', 'description'],
          fallback:
              'المعلمين: ${readField(item, ['_count.teachers'], fallback: '0')}',
        ),
        badgeOf: (item) => readField(item, [
          '_count.children',
          'childrenCount',
        ], fallback: '0'),
      );
    case DirectoryKind.employees:
      return _DirectoryMeta(
        title: 'الموظفين',
        addLabel: 'إضافة موظف',
        path: '/employees',
        icon: Icons.groups_outlined,
        color: AppColors.blue,
        loader: (api) => api.employees(),
        fallback: SampleData.employees,
        formFields: [
          const _DirectoryFormField(
            key: 'name',
            label: 'الاسم الكامل',
            icon: Icons.person_outline,
            required: true,
          ),
          const _DirectoryFormField(
            key: 'jobTitle',
            label: 'المسمى الوظيفي',
            icon: Icons.work_outline,
            required: true,
          ),
          const _DirectoryFormField(
            key: 'qualification',
            label: 'المؤهل العلمي',
            icon: Icons.school_outlined,
          ),
          _DirectoryFormField(
            key: 'status',
            label: 'الحالة الوظيفية',
            icon: Icons.verified_user_outlined,
            defaultValue: 'ACTIVE',
            options: _options({
              'ACTIVE': 'نشط',
              'INACTIVE': 'موقوف',
              'ON_LEAVE': 'إجازة',
            }),
          ),
          const _DirectoryFormField(
            key: 'address',
            label: 'العنوان',
            icon: Icons.location_on_outlined,
            multiline: true,
          ),
          const _DirectoryFormField(
            key: 'baseSalary',
            label: 'الراتب الأساسي',
            icon: Icons.payments_outlined,
            required: true,
            number: true,
            defaultValue: '0',
          ),
          _DirectoryFormField(
            key: 'hireDate',
            label: 'تاريخ التوظيف',
            icon: Icons.calendar_month_outlined,
            required: true,
            defaultValue: _todayIsoDate(),
          ),
          const _DirectoryFormField(
            key: 'notes',
            label: 'ملاحظات',
            icon: Icons.notes_outlined,
            multiline: true,
          ),
        ],
        createBody: (values) => _dropEmpty({
          'name': _value(values, 'name'),
          'jobTitle': _value(values, 'jobTitle'),
          'address': _value(values, 'address'),
          'qualification': _value(values, 'qualification'),
          'baseSalary': _numberValue(values, 'baseSalary'),
          'hireDate': _value(values, 'hireDate', _todayIsoDate()),
          'status': _value(values, 'status', 'ACTIVE'),
          'notes': _value(values, 'notes'),
        }),
        localItem: (values, {existing}) => {
          ...?existing,
          'id':
              existing?['id'] ??
              'local-employee-${DateTime.now().millisecondsSinceEpoch}',
          'name': _value(values, 'name'),
          'jobTitle': _value(values, 'jobTitle'),
          'address': _value(values, 'address'),
          'qualification': _value(values, 'qualification'),
          'baseSalary': _numberValue(values, 'baseSalary'),
          'hireDate': _value(values, 'hireDate', _todayIsoDate()),
          'status': _value(values, 'status', 'ACTIVE'),
          'notes': _value(values, 'notes'),
        },
        titleOf: (item) => readField(item, ['name', 'fullName']),
        subtitleOf: (item) =>
            readField(item, ['jobTitle', 'role'], fallback: 'موظف'),
        badgeOf: (item) => readField(item, ['status'], fallback: 'نشط'),
        valueOf: (item) => item['baseSalary'] == null && item['salary'] == null
            ? null
            : currency(item['baseSalary'] ?? item['salary']),
      );
    case DirectoryKind.transactions:
      return _DirectoryMeta(
        title: 'الإيرادات والمصروفات',
        addLabel: 'إضافة حركة',
        path: '/transactions',
        icon: Icons.wallet_outlined,
        color: AppColors.gold,
        loader: (api) => api.transactions(),
        fallback: SampleData.transactions,
        formFields: [
          _DirectoryFormField(
            key: 'type',
            label: 'النوع',
            icon: Icons.swap_vert_outlined,
            defaultValue: 'INCOME',
            options: _options({'INCOME': 'إيراد', 'EXPENSE': 'مصروف'}),
          ),
          _DirectoryFormField(
            key: 'date',
            label: 'التاريخ',
            icon: Icons.calendar_month_outlined,
            required: true,
            defaultValue: _todayIsoDate(),
          ),
          const _DirectoryFormField(
            key: 'category',
            label: 'الفئة',
            icon: Icons.category_outlined,
            required: true,
          ),
          const _DirectoryFormField(
            key: 'description',
            label: 'البيان',
            icon: Icons.description_outlined,
            required: true,
          ),
          const _DirectoryFormField(
            key: 'amount',
            label: 'المبلغ',
            icon: Icons.attach_money_outlined,
            required: true,
            number: true,
          ),
          _DirectoryFormField(
            key: 'paymentMethod',
            label: 'طريقة الدفع',
            icon: Icons.payments_outlined,
            defaultValue: 'CASH',
            options: _options({
              'CASH': 'نقدي',
              'BANK_TRANSFER': 'تحويل بنكي',
              'CARD': 'بطاقة',
              'CHECK': 'شيك',
            }),
          ),
          const _DirectoryFormField(
            key: 'notes',
            label: 'ملاحظات',
            icon: Icons.notes_outlined,
            multiline: true,
          ),
        ],
        createBody: (values) => _dropEmpty({
          'type': _value(values, 'type', 'INCOME'),
          'date': _value(values, 'date', _todayIsoDate()),
          'category': _value(values, 'category'),
          'description': _value(values, 'description'),
          'amount': _numberValue(values, 'amount'),
          'paymentMethod': _value(values, 'paymentMethod', 'CASH'),
          'notes': _value(values, 'notes'),
        }),
        localItem: (values, {existing}) => {
          ...?existing,
          'id':
              existing?['id'] ??
              'local-transaction-${DateTime.now().millisecondsSinceEpoch}',
          'title': _value(values, 'description'),
          'description': _value(values, 'description'),
          'category': _value(values, 'category'),
          'amount': _numberValue(values, 'amount'),
          'type': _value(values, 'type', 'INCOME'),
          'paymentMethod': _value(values, 'paymentMethod', 'CASH'),
          'notes': _value(values, 'notes'),
          'date': _value(values, 'date', _todayIsoDate()),
        },
        titleOf: (item) => readField(item, ['title', 'description']),
        subtitleOf: (item) =>
            readField(item, ['date', 'createdAt'], fallback: 'حركة مالية'),
        badgeOf: (item) => readField(item, ['type'], fallback: 'INCOME'),
        valueOf: (item) => currency(item['amount']),
      );
    case DirectoryKind.subscriptions:
      return _DirectoryMeta(
        title: 'الاشتراكات',
        addLabel: 'إضافة اشتراك',
        path: '/subscriptions',
        icon: Icons.credit_card_outlined,
        color: AppColors.rose,
        loader: (api) => api.subscriptions(),
        fallback: SampleData.subscriptions,
        formFields: [
          const _DirectoryFormField(
            key: 'childId',
            label: 'معرف الطفل',
            icon: Icons.child_care_outlined,
            required: true,
          ),
          _DirectoryFormField(
            key: 'type',
            label: 'نوع الاشتراك',
            icon: Icons.credit_card_outlined,
            defaultValue: 'MONTHLY',
            options: _options({'MONTHLY': 'شهري', 'ANNUAL': 'سنوي'}),
          ),
          const _DirectoryFormField(
            key: 'price',
            label: 'قيمة الاشتراك',
            icon: Icons.attach_money_outlined,
            required: true,
            number: true,
          ),
          const _DirectoryFormField(
            key: 'extraFees',
            label: 'رسوم إضافية',
            icon: Icons.add_card_outlined,
            number: true,
            defaultValue: '0',
          ),
          const _DirectoryFormField(
            key: 'extraFeesReason',
            label: 'سبب الرسوم الإضافية',
            icon: Icons.description_outlined,
          ),
          _DirectoryFormField(
            key: 'startDate',
            label: 'تاريخ البداية',
            icon: Icons.calendar_today_outlined,
            required: true,
            defaultValue: _todayIsoDate(),
          ),
          _DirectoryFormField(
            key: 'endDate',
            label: 'تاريخ النهاية',
            icon: Icons.event_available_outlined,
            required: true,
            defaultValue: _dateAfterDaysIsoDate(30),
          ),
          _DirectoryFormField(
            key: 'paymentMethod',
            label: 'طريقة الدفع',
            icon: Icons.payments_outlined,
            defaultValue: 'CASH',
            options: _options({
              'CASH': 'نقدي',
              'BANK_TRANSFER': 'تحويل بنكي',
              'CARD': 'بطاقة',
              'CHECK': 'شيك',
            }),
          ),
          _DirectoryFormField(
            key: 'status',
            label: 'الحالة',
            icon: Icons.verified_outlined,
            defaultValue: 'ACTIVE',
            options: _options({
              'ACTIVE': 'نشط',
              'EXPIRED': 'منتهي',
              'CANCELLED': 'ملغي',
            }),
          ),
          const _DirectoryFormField(
            key: 'notes',
            label: 'ملاحظات',
            icon: Icons.notes_outlined,
            multiline: true,
          ),
        ],
        createBody: (values) => _dropEmpty({
          'childId': _value(values, 'childId'),
          'price': _numberValue(values, 'price'),
          'extraFees': _numberValue(values, 'extraFees'),
          'extraFeesReason': _value(values, 'extraFeesReason'),
          'type': _value(values, 'type', 'MONTHLY'),
          'startDate': _value(values, 'startDate', _todayIsoDate()),
          'endDate': _value(values, 'endDate', _dateAfterDaysIsoDate(30)),
          'paymentMethod': _value(values, 'paymentMethod', 'CASH'),
          'status': _value(values, 'status', 'ACTIVE'),
          'notes': _value(values, 'notes'),
        }),
        localItem: (values, {existing}) => {
          ...?existing,
          'id':
              existing?['id'] ??
              'local-subscription-${DateTime.now().millisecondsSinceEpoch}',
          'child': {'name': _value(values, 'childId')},
          'childId': _value(values, 'childId'),
          'price': _numberValue(values, 'price'),
          'extraFees': _numberValue(values, 'extraFees'),
          'totalAmount':
              _numberValue(values, 'price') + _numberValue(values, 'extraFees'),
          'type': _value(values, 'type', 'MONTHLY'),
          'status': _value(values, 'status', 'ACTIVE'),
          'startDate': _value(values, 'startDate', _todayIsoDate()),
          'endDate': _value(values, 'endDate', _dateAfterDaysIsoDate(30)),
          'paymentMethod': _value(values, 'paymentMethod', 'CASH'),
          'notes': _value(values, 'notes'),
        },
        titleOf: (item) =>
            readField(item, ['child.name', 'childName', 'childId']),
        subtitleOf: (item) =>
            'ينتهي: ${readField(item, ['endDate'], fallback: '-')}',
        badgeOf: (item) => readField(item, ['status'], fallback: 'نشط'),
        valueOf: (item) => currency(item['totalAmount']),
      );
  }
}
