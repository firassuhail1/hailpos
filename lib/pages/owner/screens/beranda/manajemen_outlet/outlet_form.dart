import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:pos/models/LocationData.dart';
import 'package:pos/models/Outlet.dart';
import 'package:pos/services/location_services.dart';

class OutletForm extends StatefulWidget {
  final String? type;
  final Outlet? outlet;
  final Function(Outlet) onSave;

  const OutletForm({super.key, this.type, this.outlet, required this.onSave});

  @override
  State<OutletForm> createState() => _OutletFormState();
}

class _OutletFormState extends State<OutletForm> {
  final LocationService location_service = LocationService();
  Timer? _debounce;

  bool isLoading = false;

  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _addressController;
  late TextEditingController _note1Controller;
  late TextEditingController _note2Controller;
  late TextEditingController _note3Controller;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late bool _isActive;
  File? _image;

  // Receivables Settings Controllers (NEW)
  late bool _enableCustomerCredit;
  late bool _enableLateFee;
  late TextEditingController _lateFeePercentageController;
  late String _lateFeeType;
  late bool _requireMinimumDp;
  late TextEditingController _minimumDpPercentageController;
  late TextEditingController _minimumDpAmountController;
  late String _minimumDpType;
  late TextEditingController _defaultCreditDaysController;

  // Dropdown variables
  List<LocationData> _provinces = [];
  List<LocationData> _suggestionsProvinces = [];
  List<LocationData> _regencies = [];
  List<LocationData> _suggestionsCities = [];
  List<LocationData> _districts = [];
  List<LocationData> _suggestionsDistricts = [];
  List<LocationData> _villages = [];
  List<LocationData> _suggestionsVillages = [];

  TextEditingController provinceController = TextEditingController();
  TextEditingController cityController = TextEditingController();
  TextEditingController districtController = TextEditingController();
  TextEditingController villageController = TextEditingController();

  int? _selectedProvinceId;
  int? _selectedCityId;
  int? _selectedDistrictId;

