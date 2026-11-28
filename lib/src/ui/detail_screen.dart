import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';
import '../models/oiya.dart';
import '../theme/tokens.dart';
import '../util/format.dart';
import 'find_section.dart';
import 'widgets.dart';

class DetailScreen extends ConsumerWidget {
  const DetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = OiyaColors.of(context);
    final oiya = ref.watch(oiyaControllerProvider).where((item) => item.id == id).firstOrNull;

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: Text('oiya', style: OiyaType.wordmark(colors)),
      ),
      body: oiya == null
          ? Center(
              child: Text('gone.', style: OiyaType.display(colors).copyWith(color: colors.muted)),
            )
          : _Detail(oiya: oiya),
    );
  }
}

class _Detail extends ConsumerWidget {
  const _Detail({required this.oiya});

  final Oiya oiya;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = OiyaColors.of(context);
    final photo = oiya.photoPath;
    final hasPhoto = photo != null && File(photo).existsSync();
    final expires = oiya.expiresAt;
    final expiry = expires == null
        ? null
        : oiya.isExpired
        ? absoluteLabel(expires)
        : '${absoluteLabel(expires)} · ${expiryLabel(expires)} left';

    return ListView(
      padding: const EdgeInsets.fromLTRB(OiyaSpace.lg, OiyaSpace.md, OiyaSpace.lg, OiyaSpace.xxl),
      children: [
        MonoLabel(oiya.isExpired ? 'expired' : 'open'),
        const SizedBox(height: OiyaSpace.sm),
        Text(oiya.title, style: OiyaType.display(colors)),
        const SizedBox(height: OiyaSpace.xs),
        Text('caught ${absoluteLabel(oiya.createdAt)}', style: OiyaType.meta(colors)),
        if (hasPhoto) ...[
          const SizedBox(height: OiyaSpace.lg),
          Image.file(
            File(photo),
            width: double.infinity,
            height: 280,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        ],
        const SizedBox(height: OiyaSpace.xl),
        if (oiya.level != null) _meta(context, 'level', oiya.level!),
        for (final trigger in oiya.triggers) _meta(context, 'returns', triggerText(trigger)),
        if (expiry != null) _meta(context, 'expires', expiry),
        if (oiya.accuracyM != null) _meta(context, 'gps', '±${oiya.accuracyM!.round()} m'),
        if (oiya.hasLocation) ...[const SizedBox(height: OiyaSpace.lg), FindSection(oiya: oiya)],
        if (expires != null && oiya.isActive) ...[
          const SizedBox(height: OiyaSpace.xl),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(onPressed: () => _extend(context, ref), child: const Text('still here')),
          ),
          const SizedBox(height: OiyaSpace.xs),
          Text('adds 24 hours.', style: OiyaType.meta(colors)),
        ],
        const SizedBox(height: OiyaSpace.xl),
        FilledButton(onPressed: () => _done(context, ref), child: const Text('done')),
      ],
    );
  }

  Future<void> _extend(BuildContext context, WidgetRef ref) async {
    await ref.read(oiyaControllerProvider.notifier).extend(oiya.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('24 more hours.')));
  }

  Future<void> _done(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final controller = ref.read(oiyaControllerProvider.notifier);
    await controller.complete(oiya.id);
    if (!context.mounted) return;
    navigator.pop();
    messenger.showSnackBar(
      SnackBar(
        content: const Text('done.'),
        persist: false,
        action: SnackBarAction(label: 'undo', onPressed: () => controller.restore(oiya.id)),
      ),
    );
  }

  Widget _meta(BuildContext context, String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: OiyaSpace.xs),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 72, child: MonoLabel(label)),
        Expanded(child: Text(value, style: OiyaType.body(OiyaColors.of(context)))),
      ],
    ),
  );
}
