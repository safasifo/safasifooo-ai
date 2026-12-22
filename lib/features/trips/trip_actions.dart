import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../data/export.dart';
import '../../domain/models.dart';
import '../../domain/trip_data.dart';
import '../../platform/files.dart';
import '../../widgets/components.dart';
import '../map/map_style.dart';

Future<void> showExportSheet(BuildContext context, TripData d) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ExportSheet(d),
    );

class _ExportSheet extends ConsumerStatefulWidget {
  const _ExportSheet(this.d);
  final TripData d;
  @override
  ConsumerState<_ExportSheet> createState() => _ExportSheetState();
}

class _ExportSheetState extends ConsumerState<_ExportSheet> {
  String? _busy;

  Future<void> _run(
    String name,
    String mime,
    Future<Uint8List> Function(TripExporter) make,
  ) async {
    if (_busy != null) return;
    setState(() => _busy = name);
    final box = context.findRenderObject() as RenderBox?;
    try {
      final ex = TripExporter(
        widget.d,
        ref.read(settingsProvider).filter,
        attribution: [
          mapAttribution,
          if (widget.d.summary.isDemo) widget.d.summary.sourceNote ?? '',
        ].join('. '),
      );
      final bytes = await make(ex);
      await FileStore.share(
        name,
        bytes,
        mime: mime,
        origin: box == null
            ? null
            : box.localToGlobal(Offset.zero) & const Size(200, 40),
      );
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = null);
      showMessage(
        context,
        'The export could not be finished. Your trip is unchanged.',
      );
    }
  }

  static Future<Uint8List> _font() async => (await rootBundle.load(
    'assets/fonts/Figtree.ttf',
  )).buffer.asUint8List();

  @override
  Widget build(BuildContext context) {
    final slug = widget.d.summary.title
        .toLowerCase()
        .replaceAll(RegExp('[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    final base = slug.isEmpty ? 'trip' : slug;
    Uint8List text(String s) => Uint8List.fromList(utf8.encode(s));
    final f = ref.watch(settingsProvider);
    final n = widget.d.observations.where(f.filter.accepts).length;
    final rows =
        <
          (
            IconData,
            String,
            String,
            String,
            String,
            Future<Uint8List> Function(TripExporter),
          )
        >[
          (
            Icons.folder_zip_rounded,
            'Complete package',
            'ZIP with route, objects, telemetry, report and field guide',
            '$base.zip',
            'application/zip',
            (e) async => e.zip(fontBytes: await _font()),
          ),
          (
            Icons.route_rounded,
            'Route',
            'GeoJSON for ArcGIS Pro and QGIS',
            '$base-route.geojson',
            'application/geo+json',
            (e) async => text(e.routeGeoJson()),
          ),
          (
            Icons.place_rounded,
            'Objects',
            'GeoJSON points, placed where the phone was',
            '$base-observations.geojson',
            'application/geo+json',
            (e) async => text(e.observationsGeoJson()),
          ),
          (
            Icons.edit_location_alt_rounded,
            'Reviewed assets',
            'GeoJSON points that you placed by hand',
            '$base-reviewed.geojson',
            'application/geo+json',
            (e) async => text(e.reviewedGeoJson()),
          ),
          (
            Icons.gps_fixed_rounded,
            'GPS track',
            'GPX 1.1 with separate segments at gaps',
            '$base.gpx',
            'application/gpx+xml',
            (e) async => text(e.gpx()),
          ),
          (
            Icons.table_chart_rounded,
            'Objects table',
            'CSV, one row per object',
            '$base-observations.csv',
            'text/csv',
            (e) async => text(e.observationsCsv()),
          ),
          (
            Icons.picture_as_pdf_rounded,
            'Report',
            'PDF summary with coverage and limits',
            '$base.pdf',
            'application/pdf',
            (e) async => e.pdf(fontBytes: await _font()),
          ),
        ];
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .82,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          children: [
            const Text('Export', style: SText.title),
            const SizedBox(height: 6),
            Text(
              '$n objects at ${(f.minConfidence * 100).round()}% confidence or higher. '
              'Files contain exact locations, so share them with care.',
              style: SText.small,
            ),
            const SizedBox(height: 14),
            for (final r in rows)
              Pressable(
                label: '${r.$2}. ${r.$3}',
                onTap: _busy == null ? () => _run(r.$4, r.$5, r.$6) : null,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 26,
                        height: 26,
                        child: _busy == r.$4
                            ? const CircularProgressIndicator(strokeWidth: 2.5)
                            : Icon(r.$1, color: SColors.teal),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r.$2, style: SText.body),
                            Text(r.$3, style: SText.caption),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Rename, retry, export and delete for one trip.
Future<void> showTripMenu(
  BuildContext context,
  WidgetRef ref,
  TripSummary t,
) async {
  final running = ref.read(processorProvider).containsKey(t.id);
  final canAnalyse =
      !t.isDemo &&
      t.mode == TripMode.video &&
      ref.read(surveyServiceProvider).isSupported;
  final choice = await showModalBottomSheet<String>(
    context: context,
    builder: (sheet) {
      Widget row(String id, IconData i, String l, {bool red = false}) =>
          Pressable(
            label: l,
            onTap: () => Navigator.pop(sheet, id),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
              child: Row(
                children: [
                  Icon(i, color: red ? SColors.red : SColors.teal),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      l,
                      style: SText.body.copyWith(
                        color: red ? SColors.red : SColors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
      return SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              row('export', Icons.ios_share_rounded, 'Export'),
              if (!t.isDemo) row('rename', Icons.edit_rounded, 'Rename'),
              if (running)
                row('cancel', Icons.stop_circle_outlined, 'Stop analysis')
              else if (canAnalyse)
                row(
                  'analyse',
                  Icons.auto_awesome_rounded,
                  t.analysis == AnalysisState.failed
                      ? 'Retry analysis'
                      : 'Analyse again',
                ),
              if (!t.isDemo)
                row('delete', Icons.delete_rounded, 'Delete', red: true),
            ],
          ),
        ),
      );
    },
  );
  if (choice == null || !context.mounted) return;
  final repo = ref.read(repositoryProvider);
  final proc = ref.read(processorProvider.notifier);
  switch (choice) {
    case 'export':
      final d = await repo.loadTrip(t.id);
      if (d != null && context.mounted) await showExportSheet(context, d);
    case 'rename':
      final name = await askText(context, 'Rename trip', t.title);
      if (name != null) {
        await repo.rename(t.id, name);
        ref.invalidate(tripProvider(t.id));
      }
    case 'analyse':
      proc.analyse(t.id);
    case 'cancel':
      await proc.cancel(t.id);
    case 'delete':
      final ok = await confirm(
        context,
        title: 'Delete "${t.title}"?',
        body: 'The recording, its photos and all results are removed from this '
            'iPhone. This cannot be undone.',
        action: 'Delete',
      );
      if (ok) await proc.delete(t.id);
  }
}

Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: SColors.surface,
        title: Text(title, style: SText.heading),
        content: Text(body, style: SText.small),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(action, style: const TextStyle(color: SColors.red)),
          ),
        ],
      ),
    ) ??
    false;

Future<String?> askText(
  BuildContext context,
  String title,
  String initial, {
  String action = 'Save',
}) async {
  final c = TextEditingController(text: initial);
  final r = await showDialog<String>(
    context: context,
    builder: (x) => AlertDialog(
      backgroundColor: SColors.surface,
      title: Text(title, style: SText.heading),
      content: TextField(
        controller: c,
        autofocus: true,
        maxLength: 80,
        textCapitalization: TextCapitalization.sentences,
        onSubmitted: (v) => Navigator.pop(x, v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(x),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(x, c.text),
          child: Text(action),
        ),
      ],
    ),
  );
  final v = r?.trim();
  return v == null || v.isEmpty ? null : v;
}
