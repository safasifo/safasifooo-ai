import 'dart:math' as math;

/// WGS 84 coordinate in decimal degrees.
class GeoPoint {
  const GeoPoint(this.lon, this.lat);
  final double lon;
  final double lat;

  bool get isValid =>
      lon.isFinite &&
      lat.isFinite &&
      lon >= -180 &&
      lon <= 180 &&
      lat >= -90 &&
      lat <= 90;

  @override
  bool operator ==(Object other) =>
      other is GeoPoint && other.lon == lon && other.lat == lat;
  @override
  int get hashCode => Object.hash(lon, lat);
  @override
  String toString() => 'GeoPoint($lon, $lat)';
}

const double _earthRadiusM = 6371008.8;
double _rad(double d) => d * math.pi / 180;

/// Wraps a longitude difference into [-180, 180).
double wrapLonDelta(double d) => (d + 540) % 360 - 180;

/// Great-circle distance in metres on the mean Earth sphere.
double distanceM(GeoPoint a, GeoPoint b) {
  final dLat = _rad(b.lat - a.lat);
  final dLon = _rad(wrapLonDelta(b.lon - a.lon));
  final h =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(_rad(a.lat)) *
          math.cos(_rad(b.lat)) *
          math.pow(math.sin(dLon / 2), 2);
  return 2 * _earthRadiusM * math.asin(math.min(1, math.sqrt(h)));
}

/// Interpolates between two nearby points. The segments handled here are at
/// most a few seconds of driving, so a local linear blend is well within a
/// millimetre of the geodesic.
GeoPoint lerpPoint(GeoPoint a, GeoPoint b, double f) {
  final lon = a.lon + wrapLonDelta(b.lon - a.lon) * f;
  final wrapped = lon > 180 ? lon - 360 : (lon < -180 ? lon + 360 : lon);
  return GeoPoint(wrapped, a.lat + (b.lat - a.lat) * f);
}

/// Interpolates a compass course in degrees along its shortest arc.
double lerpCourse(double a, double b, double f) =>
    (a + wrapLonDelta(b - a) * f + 360) % 360;

/// Initial bearing from [a] to [b] in degrees clockwise from true north.
double bearingDeg(GeoPoint a, GeoPoint b) {
  final dLon = _rad(wrapLonDelta(b.lon - a.lon));
  final la = _rad(a.lat), lb = _rad(b.lat);
  final y = math.sin(dLon) * math.cos(lb);
  final x =
      math.cos(la) * math.sin(lb) -
      math.sin(la) * math.cos(lb) * math.cos(dLon);
  return (math.atan2(y, x) * 180 / math.pi + 360) % 360;
}

/// Closest point on segment a-b to [p], measured on a local metric plane.
({double fraction, double distanceM}) projectOnSegment(
  GeoPoint p,
  GeoPoint a,
  GeoPoint b,
) {
  final kx = math.cos(_rad(p.lat)) * _rad(1) * _earthRadiusM;
  final ky = _rad(1) * _earthRadiusM;
  final ax = wrapLonDelta(a.lon - p.lon) * kx, ay = (a.lat - p.lat) * ky;
  final bx = wrapLonDelta(b.lon - p.lon) * kx, by = (b.lat - p.lat) * ky;
  final dx = bx - ax, dy = by - ay;
  final len2 = dx * dx + dy * dy;
  final f = len2 == 0 ? 0.0 : (-(ax * dx + ay * dy) / len2).clamp(0.0, 1.0);
  final cx = ax + dx * f, cy = ay + dy * f;
  return (fraction: f, distanceM: math.sqrt(cx * cx + cy * cy));
}

class GeoBounds {
  const GeoBounds(this.west, this.south, this.east, this.north);
  final double west, south, east, north;

  static GeoBounds? of(Iterable<GeoPoint> points) {
    double? w, s, e, n;
    for (final p in points) {
      w = w == null ? p.lon : math.min(w, p.lon);
      e = e == null ? p.lon : math.max(e, p.lon);
      s = s == null ? p.lat : math.min(s, p.lat);
      n = n == null ? p.lat : math.max(n, p.lat);
    }
    return w == null ? null : GeoBounds(w, s!, e!, n!);
  }

  bool contains(GeoPoint p) =>
      p.lon >= west && p.lon <= east && p.lat >= south && p.lat <= north;
  GeoPoint get center => GeoPoint((west + east) / 2, (south + north) / 2);
}
