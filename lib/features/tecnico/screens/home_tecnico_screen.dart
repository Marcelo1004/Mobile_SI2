import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/providers/flujo_tecnico_provider.dart';
import 'detalle_asignacion_screen.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../../shared/widgets/state_widgets.dart';

class HomeTecnicoScreen extends StatefulWidget {
  const HomeTecnicoScreen({super.key});

  @override
  State<HomeTecnicoScreen> createState() => _HomeTecnicoScreenState();
}

class _HomeTecnicoScreenState extends State<HomeTecnicoScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FlujoTecnicoProvider>().loadMisAsignaciones();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FlujoTecnicoProvider>();
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('VELTRA TÉCNICO'),
            Text(
              auth.userEmail ?? 'Asistencia Especializada',
              style: const TextStyle(fontSize: 12, color: AppColors.accent, fontWeight: FontWeight.normal),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => provider.loadMisAsignaciones(),
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => context.read<AuthProvider>().logout(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => provider.loadMisAsignaciones(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildAvailabilityCard(provider),
              const SizedBox(height: 32),
              
              if (provider.asignacionesEnCurso.isNotEmpty) ...[
                _sectionHeader('ASIGNACIONES EN CURSO', Icons.play_circle_outline_rounded, AppColors.inProgress),
                const SizedBox(height: 16),
                ...provider.asignacionesEnCurso.map((a) => _buildAsignacionCard(a, AppColors.inProgress)),
                const SizedBox(height: 32),
              ],

              _sectionHeader('SOLICITUDES PENDIENTES', Icons.assignment_late_outlined, AppColors.pending),
              const SizedBox(height: 16),
              if (provider.asignacionesPendientes.isEmpty)
                const EmptyStateWidget(
                  title: 'Sin pendientes',
                  message: 'No tienes nuevas asignaciones por el momento.',
                  icon: Icons.assignment_turned_in_rounded,
                )
              else
                ...provider.asignacionesPendientes.map((a) => _buildAsignacionCard(a, AppColors.pending)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(String text, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 12),
        Text(
          text,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w900,
            color: color,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }

  Widget _buildAvailabilityCard(FlujoTecnicoProvider provider) {
    final bool isDisponible = provider.tecnicoEstadoOperativo == 'disponible';
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDisponible ? AppColors.accent.withOpacity(0.2) : Colors.white.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isDisponible ? Icons.sensors_rounded : Icons.sensors_off_rounded,
              color: isDisponible ? AppColors.accent : Colors.white,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isDisponible ? 'ESTADO: DISPONIBLE' : 'ESTADO: NO DISPONIBLE',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Text(
                  isDisponible ? 'Listo para recibir reportes' : 'Fuera de servicio actualmente',
                  style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12),
                ),
              ],
            ),
          ),
          Transform.scale(
            scale: 0.9,
            child: Switch(
              value: isDisponible,
              activeColor: AppColors.accent,
              activeTrackColor: AppColors.accent.withOpacity(0.3),
              inactiveThumbColor: Colors.white70,
              inactiveTrackColor: Colors.white10,
              onChanged: (val) {
                provider.cambiarMiDisponibilidad(val ? 'disponible' : 'fuera_servicio');
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAsignacionCard(dynamic a, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        child: InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => DetalleAsignacionScreen(asignacionId: a.id)),
          ),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.assignment_rounded, color: color),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Asignación #${a.id}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          StatusBadge(status: a.estado.toString(), small: true),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Solicitud vinculada #${a.solicitudId}',
                        style: const TextStyle(fontSize: 13, color: AppColors.greyText),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: AppColors.greyText),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