  bool _isLoadingProvince = false;
  bool _isLoadingCity = false;
  bool _isLoadingDistrict = false;
  bool _isLoadingVillage = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.outlet?.outletName ?? '',
    );
    _addressController = TextEditingController(
      text: widget.outlet?.streetAddress ?? '',
    );
    _note1Controller = TextEditingController(text: widget.outlet?.note1 ?? '');
    _note2Controller = TextEditingController(text: widget.outlet?.note2 ?? '');
    _note3Controller = TextEditingController(text: widget.outlet?.note3 ?? '');
    _phoneController = TextEditingController(text: widget.outlet?.noHp ?? '');
    _emailController = TextEditingController(text: widget.outlet?.email ?? '');
    _isActive = widget.outlet?.isActive ?? true;

    // Receivables Settings (NEW)
    _enableCustomerCredit = widget.outlet?.enableCustomerCredit ?? true;
    _enableLateFee = widget.outlet?.enableLateFee ?? false;
    _lateFeePercentageController = TextEditingController(
      text: widget.outlet?.lateFeePercentage?.toString() ?? '0',
    );
    _lateFeeType = widget.outlet?.lateFeeType ?? 'daily';
    _requireMinimumDp = widget.outlet?.requireMinimumDp ?? false;
    _minimumDpPercentageController = TextEditingController(
      text: widget.outlet?.minimumDpPercentage?.toString() ?? '',
    );
    _minimumDpAmountController = TextEditingController(
      text: widget.outlet?.minimumDpAmount?.toString() ?? '',
    );
    _minimumDpType = widget.outlet?.minimumDpType ?? 'percentage';
    _defaultCreditDaysController = TextEditingController(
      text: widget.outlet?.defaultCreditDays?.toString() ?? '7',
    );

    // Set location data jika edit mode
    if (widget.outlet != null) {
      provinceController.text = widget.outlet!.provinsi ?? '';
      cityController.text = widget.outlet!.kota ?? '';
      districtController.text = widget.outlet!.kecamatan ?? '';
      villageController.text = widget.outlet!.desa ?? '';
    }

    _loadProvinces();
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _image = File(picked.path));
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _note1Controller.dispose();
    _note2Controller.dispose();
    _note3Controller.dispose();
    provinceController.dispose();
    cityController.dispose();
    districtController.dispose();
    villageController.dispose();

    // Receivables Controllers (NEW)
    _lateFeePercentageController.dispose();
    _minimumDpPercentageController.dispose();
    _minimumDpAmountController.dispose();
    _defaultCreditDaysController.dispose();

    _debounce?.cancel();
    super.dispose();
  }

  void _saveOutlet() async {
    if (isLoading) return;

    if (_formKey.currentState!.validate()) {
      setState(() => isLoading = true);

      final outlet = Outlet(
        id: widget.outlet?.id ?? 0,
        outletName: _nameController.text.trim(),
        locationType: 'outlet',
        provinsi: provinceController.text,
        kota: cityController.text,
        kecamatan: districtController.text,
        desa: villageController.text,
        streetAddress: _addressController.text.trim(),
        noHp: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        note1: _note1Controller.text,
        note2: _note2Controller.text,
        note3: _note3Controller.text,
        showQueueOnReceipt: true,
        isActive: _isActive,
        imageOutlet: _image,
        image: widget.outlet?.image,
        createdAt: widget.outlet?.createdAt ?? DateTime.now(),

        // Receivables Settings (NEW)
        enableCustomerCredit: _enableCustomerCredit,
        enableLateFee: _enableLateFee,
        lateFeePercentage:
            double.tryParse(_lateFeePercentageController.text) ?? 0,
        lateFeeType: _lateFeeType,
        requireMinimumDp: _requireMinimumDp,
        minimumDpPercentage:
            _minimumDpType == 'percentage'
                ? double.tryParse(_minimumDpPercentageController.text)
                : null,
        minimumDpAmount:
            _minimumDpType == 'fixed_amount'
                ? double.tryParse(_minimumDpAmountController.text)
                : null,
        minimumDpType: _minimumDpType,
        defaultCreditDays: int.tryParse(_defaultCreditDaysController.text) ?? 7,
      );

      await widget.onSave(outlet);

      setState(() => isLoading = false);
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.white),
            SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Future<void> _loadProvinces() async {
    try {
      final provinces = await location_service.getProvinces();
      setState(() => _provinces = provinces);
    } catch (e) {
      _showErrorSnackBar('Gagal memuat data provinsi');
    }
  }

  Future<void> _loadCities(int provinceId) async {
    setState(() {
      _isLoadingCity = true;
      _selectedCityId = null;
      _selectedDistrictId = null;
      if (cityController.text.isEmpty) {
        _regencies.clear();
      }
      _districts.clear();
      _villages.clear();
      districtController.clear();
      villageController.clear();
    });

    try {
      final kabupaten = await location_service.getCities(provinceId);
      setState(() {
        _regencies = kabupaten;
        _isLoadingCity = false;
      });
    } catch (e) {
      setState(() => _isLoadingCity = false);
      _showErrorSnackBar('Gagal memuat data kabupaten');
    }
  }

  Future<void> _loadDistricts(int kabupatenId) async {
    setState(() {
      _isLoadingDistrict = true;
      _selectedDistrictId = null;
      if (districtController.text.isEmpty) {
        _districts.clear();
      }
      _villages.clear();
      villageController.clear();
    });

    try {
      final kecamatan = await location_service.getDistricts(kabupatenId);
      setState(() {
        _districts = kecamatan;
        _isLoadingDistrict = false;
      });
    } catch (e) {
      setState(() => _isLoadingDistrict = false);
    }
  }

  Future<void> _loadVillages(int kecamatanId) async {
    setState(() {
      _isLoadingVillage = true;
      if (villageController.text.isEmpty) {
        _villages.clear();
      }
    });

    try {
      final desa = await location_service.getVillages(kecamatanId);
      setState(() {
        _villages = desa;
        _isLoadingVillage = false;
      });
    } catch (e) {
      setState(() => _isLoadingVillage = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: _buildAppBar(),
      body: Stack(
        children: [_buildBody(), if (isLoading) _buildLoadingOverlay()],
      ),
      bottomNavigationBar: SafeArea(
        child: OutletFormFAB(
          onPressed: _saveOutlet,
          isEdit: widget.outlet != null,
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text(
        widget.outlet == null
            ? widget.type == 'initial'
                ? 'Buat Outlet Pertama'
                : 'Tambah Outlet Baru'
            : 'Edit Outlet',
        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
      ),
      backgroundColor: const Color(0xFF00BCD4),
      elevation: 0,
      iconTheme: const IconThemeData(color: Colors.white),
    );
  }

  Widget _buildBody() {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeaderSection(),
            SizedBox(height: 16),
            _buildFormCards(),
            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF00BCD4), Color(0xFF00BCD4).withOpacity(0.8)],
        ),
      ),
      child: Column(
        children: [
          SizedBox(height: 24),
          _buildImagePicker(),
          SizedBox(height: 16),
          Text(
            widget.outlet == null ? 'Upload Logo Outlet' : 'Ganti Logo Outlet',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildImagePicker() {
    return GestureDetector(
      onTap: _pickImage,
      child: Stack(
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 4),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: ClipOval(child: _buildImagePreview()),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(Icons.camera_alt, color: Color(0xFF00BCD4), size: 20),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePreview() {
    if (_image != null) {
      return Image.file(_image!, fit: BoxFit.cover);
    } else if (widget.outlet?.image != null &&
        widget.outlet!.image!.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: widget.outlet!.image!,
        fit: BoxFit.cover,
        placeholder:
            (context, url) => Center(
              child: CircularProgressIndicator(
                color: Color(0xFF00BCD4),
                strokeWidth: 2,
              ),
            ),
        errorWidget:
            (context, url, error) =>
                Icon(Icons.store, color: Color(0xFF00BCD4), size: 50),
      );
    } else {
      return Container(
        color: Color(0xFF00BCD4).withOpacity(0.1),
        child: Icon(Icons.store, color: Color(0xFF00BCD4), size: 50),
      );
    }
  }

  Widget _buildFormCards() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildCard(
            title: 'Informasi Dasar',
            icon: Icons.info_outline,
            color: Color(0xFF3B82F6),
            child: Column(
              children: [
                _buildTextField(
                  controller: _nameController,
                  label: 'Nama Outlet',
                  hint: 'Masukkan nama outlet',
                  icon: Icons.store_outlined,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama outlet harus diisi';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 16),
                _buildStatusToggle(),
              ],
            ),
          ),
          SizedBox(height: 16),
          _buildCard(
            title: 'Informasi Kontak',
            icon: Icons.contact_phone_outlined,
            color: Color(0xFF10B981),
            child: Column(
              children: [
                _buildTextField(
                  controller: _phoneController,
                  label: 'Nomor Telepon',
                  hint: 'Contoh: 08123456789',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),
                SizedBox(height: 16),
                _buildTextField(
                  controller: _emailController,
                  label: 'Email',
                  hint: 'outlet@example.com',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.info_outline, size: 14, color: Colors.grey[600]),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Email untuk layanan informasi outlet',
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: 16),
          _buildCard(
            title: 'Lokasi Outlet',
            icon: Icons.location_on_outlined,
            color: Color(0xFFF59E0B),
            child: Column(
              children: [
                _buildLocationField(
                  controller: provinceController,
                  label: 'Provinsi',
                  icon: Icons.map_outlined,
                  suggestions: _suggestionsProvinces,
                  isLoading: _isLoadingProvince,
                  onChanged: _onProvinceSearched,
                  onSelected: (data) {
                    setState(() {
                      provinceController.text = data.name;
                      _selectedProvinceId = int.tryParse(data.id);
                      _suggestionsProvinces = [];
                      _loadCities(_selectedProvinceId ?? 0);
                    });
                  },
                ),
                SizedBox(height: 16),
                _buildLocationField(
                  controller: cityController,
                  label: 'Kabupaten/Kota',
                  icon: Icons.location_city_outlined,
                  suggestions: _suggestionsCities,
                  isLoading: _isLoadingCity,
                  enabled: _selectedProvinceId != null,
                  onChanged:
                      (value) =>
                          _onCitySearched(value, _selectedProvinceId ?? 0),
                  onSelected: (data) {
                    setState(() {
                      cityController.text = data.name;
                      _selectedCityId = int.tryParse(data.id);
                      _suggestionsCities = [];
                      _loadDistricts(_selectedCityId ?? 0);
                    });
                  },
                ),
                SizedBox(height: 16),
                _buildLocationField(
                  controller: districtController,
                  label: 'Kecamatan',
                  icon: Icons.signpost_outlined,
                  suggestions: _suggestionsDistricts,
                  isLoading: _isLoadingDistrict,
                  enabled: _selectedCityId != null,
                  onChanged:
                      (value) =>
                          _onDistrictSearched(value, _selectedCityId ?? 0),
                  onSelected: (data) {
                    setState(() {
                      districtController.text = data.name;
                      _selectedDistrictId = int.tryParse(data.id);
                      _suggestionsDistricts = [];
                      _loadVillages(_selectedDistrictId ?? 0);
                    });
                  },
                ),
                SizedBox(height: 16),
                _buildLocationField(
                  controller: villageController,
                  label: 'Desa/Kelurahan',
                  icon: Icons.home_work_outlined,
                  suggestions: _suggestionsVillages,
                  isLoading: _isLoadingVillage,
                  enabled: _selectedDistrictId != null,
                  onChanged:
                      (value) =>
                          _onVillageSearched(value, _selectedDistrictId ?? 0),
                  onSelected: (data) {
                    setState(() {
                      villageController.text = data.name;
                      _suggestionsVillages = [];
                    });
                  },
                ),
              ],
            ),
          ),
          SizedBox(height: 16),
          _buildCard(
            title: 'Alamat Detail',
            icon: Icons.pin_drop_outlined,
            color: Color(0xFFEF4444),
            child: _buildTextField(
              controller: _addressController,
              label: 'Jalan, RT/RW, Kode Pos',
              hint: 'Contoh: Jl. Merdeka No. 123, RT 01/RW 02',
              icon: Icons.edit_location_outlined,
              maxLines: 3,
            ),
          ),
          SizedBox(height: 16),
          _buildCard(
            title: 'Note (footer di struk)',
            icon: Icons.pin_drop_outlined,
            color: Color(0xFFEF4444),
            child: Column(
              children: [
                _buildTextField(
                  controller: _note1Controller,
                  label: 'Note 1',
                  hint: 'Contoh: Informasi Wi-Fi',
                  icon: Icons.edit_location_outlined,
                  maxLines: 3,
                ),
                SizedBox(height: 16),
                _buildTextField(
                  controller: _note2Controller,
                  label: 'Note 2',
                  hint: 'Contoh: Ucapan Terimakasih',
                  icon: Icons.edit_location_outlined,
                  maxLines: 3,
                ),
                SizedBox(height: 16),
                _buildTextField(
                  controller: _note3Controller,
                  label: 'Note 3',
                  hint: 'Contoh: Informasi lainnya',
                  icon: Icons.edit_location_outlined,
                  maxLines: 3,
                ),
                SizedBox(height: 16),
              ],
            ),
          ),
          SizedBox(height: 16),
          // ========== SECTION BARU: PENGATURAN PIUTANG ==========
          _buildReceivablesSettingsCard(),
          // ========== END SECTION BARU ==========
        ],
      ),
    );
  }

  Widget _buildCard({
    required String title,
    required IconData icon,
    required Color color,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey[800],
                  ),
                ),
              ],
            ),
          ),
          Padding(padding: EdgeInsets.all(16), child: child),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      style: TextStyle(fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
        prefixIcon: Icon(icon, color: Color(0xFF00BCD4), size: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Color(0xFF00BCD4), width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.red[300]!),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.red, width: 2),
        ),
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }

  Widget _buildLocationField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required List<LocationData> suggestions,
    required bool isLoading,
    required Function(String) onChanged,
    required Function(LocationData) onSelected,
    bool enabled = true,
  }) {
    return Column(
      children: [
        TextFormField(
          controller: controller,
          enabled: enabled,
          onChanged: onChanged,
          style: TextStyle(fontSize: 15),
          decoration: InputDecoration(
            labelText: label,
            hintText: 'Ketik untuk mencari $label',
            hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
            prefixIcon: Icon(icon, color: Color(0xFF00BCD4), size: 20),
            suffixIcon:
                isLoading
                    ? Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFF00BCD4),
                        ),
                      ),
                    )
                    : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Color(0xFF00BCD4), width: 2),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
            filled: true,
            fillColor: enabled ? Colors.grey[50] : Colors.grey[100],
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
        ),
        if (suggestions.isNotEmpty) ...[
          SizedBox(height: 8),
          Container(
            constraints: BoxConstraints(maxHeight: 200),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Color(0xFF00BCD4).withOpacity(0.3)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: suggestions.length,
              separatorBuilder: (context, index) => Divider(height: 1),
              itemBuilder: (context, index) {
                final data = suggestions[index];
                return InkWell(
                  onTap: () => onSelected(data),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 18,
                          color: Color(0xFF00BCD4),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            data.name,
                            style: TextStyle(fontSize: 14),
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios,
                          size: 14,
                          color: Colors.grey[400],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStatusToggle() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:
            _isActive
                ? Color(0xFF10B981).withOpacity(0.1)
                : Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color:
              _isActive
                  ? Color(0xFF10B981).withOpacity(0.3)
                  : Colors.grey.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _isActive ? Color(0xFF10B981) : Colors.grey,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              _isActive ? Icons.check_circle : Icons.cancel,
              color: Colors.white,
              size: 20,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Status Outlet',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[800],
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  _isActive ? 'Outlet Aktif' : 'Outlet Nonaktif',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          Switch(
            value: _isActive,
            onChanged: (value) => setState(() => _isActive = value),
            activeColor: Color(0xFF10B981),
            activeTrackColor: Color(0xFF10B981).withOpacity(0.5),
            inactiveThumbColor: Colors.grey,
            inactiveTrackColor: Colors.grey.withOpacity(0.3),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.5),
      child: Center(
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: Color(0xFF00BCD4)),
                SizedBox(height: 16),
                Text(
                  'Menyimpan data outlet...',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ========== RECEIVABLES SETTINGS CARD (NEW) ==========
  Widget _buildReceivablesSettingsCard() {
    return _buildCard(
      title: 'Pengaturan Piutang Customer',
      icon: Icons.credit_card_outlined,
      color: Color(0xFF8B5CF6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Toggle: Enable Customer Credit
          _buildToggleOption(
            title: 'Aktifkan Fitur Piutang',
            subtitle: 'Izinkan customer untuk menghutang',
            value: _enableCustomerCredit,
            onChanged: (value) => setState(() => _enableCustomerCredit = value),
            icon: Icons.account_balance_wallet_outlined,
          ),
          if (_enableCustomerCredit) ...[
            SizedBox(height: 24),
            Divider(),
            SizedBox(height: 16),

            // Default Credit Days
            _buildTextField(
              controller: _defaultCreditDaysController,
              label: 'Jangka Waktu Jatuh Tempo (Hari)',
              hint: 'Contoh: 7',
              icon: Icons.calendar_today_outlined,
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Jangka waktu harus diisi';
                }
                if (int.tryParse(value) == null || int.parse(value) < 1) {
                  return 'Minimal 1 hari';
                }
                return null;
              },
            ),

            SizedBox(height: 24),
            Divider(),
            SizedBox(height: 16),

            // Toggle: Enable Late Fee
            _buildToggleOption(
              title: 'Aktifkan Denda Keterlambatan',
              subtitle: 'Kenakan denda jika customer telat bayar',
              value: _enableLateFee,
              onChanged: (value) => setState(() => _enableLateFee = value),
              icon: Icons.warning_amber_outlined,
            ),

            if (_enableLateFee) ...[
              SizedBox(height: 16),

              // Late Fee Type
              _buildDropdownField<String>(
                label: 'Tipe Denda',
                value: _lateFeeType,
                items: [
                  DropdownMenuItem(value: 'daily', child: Text('Per Hari')),
                  DropdownMenuItem(
                    value: 'one_time',
                    child: Text('Sekali Saja'),
                  ),
                ],
                onChanged: (value) => setState(() => _lateFeeType = value!),
                icon: Icons.attach_money_outlined,
              ),

              SizedBox(height: 16),

              // Late Fee Percentage
              _buildTextField(
                controller: _lateFeePercentageController,
                label: 'Persentase Denda (%)',
                hint: 'Contoh: 2.5',
                icon: Icons.percent_outlined,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (_enableLateFee &&
                      (value == null || value.trim().isEmpty)) {
                    return 'Persentase denda harus diisi';
                  }
                  if (value != null && value.isNotEmpty) {
                    final number = double.tryParse(value);
                    if (number == null || number < 0 || number > 100) {
                      return 'Persentase harus antara 0-100';
                    }
                  }
                  return null;
                },
              ),

              SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.info_outline, size: 14, color: Colors.grey[600]),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _lateFeeType == 'daily'
                          ? 'Denda dihitung per hari dari outstanding amount'
                          : 'Denda dihitung sekali saja setelah jatuh tempo',
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                  ),
                ],
              ),
            ],

            SizedBox(height: 24),
            Divider(),
            SizedBox(height: 16),

            // Toggle: Require Minimum DP
            _buildToggleOption(
              title: 'Wajibkan Minimum DP',
              subtitle: 'Set minimal down payment untuk piutang',
              value: _requireMinimumDp,
              onChanged: (value) => setState(() => _requireMinimumDp = value),
              icon: Icons.payments_outlined,
            ),

            if (_requireMinimumDp) ...[
              SizedBox(height: 16),

              // Minimum DP Type
              _buildDropdownField<String>(
                label: 'Tipe Minimum DP',
                value: _minimumDpType,
                items: [
                  DropdownMenuItem(
                    value: 'percentage',
                    child: Text('Persentase (%)'),
                  ),
                  DropdownMenuItem(
                    value: 'fixed_amount',
                    child: Text('Nominal Tetap (Rp)'),
                  ),
                ],
                onChanged: (value) => setState(() => _minimumDpType = value!),
                icon: Icons.account_balance_outlined,
              ),

              SizedBox(height: 16),

              // Conditional: Percentage atau Fixed Amount
              if (_minimumDpType == 'percentage')
                _buildTextField(
                  controller: _minimumDpPercentageController,
                  label: 'Minimum DP (%)',
                  hint: 'Contoh: 30',
                  icon: Icons.percent_outlined,
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  validator: (value) {
                    if (_requireMinimumDp && _minimumDpType == 'percentage') {
                      if (value == null || value.trim().isEmpty) {
                        return 'Persentase minimum DP harus diisi';
                      }
                      final number = double.tryParse(value);
                      if (number == null || number < 0 || number > 100) {
                        return 'Persentase harus antara 0-100';
                      }
                    }
                    return null;
                  },
                )
              else
                _buildTextField(
                  controller: _minimumDpAmountController,
                  label: 'Minimum DP (Rp)',
                  hint: 'Contoh: 100000',
                  icon: Icons.money_outlined,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (_requireMinimumDp && _minimumDpType == 'fixed_amount') {
                      if (value == null || value.trim().isEmpty) {
                        return 'Nominal minimum DP harus diisi';
                      }
                      final number = double.tryParse(value);
                      if (number == null || number < 0) {
                        return 'Nominal harus lebih dari 0';
                      }
                    }
                    return null;
                  },
                ),
            ],
          ],
        ],
      ),
    );
  }

  // Helper Widget: Toggle Option
  Widget _buildToggleOption({
    required String title,
    required String subtitle,
    required bool value,
    required Function(bool) onChanged,
    required IconData icon,
  }) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:
            value
                ? Color(0xFF8B5CF6).withOpacity(0.1)
                : Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color:
              value
                  ? Color(0xFF8B5CF6).withOpacity(0.3)
                  : Colors.grey.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: value ? Color(0xFF8B5CF6) : Colors.grey,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[800],
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Color(0xFF8B5CF6),
            activeTrackColor: Color(0xFF8B5CF6).withOpacity(0.5),
            inactiveThumbColor: Colors.grey,
            inactiveTrackColor: Colors.grey.withOpacity(0.3),
          ),
        ],
      ),
    );
  }

  // Helper Widget: Dropdown Field
  Widget _buildDropdownField<T>({
    required String label,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required Function(T?) onChanged,
    required IconData icon,
  }) {
    return DropdownButtonFormField<T>(
      value: value,
      items: items,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Color(0xFF00BCD4), size: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Color(0xFF00BCD4), width: 2),
        ),
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }

  // Search functions
  void _onProvinceSearched(String query) {
    if (query.isEmpty) {
      setState(() => _suggestionsProvinces = []);
      return;
    }
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    _debounce = Timer(const Duration(milliseconds: 300), () {
      setState(() => _isLoadingProvince = true);

      final filteredSuggestions =
          _provinces.where((province) {
            return province.name.toLowerCase().contains(query.toLowerCase());
          }).toList();

      setState(() {
        _suggestionsProvinces = filteredSuggestions;
        _isLoadingProvince = false;
      });

      if (_provinces.isEmpty) _loadProvinces();
    });
  }

  void _onCitySearched(String query, int provinceId) {
    if (query.isEmpty) {
      setState(() => _suggestionsCities = []);
      return;
    }
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    _debounce = Timer(const Duration(milliseconds: 300), () {
      setState(() => _isLoadingCity = true);

      final filteredSuggestions =
          _regencies.where((city) {
            return city.name.toLowerCase().contains(query.toLowerCase());
          }).toList();

      setState(() {
        _suggestionsCities = filteredSuggestions;
        _isLoadingCity = false;
      });

      if (_regencies.isEmpty && provinceId > 0) _loadCities(provinceId);
    });
  }

  void _onDistrictSearched(String query, int cityId) {
    if (query.isEmpty) {
      setState(() => _suggestionsDistricts = []);
      return;
    }
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    _debounce = Timer(const Duration(milliseconds: 300), () {
      setState(() => _isLoadingDistrict = true);

      final filteredSuggestions =
          _districts.where((district) {
            return district.name.toLowerCase().contains(query.toLowerCase());
          }).toList();

      setState(() {
        _suggestionsDistricts = filteredSuggestions;
        _isLoadingDistrict = false;
      });

      if (_districts.isEmpty && cityId > 0) _loadDistricts(cityId);
    });
  }

  void _onVillageSearched(String query, int districtId) {
    if (query.isEmpty) {
      setState(() => _suggestionsVillages = []);
      return;
    }
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    _debounce = Timer(const Duration(milliseconds: 300), () {
      setState(() => _isLoadingVillage = true);

      final filteredSuggestions =
          _villages.where((village) {
            return village.name.toLowerCase().contains(query.toLowerCase());
          }).toList();

      setState(() {
        _suggestionsVillages = filteredSuggestions;
        _isLoadingVillage = false;
      });

      if (_villages.isEmpty && districtId > 0) _loadVillages(districtId);
    });
  }
}

// ========== FLOATING ACTION BUTTON (TETAP DI LUAR CLASS) ==========
class OutletFormFAB extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isEdit;
  const OutletFormFAB({Key? key, required this.onPressed, this.isEdit = false})
    : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0xFF00BCD4),
            foregroundColor: Colors.white,
            elevation: 4,
            shadowColor: Color(0xFF00BCD4).withOpacity(0.4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(isEdit ? Icons.save_outlined : Icons.add_business, size: 24),
              SizedBox(width: 12),
              Text(
                isEdit ? 'Simpan Perubahan' : 'Tambah Outlet',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
