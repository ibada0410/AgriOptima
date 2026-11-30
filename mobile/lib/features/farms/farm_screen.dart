/// Add or edit a farm: drop a pin (or use GPS), name it, enter the area.
library;

import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../core/units.dart';
import '../../models/models.dart';
import '../../state/providers.dart';
import '../../widgets/common.dart';
import '../../widgets/map.dart';

enum LocationProblem { off, denied, failed }

class LocationFailure implements Exception {
  const LocationFailure(this.problem);
  final LocationProblem problem;
}

/// Asks for permission and returns the current position.
Future<LatLng> deviceLocation() async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) throw const LocationFailure(LocationProblem.off);
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      throw const LocationFailure(LocationProblem.denied);
    }
    final position = await _currentPosition();
    return LatLng(position.latitude, position.longitude);
  } on LocationFailure {
    rethrow;
  } catch (_) {
    throw const LocationFailure(LocationProblem.failed);
  }
}

/// The quick (Google) location first. On Android it needs the user to switch on "location
/// accuracy"; if they say no, or it gives nothing, the phone's own GPS is used instead.
Future<Position> _currentPosition() async {
  try {
    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(timeLimit: Duration(seconds: 15)),
    );
  } catch (_) {
    if (defaultTargetPlatform != TargetPlatform.android) rethrow;
    return Geolocator.getCurrentPosition(
      locationSettings: AndroidSettings(forceLocationManager: true, timeLimit: const Duration(seconds: 40)),
    );
  }
}

final locationProvider = Provider<Future<LatLng> Function()>((ref) => deviceLocation);

class FarmScreen extends ConsumerStatefulWidget {
  const FarmScreen({super.key, this.farm});

  final Farm? farm;

  @override
  ConsumerState<FarmScreen> createState() => _FarmScreenState();
}

class _FarmScreenState extends ConsumerState<FarmScreen> {
  final _form = GlobalKey<FormState>();
  final _map = MapController();
  late final _name = TextEditingController(text: widget.farm?.name ?? '');
  final _area = TextEditingController();
  late LatLng? _pin = widget.farm == null ? null : LatLng(widget.farm!.lat, widget.farm!.lon);
  bool _busy = false;
  bool _locating = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    final farm = widget.farm;
    if (farm != null) {
      final value = areaFromAcres(farm.acreage, ref.read(settingsProvider).areaUnit);
      _area.text = value.toStringAsFixed(value == value.roundToDouble() ? 0 : 2);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _area.dispose();
    _map.dispose();
    super.dispose();
  }

  Future<void> _locate() async {
    final l = context.l10n;
    setState(() {
      _locating = true;
      _message = null;
    });
    try {
      final point = await ref.read(locationProvider)();
      if (!mounted) return;
      setState(() => _pin = point);
      _map.move(point, 14);
    } on LocationFailure catch (e) {
      if (!mounted) return;
      setState(
        () => _message = switch (e.problem) {
          LocationProblem.off => l.locationOff,
          LocationProblem.denied => l.locationDenied,
          LocationProblem.failed => l.locationFailed,
        },
      );
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _save() async {
    final l = context.l10n;
    final valid = _form.currentState!.validate();
    final pin = _pin;
    if (pin == null) setState(() => _message = l.pickLocation);
    if (!valid || pin == null) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final unit = ref.read(settingsProvider).areaUnit;
      final saved = await ref
          .read(repositoryProvider)
          .saveFarm(
            id: widget.farm?.id,
            name: _name.text.trim(),
            lat: double.parse(pin.latitude.toStringAsFixed(6)),
            lon: double.parse(pin.longitude.toStringAsFixed(6)),
            acreage: areaToAcres(parseNumber(_area.text)!, unit),
          );
      await ref.read(selectedFarmIdProvider.notifier).select(saved.id);
      ref.invalidate(farmsProvider);
      if (mounted) context.canPop() ? context.pop() : context.go('/home');
    } catch (e) {
      if (mounted) setState(() => _message = errorText(l, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final unit = ref.watch(settingsProvider.select((s) => s.areaUnit));
    final pin = _pin;
    return AgriScaffold(
      title: widget.farm == null ? l.addFarm : l.editFarm,
      body: Form(
        key: _form,
        child: PageList(
          children: [
            Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(l.tapMap)),
            SizedBox(
              height: mapHeight(context, 320),
              child: AgriMap(
                key: const Key('farm-map'),
                controller: _map,
                center: pin ?? punjabCentre,
                zoom: pin == null ? 6.2 : 13,
                onTap: (point) => setState(() {
                  _pin = point;
                  _message = null;
                }),
                layers: [
                  if (pin != null) MarkerLayer(markers: [pinMarker(pin)]),
                ],
              ),
            ),
            if (pin != null)
              Text(
                '${pin.latitude.toStringAsFixed(4)}, ${pin.longitude.toStringAsFixed(4)}',
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.center,
                style: context.text.bodySmall,
              ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const Key('use-gps'),
              onPressed: _locating ? null : _locate,
              icon: _locating
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 3))
                  : const Icon(Icons.my_location),
              label: Text(l.useMyLocation),
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('farm-name'),
              controller: _name,
              maxLength: 120,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: l.farmName, counterText: ''),
              validator: (v) => (v ?? '').trim().isEmpty ? l.fieldRequired : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              key: const Key('farm-area'),
              controller: _area,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: l.farmArea(unit == AreaUnit.acre ? l.acre : l.hectare)),
              validator: (v) {
                final value = parseNumber(v ?? '');
                if (value == null) return l.invalidNumber;
                return value > 0 ? null : l.mustBePositive;
              },
            ),
            const SizedBox(height: 16),
            if (_message != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  _message!,
                  key: const Key('farm-message'),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.colors.error),
                ),
              ),
            FilledButton.icon(
              key: const Key('save-farm'),
              onPressed: _busy ? null : _save,
              icon: const Icon(Icons.save_outlined),
              label: Text(l.saveFarm),
            ),
          ],
        ),
      ),
    );
  }
}
