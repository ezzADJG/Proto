import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

class AssetsScreen extends StatefulWidget {
  const AssetsScreen({super.key});

  @override
  State<AssetsScreen> createState() => _AssetsScreenState();
}

class _AssetsScreenState extends State<AssetsScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser!;
    final list = state.assets.where((a) => _tab == 0 ? a.isVehicle : !a.isVehicle).toList();
    return AppPage(
      title: 'Control de Activo',
      userName: user.name,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border)),
              child: Row(
                children: [
                  _tabButton('Vehículos', 0, Icons.local_shipping_outlined),
                  _tabButton('Equipos', 1, Icons.precision_manufacturing_outlined),
                ],
              ),
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const EmptyState(message: 'No hay activos en esta categoría.', icon: Icons.local_shipping_outlined)
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: list.map((a) => _assetCard(context, a)).toList(),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _tabButton(String text, int index, IconData icon) {
    final selected = _tab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected ? AppColors.activo : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 17, color: selected ? Colors.white : AppColors.textSecondary),
              const SizedBox(width: 6),
              Text(text, style: TextStyle(fontSize: 12, fontWeight: selected ? FontWeight.w600 : FontWeight.w400, color: selected ? Colors.white : AppColors.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _assetCard(BuildContext context, Asset a) {
    final color = _statusColor(a.status);
    return AppCard(
      margin: const EdgeInsets.only(bottom: 10),
      showAccent: true,
      accent: color,
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AssetDetailScreen(assetId: a.id))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                child: Icon(a.isVehicle ? Icons.local_shipping_outlined : Icons.precision_manufacturing_outlined, color: color, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(a.plate, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    Text('${a.brand} ${a.model} · ${a.year}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              StatusChip(a.status, small: true),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _metric('Km actual', a.km.toStringAsFixed(0))),
              if (a.isVehicle) Expanded(child: _metric('Rendimiento', '${a.avgEfficiency.toStringAsFixed(1)} km/gal')),
            ],
          ),
          if (a.status == 'Disponible' || a.status == 'En ruta') ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: a.status == 'Disponible'
                      ? SecondaryButton(
                          text: 'Salida',
                          icon: Icons.play_arrow,
                          color: AppColors.activo,
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => StartTripScreen(assetId: a.id))),
                        )
                      : SecondaryButton(
                          text: 'Retorno',
                          icon: Icons.stop,
                          color: AppColors.success,
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EndTripScreen(assetId: a.id))),
                        ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SecondaryButton(
                    text: 'Combustible',
                    icon: Icons.local_gas_station_outlined,
                    color: AppColors.finanzas,
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FuelScreen(assetId: a.id))),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _metric(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Disponible':
        return AppColors.success;
      case 'En ruta':
        return AppColors.warning;
      case 'En mantenimiento':
        return AppColors.primary;
      case 'Fuera de servicio':
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
  }
}

