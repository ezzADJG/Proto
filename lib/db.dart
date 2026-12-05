import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'models.dart';
import 'sync_scope.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dir = await getDatabasesPath();
    _db = await openDatabase(
      p.join(dir, 'gaaldadi.db'),
      version: 3,
      onCreate: (db, version) async {
        await _createSchema(db);
        await _seed(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.update('users', {'password': '', 'pin': ''});
        }
        if (oldVersion < 3) {
          await _createOperationsSchema(db);
          await _seedOperations(db, DateTime.now());
        }
      },
    );
    return _db!;
  }

  Future<void> _createSchema(Database db) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        pin TEXT NOT NULL,
        name TEXT NOT NULL,
        role TEXT NOT NULL,
        area TEXT NOT NULL,
        consented INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE attendance (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER NOT NULL,
        date TEXT NOT NULL,
        checkIn TEXT,
        checkOut TEXT,
        offline INTEGER NOT NULL DEFAULT 0,
        synced INTEGER NOT NULL DEFAULT 1,
        UNIQUE(userId, date)
      )
    ''');
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        code TEXT NOT NULL,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        unit TEXT NOT NULL,
        stock REAL NOT NULL,
        minStock REAL NOT NULL,
        maxStock REAL NOT NULL,
        location TEXT NOT NULL,
        price REAL NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE movements (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        productId INTEGER NOT NULL,
        type TEXT NOT NULL,
        quantity REAL NOT NULL,
        previousStock REAL NOT NULL,
        newStock REAL NOT NULL,
        document TEXT NOT NULL,
        reason TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE requests (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        number TEXT UNIQUE NOT NULL,
        requesterId INTEGER NOT NULL,
        area TEXT NOT NULL,
        priority TEXT NOT NULL,
        status TEXT NOT NULL,
        reason TEXT NOT NULL,
        rejectionReason TEXT NOT NULL DEFAULT '',
        createdAt TEXT NOT NULL,
        approvedBy INTEGER,
        approvedAt TEXT,
        deliveredAt TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE request_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        requestId INTEGER NOT NULL,
        productId INTEGER NOT NULL,
        requestedQty REAL NOT NULL,
        approvedQty REAL NOT NULL DEFAULT 0,
        deliveredQty REAL NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE suppliers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        ruc TEXT NOT NULL,
        contact TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE purchases (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        number TEXT UNIQUE NOT NULL,
        supplierId INTEGER NOT NULL,
        documentType TEXT NOT NULL,
        documentNumber TEXT NOT NULL,
        currency TEXT NOT NULL,
        owner TEXT NOT NULL,
        managedBy TEXT NOT NULL,
        status TEXT NOT NULL,
        subtotal REAL NOT NULL,
        igv REAL NOT NULL,
        total REAL NOT NULL,
        createdAt TEXT NOT NULL,
        approvedBy INTEGER,
        approvedAt TEXT,
        receivedAt TEXT,
        rejectionReason TEXT NOT NULL DEFAULT ''
      )
    ''');
    await db.execute('''
      CREATE TABLE purchase_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        purchaseId INTEGER NOT NULL,
        productId INTEGER NOT NULL,
        quantity REAL NOT NULL,
        price REAL NOT NULL,
        receivedQty REAL NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE assets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL,
        plate TEXT NOT NULL,
        brand TEXT NOT NULL,
        model TEXT NOT NULL,
        year INTEGER NOT NULL,
        km REAL NOT NULL,
        avgEfficiency REAL NOT NULL,
        status TEXT NOT NULL,
        soatExpiry TEXT NOT NULL,
        reviewExpiry TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE trips (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        assetId INTEGER NOT NULL,
        driverId INTEGER NOT NULL,
        destination TEXT NOT NULL,
        startKm REAL NOT NULL,
        endKm REAL,
        startAt TEXT NOT NULL,
        endAt TEXT,
        status TEXT NOT NULL,
        incident TEXT NOT NULL DEFAULT 'Ninguna',
        notes TEXT NOT NULL DEFAULT ''
      )
    ''');
    await db.execute('''
      CREATE TABLE fuel (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        assetId INTEGER NOT NULL,
        km REAL NOT NULL,
        gallons REAL NOT NULL,
        amount REAL NOT NULL,
        station TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE notifications (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER NOT NULL,
        title TEXT NOT NULL,
        body TEXT NOT NULL,
        type TEXT NOT NULL,
        read INTEGER NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE counters (
        name TEXT PRIMARY KEY,
        value INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE counts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        productId INTEGER NOT NULL,
        systemStock REAL NOT NULL,
        countedStock REAL NOT NULL,
        createdAt TEXT NOT NULL,
        reason TEXT NOT NULL DEFAULT ''
      )
    ''');
    await _createOperationsSchema(db);
  }

  Future<void> _createOperationsSchema(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE finance_docs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        kind TEXT NOT NULL,
        number TEXT NOT NULL,
        counterparty TEXT NOT NULL,
        concept TEXT NOT NULL,
        amount REAL NOT NULL,
        dueDate TEXT NOT NULL,
        status TEXT NOT NULL,
        settledAt TEXT,
        method TEXT NOT NULL DEFAULT ''
      )
    ''');
    await db.execute('''
      CREATE TABLE cash_movements (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        concept TEXT NOT NULL,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        document TEXT NOT NULL DEFAULT ''
      )
    ''');
    await db.execute('''
      CREATE TABLE sales (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        number TEXT NOT NULL,
        client TEXT NOT NULL,
        service TEXT NOT NULL,
        quantity REAL NOT NULL,
        unit TEXT NOT NULL,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        status TEXT NOT NULL,
        dispatchedAt TEXT,
        collectedAt TEXT,
        financeDocId INTEGER
      )
    ''');
    await db.execute('''
      CREATE TABLE maintenance (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        number TEXT NOT NULL,
        assetId INTEGER NOT NULL,
        type TEXT NOT NULL,
        description TEXT NOT NULL,
        scheduledDate TEXT NOT NULL,
        status TEXT NOT NULL,
        technicianId INTEGER,
        cost REAL NOT NULL DEFAULT 0,
        startedAt TEXT,
        completedAt TEXT,
        notes TEXT NOT NULL DEFAULT ''
      )
    ''');
  }

  Future<void> _seed(Database db) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    String iso(DateTime d) => d.toIso8601String();
    String day(DateTime d) => d.toIso8601String().substring(0, 10);

    final users = <Map<String, Object?>>[
      {
        'username': 'gerente',
        'password': '',
        'pin': '',
        'name': 'Ariel Alexander Mendoza Legua',
        'role': 'Gerente',
        'area': 'Gerencia',
        'consented': 1,
      },
      {
        'username': 'admin',
        'password': '',
        'pin': '',
        'name': 'María Fernanda Quispe Rojas',
        'role': 'Administración',
        'area': 'Administración',
        'consented': 1,
      },
      {
        'username': 'almacen',
        'password': '',
        'pin': '',
        'name': 'Carlos Alberto Huamán Paredes',
        'role': 'Almacenero',
        'area': 'Almacén',
        'consented': 1,
      },
      {
        'username': 'operario1',
        'password': '',
        'pin': '',
        'name': 'José Luis Mamani Flores',
        'role': 'Operario',
        'area': 'Planta',
        'consented': 0,
      },
      {
        'username': 'operario2',
        'password': '',
        'pin': '',
        'name': 'Rosa Elena Ccahuana Torres',
        'role': 'Operario',
        'area': 'Planta',
        'consented': 1,
      },
      {
        'username': 'operario3',
        'password': '',
        'pin': '',
        'name': 'Pedro Pablo Choquehuanca Díaz',
        'role': 'Operario',
        'area': 'Planta',
        'consented': 1,
      },
      {
        'username': 'conductor1',
        'password': '',
        'pin': '',
        'name': 'Juan Diego Ramos Salazar',
        'role': 'Conductor',
        'area': 'Transporte',
        'consented': 1,
      },
      {
        'username': 'conductor2',
        'password': '',
        'pin': '',
        'name': 'Luis Miguel Cárdenas Vega',
        'role': 'Conductor',
        'area': 'Transporte',
        'consented': 1,
      },
      {
        'username': 'mecanico',
        'password': '',
        'pin': '',
        'name': 'Jorge Antonio Ticona Apaza',
        'role': 'Mecánico',
        'area': 'Mantenimiento',
        'consented': 1,
      },
    ];
    for (final u in users) {
      await db.insert('users', u);
    }

    final products = <List<Object?>>[
      [
        'EPP-001',
        'Guantes de nitrilo talla M',
        'EPP',
        'par',
        20,
        10,
        100,
        'A-01',
        3.50,
      ],
      [
        'EPP-002',
        'Casco de seguridad blanco',
        'EPP',
        'unidad',
        15,
        5,
        40,
        'A-02',
        25.00,
      ],
      [
        'EPP-003',
        'Lentes de seguridad transparentes',
        'EPP',
        'unidad',
        8,
        10,
        50,
        'A-03',
        12.00,
      ],
      [
        'EPP-004',
        'Botas de seguridad punta de acero',
        'EPP',
        'par',
        12,
        6,
        30,
        'A-04',
        85.00,
      ],
      ['EPP-005', 'Mascarilla N95', 'EPP', 'unidad', 40, 20, 200, 'A-05', 4.50],
      [
        'EPP-006',
        'Chaleco reflectivo',
        'EPP',
        'unidad',
        10,
        5,
        30,
        'A-06',
        18.00,
      ],
      [
        'INS-001',
        'Aceite hidráulico 20L',
        'Insumos',
        'balde',
        6,
        3,
        15,
        'B-01',
        180.00,
      ],
      [
        'INS-002',
        'Grasa industrial 1kg',
        'Insumos',
        'kg',
        12,
        5,
        30,
        'B-02',
        22.00,
      ],
      [
        'INS-003',
        'Trapo industrial',
        'Insumos',
        'kg',
        25,
        10,
        50,
        'B-03',
        6.00,
      ],
      [
        'INS-004',
        'Cinta aislante',
        'Insumos',
        'rollo',
        30,
        10,
        60,
        'B-04',
        4.00,
      ],
      [
        'INS-005',
        'Agua destilada 5L',
        'Insumos',
        'bidón',
        10,
        5,
        20,
        'B-05',
        12.00,
      ],
      [
        'INS-006',
        'Detergente industrial',
        'Insumos',
        'kg',
        18,
        8,
        40,
        'B-06',
        9.00,
      ],
      [
        'REP-001',
        'Filtro de aceite',
        'Repuestos',
        'unidad',
        14,
        5,
        30,
        'C-01',
        35.00,
      ],
      [
        'REP-002',
        'Filtro de aire',
        'Repuestos',
        'unidad',
        9,
        5,
        25,
        'C-02',
        45.00,
      ],
      ['REP-003', 'Bujía', 'Repuestos', 'unidad', 20, 8, 40, 'C-03', 18.00],
      [
        'REP-004',
        'Faja de distribución',
        'Repuestos',
        'unidad',
        4,
        2,
        10,
        'C-04',
        120.00,
      ],
      [
        'REP-005',
        'Pastillas de freno',
        'Repuestos',
        'juego',
        7,
        4,
        20,
        'C-05',
        95.00,
      ],
      [
        'REP-006',
        'Batería 12V',
        'Repuestos',
        'unidad',
        3,
        2,
        8,
        'C-06',
        320.00,
      ],
      [
        'COM-001',
        'Diésel',
        'Combustibles',
        'galón',
        150,
        50,
        500,
        'D-01',
        16.50,
      ],
      [
        'COM-002',
        'Gasolina 90',
        'Combustibles',
        'galón',
        80,
        30,
        300,
        'D-02',
        18.00,
      ],
      [
        'COM-003',
        'Aceite 2T',
        'Combustibles',
        'litro',
        12,
        5,
        30,
        'D-03',
        28.00,
      ],
      [
        'UTI-001',
        'Lapicero azul',
        'Útiles',
        'unidad',
        50,
        20,
        100,
        'E-01',
        1.50,
      ],
      [
        'UTI-002',
        'Papel bond A4',
        'Útiles',
        'paquete',
        20,
        10,
        50,
        'E-02',
        12.00,
      ],
      [
        'UTI-003',
        'Cuaderno cuadriculado',
        'Útiles',
        'unidad',
        15,
        5,
        30,
        'E-03',
        6.00,
      ],
      [
        'UTI-004',
        'Folder manila',
        'Útiles',
        'unidad',
        40,
        15,
        80,
        'E-04',
        1.00,
      ],
      [
        'UTI-005',
        'Cinta correctora',
        'Útiles',
        'unidad',
        10,
        5,
        20,
        'E-05',
        4.00,
      ],
      [
        'UTI-006',
        'Marcador permanente',
        'Útiles',
        'unidad',
        18,
        8,
        40,
        'E-06',
        3.50,
      ],
      ['UTI-007', 'Engrapadora', 'Útiles', 'unidad', 5, 2, 10, 'E-07', 18.00],
      ['UTI-008', 'Clips', 'Útiles', 'caja', 25, 10, 50, 'E-08', 2.50],
      ['UTI-009', 'Calculadora', 'Útiles', 'unidad', 6, 2, 12, 'E-09', 35.00],
    ];
    for (final row in products) {
      await db.insert('products', {
        'code': row[0],
        'name': row[1],
        'category': row[2],
        'unit': row[3],
        'stock': row[4],
        'minStock': row[5],
        'maxStock': row[6],
        'location': row[7],
        'price': row[8],
      });
    }

    final suppliers = <List<Object?>>[
      ['Ferretería Industrial San Martín S.A.C.', '20512345678', '987 654 321'],
      ['Lubricantes del Perú E.I.R.L.', '20487654321', '987 123 456'],
      ['Seguridad Laboral Andina S.A.', '20601234567', '986 543 210'],
      ['Repuestos y Servicios Cusco S.R.L.', '20556789012', '985 432 109'],
      ['Distribuidora Comercial Arequipa S.A.C.', '20445678901', '984 321 098'],
    ];
    for (final s in suppliers) {
      await db.insert('suppliers', {
        'name': s[0],
        'ruc': s[1],
        'contact': s[2],
      });
    }

    final assets = <List<Object?>>[
      [
        'Vehículo',
        'ABC-123',
        'Volvo',
        'FH 460',
        2020,
        125610,
        30.0,
        'Disponible',
        '2027-03-15',
        '2027-01-20',
      ],
      [
        'Vehículo',
        'DEF-456',
        'Mercedes-Benz',
        'Actros 2651',
        2019,
        210880,
        28.0,
        'Disponible',
        '2027-05-10',
        '2027-02-18',
      ],
      [
        'Vehículo',
        'GHI-789',
        'Toyota',
        'Hilux',
        2022,
        65400,
        35.0,
        'Disponible',
        '2027-08-22',
        '2027-04-12',
      ],
      [
        'Equipo',
        'EXC-01',
        'Komatsu',
        'PC200',
        2018,
        8900,
        0,
        'Disponible',
        '2027-01-30',
        '2026-12-15',
      ],
      [
        'Equipo',
        'GEN-01',
        'Cummins',
        '150 kVA',
        2021,
        1200,
        0,
        'En mantenimiento',
        '2027-06-11',
        '2027-03-09',
      ],
      [
        'Equipo',
        'BOM-01',
        'Grundfos',
        'Bomba de agua',
        2020,
        0,
        0,
        'Disponible',
        '2027-09-01',
        '2027-05-20',
      ],
    ];
    for (final a in assets) {
      await db.insert('assets', {
        'type': a[0],
        'plate': a[1],
        'brand': a[2],
        'model': a[3],
        'year': a[4],
        'km': a[5],
        'avgEfficiency': a[6],
        'status': a[7],
        'soatExpiry': a[8],
        'reviewExpiry': a[9],
      });
    }

    await db.insert('counters', {'name': 'requests', 'value': 4});
    await db.insert('counters', {'name': 'purchases', 'value': 3});
    await db.insert('counters', {'name': 'trips', 'value': 2});

    // Asistencia de los días hábiles del mes (≈90% de asistencia).
    for (
      var d = DateTime(today.year, today.month, 1);
      d.isBefore(today);
      d = d.add(const Duration(days: 1))
    ) {
      if (d.weekday == DateTime.saturday || d.weekday == DateTime.sunday)
        continue;
      for (var userId = 2; userId <= 9; userId++) {
        if ((d.day + userId) % 11 == 0) continue; // ausencia simulada
        await db.insert('attendance', {
          'userId': userId,
          'date': day(d),
          'checkIn': iso(
            DateTime(d.year, d.month, d.day, 7, 50 + (userId % 9)),
          ),
          'checkOut': iso(
            DateTime(d.year, d.month, d.day, 17, 30 + (userId % 12)),
          ),
          'offline': 0,
          'synced': 1,
        });
      }
    }
    await db.insert('attendance', {
      'userId': 1,
      'date': day(today),
      'checkIn': iso(DateTime(today.year, today.month, today.day, 8, 2)),
      'checkOut': null,
      'offline': 0,
      'synced': 1,
    });
    await db.insert('attendance', {
      'userId': 3,
      'date': day(today),
      'checkIn': iso(DateTime(today.year, today.month, today.day, 7, 45)),
      'checkOut': null,
      'offline': 0,
      'synced': 1,
    });

    // Requerimientos de ejemplo.
    final r1 = await db.insert('requests', {
      'number': 'REQ-0001',
      'requesterId': 4,
      'area': 'Planta',
      'priority': 'Normal',
      'status': 'Entregado',
      'reason': 'Reposición de EPP para turno mañana',
      'createdAt': iso(
        today.subtract(const Duration(days: 2)).add(const Duration(hours: 8)),
      ),
      'approvedBy': 1,
      'approvedAt': iso(
        today.subtract(const Duration(days: 2)).add(const Duration(hours: 9)),
      ),
      'deliveredAt': iso(
        today.subtract(const Duration(days: 2)).add(const Duration(hours: 11)),
      ),
    });
    await db.insert('request_items', {
      'requestId': r1,
      'productId': 1,
      'requestedQty': 4,
      'approvedQty': 4,
      'deliveredQty': 4,
    });
    await db.update('products', {'stock': 16}, where: 'id = ?', whereArgs: [1]);
    await db.insert('movements', {
      'productId': 1,
      'type': 'Salida',
      'quantity': 4,
      'previousStock': 20,
      'newStock': 16,
      'document': 'REQ-0001',
      'reason': 'Entrega de requerimiento',
      'createdAt': iso(
        today.subtract(const Duration(days: 2)).add(const Duration(hours: 11)),
      ),
    });

    final r2 = await db.insert('requests', {
      'number': 'REQ-0002',
      'requesterId': 5,
      'area': 'Planta',
      'priority': 'Urgente',
      'status': 'Solicitado',
      'reason': 'Falla hidráulica en línea de chancado',
      'createdAt': iso(today.add(const Duration(hours: 7, minutes: 40))),
    });
    await db.insert('request_items', {
      'requestId': r2,
      'productId': 7,
      'requestedQty': 2,
      'approvedQty': 0,
      'deliveredQty': 0,
    });

    final r3 = await db.insert('requests', {
      'number': 'REQ-0003',
      'requesterId': 6,
      'area': 'Mantenimiento',
      'priority': 'Normal',
      'status': 'Autorizado',
      'reason': 'Mantenimiento preventivo de camión',
      'createdAt': iso(today.add(const Duration(hours: 8, minutes: 10))),
      'approvedBy': 1,
      'approvedAt': iso(today.add(const Duration(hours: 8, minutes: 30))),
    });
    await db.insert('request_items', {
      'requestId': r3,
      'productId': 13,
      'requestedQty': 2,
      'approvedQty': 2,
      'deliveredQty': 0,
    });

    // Compras de ejemplo.
    final p1 = await db.insert('purchases', {
      'number': 'COM-00001',
      'supplierId': 3,
      'documentType': 'Factura',
      'documentNumber': 'F001-000245',
      'currency': 'Soles',
      'owner': 'GAALDADI S.A.C.',
      'managedBy': 'María Fernanda Quispe Rojas',
      'status': 'Solicitud',
      'subtotal': 62.00,
      'igv': 11.16,
      'total': 73.16,
      'createdAt': iso(today.add(const Duration(hours: 9))),
    });
    await db.insert('purchase_items', {
      'purchaseId': p1,
      'productId': 2,
      'quantity': 2,
      'price': 25.00,
      'receivedQty': 0,
    });
    await db.insert('purchase_items', {
      'purchaseId': p1,
      'productId': 3,
      'quantity': 1,
      'price': 12.00,
      'receivedQty': 0,
    });

    final p2 = await db.insert('purchases', {
      'number': 'COM-00002',
      'supplierId': 2,
      'documentType': 'Factura',
      'documentNumber': 'F001-000876',
      'currency': 'Soles',
      'owner': 'GAALDADI S.A.C.',
      'managedBy': 'María Fernanda Quispe Rojas',
      'status': 'Aprobado',
      'subtotal': 360.00,
      'igv': 64.80,
      'total': 424.80,
      'createdAt': iso(
        today.subtract(const Duration(days: 1)).add(const Duration(hours: 10)),
      ),
      'approvedBy': 1,
      'approvedAt': iso(
        today.subtract(const Duration(days: 1)).add(const Duration(hours: 11)),
      ),
    });
    await db.insert('purchase_items', {
      'purchaseId': p2,
      'productId': 7,
      'quantity': 2,
      'price': 180.00,
      'receivedQty': 0,
    });

    // Viaje y combustible de ejemplo (E6).
    await db.insert('trips', {
      'assetId': 1,
      'driverId': 7,
      'destination': 'Planta Chancado - Mina',
      'startKm': 125430,
      'endKm': 125610,
      'startAt': iso(
        today
            .subtract(const Duration(days: 1))
            .add(const Duration(hours: 7, minutes: 30)),
      ),
      'endAt': iso(
        today
            .subtract(const Duration(days: 1))
            .add(const Duration(hours: 16, minutes: 15)),
      ),
      'status': 'Finalizado',
      'incident': 'Ninguna',
      'notes': 'Viaje de prueba',
    });
    await db.insert('fuel', {
      'assetId': 1,
      'km': 125610,
      'gallons': 6,
      'amount': 99.00,
      'station': 'Grifo San Martín',
      'createdAt': iso(
        today.subtract(const Duration(days: 1)).add(const Duration(hours: 17)),
      ),
    });

    // Conteo físico de ejemplo (exactitud 90%).
    for (int i = 1; i <= 10; i++) {
      final prod = (await db.query(
        'products',
        where: 'id = ?',
        whereArgs: [i],
      )).first;
      final systemStock = (prod['stock'] as num).toDouble();
      final counted = i == 3 ? systemStock - 2 : systemStock;
      await db.insert('counts', {
        'productId': i,
        'systemStock': systemStock,
        'countedStock': counted,
        'createdAt': iso(today.subtract(const Duration(days: 3))),
        'reason': i == 3 ? 'Diferencia detectada en conteo' : '',
      });
    }

    // Notificaciones iniciales.
    final notifications = <Map<String, Object?>>[
      {
        'userId': 1,
        'title': 'Compra pendiente de aprobación',
        'body': 'COM-00001 · Seguridad Laboral Andina · S/ 73.16',
        'type': 'compra',
        'read': 0,
        'createdAt': iso(today.add(const Duration(hours: 9, minutes: 5))),
      },
      {
        'userId': 1,
        'title': 'Requerimiento urgente',
        'body': 'REQ-0002 · Rosa Elena Ccahuana · Aceite hidráulico',
        'type': 'requerimiento',
        'read': 0,
        'createdAt': iso(today.add(const Duration(hours: 7, minutes: 42))),
      },
      {
        'userId': 1,
        'title': 'Desviación de consumo',
        'body':
            'Camión Mercedes Actros · rendimiento 20% por debajo del promedio',
        'type': 'consumo',
        'read': 0,
        'createdAt': iso(
          today
              .subtract(const Duration(days: 1))
              .add(const Duration(hours: 18)),
        ),
      },
      {
        'userId': 1,
        'title': 'Stock bajo',
        'body': 'Lentes de seguridad: 8 unidades (mínimo 10)',
        'type': 'stock',
        'read': 0,
        'createdAt': iso(today.add(const Duration(hours: 8))),
      },
      {
        'userId': 4,
        'title': 'Requerimiento entregado',
        'body': 'REQ-0001 · 4 guantes de nitrilo entregados',
        'type': 'requerimiento',
        'read': 0,
        'createdAt': iso(
          today
              .subtract(const Duration(days: 2))
              .add(const Duration(hours: 11)),
        ),
      },
      {
        'userId': 3,
        'title': 'Nuevo requerimiento autorizado',
        'body': 'REQ-0003 · Filtro de aceite x2',
        'type': 'requerimiento',
        'read': 0,
        'createdAt': iso(today.add(const Duration(hours: 8, minutes: 31))),
      },
      {
        'userId': 3,
        'title': 'Stock bajo',
        'body': 'Lentes de seguridad: 8 unidades (mínimo 10)',
        'type': 'stock',
        'read': 0,
        'createdAt': iso(today.add(const Duration(hours: 8))),
      },
      {
        'userId': 7,
        'title': 'Vehículo disponible',
        'body': 'ABC-123 · Volvo FH 460 listo para salida',
        'type': 'activo',
        'read': 1,
        'createdAt': iso(today.add(const Duration(hours: 6))),
      },
    ];
    for (final n in notifications) {
      await db.insert('notifications', n);
    }

    await _seedOperations(db, today);
  }

  Future<void> _notify(
    int userId,
    String title,
    String body,
    String type,
  ) async {
    final db = await database;
    await db.insert('notifications', {
      'userId': userId,
      'title': title,
      'body': body,
      'type': type,
      'read': 0,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  Future<void> _notifyRole(
    String role,
    String title,
    String body,
    String type,
  ) async {
    final db = await database;
    final users = await db.query('users', where: 'role = ?', whereArgs: [role]);
    for (final u in users) {
      await _notify(u['id'] as int, title, body, type);
    }
  }

  Future<int> _nextCounter(DatabaseExecutor db, String name) async {
    final rows = await db.query(
      'counters',
      where: 'name = ?',
      whereArgs: [name],
    );
    final value = rows.isEmpty ? 1 : (rows.first['value'] as int) + 1;
    if (rows.isEmpty) {
      await db.insert('counters', {'name': name, 'value': value});
    } else {
      await db.update(
        'counters',
        {'value': value},
        where: 'name = ?',
        whereArgs: [name],
      );
    }
    return value;
  }

  Future<void> cacheCloudUser(User user) async {
    final db = await database;
    await db.insert('users', {
      'id': user.id,
      'username': user.username,
      'password': '',
      'pin': '',
      'name': user.name,
      'role': user.role,
      'area': user.area,
      'consented': user.consented ? 1 : 0,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<User>> users() async {
    final db = await database;
    final rows = await db.query('users', orderBy: 'name');
    return rows.map(User.fromMap).toList();
  }

  Future<void> setConsent(int userId) async {
    final db = await database;
    await db.update(
      'users',
      {'consented': 1},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<List<Product>> products() async {
    final db = await database;
    final rows = await db.query('products', orderBy: 'category, name');
    return rows.map(Product.fromMap).toList();
  }

  Future<Product?> product(int id) async {
    final db = await database;
    final rows = await db.query('products', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : Product.fromMap(rows.first);
  }

  Future<List<Movement>> movements(int productId) async {
    final db = await database;
    final rows = await db.query(
      'movements',
      where: 'productId = ?',
      whereArgs: [productId],
      orderBy: 'createdAt DESC',
    );
    return rows.map(Movement.fromMap).toList();
  }

  Future<List<Requerimiento>> requests(User user) async {
    final db = await database;
    final where = (user.isManager || user.isWarehouse || user.isAdmin)
        ? ''
        : 'WHERE r.requesterId = ${user.id}';
    final rows = await db.rawQuery('''
      SELECT r.*, u.name AS requesterName,
        (SELECT COUNT(*) FROM request_items ri WHERE ri.requestId = r.id) AS itemCount
      FROM requests r JOIN users u ON u.id = r.requesterId
      $where
      ORDER BY CASE WHEN r.priority = 'Urgente' THEN 0 ELSE 1 END, r.createdAt DESC
    ''');
    return rows.map(Requerimiento.fromMap).toList();
  }

  Future<List<RequestItem>> requestItems(int requestId) async {
    final db = await database;
    final rows = await db.rawQuery(
      '''
      SELECT ri.*, p.name AS productName, p.unit AS unit
      FROM request_items ri JOIN products p ON p.id = ri.productId
      WHERE ri.requestId = ?
    ''',
      [requestId],
    );
    return rows.map(RequestItem.fromMap).toList();
  }

  Future<String> createRequest({
    required User requester,
    required String area,
    required String priority,
    required String reason,
    required List<Map<String, dynamic>> items,
  }) async {
    final db = await database;
    return db.transaction((txn) async {
      final n = await _nextCounter(txn, 'requests');
      final number = 'REQ-${n.toString().padLeft(4, '0')}';
      final id = await txn.insert('requests', {
        'number': number,
        'requesterId': requester.id,
        'area': area,
        'priority': priority,
        'status': 'Solicitado',
        'reason': reason,
        'createdAt': DateTime.now().toIso8601String(),
      });
      for (final item in items) {
        await txn.insert('request_items', {
          'requestId': id,
          'productId': item['productId'],
          'requestedQty': item['qty'],
          'approvedQty': 0,
          'deliveredQty': 0,
        });
      }
      final managers = await txn.query('users', where: "role = 'Gerente'");
      for (final m in managers) {
        await txn.insert('notifications', {
          'userId': m['id'],
          'title': 'Nuevo requerimiento',
          'body': '$number · ${requester.name} · ${items.length} productos',
          'type': 'requerimiento',
          'read': 0,
          'createdAt': DateTime.now().toIso8601String(),
        });
      }
      return number;
    });
  }

  Future<void> approveRequest(
    int requestId,
    User manager, {
    bool reject = false,
    String reason = '',
  }) async {
    final db = await database;
    final req = (await db.query(
      'requests',
      where: 'id = ?',
      whereArgs: [requestId],
    )).first;
    final number = req['number'] as String;
    if (reject) {
      await db.update(
        'requests',
        {
          'status': 'Rechazado',
          'rejectionReason': reason,
          'approvedBy': manager.id,
          'approvedAt': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [requestId],
      );
      await _notify(
        req['requesterId'] as int,
        'Requerimiento rechazado',
        '$number · Motivo: $reason',
        'requerimiento',
      );
      return;
    }
    await db.update(
      'requests',
      {
        'status': 'Autorizado',
        'approvedBy': manager.id,
        'approvedAt': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [requestId],
    );
    await db.rawUpdate(
      'UPDATE request_items SET approvedQty = requestedQty WHERE requestId = ?',
      [requestId],
    );
    await _notify(
      req['requesterId'] as int,
      'Requerimiento autorizado',
      '$number · Tu pedido fue autorizado',
      'requerimiento',
    );
    await _notifyRole(
      'Almacenero',
      'Nuevo requerimiento por atender',
      '$number · ${req['area']}',
      'requerimiento',
    );
  }

  Future<void> updateRequestStatus(int requestId, String status) async {
    final db = await database;
    await db.update(
      'requests',
      {'status': status},
      where: 'id = ?',
      whereArgs: [requestId],
    );
  }

  Future<Map<String, dynamic>> deliverRequest(
    int requestId,
    User warehouse,
    List<Map<String, dynamic>> delivered,
  ) async {
    final db = await database;
    return db.transaction((txn) async {
      final req = (await txn.query(
        'requests',
        where: 'id = ?',
        whereArgs: [requestId],
      )).first;
      final number = req['number'] as String;
      bool complete = true;
      bool anyPartial = false;
      for (final d in delivered) {
        final itemId = d['itemId'] as int;
        final productId = d['productId'] as int;
        final approved = (d['approvedQty'] as num).toDouble();
        final wanted = (d['qty'] as num).toDouble();
        final prod = (await txn.query(
          'products',
          where: 'id = ?',
          whereArgs: [productId],
        )).first;
        final stock = (prod['stock'] as num).toDouble();
        final qty = wanted > stock ? stock : wanted;
        if (qty < approved) {
          complete = false;
          if (qty > 0) anyPartial = true;
        }
        if (qty > 0) {
          final newStock = stock - qty;
          await txn.update(
            'products',
            {'stock': newStock},
            where: 'id = ?',
            whereArgs: [productId],
          );
          await txn.insert('movements', {
            'productId': productId,
            'type': 'Salida',
            'quantity': qty,
            'previousStock': stock,
            'newStock': newStock,
            'document': number,
            'reason': 'Entrega de requerimiento',
            'createdAt': DateTime.now().toIso8601String(),
          });
          await txn.update(
            'request_items',
            {'deliveredQty': qty},
            where: 'id = ?',
            whereArgs: [itemId],
          );
        }
      }
      final status = complete
          ? 'Entregado'
          : (anyPartial ? 'En preparación' : 'Autorizado');
      await txn.update(
        'requests',
        {
          'status': status,
          if (complete) 'deliveredAt': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [requestId],
      );
      await txn.insert('notifications', {
        'userId': req['requesterId'],
        'title': complete ? 'Requerimiento entregado' : 'Entrega parcial',
        'body': complete
            ? '$number · Revisa el detalle'
            : '$number · Se entregó lo disponible',
        'type': 'requerimiento',
        'read': 0,
        'createdAt': DateTime.now().toIso8601String(),
      });
      return {'status': status, 'complete': complete};
    });
  }

  Future<List<Map<String, dynamic>>> suppliers() async {
    final db = await database;
    return db.query('suppliers', orderBy: 'name');
  }

  Future<List<Compra>> purchases() async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT p.*, s.name AS supplierName,
        (SELECT COUNT(*) FROM purchase_items pi WHERE pi.purchaseId = p.id) AS itemCount
      FROM purchases p JOIN suppliers s ON s.id = p.supplierId
      ORDER BY p.createdAt DESC
    ''');
    return rows.map(Compra.fromMap).toList();
  }

  Future<List<PurchaseItem>> purchaseItems(int purchaseId) async {
    final db = await database;
    final rows = await db.rawQuery(
      '''
      SELECT pi.*, p.name AS productName, p.unit AS unit
      FROM purchase_items pi JOIN products p ON p.id = pi.productId
      WHERE pi.purchaseId = ?
    ''',
      [purchaseId],
    );
    return rows.map(PurchaseItem.fromMap).toList();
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
    final db = await database;
    return db.transaction((txn) async {
      final n = await _nextCounter(txn, 'purchases');
      final number = 'COM-${n.toString().padLeft(5, '0')}';
      double subtotal = 0;
      for (final item in items) {
        subtotal +=
            (item['qty'] as num).toDouble() * (item['price'] as num).toDouble();
      }
      final igv = double.parse((subtotal * 0.18).toStringAsFixed(2));
      final total = double.parse((subtotal + igv).toStringAsFixed(2));
      final id = await txn.insert('purchases', {
        'number': number,
        'supplierId': supplierId,
        'documentType': documentType,
        'documentNumber': documentNumber,
        'currency': 'Soles',
        'owner': owner,
        'managedBy': managedBy,
        'status': status,
        'subtotal': subtotal,
        'igv': igv,
        'total': total,
        'createdAt': DateTime.now().toIso8601String(),
      });
      for (final item in items) {
        await txn.insert('purchase_items', {
          'purchaseId': id,
          'productId': item['productId'],
          'quantity': item['qty'],
          'price': item['price'],
          'receivedQty': 0,
        });
      }
      if (status == 'Solicitud') {
        final managers = await txn.query('users', where: "role = 'Gerente'");
        for (final m in managers) {
          await txn.insert('notifications', {
            'userId': m['id'],
            'title': 'Compra pendiente de aprobación',
            'body': '$number · S/ ${total.toStringAsFixed(2)}',
            'type': 'compra',
            'read': 0,
            'createdAt': DateTime.now().toIso8601String(),
          });
        }
      }
      return number;
    });
  }

  Future<void> approvePurchase(
    int purchaseId,
    User manager, {
    bool reject = false,
    String reason = '',
  }) async {
    final db = await database;
    final p = (await db.query(
      'purchases',
      where: 'id = ?',
      whereArgs: [purchaseId],
    )).first;
    final number = p['number'] as String;
    if (reject) {
      await db.update(
        'purchases',
        {
          'status': 'Rechazado',
          'rejectionReason': reason,
          'approvedBy': manager.id,
          'approvedAt': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [purchaseId],
      );
      await _notifyRole(
        'Administración',
        'Compra rechazada',
        '$number · Motivo: $reason',
        'compra',
      );
      return;
    }
    await db.update(
      'purchases',
      {
        'status': 'Aprobado',
        'approvedBy': manager.id,
        'approvedAt': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [purchaseId],
    );
    await _notifyRole(
      'Administración',
      'Compra aprobada',
      '$number · Lista para recepción',
      'compra',
    );
    await _notifyRole(
      'Almacenero',
      'Compra por recibir',
      '$number · Revisa la guía y cantidades',
      'compra',
    );
  }

  Future<void> receivePurchase(
    int purchaseId,
    User warehouse,
    List<Map<String, dynamic>> received,
  ) async {
    final db = await database;
    await db.transaction((txn) async {
      final p = (await txn.query(
        'purchases',
        where: 'id = ?',
        whereArgs: [purchaseId],
      )).first;
      final number = p['number'] as String;
      for (final r in received) {
        final itemId = r['itemId'] as int;
        final productId = r['productId'] as int;
        final qty = (r['qty'] as num).toDouble();
        if (qty <= 0) continue;
        final prod = (await txn.query(
          'products',
          where: 'id = ?',
          whereArgs: [productId],
        )).first;
        final stock = (prod['stock'] as num).toDouble();
        final newStock = stock + qty;
        await txn.update(
          'products',
          {'stock': newStock},
          where: 'id = ?',
          whereArgs: [productId],
        );
        await txn.insert('movements', {
          'productId': productId,
          'type': 'Entrada',
          'quantity': qty,
          'previousStock': stock,
          'newStock': newStock,
          'document': number,
          'reason': 'Recepción de compra',
          'createdAt': DateTime.now().toIso8601String(),
        });
        await txn.update(
          'purchase_items',
          {'receivedQty': qty},
          where: 'id = ?',
          whereArgs: [itemId],
        );
      }
      await txn.update(
        'purchases',
        {'status': 'Recibido', 'receivedAt': DateTime.now().toIso8601String()},
        where: 'id = ?',
        whereArgs: [purchaseId],
      );
      await txn.insert('notifications', {
        'userId': warehouse.id,
        'title': 'Compra recibida',
        'body': '$number · Stock actualizado',
        'type': 'compra',
        'read': 0,
        'createdAt': DateTime.now().toIso8601String(),
      });
    });
  }

  Future<List<Asset>> assets() async {
    final db = await database;
    final rows = await db.query('assets', orderBy: 'type, plate');
    return rows.map(Asset.fromMap).toList();
  }

  Future<Asset?> asset(int id) async {
    final db = await database;
    final rows = await db.query('assets', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : Asset.fromMap(rows.first);
  }

  Future<List<Trip>> trips({int? assetId}) async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT t.*, a.plate AS assetName, a.brand AS brand, a.model AS model, u.name AS driverName
      FROM trips t JOIN assets a ON a.id = t.assetId JOIN users u ON u.id = t.driverId
      ${assetId == null ? '' : 'WHERE t.assetId = $assetId'}
      ORDER BY t.startAt DESC
    ''');
    return rows.map((m) {
      final map = Map<String, dynamic>.from(m);
      map['assetName'] = '${m['brand']} ${m['model']} · ${m['assetName']}';
      return Trip.fromMap(map);
    }).toList();
  }

  Future<void> startTrip({
    required int assetId,
    required int driverId,
    required String destination,
    required double startKm,
  }) async {
    final db = await database;
    await db.transaction((txn) async {
      final a = (await txn.query(
        'assets',
        where: 'id = ?',
        whereArgs: [assetId],
      )).first;
      if (a['status'] != 'Disponible')
        throw Exception('El activo no está disponible');
      await txn.insert('trips', {
        'assetId': assetId,
        'driverId': driverId,
        'destination': destination,
        'startKm': startKm,
        'startAt': DateTime.now().toIso8601String(),
        'status': 'En ruta',
        'incident': 'Ninguna',
      });
      await txn.update(
        'assets',
        {'status': 'En ruta', 'km': startKm},
        where: 'id = ?',
        whereArgs: [assetId],
      );
    });
  }

  Future<void> endTrip({
    required int tripId,
    required double endKm,
    required String incident,
    required String notes,
  }) async {
    final db = await database;
    await db.transaction((txn) async {
      final t = (await txn.query(
        'trips',
        where: 'id = ?',
        whereArgs: [tripId],
      )).first;
      final startKm = (t['startKm'] as num).toDouble();
      if (endKm < startKm)
        throw Exception('El km final debe ser mayor al inicial');
      await txn.update(
        'trips',
        {
          'endKm': endKm,
          'endAt': DateTime.now().toIso8601String(),
          'status': 'Finalizado',
          'incident': incident,
          'notes': notes,
        },
        where: 'id = ?',
        whereArgs: [tripId],
      );
      final status = incident == 'Ninguna' ? 'Disponible' : 'Fuera de servicio';
      await txn.update(
        'assets',
        {'status': status, 'km': endKm},
        where: 'id = ?',
        whereArgs: [t['assetId']],
      );
      if (incident != 'Ninguna') {
        final managers = await txn.query('users', where: "role = 'Gerente'");
        for (final m in managers) {
          await txn.insert('notifications', {
            'userId': m['id'],
            'title': 'Incidencia reportada',
            'body': '${t['destination']} · $incident',
            'type': 'activo',
            'read': 0,
            'createdAt': DateTime.now().toIso8601String(),
          });
        }
      }
    });
  }

  Future<List<FuelRecord>> fuelRecords({int? assetId}) async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT f.*, a.plate AS assetName FROM fuel f JOIN assets a ON a.id = f.assetId
      ${assetId == null ? '' : 'WHERE f.assetId = $assetId'}
      ORDER BY f.createdAt DESC
    ''');
    return rows.map(FuelRecord.fromMap).toList();
  }

  Future<Map<String, dynamic>> addFuel({
    required int assetId,
    required double km,
    required double gallons,
    required double amount,
    required String station,
  }) async {
    final db = await database;
    return db.transaction((txn) async {
      final last = await txn.query(
        'fuel',
        where: 'assetId = ?',
        whereArgs: [assetId],
        orderBy: 'createdAt DESC',
        limit: 1,
      );
      final asset = (await txn.query(
        'assets',
        where: 'id = ?',
        whereArgs: [assetId],
      )).first;
      double? efficiency;
      double deviation = 0;
      if (last.isNotEmpty && gallons > 0) {
        final lastKm = (last.first['km'] as num).toDouble();
        if (km > lastKm) {
          efficiency = (km - lastKm) / gallons;
          final avg = (asset['avgEfficiency'] as num).toDouble();
          if (avg > 0) deviation = ((efficiency - avg) / avg) * 100;
        }
      }
      await txn.insert('fuel', {
        'assetId': assetId,
        'km': km,
        'gallons': gallons,
        'amount': amount,
        'station': station,
        'createdAt': DateTime.now().toIso8601String(),
      });
      if (efficiency != null && efficiency > 0) {
        await txn.update(
          'assets',
          {'avgEfficiency': efficiency, 'km': km},
          where: 'id = ?',
          whereArgs: [assetId],
        );
        if (deviation < -10) {
          final managers = await txn.query('users', where: "role = 'Gerente'");
          for (final m in managers) {
            await txn.insert('notifications', {
              'userId': m['id'],
              'title': 'Desviación de consumo',
              'body':
                  '${asset['plate']} · ${deviation.toStringAsFixed(0)}% vs. promedio. Se revisará el consumo.',
              'type': 'consumo',
              'read': 0,
              'createdAt': DateTime.now().toIso8601String(),
            });
          }
        }
      }
      return {'efficiency': efficiency ?? 0, 'deviation': deviation};
    });
  }

  Future<List<AppNotification>> notifications(int userId) async {
    final db = await database;
    final rows = await db.query(
      'notifications',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'createdAt DESC',
    );
    return rows.map(AppNotification.fromMap).toList();
  }

  Future<void> markNotificationRead(int id) async {
    final db = await database;
    await db.update(
      'notifications',
      {'read': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> markAllNotificationsRead(int userId) async {
    final db = await database;
    await db.update(
      'notifications',
      {'read': 1},
      where: 'userId = ?',
      whereArgs: [userId],
    );
  }

  Future<Attendance?> attendanceToday(int userId) async {
    final db = await database;
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final rows = await db.query(
      'attendance',
      where: 'userId = ? AND date = ?',
      whereArgs: [userId, today],
    );
    return rows.isEmpty ? null : Attendance.fromMap(rows.first);
  }

  Future<List<Attendance>> attendanceHistory(int userId) async {
    final db = await database;
    final rows = await db.query(
      'attendance',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'date DESC',
      limit: 30,
    );
    return rows.map(Attendance.fromMap).toList();
  }

  Future<int> pendingAttendance(int userId) async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT COUNT(*) AS c FROM attendance WHERE userId = ? AND synced = 0',
      [userId],
    );
    return (rows.first['c'] as int?) ?? 0;
  }

  Future<List<Attendance>> pendingAttendanceRecords(int userId) async {
    final db = await database;
    final rows = await db.query(
      'attendance',
      where: 'userId = ? AND synced = 0',
      whereArgs: [userId],
      orderBy: 'date ASC',
    );
    return rows.map(Attendance.fromMap).toList();
  }

  Future<void> markAttendanceSynced(int attendanceId) async {
    final db = await database;
    await db.update(
      'attendance',
      {'synced': 1, 'offline': 0},
      where: 'id = ?',
      whereArgs: [attendanceId],
    );
  }

  Future<Attendance> markAttendance(
    int userId,
    String type,
    bool offline,
  ) async {
    final db = await database;
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final now = DateTime.now().toIso8601String();
    final rows = await db.query(
      'attendance',
      where: 'userId = ? AND date = ?',
      whereArgs: [userId, today],
    );
    if (rows.isEmpty) {
      final id = await db.insert('attendance', {
        'userId': userId,
        'date': today,
        'checkIn': type == 'in' ? now : null,
        'checkOut': type == 'out' ? now : null,
        'offline': offline ? 1 : 0,
        'synced': 0,
      });
      return Attendance(
        id: id,
        userId: userId,
        date: today,
        checkIn: type == 'in' ? now : null,
        checkOut: type == 'out' ? now : null,
        offline: offline,
        synced: false,
      );
    }
    final row = rows.first;
    if (type == 'in' && row['checkIn'] != null)
      throw Exception('Ya marcaste tu ingreso hoy');
    if (type == 'out' && row['checkOut'] != null)
      throw Exception('Ya marcaste tu salida hoy');
    await db.update(
      'attendance',
      {
        if (type == 'in') 'checkIn': now,
        if (type == 'out') 'checkOut': now,
        'offline': offline ? 1 : 0,
        'synced': 0,
      },
      where: 'id = ?',
      whereArgs: [row['id']],
    );
    final updated = (await db.query(
      'attendance',
      where: 'id = ?',
      whereArgs: [row['id']],
    )).first;
    return Attendance.fromMap(updated);
  }

  Future<void> syncAttendance(int userId) async {
    final db = await database;
    await db.update(
      'attendance',
      {'synced': 1},
      where: 'userId = ? AND synced = 0',
      whereArgs: [userId],
    );
  }

  Future<List<FinanceDoc>> financeDocs() async {
    final db = await database;
    final rows = await db.query('finance_docs', orderBy: 'dueDate ASC');
    return rows.map(FinanceDoc.fromMap).toList();
  }

  Future<List<CashMovement>> cashMovements({int limit = 6}) async {
    final db = await database;
    final rows = await db.query(
      'cash_movements',
      orderBy: 'date DESC, id DESC',
      limit: limit,
    );
    return rows.map(CashMovement.fromMap).toList();
  }

  Future<Map<String, num>> financeStats() async {
    final db = await database;
    final payable = await db.rawQuery(
      "SELECT COALESCE(SUM(amount), 0) AS total FROM finance_docs "
      "WHERE kind = 'pagar' AND status IN ('Pendiente', 'Vencido')",
    );
    final receivable = await db.rawQuery(
      "SELECT COALESCE(SUM(amount), 0) AS total FROM finance_docs "
      "WHERE kind = 'cobrar' AND status IN ('Pendiente', 'Vencido')",
    );
    final overdue = await db.rawQuery(
      "SELECT COUNT(*) AS total FROM finance_docs WHERE status = 'Vencido'",
    );
    final income = await db.rawQuery(
      "SELECT COALESCE(SUM(amount), 0) AS total FROM cash_movements "
      "WHERE type = 'Ingreso'",
    );
    final expense = await db.rawQuery(
      "SELECT COALESCE(SUM(amount), 0) AS total FROM cash_movements "
      "WHERE type = 'Egreso'",
    );
    final cash =
        ((income.first['total'] as num?) ?? 0) -
        ((expense.first['total'] as num?) ?? 0);
    return {
      'payable': (payable.first['total'] as num?) ?? 0,
      'receivable': (receivable.first['total'] as num?) ?? 0,
      'overdue': (overdue.first['total'] as num?) ?? 0,
      'cash': cash,
    };
  }

  Future<FinanceDoc?> settleFinanceDoc(
    int id, {
    String method = 'Transferencia',
  }) async {
    final db = await database;
    final rows = await db.query(
      'finance_docs',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (rows.isEmpty) return null;
    final doc = FinanceDoc.fromMap(rows.first);
    if (doc.isSettled) return doc;
    final now = DateTime.now().toIso8601String();
    final status = doc.isPayable ? 'Pagado' : 'Cobrado';
    await db.update(
      'finance_docs',
      {'status': status, 'settledAt': now, 'method': method},
      where: 'id = ?',
      whereArgs: [id],
    );
    await db.insert('cash_movements', {
      'date': now,
      'concept':
          '${doc.isPayable ? 'Pago' : 'Cobro'} ${doc.number} · ${doc.counterparty}',
      'type': doc.isPayable ? 'Egreso' : 'Ingreso',
      'amount': doc.amount,
      'document': doc.number,
    });
    await db.update(
      'sales',
      {'status': 'Cobrado', 'collectedAt': now},
      where: 'financeDocId = ?',
      whereArgs: [id],
    );
    await _notifyRole(
      'Gerente',
      doc.isPayable ? 'Pago registrado' : 'Cobro registrado',
      '${doc.number} · ${doc.counterparty} · S/ ${doc.amount.toStringAsFixed(2)}',
      'finanzas',
    );
    final updated = await db.query(
      'finance_docs',
      where: 'id = ?',
      whereArgs: [id],
    );
    return updated.isEmpty ? null : FinanceDoc.fromMap(updated.first);
  }

  Future<List<Sale>> sales() async {
    final db = await database;
    final rows = await db.query('sales', orderBy: 'date DESC, id DESC');
    return rows.map(Sale.fromMap).toList();
  }

  Future<void> dispatchSale(int id) async {
    final db = await database;
    final rows = await db.query('sales', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return;
    final sale = Sale.fromMap(rows.first);
    if (sale.status != 'Pendiente') return;
    final now = DateTime.now();
    var financeId = sale.financeDocId;
    if (financeId == null) {
      final number = await _nextCounter(db, 'finance');
      financeId = await db.insert('finance_docs', {
        'kind': 'cobrar',
        'number': 'FIN-${number.toString().padLeft(4, '0')}',
        'counterparty': sale.client,
        'concept': '${sale.service} · ${sale.number}',
        'amount': sale.amount,
        'dueDate': now
            .add(const Duration(days: 15))
            .toIso8601String()
            .substring(0, 10),
        'status': 'Pendiente',
      });
    }
    await db.update(
      'sales',
      {
        'status': 'Despachado',
        'dispatchedAt': now.toIso8601String(),
        'financeDocId': financeId,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
    await _notifyRole(
      'Gerente',
      'Venta despachada',
      '${sale.number} · ${sale.client} · S/ ${sale.amount.toStringAsFixed(2)}',
      'ventas',
    );
  }

  Future<void> collectSale(int id, {String method = 'Transferencia'}) async {
    final db = await database;
    final rows = await db.query('sales', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return;
    final sale = Sale.fromMap(rows.first);
    if (sale.isCollected) return;
    if (sale.financeDocId != null) {
      await settleFinanceDoc(sale.financeDocId!, method: method);
      return;
    }
    final now = DateTime.now().toIso8601String();
    await db.update(
      'sales',
      {'status': 'Cobrado', 'collectedAt': now},
      where: 'id = ?',
      whereArgs: [id],
    );
    await db.insert('cash_movements', {
      'date': now,
      'concept': 'Cobro ${sale.number} · ${sale.client}',
      'type': 'Ingreso',
      'amount': sale.amount,
      'document': sale.number,
    });
    await _notifyRole(
      'Gerente',
      'Venta cobrada',
      '${sale.number} · ${sale.client} · S/ ${sale.amount.toStringAsFixed(2)}',
      'ventas',
    );
  }

  Future<List<MaintenanceOrder>> maintenanceOrders() async {
    final db = await database;
    final rows = await db.query('maintenance', orderBy: 'scheduledDate ASC');
    return rows.map(MaintenanceOrder.fromMap).toList();
  }

  Future<void> startMaintenance(int id) async {
    final db = await database;
    final rows = await db.query(
      'maintenance',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (rows.isEmpty) return;
    final order = MaintenanceOrder.fromMap(rows.first);
    if (order.status != 'Programado') return;
    final now = DateTime.now().toIso8601String();
    await db.update(
      'maintenance',
      {'status': 'En proceso', 'startedAt': now},
      where: 'id = ?',
      whereArgs: [id],
    );
    await db.update(
      'assets',
      {'status': 'En mantenimiento'},
      where: 'id = ?',
      whereArgs: [order.assetId],
    );
    await _notifyRole(
      'Gerente',
      'Mantenimiento iniciado',
      '${order.number} · ${order.description}',
      'mantenimiento',
    );
  }

  Future<void> completeMaintenance(
    int id, {
    double? cost,
    String notes = '',
  }) async {
    final db = await database;
    final rows = await db.query(
      'maintenance',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (rows.isEmpty) return;
    final order = MaintenanceOrder.fromMap(rows.first);
    if (order.isDone) return;
    final now = DateTime.now().toIso8601String();
    await db.update(
      'maintenance',
      {
        'status': 'Completado',
        'completedAt': now,
        'cost': cost ?? order.cost,
        'notes': notes.isEmpty ? order.notes : notes,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
    final open = await db.query(
      'maintenance',
      where: "assetId = ? AND status != 'Completado'",
      whereArgs: [order.assetId],
    );
    if (open.isEmpty) {
      await db.update(
        'assets',
        {'status': 'Disponible'},
        where: 'id = ?',
        whereArgs: [order.assetId],
      );
    }
    await _notifyRole(
      'Gerente',
      'Mantenimiento completado',
      '${order.number} · ${order.description}',
      'mantenimiento',
    );
  }

  /// Copia local de las tablas de negocio que se replican en Firestore.
  Future<Map<String, List<Map<String, dynamic>>>> exportSnapshot() async {
    final db = await database;
    final snapshot = <String, List<Map<String, dynamic>>>{};
    for (final table in syncedTables) {
      final rows = await db.query(table);
      snapshot[table] = rows
          .map((row) => row.map((key, value) => MapEntry(key, value)))
          .toList();
    }
    return snapshot;
  }

  /// Reemplaza la copia local de las tablas de negocio con la versión de la
  /// nube, para que todos los equipos trabajen sobre los mismos datos.
  Future<void> replaceBusinessData(
    Map<String, List<Map<String, dynamic>>> snapshot,
  ) async {
    final db = await database;
    await db.transaction((txn) async {
      for (final table in syncedTables) {
        final rows = snapshot[table] ?? const [];
        // Si la colección no existe en la nube (versión anterior o tabla
        // nueva), se conserva la copia local y se sube en el siguiente envío.
        if (rows.isEmpty) continue;
        await txn.delete(table);
        for (final row in rows) {
          final clean = Map<String, Object?>.from(row)
            ..remove('syncedAt')
            ..remove('syncedBy');
          await txn.insert(table, clean);
        }
      }
    });
  }

  Future<Map<String, dynamic>> dashboardStats() async {
    final db = await database;
    final today = DateTime.now();
    final monthStart = DateTime(
      today.year,
      today.month,
      1,
    ).toIso8601String().substring(0, 10);
    final attendanceRows = await db.rawQuery(
      "SELECT COUNT(*) AS c FROM attendance a JOIN users u ON u.id = a.userId WHERE a.date >= ? AND u.role != 'Gerente'",
      [monthStart],
    );
    final userRows = await db.rawQuery(
      "SELECT COUNT(*) AS c FROM users WHERE role != 'Gerente'",
    );
    final users = (userRows.first['c'] as int?) ?? 1;
    final workDays = _workingDays(monthStart, today);
    final attendancePct = workDays == 0
        ? 0.0
        : ((attendanceRows.first['c'] as int? ?? 0) / (users * workDays) * 100)
              .clamp(0, 100)
              .toDouble();

    final countRows = await db.rawQuery(
      'SELECT COUNT(*) AS total, SUM(CASE WHEN ABS(systemStock - countedStock) < 0.001 THEN 1 ELSE 0 END) AS ok FROM counts',
    );
    final countTotal = (countRows.first['total'] as int?) ?? 0;
    final countOk = (countRows.first['ok'] as int?) ?? 0;
    final inventoryPct = countTotal == 0 ? 100.0 : (countOk / countTotal * 100);

    final devRows = await db.rawQuery(
      "SELECT COUNT(*) AS c FROM notifications WHERE type = 'consumo' AND read = 0",
    );
    final deviationCount = (devRows.first['c'] as int?) ?? 0;

    final reqRows = await db.rawQuery('SELECT COUNT(*) AS c FROM requests');
    final purRows = await db.rawQuery('SELECT COUNT(*) AS c FROM purchases');
    final tripRows = await db.rawQuery('SELECT COUNT(*) AS c FROM trips');
    final attRows = await db.rawQuery('SELECT COUNT(*) AS c FROM attendance');
    final digital =
        ((reqRows.first['c'] as int? ?? 0) +
        (purRows.first['c'] as int? ?? 0) +
        (tripRows.first['c'] as int? ?? 0) +
        (attRows.first['c'] as int? ?? 0));
    final adoptionPct = (digital / 80 * 100).clamp(0, 100).toDouble();

    final pendingReq = await db.rawQuery(
      "SELECT COUNT(*) AS c FROM requests WHERE status = 'Solicitado'",
    );
    final pendingPur = await db.rawQuery(
      "SELECT COUNT(*) AS c FROM purchases WHERE status = 'Solicitud'",
    );
    final pending =
        (pendingReq.first['c'] as int? ?? 0) +
        (pendingPur.first['c'] as int? ?? 0);

    final lowRows = await db.rawQuery(
      'SELECT COUNT(*) AS c FROM products WHERE stock <= minStock',
    );
    final lowStock = (lowRows.first['c'] as int?) ?? 0;

    final payableRows = await db.rawQuery(
      "SELECT COALESCE(SUM(total), 0) AS s FROM purchases WHERE status IN ('Aprobado','Recibido')",
    );
    final payable = (payableRows.first['s'] as num? ?? 0).toDouble();

    final purchasesByWeek = <double>[];
    final requestsByWeek = <int>[];
    for (int w = 3; w >= 0; w--) {
      final start = today.subtract(Duration(days: (w + 1) * 7));
      final end = today.subtract(Duration(days: w * 7));
      final p = await db.rawQuery(
        "SELECT COALESCE(SUM(total), 0) AS s FROM purchases WHERE createdAt >= ? AND createdAt < ?",
        [start.toIso8601String(), end.toIso8601String()],
      );
      final r = await db.rawQuery(
        'SELECT COUNT(*) AS c FROM requests WHERE createdAt >= ? AND createdAt < ?',
        [start.toIso8601String(), end.toIso8601String()],
      );
      purchasesByWeek.add((p.first['s'] as num? ?? 0).toDouble());
      requestsByWeek.add((r.first['c'] as int?) ?? 0);
    }

    return {
      'attendancePct': attendancePct,
      'inventoryPct': inventoryPct,
      'inventoryCount': countTotal,
      'deviationCount': deviationCount,
      'adoptionPct': adoptionPct,
      'pending': pending,
      'lowStock': lowStock,
      'payable': payable,
      'purchasesByWeek': purchasesByWeek,
      'requestsByWeek': requestsByWeek,
    };
  }

  int _workingDays(String startIso, DateTime end) {
    final start = DateTime.parse(startIso);
    int count = 0;
    for (var d = start; !d.isAfter(end); d = d.add(const Duration(days: 1))) {
      if (d.weekday != DateTime.saturday && d.weekday != DateTime.sunday)
        count++;
    }
    return count;
  }

  Future<List<Map<String, dynamic>>> lowStock() async {
    final db = await database;
    return db.rawQuery(
      'SELECT * FROM products WHERE stock <= minStock ORDER BY (minStock - stock) DESC',
    );
  }

  Future<void> resetDemo() async {
    final db = await database;
    await db.transaction((txn) async {
      for (final table in [
        'attendance',
        'movements',
        'request_items',
        'requests',
        'purchase_items',
        'purchases',
        'trips',
        'fuel',
        'notifications',
        'counts',
        'finance_docs',
        'cash_movements',
        'sales',
        'maintenance',
        'counters',
        'assets',
        'suppliers',
        'products',
        'users',
      ]) {
        await txn.delete(table);
      }
      await txn.delete('sqlite_sequence');
    });
    await _seed(db);
  }

  Future<void> _seedOperations(Database db, DateTime today) async {
    String iso(DateTime d) => d.toIso8601String();
    String day(DateTime d) => d.toIso8601String().substring(0, 10);

    // Finanzas: cuentas por pagar y por cobrar.
    Future<int> addFinance(
      String kind,
      String number,
      String counterparty,
      String concept,
      double amount,
      DateTime due,
      String status, {
      DateTime? settled,
      String method = '',
    }) {
      return db.insert('finance_docs', {
        'kind': kind,
        'number': number,
        'counterparty': counterparty,
        'concept': concept,
        'amount': amount,
        'dueDate': day(due),
        'status': status,
        'settledAt': settled == null ? null : iso(settled),
        'method': method,
      });
    }

    await addFinance(
      'pagar',
      'FIN-0001',
      'Seguridad Laboral Andina',
      'Guantes y lentes de seguridad',
      730.00,
      today.add(const Duration(days: 5)),
      'Pendiente',
    );
    await addFinance(
      'pagar',
      'FIN-0002',
      'Ferretería Industrial Lima',
      'Filtros y aceite hidráulico',
      1240.50,
      today.subtract(const Duration(days: 2)),
      'Vencido',
    );
    await addFinance(
      'pagar',
      'FIN-0003',
      'Transportes del Sur',
      'Flete de materiales a mina',
      480.00,
      today.add(const Duration(days: 12)),
      'Pendiente',
    );
    await addFinance(
      'pagar',
      'FIN-0004',
      'Seguridad Laboral Andina',
      'Compra COM-00001',
      73.16,
      today.subtract(const Duration(days: 3)),
      'Pagado',
      settled: today.subtract(const Duration(days: 3)),
      method: 'Transferencia',
    );
    final f5 = await addFinance(
      'cobrar',
      'FIN-0005',
      'Minera Cerro Verde',
      'Servicio de chancado · lote 12',
      8500.00,
      today.add(const Duration(days: 8)),
      'Pendiente',
    );
    final f6 = await addFinance(
      'cobrar',
      'FIN-0006',
      'Constructora Andina',
      'Alquiler de volquete · 3 días',
      3200.00,
      today.subtract(const Duration(days: 1)),
      'Vencido',
    );
    final f7 = await addFinance(
      'cobrar',
      'FIN-0007',
      'Minera Cerro Verde',
      'Transporte de mineral · lote 11',
      6400.00,
      today.subtract(const Duration(days: 5)),
      'Cobrado',
      settled: today.subtract(const Duration(days: 5)),
      method: 'Transferencia',
    );
    final f8 = await addFinance(
      'cobrar',
      'FIN-0008',
      'Consorcio Vial Sur',
      'Movimiento de tierras · frente 3',
      4750.00,
      today.add(const Duration(days: 18)),
      'Pendiente',
    );

    final cash = <Map<String, Object?>>[
      {
        'date': iso(today.subtract(const Duration(days: 20))),
        'concept': 'Aporte de caja inicial',
        'type': 'Ingreso',
        'amount': 5000.00,
        'document': '',
      },
      {
        'date': iso(today.subtract(const Duration(days: 6))),
        'concept': 'Combustible de flota',
        'type': 'Egreso',
        'amount': 900.00,
        'document': '',
      },
      {
        'date': iso(today.subtract(const Duration(days: 5))),
        'concept': 'Cobro FIN-0007 · Minera Cerro Verde',
        'type': 'Ingreso',
        'amount': 6400.00,
        'document': 'FIN-0007',
      },
      {
        'date': iso(today.subtract(const Duration(days: 3))),
        'concept': 'Pago FIN-0004 · Seguridad Laboral Andina',
        'type': 'Egreso',
        'amount': 73.16,
        'document': 'FIN-0004',
      },
      {
        'date': iso(today.subtract(const Duration(days: 2))),
        'concept': 'Cobro parcial FIN-0005',
        'type': 'Ingreso',
        'amount': 1200.00,
        'document': 'FIN-0005',
      },
    ];
    for (final c in cash) {
      await db.insert('cash_movements', c);
    }

    // Ventas: servicios prestados y su vínculo con la cuenta por cobrar.
    final sales = <Map<String, Object?>>[
      {
        'number': 'VEN-0001',
        'client': 'Minera Cerro Verde',
        'service': 'Servicio de chancado',
        'quantity': 1200,
        'unit': 'ton',
        'amount': 8500.00,
        'date': iso(today.subtract(const Duration(days: 3))),
        'status': 'Pendiente',
        'financeDocId': f5,
      },
      {
        'number': 'VEN-0002',
        'client': 'Constructora Andina',
        'service': 'Alquiler de volquete',
        'quantity': 3,
        'unit': 'día',
        'amount': 3200.00,
        'date': iso(today.subtract(const Duration(days: 1))),
        'status': 'Pendiente',
        'financeDocId': f6,
      },
      {
        'number': 'VEN-0003',
        'client': 'Minera Cerro Verde',
        'service': 'Transporte de mineral',
        'quantity': 8,
        'unit': 'viaje',
        'amount': 6400.00,
        'date': iso(today.subtract(const Duration(days: 5))),
        'status': 'Cobrado',
        'dispatchedAt': iso(today.subtract(const Duration(days: 5))),
        'collectedAt': iso(today.subtract(const Duration(days: 5))),
        'financeDocId': f7,
      },
      {
        'number': 'VEN-0004',
        'client': 'Consorcio Vial Sur',
        'service': 'Movimiento de tierras',
        'quantity': 1,
        'unit': 'servicio',
        'amount': 4750.00,
        'date': iso(today.add(const Duration(days: 1))),
        'status': 'Pendiente',
        'financeDocId': f8,
      },
      {
        'number': 'VEN-0005',
        'client': 'Minera Cerro Verde',
        'service': 'Servicio de chancado',
        'quantity': 900,
        'unit': 'ton',
        'amount': 6300.00,
        'date': iso(today.subtract(const Duration(days: 8))),
        'status': 'Despachado',
        'dispatchedAt': iso(today.subtract(const Duration(days: 7))),
      },
    ];
    for (final s in sales) {
      await db.insert('sales', s);
    }

    // Mantenimiento: órdenes preventivas y correctivas.
    final orders = <Map<String, Object?>>[
      {
        'number': 'MNT-0001',
        'assetId': 2,
        'type': 'Preventivo',
        'description': 'Cambio de aceite y filtros',
        'scheduledDate': iso(today.add(const Duration(days: 2))),
        'status': 'Programado',
        'technicianId': 9,
        'cost': 0,
      },
      {
        'number': 'MNT-0002',
        'assetId': 4,
        'type': 'Correctivo',
        'description': 'Fuga en sistema hidráulico',
        'scheduledDate': iso(today.subtract(const Duration(days: 1))),
        'status': 'En proceso',
        'technicianId': 9,
        'cost': 450.00,
        'startedAt': iso(today.subtract(const Duration(days: 1))),
      },
      {
        'number': 'MNT-0003',
        'assetId': 3,
        'type': 'Preventivo',
        'description': 'Revisión de frenos y neumáticos',
        'scheduledDate': iso(today.subtract(const Duration(days: 6))),
        'status': 'Completado',
        'technicianId': 9,
        'cost': 320.00,
        'startedAt': iso(today.subtract(const Duration(days: 6))),
        'completedAt': iso(today.subtract(const Duration(days: 6))),
        'notes': 'Sin observaciones.',
      },
      {
        'number': 'MNT-0004',
        'assetId': 2,
        'type': 'Correctivo',
        'description': 'Cambio de batería',
        'scheduledDate': iso(today.add(const Duration(days: 5))),
        'status': 'Programado',
        'technicianId': 9,
        'cost': 0,
      },
      {
        'number': 'MNT-0005',
        'assetId': 1,
        'type': 'Preventivo',
        'description': 'Mantenimiento de 10 000 km',
        'scheduledDate': iso(today.subtract(const Duration(days: 12))),
        'status': 'Completado',
        'technicianId': 9,
        'cost': 780.00,
        'startedAt': iso(today.subtract(const Duration(days: 12))),
        'completedAt': iso(today.subtract(const Duration(days: 12))),
        'notes': 'Aceite, filtros y revisión general.',
      },
      {
        'number': 'MNT-0006',
        'assetId': 5,
        'type': 'Correctivo',
        'description': 'Reparación de generador',
        'scheduledDate': iso(today.subtract(const Duration(days: 2))),
        'status': 'En proceso',
        'technicianId': 9,
        'cost': 0,
        'startedAt': iso(today.subtract(const Duration(days: 2))),
      },
    ];
    for (final o in orders) {
      await db.insert('maintenance', o);
    }
    await db.update(
      'assets',
      {'status': 'En mantenimiento'},
      where: 'id = ?',
      whereArgs: [4],
    );

    await db.insert('counters', {'name': 'finance', 'value': 8});
    await db.insert('counters', {'name': 'sales', 'value': 5});
    await db.insert('counters', {'name': 'maintenance', 'value': 6});
  }
}
