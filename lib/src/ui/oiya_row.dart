import 'dart:io';

import 'package:flutter/material.dart';

import '../models/oiya.dart';
import '../theme/tokens.dart';
import '../util/format.dart';
import 'widgets.dart';

class OiyaRow extends StatelessWidget {
  const OiyaRow({super.key, required this.index, required this.oiya, required this.onTap, required this.onDone});

  final int index;
  final Oiya oiya;
  final VoidCallback onTap;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final colors = OiyaColors.of(context);
    final photo = oiya.photoPath;
    final hasPhoto = photo != null && File(photo).existsSync();
    return Dismissible(
      key: ValueKey(oiya.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDone(),
      background: Container(
        color: colors.ink,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: OiyaSpace.lg),
        child: Text('done', style: OiyaType.mono(colors, size: 12, color: colors.canvas)),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: OiyaSpace.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (hasPhoto)
                PhotoBox(path: photo, size: 44)
              else
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(border: Border.all(color: colors.ruleSoft)),
                  child: Text(index.toString().padLeft(2, '0'), style: OiyaType.mono(colors, color: colors.muted)),
                ),
              const SizedBox(width: OiyaSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(oiya.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: OiyaType.rowTitle(colors)),
                    const SizedBox(height: OiyaSpace.xxs),
                    Text(metaLabel(oiya), style: OiyaType.meta(colors)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
