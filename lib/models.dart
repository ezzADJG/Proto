class User {
  final int id;
  final String username;
  final String name;
  final String role;
  final String area;
  final bool consented;

  const User({
    required this.id,
    required this.username,
    required this.name,
    required this.role,
    required this.area,
    required this.consented,
  });

  factory User.fromMap(Map<String, dynamic> m) => User(
    id: m['id'] as int,
    username: m['username'] as String,
    name: m['name'] as String,
    role: m['role'] as String,
    area: (m['area'] ?? '') as String,
    consented: m['consented'] == true || (m['consented'] as int? ?? 0) == 1,
  );

  bool get isManager => role == 'Gerente';
  bool get isWarehouse => role == 'Almacenero';
  bool get isOperator => role == 'Operario';
  bool get isDriver => role == 'Conductor';
  bool get isAdmin => role == 'Administración';
  bool get isMechanic => role == 'Mecánico';

  User copyWith({bool? consented}) => User(
    id: id,
    username: username,
    name: name,
    role: role,
    area: area,
    consented: consented ?? this.consented,
  );
}

class Product {
  final int id;
  final String code;
  final String name;
  final String category;
  final String unit;
  final double stock;
  final double minStock;
  final double maxStock;
  final String location;
  final double price;

  const Product({
    required this.id,
    required this.code,
    required this.name,
    required this.category,
    required this.unit,
    required this.stock,
    required this.minStock,
    required this.maxStock,
    required this.location,
    required this.price,
  });

  factory Product.fromMap(Map<String, dynamic> m) => Product(
    id: m['id'] as int,
    code: (m['code'] ?? '') as String,
    name: m['name'] as String,
    category: m['category'] as String,
    unit: (m['unit'] ?? '') as String,
    stock: (m['stock'] as num).toDouble(),
    minStock: (m['minStock'] as num).toDouble(),
    maxStock: (m['maxStock'] as num).toDouble(),
    location: (m['location'] ?? '') as String,
    price: (m['price'] as num).toDouble(),
  );

  bool get lowStock => stock <= minStock;
  bool get mediumStock => stock > minStock && stock <= minStock * 1.5;
}

class RequestItem {
  final int id;
  final int requestId;
  final int productId;
  final String productName;
  final String unit;
  final double requestedQty;
  final double approvedQty;
  final double deliveredQty;

  const RequestItem({
    required this.id,
    required this.requestId,
    required this.productId,
    required this.productName,
    required this.unit,
    required this.requestedQty,
    required this.approvedQty,
    required this.deliveredQty,
  });

  factory RequestItem.fromMap(Map<String, dynamic> m) => RequestItem(
    id: m['id'] as int,
    requestId: m['requestId'] as int,
    productId: m['productId'] as int,
    productName: (m['productName'] ?? '') as String,
    unit: (m['unit'] ?? '') as String,
    requestedQty: (m['requestedQty'] as num).toDouble(),
    approvedQty: (m['approvedQty'] as num).toDouble(),
    deliveredQty: (m['deliveredQty'] as num).toDouble(),
  );
}

class Requerimiento {
  final int id;
  final String number;
  final int requesterId;
  final String requesterName;
  final String area;
  final String priority;
  final String status;
  final String reason;
  final String rejectionReason;
  final String createdAt;
  final int? approvedBy;
  final String? approvedAt;
  final String? deliveredAt;
  final int itemCount;

  const Requerimiento({
    required this.id,
    required this.number,
    required this.requesterId,
    required this.requesterName,
    required this.area,
    required this.priority,
    required this.status,
    required this.reason,
    required this.rejectionReason,
    required this.createdAt,
    this.approvedBy,
    this.approvedAt,
    this.deliveredAt,
    this.itemCount = 0,
  });

  factory Requerimiento.fromMap(Map<String, dynamic> m) => Requerimiento(
    id: m['id'] as int,
    number: m['number'] as String,
    requesterId: m['requesterId'] as int,
    requesterName: (m['requesterName'] ?? '') as String,
    area: (m['area'] ?? '') as String,
    priority: (m['priority'] ?? 'Normal') as String,
    status: m['status'] as String,
    reason: (m['reason'] ?? '') as String,
    rejectionReason: (m['rejectionReason'] ?? '') as String,
    createdAt: m['createdAt'] as String,
    approvedBy: m['approvedBy'] as int?,
    approvedAt: m['approvedAt'] as String?,
    deliveredAt: m['deliveredAt'] as String?,
    itemCount: (m['itemCount'] as int? ?? 0),
  );

