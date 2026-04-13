// lib/views/admin/admin_screen.dart
// Basic admin panel for managing parking locations

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/app_theme.dart';
import '../../models/parking_location_model.dart';
import '../../providers/app_providers.dart';

class AdminScreen extends ConsumerWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final parkings = ref.watch(parkingLocationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddParkingDialog(context, ref),
            tooltip: 'Add Parking Location',
          ),
        ],
      ),
      body: parkings.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
        data: (list) => Column(
          children: [
            // Summary bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              color: AppTheme.primaryGreen.withValues(alpha: 0.08),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _statItem(theme, '${list.length}', 'Total Lots'),
                  _statItem(
                    theme,
                    '${list.where((p) => p.isAvailable).length}',
                    'Available',
                    color: AppTheme.availableColor,
                  ),
                  _statItem(
                    theme,
                    '${list.where((p) => !p.isAvailable).length}',
                    'Full',
                    color: AppTheme.occupiedColor,
                  ),
                  _statItem(
                    theme,
                    '${list.fold(0, (sum, p) => sum + p.availableSlots)}',
                    'Free Slots',
                    color: AppTheme.accentBlue,
                  ),
                ],
              ),
            ),
            // Location List
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: list.length,
                separatorBuilder: (context, index) => const SizedBox(height: 10),
                itemBuilder: (context, i) =>
                    _AdminParkingCard(parking: list[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statItem(ThemeData theme, String value, String label,
      {Color? color}) {
    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            color: color ?? AppTheme.primaryGreen,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(label, style: theme.textTheme.bodySmall),
      ],
    );
  }

  Future<void> _showAddParkingDialog(BuildContext context, WidgetRef ref) async {
    final nameCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    final latCtrl = TextEditingController();
    final lngCtrl = TextEditingController();
    final slotsCtrl = TextEditingController();
    final priceCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add Parking Location'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Name')),
              TextField(
                  controller: addressCtrl,
                  decoration: const InputDecoration(labelText: 'Address')),
              TextField(
                  controller: latCtrl,
                  decoration: const InputDecoration(labelText: 'Latitude'),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true)),
              TextField(
                  controller: lngCtrl,
                  decoration: const InputDecoration(labelText: 'Longitude'),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true)),
              TextField(
                  controller: slotsCtrl,
                  decoration: const InputDecoration(labelText: 'Total Slots'),
                  keyboardType: TextInputType.number),
              TextField(
                  controller: priceCtrl,
                  decoration: const InputDecoration(labelText: 'Price/Hour (KES)'),
                  keyboardType: TextInputType.number),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                final parking = ParkingLocationModel(
                  id: '',
                  name: nameCtrl.text,
                  address: addressCtrl.text,
                  latitude: double.parse(latCtrl.text),
                  longitude: double.parse(lngCtrl.text),
                  totalSlots: int.parse(slotsCtrl.text),
                  availableSlots: int.parse(slotsCtrl.text),
                  pricePerHour: double.parse(priceCtrl.text),
                );
                await ref.read(parkingServiceProvider).addParkingLocation(parking);
                if (!context.mounted) return;
                Navigator.pop(context);
              } catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: $e')),
                );
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

class _AdminParkingCard extends ConsumerWidget {
  final ParkingLocationModel parking;
  const _AdminParkingCard({required this.parking});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: parking.isAvailable
                      ? AppTheme.availableColor
                      : AppTheme.occupiedColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(parking.name, style: theme.textTheme.titleSmall),
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 18),
                onPressed: () =>
                    _showEditAvailabilityDialog(context, ref, parking),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(parking.address, style: theme.textTheme.bodySmall),
          const SizedBox(height: 12),
          Row(
            children: [
              _chip(theme, '${parking.availableSlots}/${parking.totalSlots} slots',
                  Icons.local_parking),
              const SizedBox(width: 8),
              _chip(theme, 'KES ${parking.pricePerHour.toInt()}/hr',
                  Icons.payments_outlined),
              const SizedBox(width: 8),
              _chip(theme,
                  '${(parking.occupancyRate * 100).toInt()}% full', Icons.pie_chart_outline),
            ],
          ),
          const SizedBox(height: 12),
          // Availability slider
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Occupancy: ${(parking.occupancyRate * 100).toInt()}%',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: parking.occupancyRate,
                  backgroundColor: AppTheme.primaryGreen.withValues(alpha: 0.15),
                  valueColor: AlwaysStoppedAnimation(
                    parking.occupancyRate > 0.8
                        ? AppTheme.occupiedColor
                        : parking.occupancyRate > 0.6
                            ? AppTheme.reservedColor
                            : AppTheme.availableColor,
                  ),
                  minHeight: 6,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chip(ThemeData theme, String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: theme.textTheme.bodySmall?.color),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontSize: 11)),
        ],
      ),
    );
  }

  Future<void> _showEditAvailabilityDialog(
      BuildContext context, WidgetRef ref, ParkingLocationModel parking) async {
    int slots = parking.availableSlots;

    await showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(parking.name),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Update available slots:'),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed:
                        slots > 0 ? () => setState(() => slots--) : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text(
                    '$slots / ${parking.totalSlots}',
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w700),
                  ),
                  IconButton(
                    onPressed: slots < parking.totalSlots
                        ? () => setState(() => slots++)
                        : null,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                await ref
                    .read(parkingServiceProvider)
                    .updateParkingAvailability(parking.id, slots);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Update'),
            ),
          ],
        ),
      ),
    );
  }
}
