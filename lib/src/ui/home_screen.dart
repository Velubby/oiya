import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';
import '../models/oiya.dart';
import '../theme/tokens.dart';
import 'capture_card.dart';
import 'detail_screen.dart';
import 'oiya_row.dart';
import 'sheets/park_sheet.dart';
import 'widgets.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _openPending());
  }

  void _openPending() {
    if (!mounted) return;
    final id = ref.read(pendingOiyaProvider);
    if (id == null) return;
    if (!ref.read(oiyaControllerProvider).any((oiya) => oiya.id == id)) return;
    ref.read(pendingOiyaProvider.notifier).state = null;
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => DetailScreen(id: id)));
  }

  Future<void> _park() async {
    final saved = await showParkSheet(context);
    if (!mounted || !saved) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("parked. find it when you're close.")));
  }

  Future<void> _done(String id) async {
    final controller = ref.read(oiyaControllerProvider.notifier);
    await controller.complete(id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('done.'),
        persist: false,
        action: SnackBarAction(label: 'undo', onPressed: () => controller.restore(id)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = OiyaColors.of(context);
    final items = ref.watch(activeOiyasProvider);

    ref.listen<String?>(pendingOiyaProvider, (_, next) {
      if (next != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _openPending());
      }
    });
    ref.listen<List<Oiya>>(oiyaControllerProvider, (_, _) {
      if (ref.read(pendingOiyaProvider) != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _openPending());
      }
    });

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(OiyaSpace.lg, OiyaSpace.md, OiyaSpace.lg, OiyaSpace.xxl),
          children: [
            Row(
              children: [
                Text('oiya', style: OiyaType.wordmark(colors)),
                const Spacer(),
                TextButton(onPressed: _park, child: const Text('park')),
              ],
            ),
            const SizedBox(height: OiyaSpace.section),
            if (items.isEmpty) ...[
              MonoLabel('a thought, a photo, a place'),
              const SizedBox(height: OiyaSpace.sm),
              Text('catch it now.\nget it back later.', style: OiyaType.hero(colors)),
              const SizedBox(height: OiyaSpace.md),
              Text('private. offline. on your phone.', style: OiyaType.body(colors)),
              const SizedBox(height: OiyaSpace.xl),
            ] else ...[
              const MonoLabel('catch'),
              const SizedBox(height: OiyaSpace.sm),
            ],
            const CaptureCard(),
            const SizedBox(height: OiyaSpace.section),
            Row(
              children: [const MonoLabel('open'), const Spacer(), MonoLabel(items.length.toString().padLeft(2, '0'))],
            ),
            const SizedBox(height: OiyaSpace.xs),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: OiyaSpace.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('nothing on your mind.', style: OiyaType.rowTitle(colors).copyWith(color: colors.muted)),
                    const SizedBox(height: OiyaSpace.xs),
                    Text('caught things show up here.', style: OiyaType.meta(colors)),
                  ],
                ),
              )
            else
              for (var index = 0; index < items.length; index++) ...[
                OiyaRow(
                  index: index + 1,
                  oiya: items[index],
                  onTap: () => Navigator.of(
                    context,
                  ).push(MaterialPageRoute<void>(builder: (_) => DetailScreen(id: items[index].id))),
                  onDone: () => _done(items[index].id),
                ),
                if (index < items.length - 1) const Hairline(soft: true),
              ],
          ],
        ),
      ),
    );
  }
}
