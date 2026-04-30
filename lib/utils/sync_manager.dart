// import 'dart:async';
// import 'package:connectivity_plus/connectivity_plus.dart';
// import 'package:pos/services/sync_services.dart';

// class SyncManager {
//   StreamSubscription<List<ConnectivityResult>>? _subscription;
//   final SyncServices _services = SyncServices();

//   // Mulai memantau koneksi
//   void startMonitoring() {
//     _subscription = Connectivity().onConnectivityChanged.listen((
//       List<ConnectivityResult> results,
//     ) {
//       // Jika salah satu koneksi (WiFi atau Mobile) tersedia
//       if (results.contains(ConnectivityResult.mobile) ||
//           results.contains(ConnectivityResult.wifi)) {
//         print("Koneksi terdeteksi! Memulai sinkronisasi otomatis...");
//         _services.processPendingRequests();
//       }
//     });
//   }

//   // Berhenti memantau (panggil saat logout/aplikasi ditutup)
//   void stopMonitoring() {
//     _subscription?.cancel();
//   }
// }

import 'dart:async';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:pos/services/sync_services.dart';

class SyncManager {
  StreamSubscription? _subscription;
  final SyncServices _services = SyncServices();

  void startMonitoring() {
    // Listen terhadap status internet sesungguhnya
    _subscription = InternetConnection().onStatusChange.listen((
      InternetStatus status,
    ) {
      switch (status) {
        case InternetStatus.connected:
          print("Internet AKTIF! Memulai sinkronisasi...");
          _services.processPendingRequests();
          break;
        case InternetStatus.disconnected:
          print("Internet MATI! Mode offline aktif.");
          break;
      }
    });
  }

  void stopMonitoring() {
    _subscription?.cancel();
  }

  // Fungsi utilitas jika ingin cek manual sekali saja (misal saat klik tombol bayar)
  Future<bool> hasRealInternet() async {
    return await InternetConnection().hasInternetAccess;
  }
}
