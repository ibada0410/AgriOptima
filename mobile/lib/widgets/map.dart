/// OpenStreetMap base map (no API key). Tests override [tileProviderProvider].
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../core/config.dart';

/// Returns null to use flutter_map's network tiles.
final tileProviderProvider = Provider<TileProvider Function()?>((ref) => null);

/// Centre of Punjab.
const LatLng punjabCentre = LatLng(30.9, 72.7);

/// Maps pan with a finger drag, so on small phones they must leave enough of the
/// page uncovered to scroll past them.
double mapHeight(BuildContext context, double preferred) =>
    math.min(preferred, MediaQuery.sizeOf(context).height * 0.4);

class AgriMap extends ConsumerWidget {
  const AgriMap({
    super.key,
    this.center = punjabCentre,
    this.zoom = 6.2,
    this.layers = const [],
    this.onTap,
    this.controller,
    this.fit,
  });

  final LatLng center;
  final double zoom;
  final List<Widget> layers;
  final ValueChanged<LatLng>? onTap;
  final MapController? controller;
  final List<LatLng>? fit; // zoom to show all of these

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tiles = ref.watch(tileProviderProvider);
    final points = fit;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: FlutterMap(
        mapController: controller,
        options: MapOptions(
          initialCenter: center,
          initialZoom: zoom,
          initialCameraFit: points == null || points.length < 2
              ? null
              : CameraFit.bounds(
                  bounds: LatLngBounds.fromPoints(points),
                  padding: const EdgeInsets.all(36),
                  maxZoom: 13,
                ),
          minZoom: 4,
          maxZoom: 17,
          interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
          onTap: onTap == null ? null : (_, point) => onTap!(point),
        ),
        children: [
          TileLayer(urlTemplate: osmTileUrl, userAgentPackageName: appUserAgent, tileProvider: tiles?.call()),
          ...layers,
          const Align(
            alignment: Alignment.bottomRight,
            child: ColoredBox(
              color: Color(0xCCFFFFFF),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                child: Text(
                  '© OpenStreetMap contributors',
                  textDirection: TextDirection.ltr,
                  style: TextStyle(fontSize: 10, color: Colors.black87),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Marker pinMarker(LatLng point, {IconData icon = Icons.location_on, Color color = Colors.red}) => Marker(
  point: point,
  width: 44,
  height: 44,
  alignment: Alignment.topCenter,
  child: Icon(
    icon,
    color: color,
    size: 40,
    shadows: const [Shadow(blurRadius: 4, color: Colors.black38)],
  ),
);