  bool get urgent => priority == 'Urgente';
}

class PurchaseItem {
  final int id;
  final int purchaseId;
  final int productId;
  final String productName;
  final String unit;
  final double quantity;
  final double price;
  final double receivedQty;

  const PurchaseItem({
    required this.id,
    required this.purchaseId,
    required this.productId,
    required this.productName,
    required this.unit,
    required this.quantity,
    required this.price,
    required this.receivedQty,
  });

  factory PurchaseItem.fromMap(Map<String, dynamic> m) => PurchaseItem(
    id: m['id'] as int,
    purchaseId: m['purchaseId'] as int,
    productId: m['productId'] as int,
    productName: (m['productName'] ?? '') as String,
    unit: (m['unit'] ?? '') as String,
    quantity: (m['quantity'] as num).toDouble(),
    price: (m['price'] as num).toDouble(),
    receivedQty: (m['receivedQty'] as num? ?? 0).toDouble(),
  );

  double get total => quantity * price;
}

class Compra {
  final int id;
  final String number;
  final int supplierId;
  final String supplierName;
  final String documentType;
  final String documentNumber;
  final String currency;
  final String owner;
  final String managedBy;
  final String status;
  final double subtotal;
  final double igv;
  final double total;
  final String createdAt;
  final String? approvedAt;
  final String? receivedAt;
  final String rejectionReason;
  final int itemCount;

  const Compra({
    required this.id,
    required this.number,
    required this.supplierId,
    required this.supplierName,
    required this.documentType,
    required this.documentNumber,
    required this.currency,
    required this.owner,
    required this.managedBy,
    required this.status,
    required this.subtotal,
    required this.igv,
    required this.total,
    required this.createdAt,
    this.approvedAt,
    this.receivedAt,
    this.rejectionReason = '',
    this.itemCount = 0,
  });

  factory Compra.fromMap(Map<String, dynamic> m) => Compra(
    id: m['id'] as int,
    number: m['number'] as String,
    supplierId: m['supplierId'] as int,
    supplierName: (m['supplierName'] ?? '') as String,
    documentType: (m['documentType'] ?? '') as String,
    documentNumber: (m['documentNumber'] ?? '') as String,
    currency: (m['currency'] ?? 'Soles') as String,
    owner: (m['owner'] ?? '') as String,
    managedBy: (m['managedBy'] ?? '') as String,
    status: m['status'] as String,
    subtotal: (m['subtotal'] as num).toDouble(),
    igv: (m['igv'] as num).toDouble(),
    total: (m['total'] as num).toDouble(),
    createdAt: m['createdAt'] as String,
    approvedAt: m['approvedAt'] as String?,
    receivedAt: m['receivedAt'] as String?,
    rejectionReason: (m['rejectionReason'] ?? '') as String,
    itemCount: (m['itemCount'] as int? ?? 0),
  );

  String get documentLabel => documentType.isEmpty
      ? 'Sin comprobante'
      : '$documentType ${documentNumber.isEmpty ? '' : documentNumber}';
}

class Asset {
  final int id;
  final String type;
  final String plate;
  final String brand;
  final String model;
  final int year;
  final double km;
  final double avgEfficiency;
  final String status;
  final String soatExpiry;
  final String reviewExpiry;

  const Asset({
    required this.id,
    required this.type,
    required this.plate,
    required this.brand,
    required this.model,
    required this.year,
    required this.km,
    required this.avgEfficiency,
    required this.status,
    required this.soatExpiry,
    required this.reviewExpiry,
  });

  factory Asset.fromMap(Map<String, dynamic> m) => Asset(
    id: m['id'] as int,
    type: m['type'] as String,
    plate: m['plate'] as String,
    brand: (m['brand'] ?? '') as String,
    model: (m['model'] ?? '') as String,
    year: (m['year'] as int? ?? 0),
    km: (m['km'] as num).toDouble(),
    avgEfficiency: (m['avgEfficiency'] as num).toDouble(),
    status: m['status'] as String,
    soatExpiry: (m['soatExpiry'] ?? '') as String,
    reviewExpiry: (m['reviewExpiry'] ?? '') as String,
  );

  String get displayName =>
      '$brand $model'.trim().isEmpty ? plate : '$brand $model';
  bool get isVehicle => type == 'Vehículo';
}

