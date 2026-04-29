import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/providers/flujo_cliente_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/custom_cards.dart';
import '../../../shared/widgets/state_widgets.dart';

class ReportarIncidenteScreen extends StatefulWidget {
  const ReportarIncidenteScreen({super.key});

  @override
  State<ReportarIncidenteScreen> createState() => _ReportarIncidenteScreenState();
}

class _ReportarIncidenteScreenState extends State<ReportarIncidenteScreen> {
  int _currentStep = 0;
  final _descripcionController = TextEditingController();
  int? _selectedVehiculoId;
  dynamic _selectedTaller; // { sucursal_id, servicio_sucursal_id, nombre }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<FlujoClienteProvider>();
      provider.loadMisVehiculos();
      provider.loadSucursalesCandidatas();
    });
  }

  @override
  void dispose() {
    _descripcionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FlujoClienteProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportar Incidente'),
      ),
      body: Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
                primary: AppColors.primary,
                secondary: AppColors.accent,
              ),
        ),
        child: Stepper(
          type: StepperType.horizontal,
          elevation: 0,
          currentStep: _currentStep,
          onStepContinue: () {
            if (_validateCurrentStep()) {
              if (_currentStep < 3) {
                setState(() => _currentStep++);
              } else {
                _enviarSolicitud(context, provider);
              }
            }
          },
          onStepCancel: () {
            if (_currentStep > 0) {
              setState(() => _currentStep--);
            }
          },
          controlsBuilder: (context, details) {
            return Padding(
              padding: const EdgeInsets.only(top: 32),
              child: Row(
                children: [
                  if (_currentStep > 0) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: details.onStepCancel,
                        child: const Text('VOLVER'),
                      ),
                    ),
                    const SizedBox(width: 16),
                  ],
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: provider.isLoading ? null : details.onStepContinue,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _currentStep == 3 ? AppColors.accent : AppColors.primary,
                        foregroundColor: _currentStep == 3 ? AppColors.primary : Colors.white,
                      ),
                      child: provider.isLoading && _currentStep == 3
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                          : Text(_currentStep == 3 ? 'ENVIAR REPORTE' : 'SIGUIENTE'),
                    ),
                  ),
                ],
              ),
            );
          },
          steps: [
            Step(
              title: const Text('Auto', style: TextStyle(fontSize: 12)),
              isActive: _currentStep >= 0,
              state: _currentStep > 0 ? StepState.complete : StepState.indexed,
              content: _buildStepVehiculo(provider),
            ),
            Step(
              title: const Text('Falla', style: TextStyle(fontSize: 12)),
              isActive: _currentStep >= 1,
              state: _currentStep > 1 ? StepState.complete : StepState.indexed,
              content: _buildStepDetalle(),
            ),
            Step(
              title: const Text('Taller', style: TextStyle(fontSize: 12)),
              isActive: _currentStep >= 2,
              state: _currentStep > 2 ? StepState.complete : StepState.indexed,
              content: _buildStepTaller(provider),
            ),
            Step(
              title: const Text('Resumen', style: TextStyle(fontSize: 12)),
              isActive: _currentStep >= 3,
              content: _buildStepResumen(provider),
            ),
          ],
        ),
      ),
    );
  }

  bool _validateCurrentStep() {
    if (_currentStep == 0 && _selectedVehiculoId == null) {
      _showWarning('Selecciona un vehículo para continuar');
      return false;
    }
    if (_currentStep == 1 && _descripcionController.text.trim().length < 5) {
      _showWarning('Por favor, describe brevemente el problema');
      return false;
    }
    if (_currentStep == 2 && _selectedTaller == null) {
      _showWarning('Selecciona un taller para la atención');
      return false;
    }
    return true;
  }

  void _showWarning(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.orange.shade800,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildStepVehiculo(FlujoClienteProvider provider) {
    if (provider.isLoading && provider.misVehiculos.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: LoadingStateWidget(message: 'Cargando tus vehículos...'),
      );
    }

    if (provider.misVehiculos.isEmpty) {
      return const EmptyStateWidget(
        title: 'Sin vehículos',
        message: 'No tienes vehículos registrados en tu perfil.',
        icon: Icons.car_repair_rounded,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Selecciona tu vehículo', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text('¿Cuál de tus autos presenta el problema?', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 24),
        ...provider.misVehiculos.map((v) {
          final isSelected = _selectedVehiculoId == v['id'];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              onTap: () => setState(() => _selectedVehiculoId = v['id']),
              borderRadius: BorderRadius.circular(16),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary.withOpacity(0.05) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.border,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : Colors.grey.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.directions_car_rounded,
                        color: isSelected ? Colors.white : AppColors.greyText,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${v['marca'].toString().toUpperCase()} ${v['modelo']}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: isSelected ? AppColors.primary : AppColors.darkText,
                            ),
                          ),
                          Text('Placa: ${v['placa']}', style: Theme.of(context).textTheme.bodyMedium),
                        ],
                      ),
                    ),
                    if (isSelected)
                      const Icon(Icons.check_circle_rounded, color: AppColors.primary),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildStepDetalle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Detalles del incidente', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text('Describe lo que sucede para que el técnico esté preparado.', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 24),
        TextField(
          controller: _descripcionController,
          maxLines: 5,
          decoration: const InputDecoration(
            hintText: 'Ej: El motor no arranca y escucho un ruido metálico...',
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 24),
        Text('Evidencia (Opcional)', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        Row(
          children: [
            _buildMediaButton(Icons.camera_alt_rounded, 'Foto'),
            const SizedBox(width: 12),
            _buildMediaButton(Icons.mic_rounded, 'Audio'),
          ],
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.red.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.red.shade100),
          ),
          child: const Row(
            children: [
              Icon(Icons.location_on_rounded, color: Colors.redAccent, size: 20),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tu ubicación será enviada', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent, fontSize: 13)),
                    Text('Para que el técnico llegue lo antes posible.', style: TextStyle(color: Colors.redAccent, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMediaButton(IconData icon, String label) {
    return Expanded(
      child: OutlinedButton.icon(
        onPressed: () => _showWarning('Próximamente disponible'),
        icon: Icon(icon, size: 20),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 12),
          side: const BorderSide(color: AppColors.border),
          foregroundColor: AppColors.greyText,
        ),
      ),
    );
  }

  Widget _buildStepTaller(FlujoClienteProvider provider) {
    if (provider.isLoading && provider.talleresCandidatos.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: LoadingStateWidget(message: 'Buscando talleres cercanos...'),
      );
    }
    if (provider.talleresCandidatos.isEmpty) {
      return const EmptyStateWidget(
        title: 'Sin talleres',
        message: 'No encontramos talleres disponibles en tu zona en este momento.',
        icon: Icons.storefront_rounded,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Elegir Taller', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text('Selecciona dónde quieres que atiendan tu vehículo.', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 24),
        ...provider.talleresCandidatos.asMap().entries.map((entry) {
          final idx = entry.key;
          final t = entry.value;
          final sucursalId = t['id'];
          final servicios = t['servicios_sucursales'] as List;
          if (servicios.isEmpty) return const SizedBox();
          final ssId = servicios.first['id'];
          
          final isRecommended = idx == 0;
          final isSelected = _selectedTaller?['sucursal_id'] == sucursalId;

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: isSelected ? AppColors.primary : AppColors.border, width: isSelected ? 2 : 1),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              title: Row(
                children: [
                  Expanded(
                    child: Text(t['nombre'], style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  if (isRecommended)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(6)),
                      child: const Text('RECOMENDADO', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary)),
                    ),
                ],
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(t['direccion'], maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              leading: Icon(Icons.home_work_rounded, color: isSelected ? AppColors.primary : AppColors.greyText),
              trailing: Radio<int>(
                value: sucursalId,
                groupValue: _selectedTaller?['sucursal_id'],
                activeColor: AppColors.primary,
                onChanged: (_) {
                  setState(() {
                    _selectedTaller = {
                      'sucursal_id': sucursalId,
                      'servicio_sucursal_id': ssId,
                      'nombre': t['nombre'],
                    };
                  });
                  provider.selectTaller(sucursalId, ssId);
                },
              ),
              onTap: () {
                setState(() {
                  _selectedTaller = {
                    'sucursal_id': sucursalId,
                    'servicio_sucursal_id': ssId,
                    'nombre': t['nombre'],
                  };
                });
                provider.selectTaller(sucursalId, ssId);
              },
            ),
          );
        }),
      ],
    );
  }

  Widget _buildStepResumen(FlujoClienteProvider provider) {
    final vehiculo = provider.misVehiculos.firstWhere((v) => v['id'] == _selectedVehiculoId, orElse: () => {});
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Confirmar Reporte', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 24),
        SectionCard(
          title: 'Detalles del Vehículo',
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Icon(Icons.directions_car_rounded, color: AppColors.primary),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${vehiculo['marca']?.toString().toUpperCase()} ${vehiculo['modelo']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text('Placa: ${vehiculo['placa']}', style: const TextStyle(fontSize: 13, color: AppColors.greyText)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: 'Descripción',
          padding: const EdgeInsets.all(16),
          child: Text(_descripcionController.text, style: const TextStyle(height: 1.5)),
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: 'Taller Destino',
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Icon(Icons.storefront_rounded, color: AppColors.primary),
              const SizedBox(width: 16),
              Expanded(
                child: Text(_selectedTaller?['nombre'] ?? '-', style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_rounded, color: AppColors.primary, size: 20),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Al confirmar, notificaremos al taller para que un técnico sea asignado a tu caso.',
                  style: TextStyle(fontSize: 12, color: AppColors.primary),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _enviarSolicitud(BuildContext context, FlujoClienteProvider provider) async {
    final auth = context.read<AuthProvider>();
    if (auth.usuarioId == null) {
      _showWarning('Error: Usuario no identificado');
      return;
    }

    final ok = await provider.reportarIncidente(
      clienteId: auth.usuarioId!,
      vehiculoId: _selectedVehiculoId!,
      descripcion: _descripcionController.text.trim(),
      lat: -17.7833,
      lng: -63.1821,
    );

    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Reporte enviado correctamente'),
          backgroundColor: AppColors.completed,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Error: ${provider.errorMessage ?? 'No se pudo enviar'}'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}
