import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/oiya.dart';
import '../services/location.dart';
import '../theme/tokens.dart';
import '../util/format.dart';
import '../util/geo_uri.dart';
import 'widgets.dart';

class FindSection extends StatefulWidget {
  const FindSection({super.key, required this.oiya});

  final Oiya oiya;

  @override
  State<FindSection> createState() => _FindSectionState();
}

class _FindSectionState extends State<FindSection> {
  late Future<Position?> _position = LocationService.peek();

  Future<void> _navigate() async {
    final oiya = widget.oiya;
    try {
      final opened = await launchUrl(geoUri(oiya.lat!, oiya.lng!), mode: LaunchMode.externalApplication);
      if (!opened && mounted) _say('no maps app found.');
    } catch (_) {
      if (mounted) _say('no maps app found.');
    }
  }

  void _say(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    final colors = OiyaColors.of(context);
    final oiya = widget.oiya;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Hairline(),
        const SizedBox(height: OiyaSpace.md),
        FutureBuilder<Position?>(
          future: _position,
          builder: (context, snapshot) {
            final position = snapshot.data;
            final error = snapshot.error;
            final distance = position == null
                ? null
                : distanceMeters(position.latitude, position.longitude, oiya.lat!, oiya.lng!);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const MonoLabel('find'),
                    const Spacer(),
                    if (distance != null) Text(distanceLabel(distance), style: OiyaType.label(colors)),
                  ],
                ),
                const SizedBox(height: OiyaSpace.sm),
                if (snapshot.connectionState == ConnectionState.waiting)
                  Text('finding you…', style: OiyaType.meta(colors))
                else if (position == null) ...[
                  Text(error is LocationFailure ? error.message : 'location is off.', style: OiyaType.body(colors)),
                  const SizedBox(height: OiyaSpace.xs),
                  TextButton(
                    onPressed: () => setState(() => _position = LocationService.current()),
                    child: const Text('enable location'),
                  ),
                ] else ...[
                  Text(
                    distance! < 300 ? "you're close." : '${distanceLabel(distance)} away.',
                    style: OiyaType.display(colors),
                  ),
                  const SizedBox(height: OiyaSpace.sm),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(onPressed: _navigate, child: const Text('navigate')),
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}
