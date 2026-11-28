import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../data/providers.dart';
import '../models/oiya.dart';
import '../models/trigger.dart';
import '../services/geofences.dart';
import '../services/notifications.dart';
import '../services/photos.dart';
import '../theme/tokens.dart';
import '../util/format.dart';
import 'permissions.dart';
import 'sheets/near_sheet.dart';
import 'sheets/time_sheet.dart';
import 'widgets.dart';

class CaptureCard extends ConsumerStatefulWidget {
  const CaptureCard({super.key});

  @override
  ConsumerState<CaptureCard> createState() => _CaptureCardState();
}

class _CaptureCardState extends ConsumerState<CaptureCard> {
  final _note = TextEditingController();
  String? _photo;
  DateTime? _when;
  NearTrigger? _near;
  bool _saving = false;
  bool _kept = false;

  @override
  void dispose() {
    _note.dispose();
    if (!_kept && _photo != null) unawaited(Photos.delete(_photo));
    super.dispose();
  }

  void _say(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _takePhoto() async {
    try {
      final path = await Photos.take();
      if (!mounted || path == null) return;
      final old = _photo;
      setState(() => _photo = path);
      _kept = false;
      await Photos.delete(old);
    } catch (_) {
      if (mounted) _say('camera unavailable.');
    }
  }

  void _removePhoto() {
    final path = _photo;
    setState(() => _photo = null);
    unawaited(Photos.delete(path));
  }

  Future<void> _pickTime() async {
    final at = await showTimeSheet(context);
    if (at != null && mounted) setState(() => _when = at);
  }

  Future<void> _pickNear() async {
    final choice = await showNearSheet(context);
    if (choice == null || !mounted) return;
    setState(() {
      _near = NearTrigger(lat: choice.lat, lng: choice.lng, label: choice.label);
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    final note = _note.text.trim();
    final when = _when;
    final near = _near;
    final photo = _photo;
    if (note.isEmpty && photo == null && when == null && near == null) {
      _say('add a thought or a photo.');
      return;
    }

    setState(() => _saving = true);
    if (when != null) await Notifications.requestPermission();
    final oiya = Oiya(
      id: const Uuid().v4(),
      note: note.isEmpty ? null : note,
      photoPath: photo,
      lat: near?.lat,
      lng: near?.lng,
      createdAt: DateTime.now(),
      triggers: [if (when != null) TimeTrigger(when), ?near],
    );
    _kept = true;
    await ref.read(oiyaControllerProvider.notifier).add(oiya);
    if (!mounted) return;
    setState(() {
      _saving = false;
      _kept = false;
      _note.clear();
      _photo = null;
      _when = null;
      _near = null;
    });
    if (near != null) {
      final granted = await ensureNearPermission(context);
      if (granted) await Geofences.register(oiya);
    }
    if (!mounted) return;
    _say(when == null ? 'caught.' : 'caught. back ${timeLabel(when)}.');
  }

  @override
  Widget build(BuildContext context) {
    final colors = OiyaColors.of(context);
    final photo = _photo;
    final when = _when;
    final near = _near;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (photo != null) ...[PhotoBox(path: photo, size: 56), const SizedBox(width: OiyaSpace.md)],
            Expanded(
              child: TextField(
                controller: _note,
                minLines: 1,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                style: OiyaType.note(colors),
                decoration: const InputDecoration(hintText: "what shouldn't you forget?"),
              ),
            ),
          ],
        ),
        const SizedBox(height: OiyaSpace.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Wrap(
                spacing: OiyaSpace.xs,
                runSpacing: OiyaSpace.xs,
                children: [
                  Pill(
                    label: photo == null ? 'photo' : 'retake',
                    onTap: _takePhoto,
                    onClear: photo == null ? null : _removePhoto,
                  ),
                  Pill(
                    label: when == null ? 'time' : timeLabel(when),
                    active: when != null,
                    onTap: _pickTime,
                    onClear: when == null ? null : () => setState(() => _when = null),
                  ),
                  Pill(
                    label: near == null ? 'near' : near.label ?? 'here',
                    active: near != null,
                    onTap: _pickNear,
                    onClear: near == null ? null : () => setState(() => _near = null),
                  ),
                ],
              ),
            ),
            const SizedBox(width: OiyaSpace.sm),
            SizedBox(
              height: 38,
              child: FilledButton(
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(66, 38),
                  padding: const EdgeInsets.symmetric(horizontal: OiyaSpace.md),
                ),
                child: Text('oiya!', style: OiyaType.mono(colors, size: 12, color: colors.canvas)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
