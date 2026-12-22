import 'dart:convert';

import 'package:flutter/services.dart';

import '../../domain/geo.dart';

/// A bundled offline area.
class MapRegion {
  const MapRegion(this.id, this.name, this.bounds);
  final String id;
  final String name;
  final GeoBounds bounds;
}

const mapRegions = [
  MapRegion('dubai', 'Dubai', GeoBounds(55.00, 25.00, 55.45, 25.34)),
  MapRegion('toronto', 'Vaughan, Ontario', GeoBounds(-79.505, 43.765, -79.43, 43.822)),
];

const mapAttribution = '© OpenStreetMap contributors, Overture Maps Foundation';

class MapLabel {
  const MapLabel(this.text, this.point, this.minZoom, this.kind);
  final String text;
  final GeoPoint point;
  final double minZoom;
  final String kind;
}

/// Style and labels built once from bundled data. No network source exists in
/// the style, so the map behaves the same offline.
class BaseMap {
  const BaseMap(this.styleJson, this.labels);
  final String styleJson;
  final List<MapLabel> labels;

  static const land = '#0A2436';
  static const water = '#0E3A50';

  static Future<BaseMap> load(AssetBundle b) async {
    final sources = <String, Object>{};
    final layers = <Object>[
      {
        'id': 'background',
        'type': 'background',
        'paint': {'background-color': land},
      },
    ];
    final labels = <MapLabel>[];
    for (final r in mapRegions) {
      final areas = jsonDecode(await b.loadString('assets/maps/${r.id}_areas.geojson'));
      final roads = jsonDecode(await b.loadString('assets/maps/${r.id}_roads.geojson'));
      sources['${r.id}-areas'] = {'type': 'geojson', 'data': areas, 'tolerance': 0.3};
      sources['${r.id}-roads'] = {'type': 'geojson', 'data': roads, 'tolerance': 0.3};
      for (final l in jsonDecode(await b.loadString('assets/maps/${r.id}_labels.json')) as List) {
        labels.add(
          MapLabel(
            l['n'] as String,
            GeoPoint((l['lon'] as num).toDouble(), (l['lat'] as num).toDouble()),
            (l['z'] as num).toDouble(),
            l['k'] as String,
          ),
        );
      }
      layers.addAll([
        {
          'id': '${r.id}-park',
          'type': 'fill',
          'source': '${r.id}-areas',
          'filter': ['==', ['get', 'k'], 'park'],
          'paint': {'fill-color': '#0D3138'},
        },
        {
          'id': '${r.id}-water',
          'type': 'fill',
          'source': '${r.id}-areas',
          'filter': ['==', ['get', 'k'], 'water'],
          'paint': {'fill-color': water},
        },
        {
          'id': '${r.id}-shore',
          'type': 'line',
          'source': '${r.id}-areas',
          'filter': ['==', ['get', 'k'], 'water'],
          'paint': {'line-color': '#2F5F75', 'line-width': 0.8},
        },
        {
          'id': '${r.id}-stream',
          'type': 'line',
          'source': '${r.id}-areas',
          'filter': ['==', ['get', 'k'], 'stream'],
          'paint': {'line-color': water, 'line-width': 2},
        },
        _road(r.id, 4, '#35505F', [10, .25, 13, .8, 16, 5]),
        _road(r.id, 3, '#46606F', [10, .4, 13, 1.3, 16, 7]),
        _road(r.id, 2, '#5A7482', [10, .7, 13, 1.8, 16, 9]),
        _road(r.id, 1, '#6F8894', [9, .8, 13, 2.2, 16, 10]),
        _road(r.id, 0, '#8599A4', [9, 1, 13, 2.8, 16, 11]),
      ]);
    }
    return BaseMap(
      jsonEncode({
        'version': 8,
        'name': 'Safasifooo Night',
        'sources': sources,
        'layers': layers,
      }),
      labels,
    );
  }

  static Object _road(String region, int level, String color, List<num> w) => {
    'id': '$region-road-$level',
    'type': 'line',
    'source': '$region-roads',
    'filter': ['==', ['get', 'l'], level],
    'layout': {'line-cap': 'round', 'line-join': 'round'},
    'paint': {
      'line-color': color,
      'line-width': ['interpolate', ['exponential', 1.5], ['zoom'], ...w],
    },
  };

  static bool covers(GeoPoint p) => mapRegions.any((r) => r.bounds.contains(p));
}