class Trip {
  final int id;
  final int assetId;
  final String assetName;
  final int driverId;
  final String driverName;
  final String destination;
  final double startKm;
  final double? endKm;
  final String startAt;
  final String? endAt;
  final String status;
  final String incident;
  final String notes;

  const Trip({
    required this.id,
    required this.assetId,
    required this.assetName,
    required this.driverId,
    required this.driverName,
    required this.destination,
    required this.startKm,
    this.endKm,
    required this.startAt,
    this.endAt,
    required this.status,
    required this.incident,
    required this.notes,
  });

  factory Trip.fromMap(Map<String, dynamic> m) => Trip(
    id: m['id'] as int,
    assetId: m['assetId'] as int,
    assetName: (m['assetName'] ?? '') as String,
    driverId: m['driverId'] as int,
    driverName: (m['driverName'] ?? '') as String,
    destination: (m['destination'] ?? '') as String,
    startKm: (m['startKm'] as num).toDouble(),
    endKm: m['endKm'] == null ? null : (m['endKm'] as num).toDouble(),
    startAt: m['startAt'] as String,
    endAt: m['endAt'] as String?,
    status: m['status'] as String,
    incident: (m['incident'] ?? 'Ninguna') as String,
    notes: (m['notes'] ?? '') as String,
  );

  double get distance => (endKm ?? startKm) - startKm;
}

class FuelRecord {
  final int id;
  final int assetId;
  final String assetName;
  final double km;
  final double gallons;
  final double amount;
  final String station;
  final String createdAt;

  const FuelRecord({
    required this.id,
    required this.assetId,
    required this.assetName,
    required this.km,
    required this.gallons,
    required this.amount,
    required this.station,
    required this.createdAt,
  });

  factory FuelRecord.fromMap(Map<String, dynamic> m) => FuelRecord(
    id: m['id'] as int,
    assetId: m['assetId'] as int,
    assetName: (m['assetName'] ?? '') as String,
    km: (m['km'] as num).toDouble(),
    gallons: (m['gallons'] as num).toDouble(),
    amount: (m['amount'] as num).toDouble(),
    station: (m['station'] ?? '') as String,
    createdAt: m['createdAt'] as String,
  );
}

class Attendance {
  final int id;
  final int userId;
  final String date;
  final String? checkIn;
  final String? checkOut;
  final bool offline;
  final bool synced;

  const Attendance({
    required this.id,
    required this.userId,
    required this.date,
    this.checkIn,
    this.checkOut,
    required this.offline,
    required this.synced,
  });

  factory Attendance.fromMap(Map<String, dynamic> m) => Attendance(
    id: m['id'] as int,
    userId: m['userId'] as int,
    date: m['date'] as String,
    checkIn: m['checkIn'] as String?,
    checkOut: m['checkOut'] as String?,
    offline: (m['offline'] as int? ?? 0) == 1,
    synced: (m['synced'] as int? ?? 1) == 1,
  );
}

class AppNotification {
  final int id;
  final int userId;
  final String title;
  final String body;
  final String type;
  final bool read;
  final String createdAt;

  const AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    required this.read,
    required this.createdAt,
  });

  factory AppNotification.fromMap(Map<String, dynamic> m) => AppNotification(
    id: m['id'] as int,
    userId: m['userId'] as int,
    title: m['title'] as String,
    body: (m['body'] ?? '') as String,
    type: (m['type'] ?? 'info') as String,
    read: (m['read'] as int? ?? 0) == 1,
    createdAt: m['createdAt'] as String,
  );
}

class Movement {
  final int id;
  final int productId;
  final String type;
  final double quantity;
  final double previousStock;
  final double newStock;
  final String document;
  final String reason;
  final String createdAt;

  const Movement({
    required this.id,
    required this.productId,
    required this.type,
    required this.quantity,
    required this.previousStock,
    required this.newStock,
    required this.document,
    required this.reason,
    required this.createdAt,
  });

  factory Movement.fromMap(Map<String, dynamic> m) => Movement(
    id: m['id'] as int,
    productId: m['productId'] as int,
    type: m['type'] as String,
    quantity: (m['quantity'] as num).toDouble(),
    previousStock: (m['previousStock'] as num).toDouble(),
    newStock: (m['newStock'] as num).toDouble(),
    document: (m['document'] ?? '') as String,
    reason: (m['reason'] ?? '') as String,
    createdAt: m['createdAt'] as String,
  );
}

class FinanceDoc {
  final int id;
  final String kind; // pagar | cobrar
  final String number;
  final String counterparty;
  final String concept;
  final double amount;
  final String dueDate;
  final String status; // Pendiente | Pagado | Cobrado | Vencido
  final String? settledAt;
  final String method;

