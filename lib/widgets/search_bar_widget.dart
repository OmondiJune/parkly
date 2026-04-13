// lib/widgets/search_bar_widget.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/app_theme.dart';
import '../models/parking_location_model.dart';
import '../providers/app_providers.dart';

class ParkingSearchBar extends ConsumerStatefulWidget {
  final Function(ParkingLocationModel) onParkingSelected;
  const ParkingSearchBar({super.key, required this.onParkingSelected});

  @override
  ConsumerState<ParkingSearchBar> createState() => _ParkingSearchBarState();
}

class _ParkingSearchBarState extends ConsumerState<ParkingSearchBar> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  bool _showResults = false;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filtered = ref.watch(filteredParkingProvider);

    return Column(
      children: [
        // Search Input
        Container(
          decoration: BoxDecoration(
            color: theme.cardTheme.color,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: TextField(
            controller: _controller,
            focusNode: _focusNode,
            decoration: InputDecoration(
              hintText: 'Search parking in Nairobi...',
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _controller.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _controller.clear();
                        ref.read(searchQueryProvider.notifier).state = '';
                        setState(() => _showResults = false);
                      },
                    )
                  : null,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
            onChanged: (v) {
              ref.read(searchQueryProvider.notifier).state = v;
              setState(() => _showResults = v.isNotEmpty);
            },
            onTap: () {
              if (_controller.text.isNotEmpty) {
                setState(() => _showResults = true);
              }
            },
          ),
        ),

        // Search Results Dropdown
        if (_showResults)
          Container(
            margin: const EdgeInsets.only(top: 4),
            constraints: const BoxConstraints(maxHeight: 280),
            decoration: BoxDecoration(
              color: theme.cardTheme.color,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: filtered.when(
              data: (list) {
                if (list.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(
                        child: Text('No parking locations found')),
                  );
                }
                return ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: list.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1, indent: 56),
                  itemBuilder: (context, i) {
                    final parking = list[i];
                    return ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: (parking.isAvailable
                                  ? AppTheme.availableColor
                                  : AppTheme.occupiedColor)
                              .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.local_parking,
                          color: parking.isAvailable
                              ? AppTheme.availableColor
                              : AppTheme.occupiedColor,
                          size: 18,
                        ),
                      ),
                      title: Text(parking.name,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(
                        '${parking.availableSlots} slots • KES ${parking.currentPrice.toInt()}/hr',
                        style: const TextStyle(fontSize: 12),
                      ),
                      onTap: () {
                        _controller.text = parking.name;
                        _focusNode.unfocus();
                        setState(() => _showResults = false);
                        widget.onParkingSelected(parking);
                      },
                    );
                  },
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, stack) => const Padding(
                padding: EdgeInsets.all(20),
                child: Text('Error loading results'),
              ),
            ),
          ),
      ],
    );
  }
}

// lib/widgets/active_booking_banner.dart



// lib/widgets/shimmer_loading.dart


