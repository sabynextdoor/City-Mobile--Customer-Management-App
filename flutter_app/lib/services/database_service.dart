import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/customer.dart';
import '../models/service_record.dart';
import '../models/recharge.dart';
import '../models/shop_settings.dart';

class DatabaseService {
  static const _dbVersion = 4;
  static Database? _database;
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'citymobile_v4.db');
    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''CREATE TABLE shop_settings (
      id TEXT PRIMARY KEY, shop_name TEXT, owner_name TEXT,
      phone_number TEXT, address TEXT, email TEXT,
      upi_id TEXT, gstin TEXT, invoice_footer_message TEXT,
      terms_and_conditions TEXT, updated_at TEXT
    )''');
    await db.execute('''CREATE TABLE customers (
      id TEXT PRIMARY KEY, customer_id TEXT UNIQUE, name TEXT NOT NULL,
      phone TEXT NOT NULL, alternate_phone TEXT, address TEXT, notes TEXT,
      created_at TEXT NOT NULL, updated_at TEXT
    )''');
    await db.execute('''CREATE TABLE service_records (
      id TEXT PRIMARY KEY, order_number TEXT UNIQUE, customer_id TEXT,
      customer_name TEXT, customer_phone TEXT,
      service_used TEXT, service_description TEXT, device_model TEXT,
      date_taken TEXT, date_delivered TEXT,
      payment_amount REAL DEFAULT 0, payment_status TEXT DEFAULT 'Pending',
      payment_method TEXT DEFAULT 'Cash', status TEXT DEFAULT 'Received',
      notes TEXT, created_at TEXT NOT NULL, updated_at TEXT
    )''');
    await _createRecharges(db);
    final now = DateTime.now().toIso8601String();
    await db.insert('shop_settings', ShopSettings(updatedAt: now).toMap());
  }

  Future<void> _createRecharges(Database db) async {
    await db.execute('''CREATE TABLE recharges (
      id TEXT PRIMARY KEY, customer_name TEXT, customer_phone TEXT,
      provider TEXT, type TEXT, plan_name TEXT, amount REAL DEFAULT 0,
      validity TEXT, transaction_id TEXT, status TEXT DEFAULT 'Success',
      notes TEXT, date_taken TEXT, created_at TEXT NOT NULL, updated_at TEXT
    )''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 4) {
      await _createRecharges(db);
    }
  }

  Future<ShopSettings> getShopSettings() async {
    final db = await database;
    final rows = await db.query('shop_settings', limit: 1);
    return rows.isEmpty ? ShopSettings() : ShopSettings.fromMap(rows.first);
  }

  Future<void> updateShopSettings(ShopSettings s) async {
    final db = await database;
    s.updatedAt = DateTime.now().toIso8601String();
    await db.update('shop_settings', s.toMap(), where: 'id = ?', whereArgs: [s.id]);
  }

  Future<List<Customer>> getAllCustomers() async {
    final db = await database;
    final rows = await db.query('customers', orderBy: 'created_at DESC');
    return rows.map((r) => Customer.fromMap(r)).toList();
  }

  Future<void> insertCustomer(Customer c) async {
    final db = await database;
    await db.insert('customers', c.toMap());
  }

  Future<void> updateCustomer(Customer c) async {
    final db = await database;
    c.updatedAt = DateTime.now().toIso8601String();
    await db.update('customers', c.toMap(), where: 'id = ?', whereArgs: [c.id]);
  }

  Future<void> deleteCustomer(String id) async {
    final db = await database;
    await db.delete('customers', where: 'id = ?', whereArgs: [id]);
  }

  Future<String> generateCustomerId() async {
    final db = await database;
    final result = await db.rawQuery("SELECT customer_id FROM customers WHERE customer_id LIKE 'CM-%' ORDER BY rowid DESC LIMIT 1");
    if (result.isNotEmpty) {
      final last = (result.first['customer_id'] as String).split('-').last;
      final n = int.tryParse(last) ?? 0;
      return 'CM-${(n + 1).toString().padLeft(6, '0')}';
    }
    return 'CM-000001';
  }

  Future<List<ServiceRecord>> getAllServiceRecords() async {
    final db = await database;
    final rows = await db.query('service_records', orderBy: 'created_at DESC');
    return rows.map((r) => ServiceRecord.fromMap(r)).toList();
  }

  Future<void> insertServiceRecord(ServiceRecord r) async {
    final db = await database;
    await db.insert('service_records', r.toMap());
  }

  Future<void> updateServiceRecord(ServiceRecord r) async {
    final db = await database;
    r.updatedAt = DateTime.now().toIso8601String();
    await db.update('service_records', r.toMap(), where: 'id = ?', whereArgs: [r.id]);
  }

  Future<void> deleteServiceRecord(String id) async {
    final db = await database;
    await db.delete('service_records', where: 'id = ?', whereArgs: [id]);
  }

  Future<String> generateOrderNumber() async {
    final db = await database;
    final year = DateTime.now().year;
    final result = await db.rawQuery(
        "SELECT order_number FROM service_records WHERE order_number LIKE 'CM-$year-%' ORDER BY rowid DESC LIMIT 1");
    if (result.isNotEmpty) {
      final last = (result.first['order_number'] as String).split('-').last;
      final n = int.tryParse(last) ?? 0;
      return 'CM-$year-${(n + 1).toString().padLeft(5, '0')}';
    }
    return 'CM-$year-00001';
  }

  Future<List<ServiceRecord>> getRecordsByCustomer(String customerId) async {
    final db = await database;
    final rows = await db.query('service_records',
        where: 'customer_id = ?', whereArgs: [customerId], orderBy: 'created_at DESC');
    return rows.map((r) => ServiceRecord.fromMap(r)).toList();
  }

  Future<Map<String, dynamic>> getStats() async {
    final db = await database;
    final c = await db.rawQuery('SELECT COUNT(*) as cnt FROM customers');
    final r = await db.rawQuery('SELECT COUNT(*) as cnt FROM service_records');
    final rev = await db.rawQuery("SELECT COALESCE(SUM(payment_amount),0) as t FROM service_records WHERE payment_status='Paid'");
    final pend = await db.rawQuery("SELECT COUNT(*) as cnt FROM service_records WHERE status NOT IN ('Completed','Cancelled')");
    final comp = await db.rawQuery("SELECT COUNT(*) as cnt FROM service_records WHERE status='Completed'");
    final outst = await db.rawQuery("SELECT COALESCE(SUM(payment_amount),0) as t FROM service_records WHERE payment_status IN ('Pending','Partial')");
    final tot = await db.rawQuery("SELECT COALESCE(SUM(payment_amount),0) as t FROM service_records");

    return {
      'totalCustomers': (c.first['cnt'] as int?) ?? 0,
      'totalServices': (r.first['cnt'] as int?) ?? 0,
      'totalRevenue': (rev.first['t'] as num?)?.toDouble() ?? 0,
      'activeServices': (pend.first['cnt'] as int?) ?? 0,
      'completedServices': (comp.first['cnt'] as int?) ?? 0,
      'outstandingPayments': (outst.first['t'] as num?)?.toDouble() ?? 0,
      'totalPaymentAmount': (tot.first['t'] as num?)?.toDouble() ?? 0,
    };
  }

  Future<void> clearAll() async {
    final db = await database;
    await db.delete('recharges');
    await db.delete('customers');
    await db.delete('service_records');
    await db.update('shop_settings', ShopSettings().toMap(), where: 'id = ?', whereArgs: ['1']);
  }

  // ─── Recharges ────────────────────────────────
  Future<List<Recharge>> getAllRecharges() async {
    final db = await database;
    final rows = await db.query('recharges', orderBy: 'date_taken DESC');
    return rows.map((r) => Recharge.fromMap(r)).toList();
  }

  Future<List<Recharge>> getRechargesByCustomer(String phone) async {
    final db = await database;
    final rows = await db.query('recharges',
        where: 'customer_phone = ?', whereArgs: [phone], orderBy: 'date_taken DESC');
    return rows.map((r) => Recharge.fromMap(r)).toList();
  }

  Future<void> insertRecharge(Recharge r) async {
    final db = await database;
    await db.insert('recharges', r.toMap());
  }

  Future<void> updateRecharge(Recharge r) async {
    final db = await database;
    r.updatedAt = DateTime.now().toIso8601String();
    await db.update('recharges', r.toMap(), where: 'id = ?', whereArgs: [r.id]);
  }

  Future<void> deleteRecharge(String id) async {
    final db = await database;
    await db.delete('recharges', where: 'id = ?', whereArgs: [id]);
  }

  Future<Map<String, dynamic>> getFullBackup() async {
    return {
      'generated_at': DateTime.now().toIso8601String(),
      'shop_settings': (await getShopSettings()).toMap(),
      'customers': (await getAllCustomers()).map((c) => c.toMap()).toList(),
      'service_records': (await getAllServiceRecords()).map((r) => r.toMap()).toList(),
    };
  }
}
