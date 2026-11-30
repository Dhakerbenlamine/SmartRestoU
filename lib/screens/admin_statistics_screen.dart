import 'package:flutter/material.dart';
import 'package:smart_restou/models/admin_statistics.dart';
import 'package:smart_restou/models/app_user.dart';
import 'package:smart_restou/services/api_service.dart';
import 'package:smart_restou/services/smart_resto_api.dart';

class AdminStatisticsScreen extends StatefulWidget {
  const AdminStatisticsScreen({
    super.key,
    required this.user,
    required this.api,
    required this.onLogout,
  });

  final AppUser user;
  final SmartRestoApi api;
  final VoidCallback onLogout;

  @override
  State<AdminStatisticsScreen> createState() => _AdminStatisticsScreenState();
}

class _AdminStatisticsScreenState extends State<AdminStatisticsScreen> {
  AdminStatistics? _statistics;
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final statistics = await widget.api.getAdminStatistics();
      if (mounted) setState(() => _statistics = statistics);
    } on ApiException catch (error) {
      if (mounted) setState(() => _loadError = error.message);
    } on FormatException catch (error) {
      if (mounted) {
        setState(
          () => _loadError = 'Réponse serveur invalide : ${error.message}',
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      children: [
        Row(
          children: [
            CircleAvatar(
              backgroundColor: primary,
              foregroundColor: Colors.white,
              child: const Text(
                'S',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 12),
            Text('SmartRestoU', style: theme.textTheme.titleLarge),
            const Spacer(),
            CircleAvatar(
              backgroundColor: primary.withValues(alpha: 0.1),
              foregroundColor: primary,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  widget.user.initials,
                  maxLines: 1,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Actualiser',
              onPressed: _isLoading ? null : _loadStatistics,
              icon: const Icon(Icons.refresh),
            ),
            PopupMenuButton<String>(
              onSelected: (_) => widget.onLogout(),
              itemBuilder: (context) => const [
                PopupMenuItem(
                  key: Key('statistics-logout'),
                  value: 'logout',
                  child: Text('Se déconnecter'),
                ),
              ],
              icon: const Icon(Icons.more_vert),
            ),
          ],
        ),
        const SizedBox(height: 28),
        Text('Statistiques', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(
          'Vue d’ensemble des comptes, menus et réservations.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: const Color(0xFF8992B3),
          ),
        ),
        const SizedBox(height: 20),
        if (_isLoading)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_loadError != null)
          _StatisticsLoadError(message: _loadError!, onRetry: _loadStatistics)
        else if (_statistics != null)
          _StatisticsGrid(statistics: _statistics!),
      ],
    );
  }
}

class _StatisticsLoadError extends StatelessWidget {
  const _StatisticsLoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      children: [
        Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: const Text('Réessayer'),
        ),
      ],
    ),
  );
}

class _StatisticsGrid extends StatelessWidget {
  const _StatisticsGrid({required this.statistics});

  final AdminStatistics statistics;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 700 ? 3 : 2;
        final spacing = 14.0;
        final cardWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            _StatisticsCard(
              width: cardWidth,
              title: 'Comptes utilisateurs',
              value: statistics.totalUsers,
              icon: Icons.people_outline,
            ),
            _StatisticsCard(
              width: cardWidth,
              title: 'Menus au total',
              value: statistics.totalMenus,
              icon: Icons.restaurant_menu,
            ),
            _StatisticsCard(
              width: cardWidth,
              title: 'Menus disponibles',
              value: statistics.availableMenus,
              icon: Icons.check_circle_outline,
            ),
            _StatisticsCard(
              width: cardWidth,
              title: 'Réservations',
              value: statistics.totalReservations,
              icon: Icons.event_note,
            ),
            _StatisticsCard(
              width: cardWidth,
              title: 'Confirmées',
              value: statistics.confirmedReservations,
              icon: Icons.event_available,
            ),
            _StatisticsCard(
              width: cardWidth,
              title: 'Repas terminés',
              value: statistics.completedReservations,
              icon: Icons.restaurant,
            ),
            _StatisticsCard(
              width: cardWidth,
              title: 'Annulées',
              value: statistics.cancelledReservations,
              icon: Icons.event_busy,
            ),
          ],
        );
      },
    );
  }
}

class _StatisticsCard extends StatelessWidget {
  const _StatisticsCard({
    required this.width,
    required this.title,
    required this.value,
    required this.icon,
  });

  final double width;
  final String title;
  final int value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    return SizedBox(
      width: width,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: primary.withValues(alpha: 0.1),
                foregroundColor: primary,
                child: Icon(icon, size: 20),
              ),
              const SizedBox(height: 14),
              Text(title, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 4),
              Text('$value', style: theme.textTheme.headlineMedium),
            ],
          ),
        ),
      ),
    );
  }
}
