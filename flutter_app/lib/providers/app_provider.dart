import 'package:flutter/material.dart';
import '../models/customer.dart';
import '../models/service_record.dart';
import '../models/recharge.dart';
import '../models/shop_settings.dart';
import '../services/database_service.dart';

class AppProvider extends ChangeNotifier {
  final _db = DatabaseService();
  List<Customer> _customers = [];
  List<ServiceRecord> _records = [];
  List<Recharge> _recharges = [];
  ShopSettings _shopSettings = ShopSettings();
  bool _loading = true;

  List<Customer> get customers => _customers;
  List<ServiceRecord> get records => _records;
  List<Recharge> get recharges => _recharges;
  ShopSettings get shopSettings => _shopSettings;
  bool get loading => _loading;

  Future<void> loadAll() async {
    _loading = true;
    notifyListeners();
    _customers = await _db.getAllCustomers();
    _records = await _db.getAllServiceRecords();
    _recharges = await _db.getAllRecharges();
    _shopSettings = await _db.getShopSettings();
    _loading = false;
    notifyListeners();
  }

  Customer? customerById(String id) {
    for (final c in _customers) { if (c.id == id) return c; }
    return null;
  }

  ServiceRecord? recordById(String id) {
    for (final r in _records) { if (r.id == id) return r; }
    return null;
  }

  Customer? customerByPhone(String phone) {
    for (final c in _customers) { if (c.phone == phone) return c; }
    return null;
  }

  Map<String, dynamic> customerStats(String customerId) {
    final recs = _records.where((r) => r.customerId == customerId).toList();
    final revenue = recs.fold<double>(0, (sum, r) => sum + r.totalPaid);
    final outstanding = recs.fold<double>(0, (sum, r) => sum + r.balance);
    final pending = recs.where((r) => r.balance > 0).length;
    return {'total': recs.length, 'revenue': revenue, 'outstanding': outstanding, 'pending': pending};
  }

  Map<String, dynamic> get stats {
    final totalCustomers = _customers.length;
    final totalServices = _records.length;
    final activeServices = _records.where((r) => r.status == 'Received' || r.status == 'In Service' || r.status == 'Ready').length;
    final ready = _records.where((r) => r.status == 'Ready').length;
    final completedServices = _records.where((r) => r.status == 'Completed').length;
    final totalRevenue = _records.fold<double>(0, (sum, r) => sum + r.totalPaid);
    final outstandingPayments = _records.fold<double>(0, (sum, r) => sum + r.balance);
    final pendingRepairs = _records.where((r) => r.balance > 0).length;
    final rechargeRevenue = _recharges.fold<double>(0, (sum, r) => sum + r.amount);
    return {
      'totalCustomers': totalCustomers,
      'totalServices': totalServices,
      'activeServices': activeServices,
      'readyForPickup': ready,
      'completedServices': completedServices,
      'totalRevenue': totalRevenue,
      'outstandingPayments': outstandingPayments,
      'pendingRepairs': pendingRepairs,
      'rechargeRevenue': rechargeRevenue,
    };
  }

  // ─── Customers ────────────────────────────────
  Future<void> addCustomer(Customer c) async {
    await _db.insertCustomer(c);
    _customers = await _db.getAllCustomers();
    notifyListeners();
  }

  Future<void> updateCustomer(Customer c) async {
    await _db.updateCustomer(c);
    _customers = await _db.getAllCustomers();
    notifyListeners();
  }

  Future<void> deleteCustomer(String id) async {
    await _db.deleteCustomer(id);
    _customers = await _db.getAllCustomers();
    _records = await _db.getAllServiceRecords();
    notifyListeners();
  }

  // ─── Service Records ─────────────────────────
  Future<void> addRecord(ServiceRecord r) async {
    await _db.insertServiceRecord(r);
    _records = await _db.getAllServiceRecords();
    notifyListeners();
  }

  Future<void> updateRecord(ServiceRecord r) async {
    await _db.updateServiceRecord(r);
    _records = await _db.getAllServiceRecords();
    notifyListeners();
  }

  Future<void> deleteRecord(String id) async {
    await _db.deleteServiceRecord(id);
    _records = await _db.getAllServiceRecords();
    notifyListeners();
  }

  Future<void> addPayment(String recordId, double amount) async {
    final r = recordById(recordId);
    if (r == null) return;
    final remaining = r.balance;
    double paidNow = amount > remaining ? remaining : amount;
    final newBalance = remaining - paidNow;
    final updated = r.copyWith(
      paymentStatus: newBalance <= 0 ? 'Paid' : 'Partial',
    );
    await updateRecord(updated);
  }

  // ─── Recharges ───────────────────────────────
  Future<void> addRecharge(Recharge r) async {
    await _db.insertRecharge(r);
    _recharges = await _db.getAllRecharges();
    notifyListeners();
  }

  Future<void> updateRecharge(Recharge r) async {
    await _db.updateRecharge(r);
    _recharges = await _db.getAllRecharges();
    notifyListeners();
  }

  Future<void> deleteRecharge(String id) async {
    await _db.deleteRecharge(id);
    _recharges = await _db.getAllRecharges();
    notifyListeners();
  }

  // ─── Settings ────────────────────────────────
  Future<void> updateShopSettings(ShopSettings s) async {
    await _db.updateShopSettings(s);
    _shopSettings = await _db.getShopSettings();
    notifyListeners();
  }

  Future<void> clearAll() async {
    await _db.clearAll();
    _customers = [];
    _records = [];
    _recharges = [];
    _shopSettings = ShopSettings();
    notifyListeners();
  }

  Future<String> genCustomerId() => _db.generateCustomerId();
  Future<String> genOrderNumber() => _db.generateOrderNumber();
}
