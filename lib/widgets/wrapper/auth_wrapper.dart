import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:pos/pages/auth/login_page.dart';
import 'package:pos/models/Outlet.dart';
import 'package:pos/models/User.dart';
import 'package:pos/pages/auth/choose_outlet.dart';
import 'package:pos/pages/karyawan/home/homepage_karyawan.dart';
import 'package:pos/pages/manajer/home/homepage_manager.dart';
import 'package:pos/pages/owner/home/homepage_owner.dart';
import 'package:pos/utils/secure_storage.dart';
import 'package:pos/utils/loading_screen.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  String? _token;
  User? _user;
  Outlet? _selectedOutlet;
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initializeAuth();
  }

  /// Initialize authentication and load user data
  Future<void> _initializeAuth() async {
    try {
      await _loadAuthData();

      if (_token != null && _user != null) {
        await _loadOutletData();
      }
    } catch (e) {
      debugPrint('Error initializing auth: $e');
      setState(() {
        _hasError = true;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  /// Load authentication token and user data from storage
  Future<void> _loadAuthData() async {
    final token = await storage.read(key: '_token');
    final userJson = await storage.read(key: '_user');

    if (mounted) {
      setState(() {
        _token = token;
        _user = userJson != null ? User.fromJson(jsonDecode(userJson)) : null;
      });
    }
  }

  /// Load outlet data - only for non-owner users
  Future<void> _loadOutletData() async {
    // Owner tidak perlu proses ini
    if (_user?.role == "owner") {
      return;
    }

    try {
      // Cek apakah user sudah memilih outlet sebelumnya
      final outletJson = await storage.read(key: '_outlet');

      if (outletJson != null &&
          outletJson != 'null' &&
          outletJson.trim().isNotEmpty) {
        // final decoded = jsonDecode(outletJson);

        // if (decoded is Map<String, dynamic>) {
        //   final outlet = Outlet.fromJson(decoded);

        //   // Hanya set outlet jika bukan main_warehouse
        //   if (outlet.locationType != "main_warehouse") {
        //     if (mounted) {
        //       setState(() {
        //         _selectedOutlet = outlet;
        //       });
        //     }
        //   }
        // }
      }
    } catch (e) {
      debugPrint('Error loading outlet data: $e');
      // Jangan set error, biarkan user choose outlet
    }
  }

  /// Retry loading outlet data when connection fails
  // Future<void> _retryLoadOutlets() async {
  //   setState(() {
  //     _isLoading = true;
  //     _hasError = false;
  //   });

  //   await _loadOutletData();

  //   if (mounted) {
  //     setState(() {
  //       _isLoading = false;
  //     });
  //   }
  // }

  /// Navigate to appropriate homepage based on user role
  Widget _getHomePage() {
    if (_user == null) {
      return const LoginPage();
    }

    switch (_user!.role) {
      case "owner":
        return const HomePageOwner();

      case "manager":
        // Manager harus memilih outlet dulu
        if (_selectedOutlet == null) {
          return const ChooseOutletPage();
        }
        return const HomePageManager();

      default:
        // Staff/Kasir harus memilih outlet dulu
        if (_selectedOutlet == null) {
          return const ChooseOutletPage();
        }
        return const HomePageKaryawan();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Tampilkan loading screen saat proses inisialisasi
    if (_isLoading) {
      return const LoadingScreen();
    }

    // Tampilkan error screen jika ada error
    if (_hasError) {
      return _buildErrorScreen();
    }

    // Cek autentikasi
    if (_token == null || _token!.isEmpty) {
      return const LoginPage();
    }

    // Navigate ke halaman yang sesuai
    return _getHomePage();
  }

  Widget _buildErrorScreen() {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red[700]),
              const SizedBox(height: 16),
              const Text(
                'Terjadi Kesalahan',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Gagal memuat data. Silakan coba lagi.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _initializeAuth,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00BCD4),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
