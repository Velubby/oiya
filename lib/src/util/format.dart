import 'dart:math' as math;

import '../models/oiya.dart';
import '../models/trigger.dart';

const _months = ['jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec'];

const _weekdays = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];

String ageLabel(DateTime createdAt, {DateTime? now}) {
  final elapsed = (now ?? DateTime.now()).difference(createdAt);
  if (elapsed.inMinutes < 1) return 'now';
  if (elapsed.inHours < 1) return '${elapsed.inMinutes}m';
  if (elapsed.inDays < 1) return '${elapsed.inHours}h';
  if (elapsed.inDays < 7) return '${elapsed.inDays}d';
  return '${(elapsed.inDays / 7).floor()}w';
}

String expiryLabel(DateTime expiresAt, {DateTime? now}) {
  final left = expiresAt.difference(now ?? DateTime.now());
  if (left.isNegative) return 'expired';
  if (left.inMinutes < 60) return '${math.max(1, left.inMinutes)}m';
  if (left.inHours < 24) return '${left.inHours}h';
  return '${left.inDays}d';
}

String distanceLabel(double meters) {
  if (meters < 1000) return '${meters.round()} m';
  return '${(meters / 1000).toStringAsFixed(1)} km';
}

String clockLabel(DateTime at) => '${at.hour.toString().padLeft(2, '0')}:${at.minute.toString().padLeft(2, '0')}';

String timeLabel(DateTime at, {DateTime? now}) {
  final current = now ?? DateTime.now();
  final day = DateTime(at.year, at.month, at.day);
  final today = DateTime(current.year, current.month, current.day);
  final delta = day.difference(today).inDays;
  if (delta == 0) return 'today ${clockLabel(at)}';
  if (delta == 1) return 'tomorrow ${clockLabel(at)}';
  return '${at.day} ${_months[at.month - 1]} ${clockLabel(at)}';
}

String absoluteLabel(DateTime at) =>
    '${_weekdays[at.weekday - 1]} ${at.day} ${_months[at.month - 1]} · ${clockLabel(at)}';

String triggerText(Trigger trigger) {
  if (trigger is TimeTrigger) return 'when · ${timeLabel(trigger.at)}';
  if (trigger is NearTrigger) return 'near · ${trigger.label ?? 'here'}';
  return '';
}

String metaLabel(Oiya oiya, {DateTime? now}) {
  final current = now ?? DateTime.now();
  final bits = <String>[ageLabel(oiya.createdAt, now: current)];
  final near = oiya.nearTrigger;
  final time = oiya.timeTrigger;
  if (near != null) {
    bits.add(near.label == null ? 'near here' : 'near ${near.label}');
  } else if (time != null) {
    bits.add(timeLabel(time.at));
  } else if (oiya.hasLocation) {
    bits.add('place saved');
  }
  if (oiya.expiresAt != null && oiya.isActiveAt(current)) {
    bits.add('${expiryLabel(oiya.expiresAt!, now: current)} left');
  }
  return bits.join(' · ');
}

double distanceMeters(double lat1, double lng1, double lat2, double lng2) {
  const earth = 6371000.0;
  final dLat = _radians(lat2 - lat1);
  final dLng = _radians(lng2 - lng1);
  final a =
      math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(_radians(lat1)) * math.cos(_radians(lat2)) * math.sin(dLng / 2) * math.sin(dLng / 2);
  return earth * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
}

double _radians(double degrees) => degrees * math.pi / 180;