class AssetDetailScreen extends StatelessWidget {
  final int assetId;
  const AssetDetailScreen({super.key, required this.assetId});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser!;
    final a = state.assetById(assetId);
    if (a == null) {
      return AppPage(title: 'Ficha del activo', userName: user.name, child: const EmptyState(message: 'Activo no encontrado.'));
    }
    final trips = state.trips.where((t) => t.assetId == assetId).toList();
    final fuels = state.fuelRecords.where((f) => f.assetId == assetId).toList();
    final color = _statusColor(a.status);
    return AppPage(
      title: 'Ficha del activo',
      userName: user.name,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            showAccent: true,
            accent: color,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                      child: Icon(a.isVehicle ? Icons.local_shipping_outlined : Icons.precision_manufacturing_outlined, color: color, size: 30),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(a.plate, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                          Text('${a.brand} ${a.model} · ${a.year}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                    StatusChip(a.status),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(child: KpiCard(label: 'Km actual', value: a.km.toStringAsFixed(0), icon: Icons.speed, color: AppColors.activo)),
                    if (a.isVehicle) ...[
                      const SizedBox(width: 10),
                      Expanded(child: KpiCard(label: 'Rendimiento', value: '${a.avgEfficiency.toStringAsFixed(1)} km/gal', icon: Icons.local_gas_station_outlined, color: AppColors.finanzas)),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                InfoRow('SOAT vence', a.soatExpiry),
                InfoRow('Revisión técnica', a.reviewExpiry),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (a.status == 'Disponible')
            PrimaryButton(
              text: 'Registrar salida',
              icon: Icons.play_arrow,
              color: AppColors.activo,
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => StartTripScreen(assetId: a.id))),
            ),
          if (a.status == 'En ruta')
            PrimaryButton(
              text: 'Registrar retorno',
              icon: Icons.stop,
              color: AppColors.success,
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EndTripScreen(assetId: a.id))),
            ),
          if (a.status == 'En ruta' || a.status == 'Disponible') ...[
            const SizedBox(height: 10),
            SecondaryButton(
              text: 'Registrar combustible',
              icon: Icons.local_gas_station_outlined,
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FuelScreen(assetId: a.id))),
            ),
          ],
          if (a.status == 'En mantenimiento' || a.status == 'Fuera de servicio') ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.warning.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(10)),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, size: 18, color: AppColors.warning),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      a.status == 'En mantenimiento'
                          ? 'El activo está en mantenimiento. No se puede asignar a un viaje.'
                          : 'El activo está fuera de servicio. Revisa la orden de mantenimiento.',
                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),
          const SectionTitle('Últimos viajes'),
          const SizedBox(height: 8),
          if (trips.isEmpty)
            const EmptyState(message: 'Sin viajes registrados.', icon: Icons.route)
          else
            ...trips.take(5).map((t) => AppCard(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(t.destination, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500))),
                          StatusChip(t.status, small: true),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${shortDate(t.startAt)} · ${t.startKm.toStringAsFixed(0)} → ${t.endKm?.toStringAsFixed(0) ?? '—'} km${t.distance > 0 ? ' · ${t.distance.toStringAsFixed(0)} km' : ''}',
                        style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
                      ),
                      if (t.incident != 'Ninguna') Text('Incidencia: ${t.incident}', style: const TextStyle(fontSize: 10.5, color: AppColors.error)),
                    ],
                  ),
                )),
          const SizedBox(height: 14),
          const SectionTitle('Últimos combustibles'),
          const SizedBox(height: 8),
          if (fuels.isEmpty)
            const EmptyState(message: 'Sin cargas registradas.', icon: Icons.local_gas_station_outlined)
          else
            ...fuels.take(5).map((f) => AppCard(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Row(
                    children: [
                      const Icon(Icons.local_gas_station_outlined, size: 18, color: AppColors.finanzas),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${f.gallons.toStringAsFixed(1)} gal · ${money(f.amount)}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                            Text('${f.station} · km ${f.km.toStringAsFixed(0)} · ${shortDate(f.createdAt)}', style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                )),
        ],
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Disponible':
        return AppColors.success;
      case 'En ruta':
        return AppColors.warning;
      case 'En mantenimiento':
        return AppColors.primary;
      case 'Fuera de servicio':
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
  }
}

class StartTripScreen extends StatefulWidget {
  final int assetId;
  const StartTripScreen({super.key, required this.assetId});

  @override
  State<StartTripScreen> createState() => _StartTripScreenState();
}

class _StartTripScreenState extends State<StartTripScreen> {
  final _destination = TextEditingController();
  final _km = TextEditingController();
  final Map<String, bool> _checklist = {
    'Llantas en buen estado': false,
    'Luces y señalización': false,
    'Frenos': false,
    'Documentos vigentes': false,
    'Vehículo detenido': false,
  };
  bool _working = false;

  @override
  void initState() {
    super.initState();
    final a = context.read<AppState>().assetById(widget.assetId);
    _km.text = a?.km.toStringAsFixed(0) ?? '';
  }

