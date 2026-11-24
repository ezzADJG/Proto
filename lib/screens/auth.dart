import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _pinMode = false;
  bool _obscure = true;
  String _pin = '';
  int? _selectedUserId;
  String? _error;
  int _attempts = 0;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _loginPassword() async {
    final state = context.read<AppState>();
    if (_username.text.trim().isEmpty || _password.text.isEmpty) {
      setState(() => _error = 'Ingresa tu usuario y contraseña');
      return;
    }
    final ok = await state.login(_username.text, _password.text);
    if (!ok) {
      _attempts++;
      setState(() {
        _error = _attempts >= 5
            ? 'Cuenta bloqueada por 5 minutos'
            : 'Usuario o contraseña incorrectos';
      });
    }
  }

  Future<void> _loginPin() async {
    final state = context.read<AppState>();
    if (_selectedUserId == null) {
      setState(() => _error = 'Selecciona un trabajador');
      return;
    }
    if (_pin.length != 4) {
      setState(() => _error = 'Ingresa tu PIN de 4 dígitos');
      return;
    }
    final ok = await state.loginPin(_selectedUserId!, _pin);
    if (!ok) {
      setState(() => _error = 'PIN incorrecto');
      _pin = '';
    }
  }

  void _addDigit(String digit) {
    if (_pin.length >= 4) return;
    setState(() {
      _pin += digit;
      _error = null;
    });
  }

  void _removeDigit() {
    if (_pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: AppColors.navy,
            padding: EdgeInsets.fromLTRB(16, MediaQuery.paddingOf(context).top + 14, 16, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.menu, color: Colors.white, size: 24),
                    const SizedBox(width: 14),
                    const Text('GAALDADI', style: AppText.header),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.lock_outline, size: 13, color: Colors.white),
                          SizedBox(width: 4),
                          Text('Acceso seguro', style: TextStyle(color: Colors.white, fontSize: 10)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Padding(
                  padding: EdgeInsets.only(left: 38),
                  child: Text(
                    'Gestión integrada',
                    style: TextStyle(fontFamily: 'Poppins', fontSize: 13, color: Color(0xFFC9D6EA)),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
              child: Column(
                children: [
                  Container(
                    width: 74,
                    height: 74,
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(Icons.person_outline, size: 38, color: AppColors.primary),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'GAALDADI',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Gestión integrada de operaciones',
                    style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 24),
                  AppCard(
                    showAccent: true,
                    accent: AppColors.accent,
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text('Acceso al sistema', style: AppText.section),
                        const SizedBox(height: 16),
                        _modeSelector(),
                        const SizedBox(height: 18),
                        if (!_pinMode) ..._passwordForm() else ..._pinForm(state),
                        if (_error != null) ...[
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Icon(Icons.error_outline, size: 16, color: AppColors.error),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  _error!,
                                  style: const TextStyle(fontSize: 12, color: AppColors.error),
                                ),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 16),
                        PrimaryButton(
                          text: _pinMode ? 'Ingresar con PIN' : 'Ingresar',
                          icon: Icons.login,
                          onPressed: _pinMode ? _loginPin : _loginPassword,
                        ),
                        if (!_pinMode) ...[
                          const SizedBox(height: 10),
                          Center(
                            child: TextButton(
                              onPressed: _forgotPassword,
                              child: const Text(
                                '¿Olvidaste tu contraseña?',
                                style: TextStyle(fontSize: 12, color: AppColors.primary),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.info_outline, size: 15, color: AppColors.primary),
                            SizedBox(width: 6),
                            Text('Credenciales de prueba', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                          ],
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Gerente: gerente / gerente123\nOperario: operario1 / operario123\nPIN de gerente: 1234',
                          style: TextStyle(fontSize: 11, color: AppColors.textSecondary, height: 1.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _modeSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          _modeButton('Usuario y contraseña', !_pinMode, () => setState(() {
                _pinMode = false;
                _error = null;
              })),
          _modeButton('PIN', _pinMode, () => setState(() {
                _pinMode = true;
                _error = null;
              })),
        ],
      ),
    );
  }

  Widget _modeButton(String text, bool active, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: active ? AppColors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: active
                ? [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6)]
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: active ? FontWeight.w600 : FontWeight.w400,
              color: active ? AppColors.primary : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _passwordForm() {
    return [
      AppTextField(
        label: 'Usuario',
        controller: _username,
        hint: 'Ingresa tu usuario',
        suffix: const Icon(Icons.person_outline, size: 20, color: AppColors.textSecondary),
      ),
      const SizedBox(height: 14),
      AppTextField(
        label: 'Contraseña',
        controller: _password,
        hint: 'Ingresa tu contraseña',
        obscure: _obscure,
        suffix: IconButton(
          onPressed: () => setState(() => _obscure = !_obscure),
          icon: Icon(
            _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
            size: 20,
            color: AppColors.textSecondary,
          ),
        ),
      ),
    ];
  }

  List<Widget> _pinForm(AppState state) {
    return [
      const FieldLabel('Trabajador'),
      SizedBox(
        height: 92,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: state.users.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (context, i) {
            final u = state.users[i];
            final selected = _selectedUserId == u.id;
            return GestureDetector(
              onTap: () => setState(() {
                _selectedUserId = u.id;
                _pin = '';
                _error = null;
              }),
              child: Container(
                width: 86,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: selected ? AppColors.primarySoft : AppColors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: selected ? AppColors.primary : AppColors.border,
                    width: selected ? 1.5 : 1,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AvatarCircle(name: u.name, size: 34),
                    const SizedBox(height: 6),
                    Text(
                      u.name.split(' ').take(2).join(' '),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 9.5, height: 1.15),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      const SizedBox(height: 18),
      Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(4, (i) {
            final filled = i < _pin.length;
            return Container(
              width: 18,
              height: 18,
              margin: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: filled ? AppColors.primary : Colors.transparent,
                border: Border.all(color: filled ? AppColors.primary : AppColors.border, width: 1.5),
              ),
            );
          }),
        ),
      ),
      const SizedBox(height: 14),
      GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 3,
        childAspectRatio: 2.3,
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
        children: [
          for (var i = 1; i <= 9; i++) _key('$i'),
          _key('', enabled: false),
          _key('0'),
          _key('⌫', onTap: _removeDigit),
        ],
      ),
    ];
  }

  Widget _key(String label, {VoidCallback? onTap, bool enabled = true}) {
    return Material(
      color: enabled ? AppColors.background : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: enabled ? (onTap ?? () => _addDigit(label)) : null,
        borderRadius: BorderRadius.circular(8),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500, color: AppColors.text),
          ),
        ),
      ),
    );
  }

  Future<void> _forgotPassword() async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Recuperar contraseña', style: TextStyle(fontSize: 18)),
        content: const Text(
          'Pide al administrador que restablezca tu contraseña. Por seguridad, el cambio no se hace desde la app.',
          style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }
}

class ConsentScreen extends StatefulWidget {
  const ConsentScreen({super.key});

  @override
  State<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends State<ConsentScreen> {
  bool _accepted = false;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser!;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          AppHeader(title: 'Consentimiento de datos', subScreen: false, userName: user.name),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.shield_outlined, color: AppColors.primary, size: 30),
                        ),
                        const SizedBox(height: 16),
                        const Text('Antes de empezar', style: AppText.section),
                        const SizedBox(height: 8),
                        const Text(
                          'GAALDADI registra datos necesarios para la operación. Te pedimos tu consentimiento según la Ley 29733.',
                          style: TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.5),
                        ),
                        const SizedBox(height: 18),
                        _consentItem(Icons.fingerprint, 'Asistencia', 'Hora de ingreso y salida, incluso sin señal.'),
                        _consentItem(Icons.photo_camera_outlined, 'Fotos', 'Odómetro, comprobantes y vouchers cuando corresponda.'),
                        _consentItem(Icons.location_on_outlined, 'Ubicación del vehículo', 'Solo para viajes y control de la flota.'),
                        const SizedBox(height: 8),
                        const Text(
                          'Estos datos se usan para planilla, trazabilidad y auditoría. No se comparten con terceros.',
                          style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  CheckboxListTile(
                    value: _accepted,
                    onChanged: (v) => setState(() => _accepted = v ?? false),
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    activeColor: AppColors.primary,
                    title: const Text(
                      'Acepto el tratamiento de mis datos personales',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                  ),
                  const SizedBox(height: 8),
                  PrimaryButton(
                    text: 'Acepto y continúo',
                    onPressed: _accepted ? () => context.read<AppState>().acceptConsent() : null,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Puedes solicitar acceso, rectificación o eliminación de tus datos al administrador.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _consentItem(IconData icon, String title, String body) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: AppColors.primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                Text(body, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
