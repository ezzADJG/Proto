import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'db.dart';
import 'firebase_sync.dart';
import 'models.dart';

class AppState extends ChangeNotifier {
  final AppDatabase _db = AppDatabase.instance;

  User? currentUser;
  bool offlineMode = false;
  bool syncing = false;

  List<User> users = [];
  List<Product> products = [];
  List<Map<String, dynamic>> suppliers = [];
  List<Requerimiento> requests = [];
  List<Compra> purchases = [];
  List<Asset> assets = [];
  List<Trip> trips = [];
  List<FuelRecord> fuelRecords = [];
  List<AppNotification> notifications = [];
  List<Map<String, dynamic>> lowStock = [];
  List<FinanceDoc> finance = [];
  Map<String, num> financeSummary = {};
  List<CashMovement> cash = [];
  List<Sale> sales = [];
  List<MaintenanceOrder> maintenance = [];
  Attendance? attendanceToday;
  List<Attendance> attendanceHistory = [];
  int pendingAttendance = 0;
  Map<String, dynamic> stats = {};
  String? syncError;

  final Map<String, String> _cloudHashes = {};
  bool _cloudBusy = false;
  bool _cloudQueued = false;

  Future<void> init() async {
    users = await _db.users();
    await refreshAll();
  }

  Future<void> refreshAll() async {
    products = await _db.products();
    suppliers = await _db.suppliers();
    assets = await _db.assets();
    stats = await _db.dashboardStats();
    lowStock = await _db.lowStock();
    if (currentUser != null) {
      requests = await _db.requests(currentUser!);
      purchases = await _db.purchases();
      notifications = await _db.notifications(currentUser!.id);
      attendanceToday = await _db.attendanceToday(currentUser!.id);
      attendanceHistory = await _db.attendanceHistory(currentUser!.id);
      pendingAttendance = await _db.pendingAttendance(currentUser!.id);
      trips = await _db.trips();
      fuelRecords = await _db.fuelRecords();
      finance = await _db.financeDocs();
      financeSummary = await _db.financeStats();
      cash = await _db.cashMovements();
      sales = await _db.sales();
      maintenance = await _db.maintenanceOrders();
    }
    notifyListeners();
    _scheduleCloudSync();
  }

  /// Replica en Firestore solo las tablas que cambiaron desde el último envío.
  void _scheduleCloudSync() {
    if (currentUser == null) return;
    if (!FirebaseSyncService.instance.isSignedIn) return;
    if (_cloudBusy) {
      _cloudQueued = true;
      return;
    }
    unawaited(_runCloudSync());
  }

  Future<void> _runCloudSync() async {
    _cloudBusy = true;
    try {
      do {
        _cloudQueued = false;
        await _pushChangedTables();
      } while (_cloudQueued);
    } finally {
      _cloudBusy = false;
    }
  }

  Future<void> _pushChangedTables() async {
    try {
      final snapshot = await _db.exportSnapshot();
      final changed = <String, List<Map<String, dynamic>>>{};
      snapshot.forEach((collection, rows) {
        final encoded = jsonEncode(rows);
        if (_cloudHashes[collection] == encoded) return;
        _cloudHashes[collection] = encoded;
        changed[collection] = rows;
      });
      if (changed.isEmpty) return;
      await FirebaseSyncService.instance.pushSnapshot(changed);
      syncError = null;
    } catch (error) {
      debugPrint('Datos guardados solo en el equipo: $error');
      syncError = 'No se pudo sincronizar con Firebase: $error';
      notifyListeners();
    }
  }

  /// Descarga los datos compartidos de Firestore y refresca la vista.
  ///
  /// Si la nube está vacía (primer uso), conserva los datos locales y los sube.
  Future<void> syncNow() async {
    if (currentUser != null && FirebaseSyncService.instance.isSignedIn) {
      try {
        final snapshot = await FirebaseSyncService.instance.pullSnapshot();
        if (snapshot.values.any((rows) => rows.isNotEmpty)) {
          await _db.replaceBusinessData(snapshot);
          final local = await _db.exportSnapshot();
          local.forEach((table, rows) {
            final cloudRows = snapshot[table] ?? const [];
            if (cloudRows.isNotEmpty) {
              _cloudHashes[table] = jsonEncode(rows);
            }
          });
          syncError = null;
        }
      } catch (error) {
        syncError = 'Sin conexión: se muestran los datos guardados.';
        debugPrint('No se pudo descargar de Firestore: $error');
      }
    }
    await refreshAll();
  }

  Future<bool> login(String email, String password) async {
    final user = await FirebaseSyncService.instance.signIn(email, password);
    await _db.cacheCloudUser(user);
    currentUser = user;
    await syncNow();
    return true;
  }

  Future<void> sendPasswordReset(String email) =>
      FirebaseSyncService.instance.sendPasswordReset(email);

  Future<void> acceptConsent() async {
    if (currentUser == null) return;
    try {
      await FirebaseSyncService.instance.updateConsent();
    } catch (error) {
      debugPrint('Consentimiento guardado solo en el equipo: $error');
    }
    await _db.setConsent(currentUser!.id);
    currentUser = currentUser!.copyWith(consented: true);
    users = await _db.users();
    notifyListeners();
  }

