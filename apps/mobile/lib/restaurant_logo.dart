import 'package:flutter/material.dart';
import 'api_client.dart';

class RestaurantLogo extends StatelessWidget {
  const RestaurantLogo({
    super.key,
    required this.name,
    this.api,
    this.path,
    this.private = false,
  });
  final String name;
  final ApiClient? api;
  final String? path;
  final bool private;

  @override
  Widget build(BuildContext context) {
    final initials = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .take(2)
        .map((word) => word.characters.first)
        .join()
        .toUpperCase();
    Widget fallback() => Center(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            initials.isEmpty ? '?' : initials,
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: Color(0xFF222222),
            ),
          ),
        ),
      ),
    );
    final validPath =
        path != null &&
        RegExp(
          r'^/(restaurant-onboarding/logos/[^/?#]+|catalog/restaurants/[^/?#]+/logo/[^/?#]+)$',
        ).hasMatch(path!);
    return Semantics(
      label: '$name logo',
      image: true,
      child: ExcludeSemantics(
        child: ColoredBox(
          color: Colors.white,
          child: api == null || !validPath
              ? fallback()
              : Image.network(
                  api!.imageUrl(path!),
                  headers: private ? api!.imageHeaders : const {},
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => fallback(),
                  loadingBuilder: (context, child, loading) =>
                      loading == null ? child : fallback(),
                ),
        ),
      ),
    );
  }
}