  const FinanceDoc({
    required this.id,
    required this.kind,
    required this.number,
    required this.counterparty,
    required this.concept,
    required this.amount,
    required this.dueDate,
    required this.status,
    this.settledAt,
    this.method = '',
  });

  factory FinanceDoc.fromMap(Map<String, dynamic> m) => FinanceDoc(
    id: m['id'] as int,
    kind: m['kind'] as String,
    number: m['number'] as String,
    counterparty: m['counterparty'] as String,
    concept: (m['concept'] ?? '') as String,
    amount: (m['amount'] as num).toDouble(),
    dueDate: m['dueDate'] as String,
    status: m['status'] as String,
    settledAt: m['settledAt'] as String?,
    method: (m['method'] ?? '') as String,
  );

  bool get isPayable => kind == 'pagar';
  bool get isSettled => status == 'Pagado' || status == 'Cobrado';
  bool get isOverdue {
    if (isSettled) return false;
    final due = DateTime.tryParse(dueDate);
    if (due == null) return false;
    final today = DateTime.now();
    final end = DateTime(today.year, today.month, today.day);
    return due.isBefore(end);
  }
}

class CashMovement {
  final int id;
  final String date;
  final String concept;
  final String type; // Ingreso | Egreso
  final double amount;
  final String document;

  const CashMovement({
    required this.id,
    required this.date,
    required this.concept,
    required this.type,
    required this.amount,
    required this.document,
  });

  factory CashMovement.fromMap(Map<String, dynamic> m) => CashMovement(
    id: m['id'] as int,
    date: m['date'] as String,
    concept: m['concept'] as String,
    type: m['type'] as String,
    amount: (m['amount'] as num).toDouble(),
    document: (m['document'] ?? '') as String,
  );

  bool get isIncome => type == 'Ingreso';
}

class Sale {
  final int id;
  final String number;
  final String client;
  final String service;
  final double quantity;
  final String unit;
  final double amount;
  final String date;
  final String status; // Pendiente | Despachado | Cobrado
  final String? dispatchedAt;
  final String? collectedAt;
  final int? financeDocId;

  const Sale({
    required this.id,
    required this.number,
    required this.client,
    required this.service,
    required this.quantity,
    required this.unit,
    required this.amount,
    required this.date,
    required this.status,
    this.dispatchedAt,
    this.collectedAt,
    this.financeDocId,
  });

  factory Sale.fromMap(Map<String, dynamic> m) => Sale(
    id: m['id'] as int,
    number: m['number'] as String,
    client: m['client'] as String,
    service: m['service'] as String,
    quantity: (m['quantity'] as num).toDouble(),
    unit: (m['unit'] ?? '') as String,
    amount: (m['amount'] as num).toDouble(),
    date: m['date'] as String,
    status: m['status'] as String,
    dispatchedAt: m['dispatchedAt'] as String?,
    collectedAt: m['collectedAt'] as String?,
    financeDocId: m['financeDocId'] as int?,
  );

  bool get isCollected => status == 'Cobrado';
}

class MaintenanceOrder {
  final int id;
  final String number;
  final int assetId;
  final String type; // Preventivo | Correctivo
  final String description;
  final String scheduledDate;
  final String status; // Programado | En proceso | Completado
  final int? technicianId;
  final double cost;
  final String? startedAt;
  final String? completedAt;
  final String notes;

  const MaintenanceOrder({
    required this.id,
    required this.number,
    required this.assetId,
    required this.type,
    required this.description,
    required this.scheduledDate,
    required this.status,
    this.technicianId,
    this.cost = 0,
    this.startedAt,
    this.completedAt,
    this.notes = '',
  });

  factory MaintenanceOrder.fromMap(Map<String, dynamic> m) => MaintenanceOrder(
    id: m['id'] as int,
    number: m['number'] as String,
    assetId: m['assetId'] as int,
    type: m['type'] as String,
    description: (m['description'] ?? '') as String,
    scheduledDate: m['scheduledDate'] as String,
    status: m['status'] as String,
    technicianId: m['technicianId'] as int?,
    cost: (m['cost'] as num? ?? 0).toDouble(),
    startedAt: m['startedAt'] as String?,
    completedAt: m['completedAt'] as String?,
    notes: (m['notes'] ?? '') as String,
  );

  bool get isDone => status == 'Completado';
}