  @override
  void dispose() {
    _destination.dispose();
    _km.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser!;
    final a = state.assetById(widget.assetId);
    final allChecked = _checklist.values.every((v) => v);
    return AppPage(
      title: 'Salida de vehículo',
      userName: user.name,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Column(
              children: [
                InfoRow('Vehículo', a?.plate ?? '—'),
                InfoRow('Conductor', user.name),
                InfoRow('Km actual', a?.km.toStringAsFixed(0) ?? '—'),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppTextField(label: 'Destino o despacho vinculado', controller: _destination, required: true, hint: 'Ej. Planta Chancado - Mina'),
          const SizedBox(height: 12),
          AppTextField(label: 'Km inicial', controller: _km, keyboardType: TextInputType.number, required: true, hint: 'Km del odómetro'),
          const SizedBox(height: 6),
          const Text('Adjunta foto del odómetro (simulada en esta demo).', style: TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
          const SizedBox(height: 14),
          const SectionTitle('Checklist de seguridad'),
          const SizedBox(height: 8),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: _checklist.entries.map((e) => CheckboxListTile(
                    value: e.value,
                    onChanged: (v) => setState(() => _checklist[e.key] = v ?? false),
                    dense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                    activeColor: AppColors.activo,
                    title: Text(e.key, style: const TextStyle(fontSize: 12.5)),
                  )).toList(),
            ),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            text: 'Iniciar viaje',
            icon: Icons.play_arrow,
            color: AppColors.activo,
            loading: _working,
            onPressed: !allChecked || _destination.text.trim().isEmpty
                ? null
                : () => _start(state),
          ),
          if (!allChecked)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'Completa el checklist para iniciar el viaje.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10.5, color: AppColors.warning),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _start(AppState state) async {
    final km = double.tryParse(_km.text);
    if (km == null) {
      showToast(context, 'Ingresa un km inicial válido', error: true);
      return;
    }
    final ok = await showConfirmDialog(
      context,
      title: '¿Iniciar viaje?',
      message: '${state.assetById(widget.assetId)?.plate ?? ''} · Km inicial ${km.toStringAsFixed(0)}\nDestino: ${_destination.text}',
      confirmText: 'Iniciar',
    );
    if (!ok) return;
    setState(() => _working = true);
    try {
      await state.startTrip(assetId: widget.assetId, destination: _destination.text, startKm: km);
      if (!mounted) return;
      showToast(context, 'Viaje iniciado. Vehículo En ruta.');
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      showToast(context, e.toString().replaceFirst('Exception: ', ''), error: true);
      setState(() => _working = false);
    }
  }
}

class EndTripScreen extends StatefulWidget {
  final int assetId;
  const EndTripScreen({super.key, required this.assetId});

  @override
  State<EndTripScreen> createState() => _EndTripScreenState();
}

class _EndTripScreenState extends State<EndTripScreen> {
  final _km = TextEditingController();
  final _notes = TextEditingController();
  String _incident = 'Ninguna';
  bool _working = false;

  @override
  void initState() {
    super.initState();
    final a = context.read<AppState>().assetById(widget.assetId);
    _km.text = a?.km.toStringAsFixed(0) ?? '';
  }

  @override
  void dispose() {
    _km.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser!;
    final a = state.assetById(widget.assetId);
    final trip = state.activeTripForAsset(widget.assetId);
    return AppPage(
      title: 'Retorno de vehículo',
      userName: user.name,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Column(
              children: [
                InfoRow('Vehículo', a?.plate ?? '—'),
                InfoRow('Destino', trip?.destination ?? '—'),
                InfoRow('Km inicial', trip?.startKm.toStringAsFixed(0) ?? '—'),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppTextField(label: 'Km final', controller: _km, keyboardType: TextInputType.number, required: true, hint: 'Km del odómetro al retornar'),
          const SizedBox(height: 6),
          const Text('Adjunta foto del odómetro (simulada en esta demo).', style: TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
          const SizedBox(height: 12),
          AppDropdown<String>(
            label: 'Incidencias',
            value: _incident,
            items: const [
              DropdownMenuItem(value: 'Ninguna', child: Text('Ninguna')),
              DropdownMenuItem(value: 'Falla', child: Text('Falla mecánica')),
              DropdownMenuItem(value: 'Accidente', child: Text('Accidente')),
            ],
            onChanged: (v) => setState(() => _incident = v ?? 'Ninguna'),
          ),
          const SizedBox(height: 12),
          AppTextField(label: 'Observaciones', controller: _notes, hint: 'Describe la incidencia si corresponde', maxLines: 3),
          const SizedBox(height: 16),
          PrimaryButton(
            text: 'Finalizar viaje',
            icon: Icons.stop,
            color: AppColors.success,
            loading: _working,
            onPressed: trip == null ? null : () => _end(state, trip),
          ),
          if (trip == null)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text('No hay un viaje activo para este vehículo.', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: AppColors.error)),
            ),
        ],
      ),
    );
  }

  Future<void> _end(AppState state, Trip trip) async {
    final km = double.tryParse(_km.text);
    if (km == null || km < trip.startKm) {
      showToast(context, 'El km final debe ser mayor o igual al inicial', error: true);
      return;
    }
    final ok = await showConfirmDialog(
      context,
      title: '¿Finalizar viaje?',
      message: 'Distancia: ${(km - trip.startKm).toStringAsFixed(0)} km\nIncidencia: $_incident',
      confirmText: 'Finalizar',
    );
    if (!ok) return;
    setState(() => _working = true);
    try {
      await state.endTrip(tripId: trip.id, endKm: km, incident: _incident, notes: _notes.text);
      if (!mounted) return;
      showToast(context, _incident == 'Ninguna' ? 'Viaje finalizado. Vehículo Disponible.' : 'Viaje finalizado. Se notificó la incidencia.');
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      showToast(context, e.toString().replaceFirst('Exception: ', ''), error: true);
      setState(() => _working = false);
    }
  }
}

class FuelScreen extends StatefulWidget {
  final int assetId;
  const FuelScreen({super.key, required this.assetId});

