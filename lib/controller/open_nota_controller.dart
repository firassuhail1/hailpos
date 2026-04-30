import 'package:flutter/material.dart';
import 'package:pos/models/OpenNota.dart';
import 'package:pos/services/open_nota_services.dart';

class OpenNotaController extends ChangeNotifier {
  final OpenNotaService _service;

  OpenNotaController(this._service);

  // State
  List<OpenNota> _openNotas = [];
  OpenNota? _selectedNota;
  OpenNotaStatistics? _statistics;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<OpenNota> get openNotas => _openNotas;
  OpenNota? get selectedNota => _selectedNota;
  OpenNotaStatistics? get statistics => _statistics;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;

  // Load all open notas
  Future<void> loadOpenNotas({
    String? customerName,
    String? tableNumber,
    String? transactionCode,
    String? startDate,
    String? endDate,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _openNotas = await _service.getOpenNotas(
        customerName: customerName,
        tableNumber: tableNumber,
        transactionCode: transactionCode,
        startDate: startDate,
        endDate: endDate,
      );
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Search open notas
  Future<void> searchOpenNotas(String query) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _openNotas = await _service.searchOpenNotas(query);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load statistics
  Future<void> loadStatistics() async {
    try {
      _statistics = await _service.getStatistics();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Load detail
  Future<void> loadNotaDetail(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedNota = await _service.getOpenNotaDetail(id);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Create open nota
  // Future<bool> createOpenNota({
  //   required int cashierSessionId,
  //   String? customerName,
  //   String? tableNumber,
  //   required List<CartItems> items,
  //   double discount = 0,
  //   double tax = 0,
  //   double downPayment = 0,
  //   String paymentMethod = 'cash',
  //   String? bank,
  //   String? ewalletType,
  //   String? referenceNumber,
  //   String? notes,
  // }) async {
  //   _isLoading = true;
  //   _errorMessage = null;
  //   notifyListeners();

  //   try {
  //     final nota = await _service.createOpenNota(
  //       customerName: customerName,
  //       tableNumber: tableNumber,
  //       items: items,
  //       discount: discount,
  //       tax: tax,
  //       downPayment: downPayment,
  //       paymentMethod: paymentMethod,
  //       bank: bank,
  //       ewalletType: ewalletType,
  //       referenceNumber: referenceNumber,
  //       notes: notes,
  //     );

  //     _selectedNota = nota;
  //     _isLoading = false;
  //     notifyListeners();
  //     return true;
  //   } catch (e) {
  //     _errorMessage = e.toString();
  //     _isLoading = false;
  //     notifyListeners();
  //     return false;
  //   }
  // }

  // // Update items
  // Future<bool> updateItems({
  //   required int id,
  //   required List<CartItems> items,
  //   double discount = 0,
  //   double tax = 0,
  // }) async {
  //   _isLoading = true;
  //   _errorMessage = null;
  //   notifyListeners();

  //   try {
  //     _selectedNota = await _service.updateItems(
  //       id: id,
  //       items: items,
  //       discount: discount,
  //       tax: tax,
  //     );
  //     _isLoading = false;
  //     notifyListeners();
  //     return true;
  //   } catch (e) {
  //     _errorMessage = e.toString();
  //     _isLoading = false;
  //     notifyListeners();
  //     return false;
  //   }
  // }

  // // Add payment
  // Future<bool> addPayment({
  //   required int id,
  //   required double amount,
  //   required String paymentMethod,
  //   String? bank,
  //   String? ewalletType,
  //   String? referenceNumber,
  //   String? notes,
  // }) async {
  //   _isLoading = true;
  //   _errorMessage = null;
  //   notifyListeners();

  //   try {
  //     await _service.addPayment(
  //       id: id,
  //       amount: amount,
  //       paymentMethod: paymentMethod,
  //       bank: bank,
  //       ewalletType: ewalletType,
  //       referenceNumber: referenceNumber,
  //       notes: notes,
  //     );
  //     _isLoading = false;
  //     notifyListeners();
  //     return true;
  //   } catch (e) {
  //     _errorMessage = e.toString();
  //     _isLoading = false;
  //     notifyListeners();
  //     return false;
  //   }
  // }

  // // Close open nota
  // Future<bool> closeOpenNota({
  //   required int id,
  //   required String paymentMethod,
  //   String? bank,
  //   String? ewalletType,
  //   String? referenceNumber,
  //   double changeAmount = 0,
  // }) async {
  //   _isLoading = true;
  //   _errorMessage = null;
  //   notifyListeners();

  //   try {
  //     await _service.closeOpenNota(
  //       id: id,
  //       paymentMethod: paymentMethod,
  //       bank: bank,
  //       ewalletType: ewalletType,
  //       referenceNumber: referenceNumber,
  //       changeAmount: changeAmount,
  //     );
  //     _isLoading = false;
  //     notifyListeners();
  //     return true;
  //   } catch (e) {
  //     _errorMessage = e.toString();
  //     _isLoading = false;
  //     notifyListeners();
  //     return false;
  //   }
  // }

  // Cancel open nota
  Future<bool> cancelOpenNota({required int id, String? reason}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // _selectedNota = await _service.cancelOpenNota(id: id, reason: reason);
      await _service.cancelOpenNota(id: id, reason: reason);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Reset
  void reset() {
    _openNotas = [];
    _selectedNota = null;
    _statistics = null;
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }
}
