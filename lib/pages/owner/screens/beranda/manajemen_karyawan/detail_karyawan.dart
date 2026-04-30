import 'package:flutter/material.dart';
import 'package:pos/services/outlet_services.dart';
import 'package:pos/services/role_services.dart';
import 'package:pos/services/user_outlet_role_services.dart';
import 'package:pos/utils/capitalize.dart';
import 'package:pos/utils/flushbar.dart';
import 'package:pos/models/Outlet.dart';
import 'package:pos/models/Role.dart';
import 'package:pos/models/User.dart';
import 'package:pos/models/UserOutletRole.dart';
import 'package:pos/utils/formatter.dart';

class DetailKaryawan extends StatefulWidget {
  final User karyawan;

  const DetailKaryawan({Key? key, required this.karyawan}) : super(key: key);

  @override
  State<DetailKaryawan> createState() => _DetailKaryawanState();
}

class _DetailKaryawanState extends State<DetailKaryawan> {
  final OutletService outletServices = OutletService();
  final RoleService roleServices = RoleService();
  final UserOutletRoleService userOutletRoleServices = UserOutletRoleService();

  List<Outlet> outlets = [];
  List<Role> roles = [];
  List<UserOutletRole> userOutletRole = [];
  bool isLoading = true;

  // Color scheme
  static const Color primaryCyan = Color(0xFF00BCD4);
  // static const Color darkCyan = Color(0xFF0097A7);
  // static const Color backgroundCyan = Color(0xFFE0F7FA);
  static const Color avatarColor = Color(0xFF4DB6AC);

