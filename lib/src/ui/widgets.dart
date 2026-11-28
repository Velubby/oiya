import 'dart:io';

import 'package:flutter/material.dart';

import '../theme/tokens.dart';

class Hairline extends StatelessWidget {
  const Hairline({super.key, this.soft = false});

  final bool soft;

  @override
  Widget build(BuildContext context) {
    final colors = OiyaColors.of(context);
    return Container(height: 1, color: soft ? colors.ruleSoft : colors.rule);
  }
}

class MonoLabel extends StatelessWidget {
  const MonoLabel(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = OiyaColors.of(context);
    return Text(text.toUpperCase(), style: OiyaType.label(colors).copyWith(color: color));
  }
}

class PhotoBox extends StatelessWidget {
  const PhotoBox({super.key, required this.path, this.size = 48});

  final String? path;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = OiyaColors.of(context);
    final file = path;
    if (file == null) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(border: Border.all(color: colors.ruleSoft)),
        alignment: Alignment.center,
        child: Icon(Icons.image_outlined, size: size * .36, color: colors.muted),
      );
    }
    return Image.file(
      File(file),
      width: size,
      height: size,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => Container(width: size, height: size, color: colors.ruleSoft),
    );
  }
}

class Pill extends StatelessWidget {
  const Pill({super.key, required this.label, this.active = false, this.onTap, this.onClear});

  final String label;
  final bool active;
  final VoidCallback? onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final colors = OiyaColors.of(context);
    final fg = active ? colors.canvas : colors.inkSoft;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.fromLTRB(
          OiyaSpace.sm,
          OiyaSpace.xs,
          onClear == null ? OiyaSpace.sm : OiyaSpace.xs,
          OiyaSpace.xs,
        ),
        decoration: BoxDecoration(
          color: active ? colors.ink : null,
          border: Border.all(color: active ? colors.ink : colors.rule),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: OiyaType.mono(colors, color: fg)),
            if (onClear != null) ...[
              const SizedBox(width: OiyaSpace.xs),
              GestureDetector(
                onTap: onClear,
                child: Icon(Icons.close, size: 13, color: fg),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class SheetBody extends StatelessWidget {
  const SheetBody({super.key, required this.children, this.bottom = OiyaSpace.lg});

  final List<Widget> children;
  final double bottom;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        OiyaSpace.lg,
        OiyaSpace.lg,
        OiyaSpace.lg,
        bottom + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: children),
    ),
  );
}

class SheetRow extends StatelessWidget {
  const SheetRow({super.key, required this.title, this.subtitle, this.onTap});

  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = OiyaColors.of(context);
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: OiyaSpace.md),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: colors.ruleSoft)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: OiyaType.rowTitle(colors)),
                  if (subtitle != null) ...[const SizedBox(height: 2), Text(subtitle!, style: OiyaType.meta(colors))],
                ],
              ),
            ),
            if (onTap != null) Text('→', style: OiyaType.mono(colors, color: colors.muted)),
          ],
        ),
      ),
    );
  }
}
