import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/providers.dart';
import '../../models/place.dart';
import '../../services/location.dart';
import '../../theme/tokens.dart';
import '../widgets.dart';

class NearChoice {
  const NearChoice({required this.lat, required this.lng, this.label});

  final double lat;
  final double lng;
  final String? label;
}

Future<NearChoice?> showNearSheet(BuildContext context) =>
    showModalBottomSheet<NearChoice>(context: context, isScrollControlled: true, builder: (_) => const NearSheet());

class NearSheet extends ConsumerStatefulWidget {
  const NearSheet({super.key});

  @override
  ConsumerState<NearSheet> createState() => _NearSheetState();
}

class _NearSheetState extends ConsumerState<NearSheet> {
  String? _busyLabel;
  String? _error;

  bool get _busy => _busyLabel != null;

  Future<void> _run(Future<NearChoice?> Function() action) async {
    setState(() {
      _busyLabel = 'finding you…';
      _error = null;
    });
    try {
      final choice = await action();
      if (choice != null && mounted) Navigator.pop(context, choice);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error is LocationFailure ? error.message : 'could not get location.';
      });
    } finally {
      if (mounted) setState(() => _busyLabel = null);
    }
  }

  Future<void> _here() {
    return _run(() async {
      final position = await LocationService.current();
      if (!mounted) return null;
      if (position == null) {
        throw const LocationFailure('location is off. enable it to add a near trigger.');
      }
      return NearChoice(lat: position.latitude, lng: position.longitude, label: 'here');
    });
  }

  Future<void> _savePlace() async {
    final name = await _askName();
    if (name == null || !mounted) return;
    await _run(() async {
      final position = await LocationService.current();
      if (!mounted) return null;
      if (position == null) {
        throw const LocationFailure('location is off. enable it to save a place.');
      }
      final place = Place(id: const Uuid().v4(), name: name, lat: position.latitude, lng: position.longitude);
      await ref.read(placeControllerProvider.notifier).add(place);
      if (!mounted) return null;
      return NearChoice(lat: place.lat, lng: place.lng, label: place.name);
    });
  }

  Future<String?> _askName() async {
    var name = '';
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('name this place'),
        content: TextField(
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'home, campus, gym…'),
          onChanged: (value) => name = value,
          onSubmitted: (value) => Navigator.pop(context, value.trim()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('cancel')),
          TextButton(onPressed: () => Navigator.pop(context, name.trim()), child: const Text('save')),
        ],
      ),
    );
    return result == null || result.isEmpty ? null : result;
  }

  @override
  Widget build(BuildContext context) {
    final colors = OiyaColors.of(context);
    final places = ref.watch(placeControllerProvider);
    return SheetBody(
      children: [
        Text('near where?', style: OiyaType.display(colors)),
        const SizedBox(height: OiyaSpace.md),
        if (_busy) ...[Text(_busyLabel!, style: OiyaType.meta(colors)), const SizedBox(height: OiyaSpace.xs)],
        SheetRow(title: 'where i am', subtitle: 'drop a pin here', onTap: _busy ? null : _here),
        for (final place in places)
          SheetRow(
            title: place.name,
            subtitle: 'saved place',
            onTap: _busy
                ? null
                : () => Navigator.pop(context, NearChoice(lat: place.lat, lng: place.lng, label: place.name)),
          ),
        SheetRow(title: 'save this place', subtitle: 'name where you are', onTap: _busy ? null : _savePlace),
        if (_error != null) ...[const SizedBox(height: OiyaSpace.sm), Text(_error!, style: OiyaType.body(colors))],
        const SizedBox(height: OiyaSpace.md),
        Text("near alerts need 'allow all the time' location.", style: OiyaType.meta(colors)),
      ],
    );
  }
}