  // Breakpoints
  // static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 900;
  static const double desktopBreakpoint = 1200;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  bool _isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= desktopBreakpoint;
  }

  bool _isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= tabletBreakpoint && width < desktopBreakpoint;
  }

  Future<void> _loadData() async {
    setState(() => isLoading = true);
    await Future.wait([
      _loadOutlets(),
      _loadRoles(),
      _initializeOutletAccess(),
    ]);
    setState(() => isLoading = false);
  }

  Future<void> _loadOutlets() async {
    final result = await outletServices.getAllOutlets();
    print("outletss : $result");
    setState(() => outlets = result);
  }

  Future<void> _loadRoles() async {
    final result = await roleServices.getAllRoles();
    setState(() => roles = result);
  }

  Future<void> _initializeOutletAccess() async {
    final result = await userOutletRoleServices.getUserOutletRoleByUser(
      widget.karyawan.id,
    );
    setState(() => userOutletRole = result);
  }

  void _navigateToOutletAccess() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => OutletAccessPage(
              karyawan: widget.karyawan,
              outletAccess: userOutletRole,
              availableOutlets: outlets,
              availableRoles: roles,
              onAccessUpdated: (updatedAccess) {
                setState(() {
                  userOutletRole = updatedAccess;
                  _initializeOutletAccess();
                });
              },
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = _isDesktop(context);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Row(
        children: [
          if (isDesktop)
            Container(
              width: 280,
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: Offset(2, 0),
                  ),
                ],
              ),
            ),
          Expanded(
            child: CustomScrollView(
              slivers: [
                _buildSliverAppBar(),
                SliverToBoxAdapter(
                  child: isLoading ? _buildLoadingState() : _buildContent(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar() {
    final isDesktop = _isDesktop(context);

    return SliverAppBar(
      expandedHeight: 220,
      pinned: true,
      backgroundColor: Colors.white,
      elevation: 0,
      iconTheme: IconThemeData(color: Colors.grey[800]),
      automaticallyImplyLeading: !isDesktop,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                avatarColor.withOpacity(0.1),
                primaryCyan.withOpacity(0.05),
              ],
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: 40),
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: avatarColor,
                    borderRadius: BorderRadius.circular(40),
                    boxShadow: [
                      BoxShadow(
                        color: avatarColor.withOpacity(0.3),
                        blurRadius: 12,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      widget.karyawan.name
                          .split(' ')
                          .map((e) => e[0])
                          .take(2)
                          .join()
                          .toUpperCase(),
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 28,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  widget.karyawan.name.capitalize(),
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
                SizedBox(height: 6),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: primaryCyan.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    widget.karyawan.role.capitalize(),
                    style: TextStyle(
                      color: primaryCyan,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(40),
        child: CircularProgressIndicator(color: avatarColor),
      ),
    );
  }

  Widget _buildContent() {
    final isDesktop = _isDesktop(context);
    final isTablet = _isTablet(context);
    final padding = isDesktop ? 32.0 : 16.0;

    if (isDesktop || isTablet) {
      return Padding(
        padding: EdgeInsets.all(padding),
        child: Column(
          children: [
            _buildQuickStats(),
            SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildPersonalInfoCard()),
                SizedBox(width: 16),
                Expanded(child: _buildOutletAccessSection()),
              ],
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.all(padding),
      child: Column(
        children: [
          _buildQuickStats(),
          SizedBox(height: 16),
          _buildPersonalInfoCard(),
          SizedBox(height: 16),
          _buildOutletAccessSection(),
        ],
      ),
    );
  }

  Widget _buildQuickStats() {
    final isDesktop = _isDesktop(context);
    final isTablet = _isTablet(context);

    if (isDesktop || isTablet) {
      return Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          _buildStatCard(
            icon: Icons.calendar_today_outlined,
            label: 'Bergabung',
            value: formatDateShort(widget.karyawan.createdAt.toString()),
            color: Color(0xFF10B981),
          ),
          _buildStatCard(
            icon: Icons.store_outlined,
            label: 'Akses Outlet',
            value: '${userOutletRole.length}',
            color: Color(0xFF3B82F6),
          ),
          _buildStatCard(
            icon:
                widget.karyawan.status == "active"
                    ? Icons.check_circle_outline
                    : Icons.cancel_outlined,
            label: 'Status',
            value: widget.karyawan.status == "active" ? 'Aktif' : 'Nonaktif',
            color:
                widget.karyawan.status == "active"
                    ? Color(0xFF10B981)
                    : Color(0xFFEF4444),
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            icon: Icons.calendar_today_outlined,
            label: 'Bergabung',
            value: formatDateShort(widget.karyawan.createdAt.toString()),
            color: Color(0xFF10B981),
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            icon: Icons.store_outlined,
            label: 'Akses Outlet',
            value: '${userOutletRole.length}',
            color: Color(0xFF3B82F6),
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            icon:
                widget.karyawan.status == "active"
                    ? Icons.check_circle_outline
                    : Icons.cancel_outlined,
            label: 'Status',
            value: widget.karyawan.status == "active" ? 'Aktif' : 'Nonaktif',
            color:
                widget.karyawan.status == "active"
                    ? Color(0xFF10B981)
                    : Color(0xFFEF4444),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    final isDesktop = _isDesktop(context);
    final isTablet = _isTablet(context);

    return Container(
      width: (isDesktop || isTablet) ? 140 : null,
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInfoCard() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: avatarColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.person_outline, color: avatarColor, size: 20),
              ),
              SizedBox(width: 12),
              Text(
                'Informasi Kontak',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey[800],
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          _buildInfoRow(
            icon: Icons.email_outlined,
            label: 'Email',
            value: widget.karyawan.email ?? '-',
          ),
          _buildDivider(),
          _buildInfoRow(
            icon: Icons.phone_outlined,
            label: 'Telepon',
            value: widget.karyawan.noHp ?? '-',
          ),
          _buildDivider(),
          _buildInfoRow(
            icon: Icons.location_on_outlined,
            label: 'Alamat',
            value: widget.karyawan.alamat ?? '-',
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, size: 16, color: Colors.grey[600]),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[500],
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[800],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Divider(height: 1, color: Colors.grey[200]),
    );
  }

  Widget _buildOutletAccessSection() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Color(0xFF3B82F6).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.store_outlined,
                      color: Color(0xFF3B82F6),
                      size: 20,
                    ),
                  ),
                  SizedBox(width: 12),
                  Text(
                    'Akses Outlet',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.grey[800],
                    ),
                  ),
                ],
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Color(0xFF3B82F6).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${userOutletRole.length} Outlet',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF3B82F6),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          if (userOutletRole.isNotEmpty)
            ...userOutletRole.map((access) => _buildOutletAccessItem(access))
          else
            _buildNoAccessState(),
          SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _navigateToOutletAccess,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryCyan,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.settings_outlined, size: 18),
                  SizedBox(width: 8),
                  Text(
                    'Kelola Akses',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOutletAccessItem(UserOutletRole access) {
    return Container(
      margin: EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Color(0xFF3B82F6).withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Color(0xFF3B82F6).withOpacity(0.15)),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Color(0xFF3B82F6).withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.store, color: Color(0xFF3B82F6), size: 18),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  access.outlet.outletName,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: Colors.grey[800],
                  ),
                ),
                SizedBox(height: 4),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Color(0xFF3B82F6).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    access.role.role.capitalize(),
                    style: TextStyle(
                      color: Color(0xFF3B82F6),
                      fontWeight: FontWeight.w600,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoAccessState() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(Icons.store_outlined, size: 48, color: Colors.grey[400]),
          SizedBox(height: 12),
          Text(
            'Belum Ada Akses',
            style: TextStyle(
              color: Colors.grey[700],
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Karyawan ini belum memiliki akses outlet',
            style: TextStyle(color: Colors.grey[500], fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// Halaman untuk mengelola akses outlet dan peran
class OutletAccessPage extends StatefulWidget {
  final User karyawan;
  final List<UserOutletRole> outletAccess;
  final List<Outlet> availableOutlets;
  final List<Role> availableRoles;
  final Function(List<UserOutletRole>) onAccessUpdated;

  const OutletAccessPage({
    Key? key,
    required this.karyawan,
    required this.outletAccess,
    required this.availableOutlets,
    required this.availableRoles,
    required this.onAccessUpdated,
  }) : super(key: key);

  @override
  State<OutletAccessPage> createState() => _OutletAccessPageState();
}

class _OutletAccessPageState extends State<OutletAccessPage> {
  late List<UserOutletRole> _currentAccess;
  final UserOutletRoleService userOutletRoleServices = UserOutletRoleService();

  static const Color primaryCyan = Color(0xFF00BCD4);
  // static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 900;
  static const double desktopBreakpoint = 1200;

  @override
  void initState() {
    super.initState();
    _currentAccess = List.from(widget.outletAccess);
  }

  bool _isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= desktopBreakpoint;
  }

  bool _isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= tabletBreakpoint && width < desktopBreakpoint;
  }

  int _getCrossAxisCount(BuildContext context) {
    if (_isDesktop(context)) return 3;
    if (_isTablet(context)) return 2;
    return 1;
  }

  List<Outlet> _getAvailableOutlets() {
    final existingOutletIds =
        _currentAccess.map((access) => access.outlet.id).toList();
    return widget.availableOutlets
        .where((outlet) => !existingOutletIds.contains(outlet.id))
        .toList();
  }

  void _showAddAccessDialog() {
    int? selectedOutletId;
    int? selectedRole;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: const Text(
                'Tambah Akses Outlet',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: primaryCyan,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pilih Outlet',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: primaryCyan),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        isExpanded: true,
                        value: selectedOutletId,
                        hint: const Text('Pilih Outlet'),
                        items:
                            _getAvailableOutlets().map((outlet) {
                              return DropdownMenuItem<int>(
                                value: outlet.id,
                                child: Text(outlet.outletName),
                              );
                            }).toList(),
                        onChanged: (value) {
                          setDialogState(() {
                            selectedOutletId = value;
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Pilih Peran',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: primaryCyan),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        isExpanded: true,
                        value: selectedRole,
                        hint: const Text('Pilih Peran'),
                        items:
                            widget.availableRoles.map((role) {
                              return DropdownMenuItem<int>(
                                value: role.id,
                                child: Text(role.role.capitalize()),
                              );
                            }).toList(),
                        onChanged: (value) {
                          setDialogState(() {
                            selectedRole = value;
                          });
                        },
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    'Batal',
                    style: TextStyle(color: Colors.grey[700]),
                  ),
                ),
                ElevatedButton(
                  onPressed:
                      selectedOutletId != null && selectedRole != null
                          ? () =>
                              _addOutletAccess(selectedOutletId!, selectedRole!)
                          : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryCyan,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _addOutletAccess(int outletId, int roleId) async {
    final result = await userOutletRoleServices.addUserOutletRole(
      widget.karyawan.id,
      outletId,
      roleId,
    );

    if (result != null) {
      setState(() {
        _currentAccess.add(result);
      });
      widget.onAccessUpdated(_currentAccess);
      Navigator.of(context).pop();
      _showSuccessSnackBar('Akses outlet berhasil ditambahkan');
    } else {
      await flushbar(
        context,
        "Akses outlet gagal dibuat",
        Colors.red.shade600,
        Icons.warning,
      );
    }
  }

  void _showEditAccessDialog(UserOutletRole access) {
    int selectedRole = access.role.id;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Text(
                'Edit Akses ${access.outlet.outletName}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: primaryCyan,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ubah Peran',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: primaryCyan),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        isExpanded: true,
                        value: selectedRole,
                        items:
                            widget.availableRoles.map((role) {
                              return DropdownMenuItem<int>(
                                value: role.id,
                                child: Text(role.role.capitalize()),
                              );
                            }).toList(),
                        onChanged: (value) {
                          setDialogState(() {
                            selectedRole = value!;
                          });
                        },
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    'Batal',
                    style: TextStyle(color: Colors.grey[700]),
                  ),
                ),
                ElevatedButton(
                  onPressed: () => _updateOutletAccess(access, selectedRole),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryCyan,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Update'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _updateOutletAccess(UserOutletRole access, int newRoleId) async {
    final result = await userOutletRoleServices.updateUserOutletRole(
      access,
      newRoleId,
    );

    if (result != null) {
      setState(() {
        _currentAccess.removeWhere((element) => element.id == access.id);
        _currentAccess.add(result);
      });
      widget.onAccessUpdated(_currentAccess);
      Navigator.of(context).pop();
      _showSuccessSnackBar('Peran berhasil diperbarui');
    } else {
      await flushbar(
        context,
        "Peran dalam outlet gagal diperbarui",
        Colors.red.shade600,
        Icons.warning,
      );
    }
  }

  void _removeOutletAccess(UserOutletRole access) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.warning_rounded, color: Colors.red, size: 28),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Konfirmasi Hapus',
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Apakah Anda yakin ingin menghapus akses ke outlet ini?',
                style: TextStyle(fontSize: 16),
              ),
              SizedBox(height: 12),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Outlet: ${access.outlet.outletName}',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    SizedBox(height: 4),
                    Text('Peran: ${access.role.role.capitalize()}'),
                  ],
                ),
              ),
              SizedBox(height: 12),
              Text(
                'Tindakan ini tidak dapat dibatalkan.',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Batal', style: TextStyle(color: Colors.grey[700])),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _currentAccess.remove(access);
                });
                widget.onAccessUpdated(_currentAccess);
                Navigator.of(context).pop();
                _showSuccessSnackBar('Akses outlet berhasil dihapus');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text('Hapus'),
            ),
          ],
        );
      },
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: primaryCyan,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = _isDesktop(context);

    return Scaffold(
      backgroundColor: Colors.white,
      // drawer: isDesktop ? null : OwnerDrawer(currentRoute: 'karyawan'),
      appBar: _buildAppBar(),
      body: Row(
        children: [
          if (isDesktop)
            Container(
              width: 280,
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: Offset(2, 0),
                  ),
                ],
              ),
            ),
          Expanded(child: _buildBody()),
        ],
      ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    final isDesktop = _isDesktop(context);

    return AppBar(
      title: const Text(
        'Akses Outlet & Peran',
        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
      ),
      backgroundColor: primaryCyan,
      elevation: 4,
      iconTheme: const IconThemeData(color: Colors.white),
      automaticallyImplyLeading: !isDesktop,
    );
  }

  Widget _buildBody() {
    final isDesktop = _isDesktop(context);
    final padding = isDesktop ? 32.0 : 16.0;

    return Padding(
      padding: EdgeInsets.all(padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 20),
          Expanded(child: _buildAccessGrid()),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final totalAccess = _currentAccess.length;
    final availableOutlets = _getAvailableOutlets().length;

    final Map<String, int> roleCount = {};
    for (var access in _currentAccess) {
      roleCount[access.role.role] = (roleCount[access.role.role] ?? 0) + 1;
    }

    final kasirCount = roleCount['kasir'] ?? 0;
    final managerCount = roleCount['manager'] ?? 0;

    final isDesktop = _isDesktop(context);
    final isTablet = _isTablet(context);

    if (isDesktop || isTablet) {
      return Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          _buildStatCard(
            title: 'Total Akses',
            value: totalAccess.toString(),
            icon: Icons.store,
            color: Color(0xFF10B981),
          ),
          _buildStatCard(
            title: 'Outlet Tersedia',
            value: availableOutlets.toString(),
            icon: Icons.add_business,
            color: Color(0xFF3B82F6),
          ),
          _buildStatCard(
            title: 'Sebagai Kasir',
            value: kasirCount.toString(),
            icon: Icons.point_of_sale,
            color: Color(0xFFF59E0B),
          ),
          _buildStatCard(
            title: 'Sebagai Manager',
            value: managerCount.toString(),
            icon: Icons.admin_panel_settings,
            color: Color(0xFFEF4444),
          ),
        ],
      );
    }

    return SizedBox(
      height: 110,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _buildStatCard(
            title: 'Total Akses',
            value: totalAccess.toString(),
            icon: Icons.store,
            color: Color(0xFF10B981),
          ),
          SizedBox(width: 12),
          _buildStatCard(
            title: 'Outlet Tersedia',
            value: availableOutlets.toString(),
            icon: Icons.add_business,
            color: Color(0xFF3B82F6),
          ),
          SizedBox(width: 12),
          _buildStatCard(
            title: 'Sebagai Kasir',
            value: kasirCount.toString(),
            icon: Icons.point_of_sale,
            color: Color(0xFFF59E0B),
          ),
          SizedBox(width: 12),
          _buildStatCard(
            title: 'Sebagai Manager',
            value: managerCount.toString(),
            icon: Icons.admin_panel_settings,
            color: Color(0xFFEF4444),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    final isDesktop = _isDesktop(context);
    final isTablet = _isTablet(context);

    return Container(
      width: (isDesktop || isTablet) ? 140 : 140,
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.grey[800],
            ),
          ),
          SizedBox(height: 2),
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildAccessGrid() {
    final crossAxisCount = _getCrossAxisCount(context);

    if (_currentAccess.isEmpty) {
      return _buildEmptyState();
    }

    if (crossAxisCount == 1) {
      return ListView.builder(
        itemCount: _currentAccess.length,
        itemBuilder: (context, index) {
          final access = _currentAccess[index];
          return _buildAccessCard(access);
        },
      );
    } else {
      return GridView.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.3,
        ),
        itemCount: _currentAccess.length,
        itemBuilder: (context, index) {
          final access = _currentAccess[index];
          return _buildAccessCard(access);
        },
      );
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.store_outlined, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'Belum Ada Akses Outlet',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tambahkan akses outlet untuk karyawan ini',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildAccessCard(UserOutletRole access) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildAvatar(),
          const SizedBox(width: 16),
          Expanded(child: _buildAccessInfo(access)),
          _buildActionButton(access),
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    const Color avatarColor = Color(0xFF4DB6AC);

    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: avatarColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Center(child: Icon(Icons.store, color: Colors.white, size: 24)),
    );
  }

  Widget _buildAccessInfo(UserOutletRole access) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          access.outlet.outletName,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 15,
            color: Colors.black87,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 3),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: primaryCyan.withOpacity(0.15),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            access.role.role.capitalize(),
            style: TextStyle(
              color: primaryCyan,
              fontWeight: FontWeight.w600,
              fontSize: 10,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Sejak: ${_formatDate(access.createdAt.toString())}',
          style: TextStyle(color: Colors.grey[500], fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildActionButton(UserOutletRole access) {
    return PopupMenuButton<String>(
      onSelected: (value) => _handleAccessMenuAction(value, access),
      itemBuilder:
          (BuildContext context) => [
            const PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit, color: Colors.orange, size: 20),
                  SizedBox(width: 8),
                  Text('Edit Peran'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, color: Colors.red, size: 20),
                  SizedBox(width: 8),
                  Text('Hapus Akses'),
                ],
              ),
            ),
          ],
      icon: const Icon(Icons.more_vert, color: Colors.grey, size: 24),
    );
  }

  void _handleAccessMenuAction(String action, UserOutletRole access) {
    switch (action) {
      case 'edit':
        _showEditAccessDialog(access);
        break;
      case 'delete':
        _removeOutletAccess(access);
        break;
    }
  }

  Widget _buildFloatingActionButton() {
    return FloatingActionButton.extended(
      onPressed:
          _getAvailableOutlets().isNotEmpty ? _showAddAccessDialog : null,
      backgroundColor:
          _getAvailableOutlets().isNotEmpty ? primaryCyan : Colors.grey,
      foregroundColor: Colors.white,
      icon: const Icon(Icons.add),
      label: const Text('Tambah Akses'),
    );
  }

  String _formatDate(String dateString) {
    try {
      DateTime date = DateTime.parse(dateString);
      List<String> months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'Mei',
        'Jun',
        'Jul',
        'Agu',
        'Sep',
        'Okt',
        'Nov',
        'Des',
      ];
      return '${date.day} ${months[date.month - 1]} ${date.year}';
    } catch (e) {
      return dateString;
    }
  }
}