  @override
  State<FuelScreen> createState() => _FuelScreenState();
}

class _FuelScreenState extends State<FuelScreen> {
  final _km = TextEditingController();
  final _gallons = TextEditingController();
  final _amount = TextEditingController();
  final _station = TextEditingController(text: 'Grifo San Martín');
  bool _working = false;

  @override
  void initState() {
    super.initState();
    final a = context.read<AppState>().assetById(widget.assetId);
    _km.text = a?.km.toStringAsFixed(0) ?? '';
  }

  @override
  void dispose() {
    _km.dispose();
    _gallons.dispose();
    _amount.dispose();
    _station.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser!;
    final a = state.assetById(widget.assetId);
    return AppPage(
      title: 'Registro de combustible',
      userName: user.name,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Column(
              children: [
                InfoRow('Vehículo', a?.plate ?? '—'),
                InfoRow('Rendimiento promedio', '${a?.avgEfficiency.toStringAsFixed(1) ?? '0'} km/gal'),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppTextField(label: 'Km actual', controller: _km, keyboardType: TextInputType.number, required: true),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: AppTextField(label: 'Galones', controller: _gallons, keyboardType: TextInputType.number, required: true)),
              const SizedBox(width: 10),
              Expanded(child: AppTextField(label: 'Monto (S/)', controller: _amount, keyboardType: TextInputType.number, required: true)),
            ],
          ),
          const SizedBox(height: 12),
          AppTextField(label: 'Grifo', controller: _station, required: true),
          const SizedBox(height: 6),
          const Text('Adjunta foto del comprobante (simulada en esta demo).', style: TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
          const SizedBox(height: 16),
          PrimaryButton(
            text: 'Guardar y calcular rendimiento',
            icon: Icons.local_gas_station_outlined,
            loading: _working,
            onPressed: () => _save(state),
          ),
          const SizedBox(height: 12),
          const AppCard(
            child: Row(
              children: [
                Icon(Icons.info_outline, size: 18, color: AppColors.primary),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'El rendimiento se calcula entre dos cargas. Si baja más de 10% del promedio, se crea una alerta solo para el gerente.',
                    style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _save(AppState state) async {
    final km = double.tryParse(_km.text);
    final gallons = double.tryParse(_gallons.text);
    final amount = double.tryParse(_amount.text);
    if (km == null || gallons == null || gallons <= 0 || amount == null) {
      showToast(context, 'Completa km, galones y monto', error: true);
      return;
    }
    setState(() => _working = true);
    try {
      final result = await state.addFuel(assetId: widget.assetId, km: km, gallons: gallons, amount: amount, station: _station.text);
      if (!mounted) return;
      final efficiency = (result['efficiency'] as num).toDouble();
      final deviation = (result['deviation'] as num).toDouble();
      await showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Combustible registrado'),
          content: Text(
            efficiency > 0
                ? 'Rendimiento calculado: ${efficiency.toStringAsFixed(1)} km/gal.\n${deviation < -10 ? 'Se generó una alerta de consumo para el gerente.' : 'Consumo dentro del promedio.'}'
                : 'Carga registrada. El rendimiento se calculará en la próxima carga.',
          ),
          actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Entendido'))],
        ),
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      showToast(context, e.toString().replaceFirst('Exception: ', ''), error: true);
      setState(() => _working = false);
    }
  }
}
