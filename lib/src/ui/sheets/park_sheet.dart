import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:uuid/uuid.dart';

import '../../data/providers.dart';
import '../../models/oiya.dart';
import '../../models/trigger.dart';
import '../../services/geofences.dart';
import '../../services/location.dart';
import '../../services/photos.dart';
import '../../theme/tokens.dart';
import '../permissions.dart';
import '../widgets.dart';

Future<bool> showParkSheet(BuildContext context) async =>
    await showModalBottomSheet<bool>(context: context, isScrollControlled: true, builder: (_) => const ParkSheet()) ??
    false;

class ParkSheet extends ConsumerStatefulWidget {
  const ParkSheet({super.key});

  @override
  ConsumerState<ParkSheet> createState() => _ParkSheetState();
}

class _ParkSheetState extends ConsumerState<ParkSheet> {
  final _level = TextEditingController();
  Position? _position;
  String? _photo;
  String? _error;
  String? _busyLabel;
  bool _saved = false;

  bool get _busy => _busyLabel != null;

  @override
  void initState() {
    super.initState();
    _locate();
  }

  @override
  void dispose() {
    _level.dispose();
    if (!_saved) Photos.delete(_photo);
    super.dispose();
  }

  Future<void> _run(String label, Future<void> Function() action) async {
    setState(() {
      _busyLabel = label;
      _error = null;
    });
    try {
      await action();
    } catch (error) {
      if (mounted) setState(() => _error = error is LocationFailure ? error.message : 'could not get location.');
    } finally {
      if (mounted) setState(() => _busyLabel = null);
    }
  }

  Future<void> _locate() => _run('finding you…', () async {
    final position = await LocationService.current();
    if (mounted) setState(() => _position = position);
  });

  Future<void> _retake() => _run('opening camera…', () async {
    final path = await Photos.take();
    if (!mounted || path == null) return;
    final old = _photo;
    setState(() => _photo = path);
    if (old != null) Photos.delete(old);
  });

  Future<void> _park() async {
    if (_busy) return;
    setState(() => _busyLabel = 'parking…');
    try {
      var photo = _photo;
      if (photo == null) {
        photo = await Photos.take();
        if (photo == null) {
          if (mounted) setState(() => _busyLabel = null);
          return;
        }
        if (!mounted) return;
        setState(() => _photo = photo);
      }
      final position = _position ?? await LocationService.current();
      if (!mounted) return;
      if (position == null) {
        setState(() {
          _busyLabel = null;
          _error = 'location is off. enable it to park.';
        });
        return;
      }
      final now = DateTime.now();
      final level = _level.text.trim();
      final oiya = Oiya(
        id: const Uuid().v4(),
        level: level.isEmpty ? null : level,
        photoPath: photo,
        lat: position.latitude,
        lng: position.longitude,
        accuracyM: position.accuracy,
        createdAt: now,
        expiresAt: now.add(const Duration(hours: 24)),
        triggers: [NearTrigger(lat: position.latitude, lng: position.longitude, radiusM: 200)],
      );
      await ref.read(oiyaControllerProvider.notifier).add(oiya);
      _saved = true;
      if (!mounted) return;
      try {
        if (await ensureNearPermission(context)) await Geofences.register(oiya);
      } catch (_) {}
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busyLabel = null;
        _error = error is LocationFailure ? error.message : 'could not park.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = OiyaColors.of(context);
    final accuracy = _position?.accuracy;
    return SheetBody(
      children: [
        Text('park here', style: OiyaType.display(colors)),
        const SizedBox(height: OiyaSpace.xs),
        Text('a photo and your spot. 24 hours.', style: OiyaType.body(colors)),
        const SizedBox(height: OiyaSpace.lg),
        Row(
          children: [
            PhotoBox(path: _photo, size: 72),
            const SizedBox(width: OiyaSpace.md),
            TextButton(onPressed: _busy ? null : _retake, child: Text(_photo == null ? 'take a photo' : 'retake')),
          ],
        ),
        const SizedBox(height: OiyaSpace.md),
        Text('level or zone (optional)', style: OiyaType.label(colors)),
        TextField(
          controller: _level,
          style: OiyaType.note(colors),
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(hintText: 'L2, row c…'),
        ),
        const SizedBox(height: OiyaSpace.md),
        if (_position == null && _busy)
          Text(_busyLabel!, style: OiyaType.mono(colors, color: colors.muted))
        else if (_position == null)
          Row(
            children: [
              Text('location off', style: OiyaType.meta(colors)),
              const SizedBox(width: OiyaSpace.sm),
              TextButton(onPressed: _locate, child: const Text('try again')),
            ],
          )
        else
          Text('±${accuracy!.round()} m', style: OiyaType.mono(colors, color: colors.muted)),
        if (accuracy != null && accuracy > 50) Text('rough signal. the photo helps.', style: OiyaType.meta(colors)),
        if (_error != null) ...[const SizedBox(height: OiyaSpace.sm), Text(_error!, style: OiyaType.body(colors))],
        const SizedBox(height: OiyaSpace.lg),
        FilledButton(
          onPressed: _busy || _position == null ? null : _park,
          child: Text(_busyLabel ?? (_photo == null ? 'photo & park' : 'park')),
        ),
      ],
    );
  }
}
