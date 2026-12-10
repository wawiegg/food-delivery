import 'package:flutter/material.dart';
import 'api_client.dart';
import 'brand.dart';
import 'restaurant_cover.dart';
import 'restaurant_logo.dart';

class RestaurantTile extends StatelessWidget {
  const RestaurantTile({
    super.key,
    required this.restaurant,
    required this.saved,
    required this.onSave,
    required this.onTap,
    this.api,
  });
  final Map<String, dynamic> restaurant;
  final bool saved;
  final VoidCallback onSave, onTap;
  final ApiClient? api;

  String get id => restaurant['id'] as String;
  String get name => restaurantDisplayName(id, restaurant['name'] as String);
  String get address =>
      restaurantDisplayAddress(id, restaurant['address'] as String);
  String get status =>
      restaurant['isOpen'] == true ? 'Open now' : 'Currently closed';
  String? get distance {
    final value = restaurant['distanceMetres'];
    if (value is! num || !value.isFinite || value < 0) return null;
    return value < 1000
        ? '${value.round()} m away'
        : '${(value / 1000).toStringAsFixed(1)} km away';
  }

  void location(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (sheetContext) => SingleChildScrollView(
      padding: AppBrand.pageInsets(sheetContext),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          Text(address),
          if (restaurant['latitude'] is num &&
              restaurant['longitude'] is num) ...[
            const SizedBox(height: 12),
            Text(
              'Pickup coordinates: ${(restaurant['latitude'] as num).toStringAsFixed(5)}, ${(restaurant['longitude'] as num).toStringAsFixed(5)}',
            ),
          ],
          const SizedBox(height: 20),
          TextButton(
            onPressed: () => Navigator.pop(sheetContext),
            child: const Text('Close location'),
          ),
        ],
      ),
    ),
  );

  void details(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (sheetContext) => SingleChildScrollView(
      padding: AppBrand.pageInsets(sheetContext),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(name, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Text(status),
          if (distance != null) ...[const SizedBox(height: 8), Text(distance!)],
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () {
              Navigator.pop(sheetContext);
              onTap();
            },
            icon: const Icon(Icons.restaurant_menu),
            label: const Text('View menu'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.pop(sheetContext);
              onSave();
            },
            icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
            label: Text(saved ? 'Unsave restaurant' : 'Save restaurant'),
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: () {
              Navigator.pop(sheetContext);
              location(context);
            },
            icon: const Icon(Icons.location_on_outlined),
            label: const Text('View location'),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            child: Column(
              children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: Container(
                    clipBehavior: Clip.antiAlias,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: colors.outline.withValues(alpha: .45),
                      ),
                    ),
                    child: RestaurantLogo(
                      api: api,
                      name: name,
                      path: restaurant['logoUrl'] as String?,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 40 * scale,
                  child: Center(
                    child: Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          status,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        TextButton(
          onPressed: () => details(context),
          child: const Text('Details'),
        ),
      ],
    );
  }
}
