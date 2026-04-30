import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pos/controller/pos_controller.dart';

class CustomerSelector extends StatelessWidget {
  const CustomerSelector({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<PosController>(
      builder: (context, controller, _) {
        final isGuest = controller.customerName == 'Guest Customer';
        final initials = _getInitials(controller.customerName);

        return GestureDetector(
          onTap: () => _showCustomerSheet(context, controller),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.cyan.withOpacity(0.08),
              border: Border(
                bottom: BorderSide(color: Colors.cyan.withOpacity(0.2)),
              ),
            ),
            child: Row(
              children: [
                // Avatar
                CircleAvatar(
                  radius: 16,
                  backgroundColor:
                      isGuest ? Colors.grey.shade300 : Colors.cyan.shade100,
                  child: Text(
                    initials,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color:
                          isGuest ? Colors.grey.shade600 : Colors.cyan.shade800,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // Name info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pelanggan',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.cyan.shade700,
                        ),
                      ),
                      Text(
                        controller.customerName,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                // Edit button
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.cyan.shade600,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: const [
                      Icon(Icons.edit, size: 12, color: Colors.white),
                      SizedBox(width: 4),
                      Text(
                        'Ubah',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : 'G';
  }

  void _showCustomerSheet(BuildContext context, PosController controller) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CustomerInputSheet(controller: controller),
    );
  }
}

class CustomerInputSheet extends StatefulWidget {
  final PosController controller;
  const CustomerInputSheet({Key? key, required this.controller})
    : super(key: key);

  @override
  State<CustomerInputSheet> createState() => _CustomerInputSheetState();
}

class _CustomerInputSheetState extends State<CustomerInputSheet> {
  final _nameController = TextEditingController();
  final _searchController = TextEditingController();
  List<Map<String, String>> _filteredMembers = [];

  // Contoh data member — ganti dengan fetch dari DB/API
  final List<Map<String, String>> _allMembers = [
    // // ini ketika dihapus dan di replace API, pastikan item guest customer dengan id 'guest' ini tetap ada!.
    // {'id': 'guest', 'name': 'Guest Customer', 'phone': '', 'type': 'guest'},
    // {
    //   'id': '1',
    //   'name': 'Budi Santoso',
    //   'phone': '0812-3456-7890',
    //   'type': 'member',
    // },
    // {
    //   'id': '2',
    //   'name': 'Siti Rahayu',
    //   'phone': '0856-1234-5678',
    //   'type': 'member',
    // },
    // {
    //   'id': '3',
    //   'name': 'Ahmad Fauzi',
    //   'phone': '0878-9012-3456',
    //   'type': 'member',
    // },
  ];

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.controller.customerName;
    _filteredMembers = _allMembers;
    _searchController.addListener(_onSearch);
  }

  void _onSearch() {
    final q = _searchController.text.toLowerCase();
    setState(() {
      _filteredMembers =
          _allMembers
              .where(
                (m) =>
                    m['name']!.toLowerCase().contains(q) ||
                    m['phone']!.contains(q),
              )
              .toList();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _selectMember(Map<String, String> member) {
    widget.controller.setCustomer(
      name: member['name']!,
      id: member['id'] == 'guest' ? null : member['id'],
    );
    Navigator.pop(context);
  }

  void _confirmManualName() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    widget.controller.setCustomer(name: name, id: null);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Title
              Row(
                children: [
                  Icon(Icons.person_outline, color: Colors.cyan.shade700),
                  const SizedBox(width: 8),
                  const Text(
                    'Pilih Pelanggan',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Manual input
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Nama Pelanggan',
                  hintText: 'Ketik nama manual...',
                  prefixIcon: const Icon(Icons.edit_outlined, size: 18),
                  suffixIcon:
                      _nameController.text.isNotEmpty
                          ? IconButton(
                            icon: const Icon(Icons.close, size: 18),
                            onPressed: () {
                              _nameController.clear();
                              setState(() {});
                            },
                          )
                          : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Search member
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Cari member...',
                  prefixIcon: const Icon(Icons.search, size: 18),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Member list
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 220),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _filteredMembers.length,
                  separatorBuilder:
                      (_, __) =>
                          Divider(color: Colors.grey.shade100, height: 1),
                  itemBuilder: (context, i) {
                    final m = _filteredMembers[i];
                    final isGuest = m['type'] == 'guest';
                    final initials =
                        m['name']!.isNotEmpty
                            ? m['name']!
                                .split(' ')
                                .take(2)
                                .map((w) => w[0])
                                .join()
                                .toUpperCase()
                            : 'G';
                    return ListTile(
                      dense: true,
                      leading: CircleAvatar(
                        radius: 18,
                        backgroundColor:
                            isGuest
                                ? Colors.grey.shade200
                                : Colors.cyan.shade50,
                        child: Text(
                          initials,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color:
                                isGuest
                                    ? Colors.grey.shade600
                                    : Colors.cyan.shade800,
                          ),
                        ),
                      ),
                      title: Text(
                        m['name']!,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      subtitle:
                          m['phone']!.isNotEmpty
                              ? Text(
                                m['phone']!,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade500,
                                ),
                              )
                              : Text(
                                'Pelanggan umum',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade400,
                                ),
                              ),
                      trailing: Icon(
                        Icons.chevron_right,
                        color: Colors.grey.shade400,
                        size: 18,
                      ),
                      onTap: () => _selectMember(m),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),

              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text('Batal'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _confirmManualName,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.cyan,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Konfirmasi',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
