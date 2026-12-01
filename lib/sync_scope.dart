/// Tablas locales que se replican en Firestore.
///
/// Cada tabla se guarda como una colección con el mismo nombre y un documento
/// por fila, usando el `id` local como identificador del documento.
const List<String> syncedTables = [
  'products',
  'movements',
  'suppliers',
  'assets',
  'requests',
  'request_items',
  'purchases',
  'purchase_items',
  'trips',
  'fuel',
  'counts',
  'finance_docs',
  'cash_movements',
  'sales',
  'maintenance',
  'counters',
];