  Future<void> logout() async {
    await FirebaseSyncService.instance.signOut();
    currentUser = null;
    requests = [];
    purchases = [];
    notifications = [];
    attendanceToday = null;
    attendanceHistory = [];
    pendingAttendance = 0;
    finance = [];
    financeSummary = {};
    cash = [];
    sales = [];
    maintenance = [];
    notifyListeners();
  }

  void setOffline(bool value) {
    offlineMode = value;
    notifyListeners();
  }

  Future<String> markAttendance(String type) async {
    final user = currentUser!;
    final result = await _db.markAttendance(user.id, type, offlineMode);
    attendanceToday = result;
    attendanceHistory = await _db.attendanceHistory(user.id);
    pendingAttendance = await _db.pendingAttendance(user.id);
    stats = await _db.dashboardStats();
    notifyListeners();
    if (!offlineMode) {
      await syncAttendanceNow(showDelay: false);
    }
    return result.checkIn != null && type == 'in'
        ? result.checkIn!
        : (result.checkOut ?? '');
  }

  Future<void> syncAttendanceNow({bool showDelay = true}) async {
    if (currentUser == null) return;
    syncing = true;
    syncError = null;
    notifyListeners();
    if (showDelay) {
      await Future<void>.delayed(const Duration(milliseconds: 700));
    }
    try {
      await FirebaseSyncService.instance.syncPendingAttendance(
        currentUser!.id,
        await _db.pendingAttendanceRecords(currentUser!.id),
        onSynced: _db.markAttendanceSynced,
      );
    } catch (error) {
      syncError = kDebugMode
          ? 'No se pudo sincronizar: $error'
          : 'No se pudo sincronizar. Se conservará en el equipo.';
    }
    pendingAttendance = await _db.pendingAttendance(currentUser!.id);
    attendanceToday = await _db.attendanceToday(currentUser!.id);
    attendanceHistory = await _db.attendanceHistory(currentUser!.id);
    syncing = false;
    notifyListeners();
  }

  Future<String> createRequest({
    required String area,
    required String priority,
    required String reason,
    required List<Map<String, dynamic>> items,
  }) async {
    final number = await _db.createRequest(
      requester: currentUser!,
      area: area,
      priority: priority,
      reason: reason,
      items: items,
    );
    await refreshAll();
    return number;
  }

  Future<void> approveRequest(
    int id, {
    bool reject = false,
    String reason = '',
  }) async {
    await _db.approveRequest(id, currentUser!, reject: reject, reason: reason);
    await refreshAll();
  }

  Future<void> updateRequestStatus(int id, String status) async {
    await _db.updateRequestStatus(id, status);
    await refreshAll();
  }

  Future<Map<String, dynamic>> deliverRequest(
    int id,
    List<Map<String, dynamic>> items,
  ) async {
    final result = await _db.deliverRequest(id, currentUser!, items);
    await refreshAll();
    return result;
  }

  Future<String> createPurchase({
    required int supplierId,
    required String documentType,
    required String documentNumber,
    required String owner,
    required String managedBy,
    required List<Map<String, dynamic>> items,
    String status = 'Solicitud',
  }) async {
    final number = await _db.createPurchase(
      supplierId: supplierId,
      documentType: documentType,
      documentNumber: documentNumber,
      owner: owner,
      managedBy: managedBy,
      items: items,
      status: status,
    );
    await refreshAll();
    return number;
  }

  Future<void> approvePurchase(
    int id, {
    bool reject = false,
    String reason = '',
  }) async {
    await _db.approvePurchase(id, currentUser!, reject: reject, reason: reason);
    await refreshAll();
  }

  Future<void> receivePurchase(int id, List<Map<String, dynamic>> items) async {
    await _db.receivePurchase(id, currentUser!, items);
    await refreshAll();
  }

  Future<void> startTrip({
    required int assetId,
    required String destination,
    required double startKm,
  }) async {
    await _db.startTrip(
      assetId: assetId,
      driverId: currentUser!.id,
      destination: destination,
      startKm: startKm,
    );
    await refreshAll();
  }

  Future<void> endTrip({
    required int tripId,
    required double endKm,
    required String incident,
    required String notes,
  }) async {
    await _db.endTrip(
      tripId: tripId,
      endKm: endKm,
      incident: incident,
      notes: notes,
    );
    await refreshAll();
  }

  Future<Map<String, dynamic>> addFuel({
    required int assetId,
    required double km,
    required double gallons,
    required double amount,
    required String station,
  }) async {
    final result = await _db.addFuel(
      assetId: assetId,
      km: km,
      gallons: gallons,
      amount: amount,
      station: station,
    );
    await refreshAll();
    return result;
  }

  Future<void> settleFinance(int id) async {
    await _db.settleFinanceDoc(id);
    await refreshAll();
  }

  Future<void> dispatchSale(int id) async {
    await _db.dispatchSale(id);
    await refreshAll();
  }

  Future<void> collectSale(int id) async {
    await _db.collectSale(id);
    await refreshAll();
  }

