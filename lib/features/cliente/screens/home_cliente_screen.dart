import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/providers/flujo_cliente_provider.dart';
import 'historial_cliente_screen.dart';
import 'reportar_incidente_screen.dart';
import 'seguimiento_solicitud_screen.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/custom_cards.dart';
import '../../../shared/widgets/status_badge.dart';

class HomeClienteScreen extends StatefulWidget {
  const HomeClienteScreen({super.key});

  @override
  State<HomeClienteScreen> createState() => _HomeClienteScreenState();
}

class _HomeClienteScreenState extends State<HomeClienteScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FlujoClienteProvider>().loadMisSolicitudes();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final provider = context.watch<FlujoClienteProvider>();
    final activas = provider.solicitudesActivas;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('VELTRA'),
            Text(
              auth.userEmail ?? 'Asistencia Vehicular',
              style: const TextStyle(fontSize: 12, color: AppColors.accent, fontWeight: FontWeight.normal),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => provider.loadMisSolicitudes(),
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Cerrar sesión',
            onPressed: () => context.read<AuthProvider>().logout(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => provider.loadMisSolicitudes(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome / Summary Header
              _buildHeader(auth),
              const SizedBox(height: 24),

              // Active Request Section
              if (activas.isNotEmpty) ...[
                Text(
                  'Solicitud en curso',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.primary),
                ),
                const SizedBox(height: 12),
                _buildActiveSolicitudCard(context, activas.first),
                const SizedBox(height: 24),
              ],

              // Services Section
              Text(
                'Servicios',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.primary),
              ),
              const SizedBox(height: 12),

              ActionCard(
                icon: Icons.add_alert_rounded,
                iconColor: Colors.orange,
                title: 'Reportar Incidente',
                subtitle: 'Solicita asistencia técnica inmediata',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ReportarIncidenteScreen()),
                ),
              ),
              const SizedBox(height: 12),

              ActionCard(
                icon: Icons.history_rounded,
                iconColor: AppColors.primary,
                title: 'Mis Solicitudes',
                subtitle: 'Historial y estado de reportes',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HistorialClienteScreen()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(AuthProvider auth) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: AppColors.accent,
                child: Icon(Icons.person, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Hola,',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    Text(
                      auth.userEmail?.split('@').first ?? 'Usuario',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(color: Colors.white24),
          const SizedBox(height: 12),
          const Row(
            children: [
              Icon(Icons.verified_user_rounded, color: AppColors.accent, size: 16),
              SizedBox(width: 8),
              Text(
                'Tu cuenta está activa y protegida',
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActiveSolicitudCard(BuildContext context, dynamic sol) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.accent, width: 1),
      ),
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => SeguimientoSolicitudScreen(solicitudId: sol.id)),
        ),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  StatusBadge(status: sol.estado.toString()),
                  Text(
                    '#${sol.id}',
                    style: const TextStyle(color: AppColors.greyText, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                sol.descripcion ?? 'Sin descripción',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              const Row(
                children: [
                  Icon(Icons.location_on_rounded, size: 16, color: Colors.redAccent),
                  SizedBox(width: 6),
                  Text(
                    'Ver seguimiento en vivo',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  Spacer(),
                  Icon(Icons.chevron_right_rounded, color: AppColors.primary),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