  Future<void> startMaintenance(int id) async {
    await _db.startMaintenance(id);
    await refreshAll();
  }

  Future<void> completeMaintenance(
    int id, {
    double? cost,
    String notes = '',
  }) async {
    await _db.completeMaintenance(id, cost: cost, notes: notes);
    await refreshAll();
  }

  num get monthlySales {
    final now = DateTime.now();
    return sales
        .where((s) {
          final d = DateTime.tryParse(s.date);
          return d != null && d.year == now.year && d.month == now.month;
        })
        .fold<num>(0, (sum, s) => sum + s.amount);
  }

  int get pendingSales => sales.where((s) => s.status == 'Pendiente').length;

  int get scheduledMaintenance =>
      maintenance.where((m) => m.status == 'Programado').length;

  int get activeMaintenance =>
      maintenance.where((m) => m.status == 'En proceso').length;

  double get monthMaintenanceCost {
    final now = DateTime.now();
    return maintenance
        .where((m) {
          if (m.completedAt == null) return false;
          final d = DateTime.tryParse(m.completedAt!);
          return d != null && d.year == now.year && d.month == now.month;
        })
        .fold<double>(0, (sum, m) => sum + m.cost);
  }

  Future<void> markNotificationRead(int id) async {
    await _db.markNotificationRead(id);
    if (currentUser != null) {
      notifications = await _db.notifications(currentUser!.id);
    }
    notifyListeners();
  }

  Future<void> markAllNotificationsRead() async {
    if (currentUser == null) return;
    await _db.markAllNotificationsRead(currentUser!.id);
    notifications = await _db.notifications(currentUser!.id);
    notifyListeners();
  }

  Future<void> resetDemo() async {
    try {
      await FirebaseSyncService.instance.resetConsent();
    } catch (error) {
      debugPrint('No se pudo reiniciar el consentimiento en Firestore: $error');
    }
    try {
      await FirebaseSyncService.instance.clearBusinessData();
    } catch (error) {
      debugPrint('No se pudo limpiar la réplica en Firestore: $error');
    }
    _cloudHashes.clear();
    await FirebaseSyncService.instance.signOut();
    await _db.resetDemo();
    currentUser = null;
    users = await _db.users();
    await refreshAll();
    notifyListeners();
  }

  int get unreadNotifications => notifications.where((n) => !n.read).length;

  int get pendingRequestsForMe {
    if (currentUser == null) return 0;
    if (currentUser!.isManager)
      return requests.where((r) => r.status == 'Solicitado').length;
    if (currentUser!.isWarehouse) {
      return requests
          .where(
            (r) =>
                r.status == 'Autorizado' ||
                r.status == 'En preparación' ||
                r.status == 'Listo',
          )
          .length;
    }
    return 0;
  }

  int get pendingPurchasesForMe {
    if (currentUser == null) return 0;
    if (currentUser!.isManager)
      return purchases.where((p) => p.status == 'Solicitud').length;
    if (currentUser!.isWarehouse)
      return purchases.where((p) => p.status == 'Aprobado').length;
    return 0;
  }

  int get pendingTotal => pendingRequestsForMe + pendingPurchasesForMe;

  List<String> get modules {
    if (currentUser == null) return [];
    switch (currentUser!.role) {
      case 'Gerente':
        return [
          'Dashboard',
          'Aprobaciones',
          'Compras',
          'Requerimiento',
          'Almacén',
          'Control de Activo',
          'Personal',
          'Finanzas',
          'Ventas',
          'Mantenimiento',
        ];
      case 'Administración':
        return ['Compras', 'Requerimiento', 'Personal', 'Finanzas'];
      case 'Almacenero':
        return ['Almacén', 'Requerimiento', 'Personal'];
      case 'Operario':
        return ['Requerimiento', 'Personal'];
      case 'Conductor':
        return ['Control de Activo', 'Requerimiento', 'Personal'];
      case 'Mecánico':
        return [
          'Mantenimiento',
          'Control de Activo',
          'Requerimiento',
          'Personal',
        ];
      default:
        return ['Requerimiento', 'Personal'];
    }
  }

  Future<List<RequestItem>> loadRequestItems(int id) => _db.requestItems(id);

  Future<List<PurchaseItem>> loadPurchaseItems(int id) => _db.purchaseItems(id);

  Future<List<Movement>> loadMovements(int productId) =>
      _db.movements(productId);

  Requerimiento? requestById(int id) {
    for (final r in requests) {
      if (r.id == id) return r;
    }
    return null;
  }

  Compra? purchaseById(int id) {
    for (final p in purchases) {
      if (p.id == id) return p;
    }
    return null;
  }

  Asset? assetById(int id) {
    for (final a in assets) {
      if (a.id == id) return a;
    }
    return null;
  }

  Product? productById(int id) {
    for (final p in products) {
      if (p.id == id) return p;
    }
    return null;
  }

  Trip? activeTripForAsset(int assetId) {
    for (final t in trips) {
      if (t.assetId == assetId && t.status == 'En ruta') return t;
    }
    return null;
  }
}
