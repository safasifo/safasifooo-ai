// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'db.dart';

// ignore_for_file: type=lint
class $TripsTable extends Trips with TableInfo<$TripsTable, TripRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TripsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedUtcUsMeta = const VerificationMeta(
    'startedUtcUs',
  );
  @override
  late final GeneratedColumn<int> startedUtcUs = GeneratedColumn<int>(
    'started_utc_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _analysisStateMeta = const VerificationMeta(
    'analysisState',
  );
  @override
  late final GeneratedColumn<String> analysisState = GeneratedColumn<String>(
    'analysis_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _durationUsMeta = const VerificationMeta(
    'durationUs',
  );
  @override
  late final GeneratedColumn<int> durationUs = GeneratedColumn<int>(
    'duration_us',
    aliasedName,
    false,
    check: () => ComparableExpr(durationUs).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _distanceMMeta = const VerificationMeta(
    'distanceM',
  );
  @override
  late final GeneratedColumn<double> distanceM = GeneratedColumn<double>(
    'distance_m',
    aliasedName,
    false,
    check: () => ComparableExpr(distanceM).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isDemoMeta = const VerificationMeta('isDemo');
  @override
  late final GeneratedColumn<bool> isDemo = GeneratedColumn<bool>(
    'is_demo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_demo" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _activeRunIdMeta = const VerificationMeta(
    'activeRunId',
  );
  @override
  late final GeneratedColumn<String> activeRunId = GeneratedColumn<String>(
    'active_run_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _settingsJsonMeta = const VerificationMeta(
    'settingsJson',
  );
  @override
  late final GeneratedColumn<String> settingsJson = GeneratedColumn<String>(
    'settings_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _sourceNoteMeta = const VerificationMeta(
    'sourceNote',
  );
  @override
  late final GeneratedColumn<String> sourceNote = GeneratedColumn<String>(
    'source_note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _thumbnailPathMeta = const VerificationMeta(
    'thumbnailPath',
  );
  @override
  late final GeneratedColumn<String> thumbnailPath = GeneratedColumn<String>(
    'thumbnail_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    mode,
    title,
    startedUtcUs,
    state,
    analysisState,
    durationUs,
    distanceM,
    isDemo,
    activeRunId,
    settingsJson,
    sourceNote,
    thumbnailPath,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trip';
  @override
  VerificationContext validateIntegrity(
    Insertable<TripRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('started_utc_us')) {
      context.handle(
        _startedUtcUsMeta,
        startedUtcUs.isAcceptableOrUnknown(
          data['started_utc_us']!,
          _startedUtcUsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startedUtcUsMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('analysis_state')) {
      context.handle(
        _analysisStateMeta,
        analysisState.isAcceptableOrUnknown(
          data['analysis_state']!,
          _analysisStateMeta,
        ),
      );
    }
    if (data.containsKey('duration_us')) {
      context.handle(
        _durationUsMeta,
        durationUs.isAcceptableOrUnknown(data['duration_us']!, _durationUsMeta),
      );
    }
    if (data.containsKey('distance_m')) {
      context.handle(
        _distanceMMeta,
        distanceM.isAcceptableOrUnknown(data['distance_m']!, _distanceMMeta),
      );
    }
    if (data.containsKey('is_demo')) {
      context.handle(
        _isDemoMeta,
        isDemo.isAcceptableOrUnknown(data['is_demo']!, _isDemoMeta),
      );
    }
    if (data.containsKey('active_run_id')) {
      context.handle(
        _activeRunIdMeta,
        activeRunId.isAcceptableOrUnknown(
          data['active_run_id']!,
          _activeRunIdMeta,
        ),
      );
    }
    if (data.containsKey('settings_json')) {
      context.handle(
        _settingsJsonMeta,
        settingsJson.isAcceptableOrUnknown(
          data['settings_json']!,
          _settingsJsonMeta,
        ),
      );
    }
    if (data.containsKey('source_note')) {
      context.handle(
        _sourceNoteMeta,
        sourceNote.isAcceptableOrUnknown(data['source_note']!, _sourceNoteMeta),
      );
    }
    if (data.containsKey('thumbnail_path')) {
      context.handle(
        _thumbnailPathMeta,
        thumbnailPath.isAcceptableOrUnknown(
          data['thumbnail_path']!,
          _thumbnailPathMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TripRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TripRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      startedUtcUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_utc_us'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      analysisState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}analysis_state'],
      )!,
      durationUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_us'],
      )!,
      distanceM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}distance_m'],
      )!,
      isDemo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_demo'],
      )!,
      activeRunId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}active_run_id'],
      ),
      settingsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}settings_json'],
      )!,
      sourceNote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_note'],
      ),
      thumbnailPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumbnail_path'],
      ),
    );
  }

  @override
  $TripsTable createAlias(String alias) {
    return $TripsTable(attachedDatabase, alias);
  }
}

class TripRow extends DataClass implements Insertable<TripRow> {
  final String id;
  final String mode;
  final String title;
  final int startedUtcUs;
  final String state;
  final String analysisState;
  final int durationUs;
  final double distanceM;
  final bool isDemo;
  final String? activeRunId;
  final String settingsJson;
  final String? sourceNote;
  final String? thumbnailPath;
  const TripRow({
    required this.id,
    required this.mode,
    required this.title,
    required this.startedUtcUs,
    required this.state,
    required this.analysisState,
    required this.durationUs,
    required this.distanceM,
    required this.isDemo,
    this.activeRunId,
    required this.settingsJson,
    this.sourceNote,
    this.thumbnailPath,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['mode'] = Variable<String>(mode);
    map['title'] = Variable<String>(title);
    map['started_utc_us'] = Variable<int>(startedUtcUs);
    map['state'] = Variable<String>(state);
    map['analysis_state'] = Variable<String>(analysisState);
    map['duration_us'] = Variable<int>(durationUs);
    map['distance_m'] = Variable<double>(distanceM);
    map['is_demo'] = Variable<bool>(isDemo);
    if (!nullToAbsent || activeRunId != null) {
      map['active_run_id'] = Variable<String>(activeRunId);
    }
    map['settings_json'] = Variable<String>(settingsJson);
    if (!nullToAbsent || sourceNote != null) {
      map['source_note'] = Variable<String>(sourceNote);
    }
    if (!nullToAbsent || thumbnailPath != null) {
      map['thumbnail_path'] = Variable<String>(thumbnailPath);
    }
    return map;
  }

  TripsCompanion toCompanion(bool nullToAbsent) {
    return TripsCompanion(
      id: Value(id),
      mode: Value(mode),
      title: Value(title),
      startedUtcUs: Value(startedUtcUs),
      state: Value(state),
      analysisState: Value(analysisState),
      durationUs: Value(durationUs),
      distanceM: Value(distanceM),
      isDemo: Value(isDemo),
      activeRunId: activeRunId == null && nullToAbsent
          ? const Value.absent()
          : Value(activeRunId),
      settingsJson: Value(settingsJson),
      sourceNote: sourceNote == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceNote),
      thumbnailPath: thumbnailPath == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbnailPath),
    );
  }

  factory TripRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TripRow(
      id: serializer.fromJson<String>(json['id']),
      mode: serializer.fromJson<String>(json['mode']),
      title: serializer.fromJson<String>(json['title']),
      startedUtcUs: serializer.fromJson<int>(json['startedUtcUs']),
      state: serializer.fromJson<String>(json['state']),
      analysisState: serializer.fromJson<String>(json['analysisState']),
      durationUs: serializer.fromJson<int>(json['durationUs']),
      distanceM: serializer.fromJson<double>(json['distanceM']),
      isDemo: serializer.fromJson<bool>(json['isDemo']),
      activeRunId: serializer.fromJson<String?>(json['activeRunId']),
      settingsJson: serializer.fromJson<String>(json['settingsJson']),
      sourceNote: serializer.fromJson<String?>(json['sourceNote']),
      thumbnailPath: serializer.fromJson<String?>(json['thumbnailPath']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'mode': serializer.toJson<String>(mode),
      'title': serializer.toJson<String>(title),
      'startedUtcUs': serializer.toJson<int>(startedUtcUs),
      'state': serializer.toJson<String>(state),
      'analysisState': serializer.toJson<String>(analysisState),
      'durationUs': serializer.toJson<int>(durationUs),
      'distanceM': serializer.toJson<double>(distanceM),
      'isDemo': serializer.toJson<bool>(isDemo),
      'activeRunId': serializer.toJson<String?>(activeRunId),
      'settingsJson': serializer.toJson<String>(settingsJson),
      'sourceNote': serializer.toJson<String?>(sourceNote),
      'thumbnailPath': serializer.toJson<String?>(thumbnailPath),
    };
  }

  TripRow copyWith({
    String? id,
    String? mode,
    String? title,
    int? startedUtcUs,
    String? state,
    String? analysisState,
    int? durationUs,
    double? distanceM,
    bool? isDemo,
    Value<String?> activeRunId = const Value.absent(),
    String? settingsJson,
    Value<String?> sourceNote = const Value.absent(),
    Value<String?> thumbnailPath = const Value.absent(),
  }) => TripRow(
    id: id ?? this.id,
    mode: mode ?? this.mode,
    title: title ?? this.title,
    startedUtcUs: startedUtcUs ?? this.startedUtcUs,
    state: state ?? this.state,
    analysisState: analysisState ?? this.analysisState,
    durationUs: durationUs ?? this.durationUs,
    distanceM: distanceM ?? this.distanceM,
    isDemo: isDemo ?? this.isDemo,
    activeRunId: activeRunId.present ? activeRunId.value : this.activeRunId,
    settingsJson: settingsJson ?? this.settingsJson,
    sourceNote: sourceNote.present ? sourceNote.value : this.sourceNote,
    thumbnailPath: thumbnailPath.present
        ? thumbnailPath.value
        : this.thumbnailPath,
  );
  TripRow copyWithCompanion(TripsCompanion data) {
    return TripRow(
      id: data.id.present ? data.id.value : this.id,
      mode: data.mode.present ? data.mode.value : this.mode,
      title: data.title.present ? data.title.value : this.title,
      startedUtcUs: data.startedUtcUs.present
          ? data.startedUtcUs.value
          : this.startedUtcUs,
      state: data.state.present ? data.state.value : this.state,
      analysisState: data.analysisState.present
          ? data.analysisState.value
          : this.analysisState,
      durationUs: data.durationUs.present
          ? data.durationUs.value
          : this.durationUs,
      distanceM: data.distanceM.present ? data.distanceM.value : this.distanceM,
      isDemo: data.isDemo.present ? data.isDemo.value : this.isDemo,
      activeRunId: data.activeRunId.present
          ? data.activeRunId.value
          : this.activeRunId,
      settingsJson: data.settingsJson.present
          ? data.settingsJson.value
          : this.settingsJson,
      sourceNote: data.sourceNote.present
          ? data.sourceNote.value
          : this.sourceNote,
      thumbnailPath: data.thumbnailPath.present
          ? data.thumbnailPath.value
          : this.thumbnailPath,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TripRow(')
          ..write('id: $id, ')
          ..write('mode: $mode, ')
          ..write('title: $title, ')
          ..write('startedUtcUs: $startedUtcUs, ')
          ..write('state: $state, ')
          ..write('analysisState: $analysisState, ')
          ..write('durationUs: $durationUs, ')
          ..write('distanceM: $distanceM, ')
          ..write('isDemo: $isDemo, ')
          ..write('activeRunId: $activeRunId, ')
          ..write('settingsJson: $settingsJson, ')
          ..write('sourceNote: $sourceNote, ')
          ..write('thumbnailPath: $thumbnailPath')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    mode,
    title,
    startedUtcUs,
    state,
    analysisState,
    durationUs,
    distanceM,
    isDemo,
    activeRunId,
    settingsJson,
    sourceNote,
    thumbnailPath,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TripRow &&
          other.id == this.id &&
          other.mode == this.mode &&
          other.title == this.title &&
          other.startedUtcUs == this.startedUtcUs &&
          other.state == this.state &&
          other.analysisState == this.analysisState &&
          other.durationUs == this.durationUs &&
          other.distanceM == this.distanceM &&
          other.isDemo == this.isDemo &&
          other.activeRunId == this.activeRunId &&
          other.settingsJson == this.settingsJson &&
          other.sourceNote == this.sourceNote &&
          other.thumbnailPath == this.thumbnailPath);
}

class TripsCompanion extends UpdateCompanion<TripRow> {
  final Value<String> id;
  final Value<String> mode;
  final Value<String> title;
  final Value<int> startedUtcUs;
  final Value<String> state;
  final Value<String> analysisState;
  final Value<int> durationUs;
  final Value<double> distanceM;
  final Value<bool> isDemo;
  final Value<String?> activeRunId;
  final Value<String> settingsJson;
  final Value<String?> sourceNote;
  final Value<String?> thumbnailPath;
  final Value<int> rowid;
  const TripsCompanion({
    this.id = const Value.absent(),
    this.mode = const Value.absent(),
    this.title = const Value.absent(),
    this.startedUtcUs = const Value.absent(),
    this.state = const Value.absent(),
    this.analysisState = const Value.absent(),
    this.durationUs = const Value.absent(),
    this.distanceM = const Value.absent(),
    this.isDemo = const Value.absent(),
    this.activeRunId = const Value.absent(),
    this.settingsJson = const Value.absent(),
    this.sourceNote = const Value.absent(),
    this.thumbnailPath = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TripsCompanion.insert({
    required String id,
    required String mode,
    required String title,
    required int startedUtcUs,
    required String state,
    this.analysisState = const Value.absent(),
    this.durationUs = const Value.absent(),
    this.distanceM = const Value.absent(),
    this.isDemo = const Value.absent(),
    this.activeRunId = const Value.absent(),
    this.settingsJson = const Value.absent(),
    this.sourceNote = const Value.absent(),
    this.thumbnailPath = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       mode = Value(mode),
       title = Value(title),
       startedUtcUs = Value(startedUtcUs),
       state = Value(state);
  static Insertable<TripRow> custom({
    Expression<String>? id,
    Expression<String>? mode,
    Expression<String>? title,
    Expression<int>? startedUtcUs,
    Expression<String>? state,
    Expression<String>? analysisState,
    Expression<int>? durationUs,
    Expression<double>? distanceM,
    Expression<bool>? isDemo,
    Expression<String>? activeRunId,
    Expression<String>? settingsJson,
    Expression<String>? sourceNote,
    Expression<String>? thumbnailPath,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (mode != null) 'mode': mode,
      if (title != null) 'title': title,
      if (startedUtcUs != null) 'started_utc_us': startedUtcUs,
      if (state != null) 'state': state,
      if (analysisState != null) 'analysis_state': analysisState,
      if (durationUs != null) 'duration_us': durationUs,
      if (distanceM != null) 'distance_m': distanceM,
      if (isDemo != null) 'is_demo': isDemo,
      if (activeRunId != null) 'active_run_id': activeRunId,
      if (settingsJson != null) 'settings_json': settingsJson,
      if (sourceNote != null) 'source_note': sourceNote,
      if (thumbnailPath != null) 'thumbnail_path': thumbnailPath,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TripsCompanion copyWith({
    Value<String>? id,
    Value<String>? mode,
    Value<String>? title,
    Value<int>? startedUtcUs,
    Value<String>? state,
    Value<String>? analysisState,
    Value<int>? durationUs,
    Value<double>? distanceM,
    Value<bool>? isDemo,
    Value<String?>? activeRunId,
    Value<String>? settingsJson,
    Value<String?>? sourceNote,
    Value<String?>? thumbnailPath,
    Value<int>? rowid,
  }) {
    return TripsCompanion(
      id: id ?? this.id,
      mode: mode ?? this.mode,
      title: title ?? this.title,
      startedUtcUs: startedUtcUs ?? this.startedUtcUs,
      state: state ?? this.state,
      analysisState: analysisState ?? this.analysisState,
      durationUs: durationUs ?? this.durationUs,
      distanceM: distanceM ?? this.distanceM,
      isDemo: isDemo ?? this.isDemo,
      activeRunId: activeRunId ?? this.activeRunId,
      settingsJson: settingsJson ?? this.settingsJson,
      sourceNote: sourceNote ?? this.sourceNote,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (startedUtcUs.present) {
      map['started_utc_us'] = Variable<int>(startedUtcUs.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (analysisState.present) {
      map['analysis_state'] = Variable<String>(analysisState.value);
    }
    if (durationUs.present) {
      map['duration_us'] = Variable<int>(durationUs.value);
    }
    if (distanceM.present) {
      map['distance_m'] = Variable<double>(distanceM.value);
    }
    if (isDemo.present) {
      map['is_demo'] = Variable<bool>(isDemo.value);
    }
    if (activeRunId.present) {
      map['active_run_id'] = Variable<String>(activeRunId.value);
    }
    if (settingsJson.present) {
      map['settings_json'] = Variable<String>(settingsJson.value);
    }
    if (sourceNote.present) {
      map['source_note'] = Variable<String>(sourceNote.value);
    }
    if (thumbnailPath.present) {
      map['thumbnail_path'] = Variable<String>(thumbnailPath.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TripsCompanion(')
          ..write('id: $id, ')
          ..write('mode: $mode, ')
          ..write('title: $title, ')
          ..write('startedUtcUs: $startedUtcUs, ')
          ..write('state: $state, ')
          ..write('analysisState: $analysisState, ')
          ..write('durationUs: $durationUs, ')
          ..write('distanceM: $distanceM, ')
          ..write('isDemo: $isDemo, ')
          ..write('activeRunId: $activeRunId, ')
          ..write('settingsJson: $settingsJson, ')
          ..write('sourceNote: $sourceNote, ')
          ..write('thumbnailPath: $thumbnailPath, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SegmentsTable extends Segments
    with TableInfo<$SegmentsTable, SegmentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SegmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tripIdMeta = const VerificationMeta('tripId');
  @override
  late final GeneratedColumn<String> tripId = GeneratedColumn<String>(
    'trip_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES trip (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _ordinalMeta = const VerificationMeta(
    'ordinal',
  );
  @override
  late final GeneratedColumn<int> ordinal = GeneratedColumn<int>(
    'ordinal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _continuityIdMeta = const VerificationMeta(
    'continuityId',
  );
  @override
  late final GeneratedColumn<int> continuityId = GeneratedColumn<int>(
    'continuity_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _mediaIdMeta = const VerificationMeta(
    'mediaId',
  );
  @override
  late final GeneratedColumn<String> mediaId = GeneratedColumn<String>(
    'media_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startUsMeta = const VerificationMeta(
    'startUs',
  );
  @override
  late final GeneratedColumn<int> startUs = GeneratedColumn<int>(
    'start_us',
    aliasedName,
    false,
    check: () => ComparableExpr(startUs).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationUsMeta = const VerificationMeta(
    'durationUs',
  );
  @override
  late final GeneratedColumn<int> durationUs = GeneratedColumn<int>(
    'duration_us',
    aliasedName,
    false,
    check: () => ComparableExpr(durationUs).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _firstPtsValueMeta = const VerificationMeta(
    'firstPtsValue',
  );
  @override
  late final GeneratedColumn<int> firstPtsValue = GeneratedColumn<int>(
    'first_pts_value',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _timescaleMeta = const VerificationMeta(
    'timescale',
  );
  @override
  late final GeneratedColumn<int> timescale = GeneratedColumn<int>(
    'timescale',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _firstHostUsMeta = const VerificationMeta(
    'firstHostUs',
  );
  @override
  late final GeneratedColumn<int> firstHostUs = GeneratedColumn<int>(
    'first_host_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _startedUtcUsMeta = const VerificationMeta(
    'startedUtcUs',
  );
  @override
  late final GeneratedColumn<int> startedUtcUs = GeneratedColumn<int>(
    'started_utc_us',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('sealed'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tripId,
    ordinal,
    continuityId,
    mediaId,
    startUs,
    durationUs,
    firstPtsValue,
    timescale,
    firstHostUs,
    startedUtcUs,
    state,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'segment';
  @override
  VerificationContext validateIntegrity(
    Insertable<SegmentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('trip_id')) {
      context.handle(
        _tripIdMeta,
        tripId.isAcceptableOrUnknown(data['trip_id']!, _tripIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tripIdMeta);
    }
    if (data.containsKey('ordinal')) {
      context.handle(
        _ordinalMeta,
        ordinal.isAcceptableOrUnknown(data['ordinal']!, _ordinalMeta),
      );
    } else if (isInserting) {
      context.missing(_ordinalMeta);
    }
    if (data.containsKey('continuity_id')) {
      context.handle(
        _continuityIdMeta,
        continuityId.isAcceptableOrUnknown(
          data['continuity_id']!,
          _continuityIdMeta,
        ),
      );
    }
    if (data.containsKey('media_id')) {
      context.handle(
        _mediaIdMeta,
        mediaId.isAcceptableOrUnknown(data['media_id']!, _mediaIdMeta),
      );
    }
    if (data.containsKey('start_us')) {
      context.handle(
        _startUsMeta,
        startUs.isAcceptableOrUnknown(data['start_us']!, _startUsMeta),
      );
    } else if (isInserting) {
      context.missing(_startUsMeta);
    }
    if (data.containsKey('duration_us')) {
      context.handle(
        _durationUsMeta,
        durationUs.isAcceptableOrUnknown(data['duration_us']!, _durationUsMeta),
      );
    } else if (isInserting) {
      context.missing(_durationUsMeta);
    }
    if (data.containsKey('first_pts_value')) {
      context.handle(
        _firstPtsValueMeta,
        firstPtsValue.isAcceptableOrUnknown(
          data['first_pts_value']!,
          _firstPtsValueMeta,
        ),
      );
    }
    if (data.containsKey('timescale')) {
      context.handle(
        _timescaleMeta,
        timescale.isAcceptableOrUnknown(data['timescale']!, _timescaleMeta),
      );
    }
    if (data.containsKey('first_host_us')) {
      context.handle(
        _firstHostUsMeta,
        firstHostUs.isAcceptableOrUnknown(
          data['first_host_us']!,
          _firstHostUsMeta,
        ),
      );
    }
    if (data.containsKey('started_utc_us')) {
      context.handle(
        _startedUtcUsMeta,
        startedUtcUs.isAcceptableOrUnknown(
          data['started_utc_us']!,
          _startedUtcUsMeta,
        ),
      );
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {tripId, ordinal},
  ];
  @override
  SegmentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SegmentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      tripId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trip_id'],
      )!,
      ordinal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ordinal'],
      )!,
      continuityId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}continuity_id'],
      )!,
      mediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_id'],
      ),
      startUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_us'],
      )!,
      durationUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_us'],
      )!,
      firstPtsValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}first_pts_value'],
      ),
      timescale: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}timescale'],
      ),
      firstHostUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}first_host_us'],
      )!,
      startedUtcUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_utc_us'],
      ),
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
    );
  }

  @override
  $SegmentsTable createAlias(String alias) {
    return $SegmentsTable(attachedDatabase, alias);
  }
}

class SegmentRow extends DataClass implements Insertable<SegmentRow> {
  final String id;
  final String tripId;
  final int ordinal;
  final int continuityId;
  final String? mediaId;
  final int startUs;
  final int durationUs;
  final int? firstPtsValue;
  final int? timescale;
  final int firstHostUs;
  final int? startedUtcUs;
  final String state;
  const SegmentRow({
    required this.id,
    required this.tripId,
    required this.ordinal,
    required this.continuityId,
    this.mediaId,
    required this.startUs,
    required this.durationUs,
    this.firstPtsValue,
    this.timescale,
    required this.firstHostUs,
    this.startedUtcUs,
    required this.state,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['trip_id'] = Variable<String>(tripId);
    map['ordinal'] = Variable<int>(ordinal);
    map['continuity_id'] = Variable<int>(continuityId);
    if (!nullToAbsent || mediaId != null) {
      map['media_id'] = Variable<String>(mediaId);
    }
    map['start_us'] = Variable<int>(startUs);
    map['duration_us'] = Variable<int>(durationUs);
    if (!nullToAbsent || firstPtsValue != null) {
      map['first_pts_value'] = Variable<int>(firstPtsValue);
    }
    if (!nullToAbsent || timescale != null) {
      map['timescale'] = Variable<int>(timescale);
    }
    map['first_host_us'] = Variable<int>(firstHostUs);
    if (!nullToAbsent || startedUtcUs != null) {
      map['started_utc_us'] = Variable<int>(startedUtcUs);
    }
    map['state'] = Variable<String>(state);
    return map;
  }

  SegmentsCompanion toCompanion(bool nullToAbsent) {
    return SegmentsCompanion(
      id: Value(id),
      tripId: Value(tripId),
      ordinal: Value(ordinal),
      continuityId: Value(continuityId),
      mediaId: mediaId == null && nullToAbsent
          ? const Value.absent()
          : Value(mediaId),
      startUs: Value(startUs),
      durationUs: Value(durationUs),
      firstPtsValue: firstPtsValue == null && nullToAbsent
          ? const Value.absent()
          : Value(firstPtsValue),
      timescale: timescale == null && nullToAbsent
          ? const Value.absent()
          : Value(timescale),
      firstHostUs: Value(firstHostUs),
      startedUtcUs: startedUtcUs == null && nullToAbsent
          ? const Value.absent()
          : Value(startedUtcUs),
      state: Value(state),
    );
  }

  factory SegmentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SegmentRow(
      id: serializer.fromJson<String>(json['id']),
      tripId: serializer.fromJson<String>(json['tripId']),
      ordinal: serializer.fromJson<int>(json['ordinal']),
      continuityId: serializer.fromJson<int>(json['continuityId']),
      mediaId: serializer.fromJson<String?>(json['mediaId']),
      startUs: serializer.fromJson<int>(json['startUs']),
      durationUs: serializer.fromJson<int>(json['durationUs']),
      firstPtsValue: serializer.fromJson<int?>(json['firstPtsValue']),
      timescale: serializer.fromJson<int?>(json['timescale']),
      firstHostUs: serializer.fromJson<int>(json['firstHostUs']),
      startedUtcUs: serializer.fromJson<int?>(json['startedUtcUs']),
      state: serializer.fromJson<String>(json['state']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'tripId': serializer.toJson<String>(tripId),
      'ordinal': serializer.toJson<int>(ordinal),
      'continuityId': serializer.toJson<int>(continuityId),
      'mediaId': serializer.toJson<String?>(mediaId),
      'startUs': serializer.toJson<int>(startUs),
      'durationUs': serializer.toJson<int>(durationUs),
      'firstPtsValue': serializer.toJson<int?>(firstPtsValue),
      'timescale': serializer.toJson<int?>(timescale),
      'firstHostUs': serializer.toJson<int>(firstHostUs),
      'startedUtcUs': serializer.toJson<int?>(startedUtcUs),
      'state': serializer.toJson<String>(state),
    };
  }

  SegmentRow copyWith({
    String? id,
    String? tripId,
    int? ordinal,
    int? continuityId,
    Value<String?> mediaId = const Value.absent(),
    int? startUs,
    int? durationUs,
    Value<int?> firstPtsValue = const Value.absent(),
    Value<int?> timescale = const Value.absent(),
    int? firstHostUs,
    Value<int?> startedUtcUs = const Value.absent(),
    String? state,
  }) => SegmentRow(
    id: id ?? this.id,
    tripId: tripId ?? this.tripId,
    ordinal: ordinal ?? this.ordinal,
    continuityId: continuityId ?? this.continuityId,
    mediaId: mediaId.present ? mediaId.value : this.mediaId,
    startUs: startUs ?? this.startUs,
    durationUs: durationUs ?? this.durationUs,
    firstPtsValue: firstPtsValue.present
        ? firstPtsValue.value
        : this.firstPtsValue,
    timescale: timescale.present ? timescale.value : this.timescale,
    firstHostUs: firstHostUs ?? this.firstHostUs,
    startedUtcUs: startedUtcUs.present ? startedUtcUs.value : this.startedUtcUs,
    state: state ?? this.state,
  );
  SegmentRow copyWithCompanion(SegmentsCompanion data) {
    return SegmentRow(
      id: data.id.present ? data.id.value : this.id,
      tripId: data.tripId.present ? data.tripId.value : this.tripId,
      ordinal: data.ordinal.present ? data.ordinal.value : this.ordinal,
      continuityId: data.continuityId.present
          ? data.continuityId.value
          : this.continuityId,
      mediaId: data.mediaId.present ? data.mediaId.value : this.mediaId,
      startUs: data.startUs.present ? data.startUs.value : this.startUs,
      durationUs: data.durationUs.present
          ? data.durationUs.value
          : this.durationUs,
      firstPtsValue: data.firstPtsValue.present
          ? data.firstPtsValue.value
          : this.firstPtsValue,
      timescale: data.timescale.present ? data.timescale.value : this.timescale,
      firstHostUs: data.firstHostUs.present
          ? data.firstHostUs.value
          : this.firstHostUs,
      startedUtcUs: data.startedUtcUs.present
          ? data.startedUtcUs.value
          : this.startedUtcUs,
      state: data.state.present ? data.state.value : this.state,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SegmentRow(')
          ..write('id: $id, ')
          ..write('tripId: $tripId, ')
          ..write('ordinal: $ordinal, ')
          ..write('continuityId: $continuityId, ')
          ..write('mediaId: $mediaId, ')
          ..write('startUs: $startUs, ')
          ..write('durationUs: $durationUs, ')
          ..write('firstPtsValue: $firstPtsValue, ')
          ..write('timescale: $timescale, ')
          ..write('firstHostUs: $firstHostUs, ')
          ..write('startedUtcUs: $startedUtcUs, ')
          ..write('state: $state')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tripId,
    ordinal,
    continuityId,
    mediaId,
    startUs,
    durationUs,
    firstPtsValue,
    timescale,
    firstHostUs,
    startedUtcUs,
    state,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SegmentRow &&
          other.id == this.id &&
          other.tripId == this.tripId &&
          other.ordinal == this.ordinal &&
          other.continuityId == this.continuityId &&
          other.mediaId == this.mediaId &&
          other.startUs == this.startUs &&
          other.durationUs == this.durationUs &&
          other.firstPtsValue == this.firstPtsValue &&
          other.timescale == this.timescale &&
          other.firstHostUs == this.firstHostUs &&
          other.startedUtcUs == this.startedUtcUs &&
          other.state == this.state);
}

class SegmentsCompanion extends UpdateCompanion<SegmentRow> {
  final Value<String> id;
  final Value<String> tripId;
  final Value<int> ordinal;
  final Value<int> continuityId;
  final Value<String?> mediaId;
  final Value<int> startUs;
  final Value<int> durationUs;
  final Value<int?> firstPtsValue;
  final Value<int?> timescale;
  final Value<int> firstHostUs;
  final Value<int?> startedUtcUs;
  final Value<String> state;
  final Value<int> rowid;
  const SegmentsCompanion({
    this.id = const Value.absent(),
    this.tripId = const Value.absent(),
    this.ordinal = const Value.absent(),
    this.continuityId = const Value.absent(),
    this.mediaId = const Value.absent(),
    this.startUs = const Value.absent(),
    this.durationUs = const Value.absent(),
    this.firstPtsValue = const Value.absent(),
    this.timescale = const Value.absent(),
    this.firstHostUs = const Value.absent(),
    this.startedUtcUs = const Value.absent(),
    this.state = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SegmentsCompanion.insert({
    required String id,
    required String tripId,
    required int ordinal,
    this.continuityId = const Value.absent(),
    this.mediaId = const Value.absent(),
    required int startUs,
    required int durationUs,
    this.firstPtsValue = const Value.absent(),
    this.timescale = const Value.absent(),
    this.firstHostUs = const Value.absent(),
    this.startedUtcUs = const Value.absent(),
    this.state = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       tripId = Value(tripId),
       ordinal = Value(ordinal),
       startUs = Value(startUs),
       durationUs = Value(durationUs);
  static Insertable<SegmentRow> custom({
    Expression<String>? id,
    Expression<String>? tripId,
    Expression<int>? ordinal,
    Expression<int>? continuityId,
    Expression<String>? mediaId,
    Expression<int>? startUs,
    Expression<int>? durationUs,
    Expression<int>? firstPtsValue,
    Expression<int>? timescale,
    Expression<int>? firstHostUs,
    Expression<int>? startedUtcUs,
    Expression<String>? state,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tripId != null) 'trip_id': tripId,
      if (ordinal != null) 'ordinal': ordinal,
      if (continuityId != null) 'continuity_id': continuityId,
      if (mediaId != null) 'media_id': mediaId,
      if (startUs != null) 'start_us': startUs,
      if (durationUs != null) 'duration_us': durationUs,
      if (firstPtsValue != null) 'first_pts_value': firstPtsValue,
      if (timescale != null) 'timescale': timescale,
      if (firstHostUs != null) 'first_host_us': firstHostUs,
      if (startedUtcUs != null) 'started_utc_us': startedUtcUs,
      if (state != null) 'state': state,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SegmentsCompanion copyWith({
    Value<String>? id,
    Value<String>? tripId,
    Value<int>? ordinal,
    Value<int>? continuityId,
    Value<String?>? mediaId,
    Value<int>? startUs,
    Value<int>? durationUs,
    Value<int?>? firstPtsValue,
    Value<int?>? timescale,
    Value<int>? firstHostUs,
    Value<int?>? startedUtcUs,
    Value<String>? state,
    Value<int>? rowid,
  }) {
    return SegmentsCompanion(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      ordinal: ordinal ?? this.ordinal,
      continuityId: continuityId ?? this.continuityId,
      mediaId: mediaId ?? this.mediaId,
      startUs: startUs ?? this.startUs,
      durationUs: durationUs ?? this.durationUs,
      firstPtsValue: firstPtsValue ?? this.firstPtsValue,
      timescale: timescale ?? this.timescale,
      firstHostUs: firstHostUs ?? this.firstHostUs,
      startedUtcUs: startedUtcUs ?? this.startedUtcUs,
      state: state ?? this.state,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (tripId.present) {
      map['trip_id'] = Variable<String>(tripId.value);
    }
    if (ordinal.present) {
      map['ordinal'] = Variable<int>(ordinal.value);
    }
    if (continuityId.present) {
      map['continuity_id'] = Variable<int>(continuityId.value);
    }
    if (mediaId.present) {
      map['media_id'] = Variable<String>(mediaId.value);
    }
    if (startUs.present) {
      map['start_us'] = Variable<int>(startUs.value);
    }
    if (durationUs.present) {
      map['duration_us'] = Variable<int>(durationUs.value);
    }
    if (firstPtsValue.present) {
      map['first_pts_value'] = Variable<int>(firstPtsValue.value);
    }
    if (timescale.present) {
      map['timescale'] = Variable<int>(timescale.value);
    }
    if (firstHostUs.present) {
      map['first_host_us'] = Variable<int>(firstHostUs.value);
    }
    if (startedUtcUs.present) {
      map['started_utc_us'] = Variable<int>(startedUtcUs.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SegmentsCompanion(')
          ..write('id: $id, ')
          ..write('tripId: $tripId, ')
          ..write('ordinal: $ordinal, ')
          ..write('continuityId: $continuityId, ')
          ..write('mediaId: $mediaId, ')
          ..write('startUs: $startUs, ')
          ..write('durationUs: $durationUs, ')
          ..write('firstPtsValue: $firstPtsValue, ')
          ..write('timescale: $timescale, ')
          ..write('firstHostUs: $firstHostUs, ')
          ..write('startedUtcUs: $startedUtcUs, ')
          ..write('state: $state, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ClockAnchorsTable extends ClockAnchors
    with TableInfo<$ClockAnchorsTable, ClockAnchorRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClockAnchorsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _segmentIdMeta = const VerificationMeta(
    'segmentId',
  );
  @override
  late final GeneratedColumn<String> segmentId = GeneratedColumn<String>(
    'segment_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES segment (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _hostUsMeta = const VerificationMeta('hostUs');
  @override
  late final GeneratedColumn<int> hostUs = GeneratedColumn<int>(
    'host_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _utcUsMeta = const VerificationMeta('utcUs');
  @override
  late final GeneratedColumn<int> utcUs = GeneratedColumn<int>(
    'utc_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _calibrationIdMeta = const VerificationMeta(
    'calibrationId',
  );
  @override
  late final GeneratedColumn<int> calibrationId = GeneratedColumn<int>(
    'calibration_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _uncertaintyUsMeta = const VerificationMeta(
    'uncertaintyUs',
  );
  @override
  late final GeneratedColumn<int> uncertaintyUs = GeneratedColumn<int>(
    'uncertainty_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    segmentId,
    hostUs,
    utcUs,
    calibrationId,
    uncertaintyUs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'clock_anchor';
  @override
  VerificationContext validateIntegrity(
    Insertable<ClockAnchorRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('segment_id')) {
      context.handle(
        _segmentIdMeta,
        segmentId.isAcceptableOrUnknown(data['segment_id']!, _segmentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_segmentIdMeta);
    }
    if (data.containsKey('host_us')) {
      context.handle(
        _hostUsMeta,
        hostUs.isAcceptableOrUnknown(data['host_us']!, _hostUsMeta),
      );
    } else if (isInserting) {
      context.missing(_hostUsMeta);
    }
    if (data.containsKey('utc_us')) {
      context.handle(
        _utcUsMeta,
        utcUs.isAcceptableOrUnknown(data['utc_us']!, _utcUsMeta),
      );
    } else if (isInserting) {
      context.missing(_utcUsMeta);
    }
    if (data.containsKey('calibration_id')) {
      context.handle(
        _calibrationIdMeta,
        calibrationId.isAcceptableOrUnknown(
          data['calibration_id']!,
          _calibrationIdMeta,
        ),
      );
    }
    if (data.containsKey('uncertainty_us')) {
      context.handle(
        _uncertaintyUsMeta,
        uncertaintyUs.isAcceptableOrUnknown(
          data['uncertainty_us']!,
          _uncertaintyUsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ClockAnchorRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ClockAnchorRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      segmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}segment_id'],
      )!,
      hostUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}host_us'],
      )!,
      utcUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}utc_us'],
      )!,
      calibrationId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}calibration_id'],
      )!,
      uncertaintyUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}uncertainty_us'],
      )!,
    );
  }

  @override
  $ClockAnchorsTable createAlias(String alias) {
    return $ClockAnchorsTable(attachedDatabase, alias);
  }
}

class ClockAnchorRow extends DataClass implements Insertable<ClockAnchorRow> {
  final int id;
  final String segmentId;
  final int hostUs;
  final int utcUs;
  final int calibrationId;
  final int uncertaintyUs;
  const ClockAnchorRow({
    required this.id,
    required this.segmentId,
    required this.hostUs,
    required this.utcUs,
    required this.calibrationId,
    required this.uncertaintyUs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['segment_id'] = Variable<String>(segmentId);
    map['host_us'] = Variable<int>(hostUs);
    map['utc_us'] = Variable<int>(utcUs);
    map['calibration_id'] = Variable<int>(calibrationId);
    map['uncertainty_us'] = Variable<int>(uncertaintyUs);
    return map;
  }

  ClockAnchorsCompanion toCompanion(bool nullToAbsent) {
    return ClockAnchorsCompanion(
      id: Value(id),
      segmentId: Value(segmentId),
      hostUs: Value(hostUs),
      utcUs: Value(utcUs),
      calibrationId: Value(calibrationId),
      uncertaintyUs: Value(uncertaintyUs),
    );
  }

  factory ClockAnchorRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ClockAnchorRow(
      id: serializer.fromJson<int>(json['id']),
      segmentId: serializer.fromJson<String>(json['segmentId']),
      hostUs: serializer.fromJson<int>(json['hostUs']),
      utcUs: serializer.fromJson<int>(json['utcUs']),
      calibrationId: serializer.fromJson<int>(json['calibrationId']),
      uncertaintyUs: serializer.fromJson<int>(json['uncertaintyUs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'segmentId': serializer.toJson<String>(segmentId),
      'hostUs': serializer.toJson<int>(hostUs),
      'utcUs': serializer.toJson<int>(utcUs),
      'calibrationId': serializer.toJson<int>(calibrationId),
      'uncertaintyUs': serializer.toJson<int>(uncertaintyUs),
    };
  }

  ClockAnchorRow copyWith({
    int? id,
    String? segmentId,
    int? hostUs,
    int? utcUs,
    int? calibrationId,
    int? uncertaintyUs,
  }) => ClockAnchorRow(
    id: id ?? this.id,
    segmentId: segmentId ?? this.segmentId,
    hostUs: hostUs ?? this.hostUs,
    utcUs: utcUs ?? this.utcUs,
    calibrationId: calibrationId ?? this.calibrationId,
    uncertaintyUs: uncertaintyUs ?? this.uncertaintyUs,
  );
  ClockAnchorRow copyWithCompanion(ClockAnchorsCompanion data) {
    return ClockAnchorRow(
      id: data.id.present ? data.id.value : this.id,
      segmentId: data.segmentId.present ? data.segmentId.value : this.segmentId,
      hostUs: data.hostUs.present ? data.hostUs.value : this.hostUs,
      utcUs: data.utcUs.present ? data.utcUs.value : this.utcUs,
      calibrationId: data.calibrationId.present
          ? data.calibrationId.value
          : this.calibrationId,
      uncertaintyUs: data.uncertaintyUs.present
          ? data.uncertaintyUs.value
          : this.uncertaintyUs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ClockAnchorRow(')
          ..write('id: $id, ')
          ..write('segmentId: $segmentId, ')
          ..write('hostUs: $hostUs, ')
          ..write('utcUs: $utcUs, ')
          ..write('calibrationId: $calibrationId, ')
          ..write('uncertaintyUs: $uncertaintyUs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, segmentId, hostUs, utcUs, calibrationId, uncertaintyUs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ClockAnchorRow &&
          other.id == this.id &&
          other.segmentId == this.segmentId &&
          other.hostUs == this.hostUs &&
          other.utcUs == this.utcUs &&
          other.calibrationId == this.calibrationId &&
          other.uncertaintyUs == this.uncertaintyUs);
}

class ClockAnchorsCompanion extends UpdateCompanion<ClockAnchorRow> {
  final Value<int> id;
  final Value<String> segmentId;
  final Value<int> hostUs;
  final Value<int> utcUs;
  final Value<int> calibrationId;
  final Value<int> uncertaintyUs;
  const ClockAnchorsCompanion({
    this.id = const Value.absent(),
    this.segmentId = const Value.absent(),
    this.hostUs = const Value.absent(),
    this.utcUs = const Value.absent(),
    this.calibrationId = const Value.absent(),
    this.uncertaintyUs = const Value.absent(),
  });
  ClockAnchorsCompanion.insert({
    this.id = const Value.absent(),
    required String segmentId,
    required int hostUs,
    required int utcUs,
    this.calibrationId = const Value.absent(),
    this.uncertaintyUs = const Value.absent(),
  }) : segmentId = Value(segmentId),
       hostUs = Value(hostUs),
       utcUs = Value(utcUs);
  static Insertable<ClockAnchorRow> custom({
    Expression<int>? id,
    Expression<String>? segmentId,
    Expression<int>? hostUs,
    Expression<int>? utcUs,
    Expression<int>? calibrationId,
    Expression<int>? uncertaintyUs,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (segmentId != null) 'segment_id': segmentId,
      if (hostUs != null) 'host_us': hostUs,
      if (utcUs != null) 'utc_us': utcUs,
      if (calibrationId != null) 'calibration_id': calibrationId,
      if (uncertaintyUs != null) 'uncertainty_us': uncertaintyUs,
    });
  }

  ClockAnchorsCompanion copyWith({
    Value<int>? id,
    Value<String>? segmentId,
    Value<int>? hostUs,
    Value<int>? utcUs,
    Value<int>? calibrationId,
    Value<int>? uncertaintyUs,
  }) {
    return ClockAnchorsCompanion(
      id: id ?? this.id,
      segmentId: segmentId ?? this.segmentId,
      hostUs: hostUs ?? this.hostUs,
      utcUs: utcUs ?? this.utcUs,
      calibrationId: calibrationId ?? this.calibrationId,
      uncertaintyUs: uncertaintyUs ?? this.uncertaintyUs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (segmentId.present) {
      map['segment_id'] = Variable<String>(segmentId.value);
    }
    if (hostUs.present) {
      map['host_us'] = Variable<int>(hostUs.value);
    }
    if (utcUs.present) {
      map['utc_us'] = Variable<int>(utcUs.value);
    }
    if (calibrationId.present) {
      map['calibration_id'] = Variable<int>(calibrationId.value);
    }
    if (uncertaintyUs.present) {
      map['uncertainty_us'] = Variable<int>(uncertaintyUs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClockAnchorsCompanion(')
          ..write('id: $id, ')
          ..write('segmentId: $segmentId, ')
          ..write('hostUs: $hostUs, ')
          ..write('utcUs: $utcUs, ')
          ..write('calibrationId: $calibrationId, ')
          ..write('uncertaintyUs: $uncertaintyUs')
          ..write(')'))
        .toString();
  }
}

class $MediaTable extends Media with TableInfo<$MediaTable, MediaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MediaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tripIdMeta = const VerificationMeta('tripId');
  @override
  late final GeneratedColumn<String> tripId = GeneratedColumn<String>(
    'trip_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES trip (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _relativePathMeta = const VerificationMeta(
    'relativePath',
  );
  @override
  late final GeneratedColumn<String> relativePath = GeneratedColumn<String>(
    'relative_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _captureUtcUsMeta = const VerificationMeta(
    'captureUtcUs',
  );
  @override
  late final GeneratedColumn<int> captureUtcUs = GeneratedColumn<int>(
    'capture_utc_us',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
    'width',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
    'height',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rotationMeta = const VerificationMeta(
    'rotation',
  );
  @override
  late final GeneratedColumn<int> rotation = GeneratedColumn<int>(
    'rotation',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _mirroredMeta = const VerificationMeta(
    'mirrored',
  );
  @override
  late final GeneratedColumn<bool> mirrored = GeneratedColumn<bool>(
    'mirrored',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("mirrored" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _checksumMeta = const VerificationMeta(
    'checksum',
  );
  @override
  late final GeneratedColumn<String> checksum = GeneratedColumn<String>(
    'checksum',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('ready'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tripId,
    kind,
    relativePath,
    captureUtcUs,
    width,
    height,
    rotation,
    mirrored,
    checksum,
    status,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'media';
  @override
  VerificationContext validateIntegrity(
    Insertable<MediaRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('trip_id')) {
      context.handle(
        _tripIdMeta,
        tripId.isAcceptableOrUnknown(data['trip_id']!, _tripIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tripIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('relative_path')) {
      context.handle(
        _relativePathMeta,
        relativePath.isAcceptableOrUnknown(
          data['relative_path']!,
          _relativePathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_relativePathMeta);
    }
    if (data.containsKey('capture_utc_us')) {
      context.handle(
        _captureUtcUsMeta,
        captureUtcUs.isAcceptableOrUnknown(
          data['capture_utc_us']!,
          _captureUtcUsMeta,
        ),
      );
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    }
    if (data.containsKey('rotation')) {
      context.handle(
        _rotationMeta,
        rotation.isAcceptableOrUnknown(data['rotation']!, _rotationMeta),
      );
    }
    if (data.containsKey('mirrored')) {
      context.handle(
        _mirroredMeta,
        mirrored.isAcceptableOrUnknown(data['mirrored']!, _mirroredMeta),
      );
    }
    if (data.containsKey('checksum')) {
      context.handle(
        _checksumMeta,
        checksum.isAcceptableOrUnknown(data['checksum']!, _checksumMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MediaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MediaRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      tripId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trip_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      relativePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relative_path'],
      )!,
      captureUtcUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}capture_utc_us'],
      ),
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width'],
      ),
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height'],
      ),
      rotation: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rotation'],
      )!,
      mirrored: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}mirrored'],
      )!,
      checksum: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}checksum'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
    );
  }

  @override
  $MediaTable createAlias(String alias) {
    return $MediaTable(attachedDatabase, alias);
  }
}

class MediaRow extends DataClass implements Insertable<MediaRow> {
  final String id;
  final String tripId;
  final String kind;
  final String relativePath;
  final int? captureUtcUs;
  final int? width;
  final int? height;
  final int rotation;
  final bool mirrored;
  final String? checksum;
  final String status;
  const MediaRow({
    required this.id,
    required this.tripId,
    required this.kind,
    required this.relativePath,
    this.captureUtcUs,
    this.width,
    this.height,
    required this.rotation,
    required this.mirrored,
    this.checksum,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['trip_id'] = Variable<String>(tripId);
    map['kind'] = Variable<String>(kind);
    map['relative_path'] = Variable<String>(relativePath);
    if (!nullToAbsent || captureUtcUs != null) {
      map['capture_utc_us'] = Variable<int>(captureUtcUs);
    }
    if (!nullToAbsent || width != null) {
      map['width'] = Variable<int>(width);
    }
    if (!nullToAbsent || height != null) {
      map['height'] = Variable<int>(height);
    }
    map['rotation'] = Variable<int>(rotation);
    map['mirrored'] = Variable<bool>(mirrored);
    if (!nullToAbsent || checksum != null) {
      map['checksum'] = Variable<String>(checksum);
    }
    map['status'] = Variable<String>(status);
    return map;
  }

  MediaCompanion toCompanion(bool nullToAbsent) {
    return MediaCompanion(
      id: Value(id),
      tripId: Value(tripId),
      kind: Value(kind),
      relativePath: Value(relativePath),
      captureUtcUs: captureUtcUs == null && nullToAbsent
          ? const Value.absent()
          : Value(captureUtcUs),
      width: width == null && nullToAbsent
          ? const Value.absent()
          : Value(width),
      height: height == null && nullToAbsent
          ? const Value.absent()
          : Value(height),
      rotation: Value(rotation),
      mirrored: Value(mirrored),
      checksum: checksum == null && nullToAbsent
          ? const Value.absent()
          : Value(checksum),
      status: Value(status),
    );
  }

  factory MediaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MediaRow(
      id: serializer.fromJson<String>(json['id']),
      tripId: serializer.fromJson<String>(json['tripId']),
      kind: serializer.fromJson<String>(json['kind']),
      relativePath: serializer.fromJson<String>(json['relativePath']),
      captureUtcUs: serializer.fromJson<int?>(json['captureUtcUs']),
      width: serializer.fromJson<int?>(json['width']),
      height: serializer.fromJson<int?>(json['height']),
      rotation: serializer.fromJson<int>(json['rotation']),
      mirrored: serializer.fromJson<bool>(json['mirrored']),
      checksum: serializer.fromJson<String?>(json['checksum']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'tripId': serializer.toJson<String>(tripId),
      'kind': serializer.toJson<String>(kind),
      'relativePath': serializer.toJson<String>(relativePath),
      'captureUtcUs': serializer.toJson<int?>(captureUtcUs),
      'width': serializer.toJson<int?>(width),
      'height': serializer.toJson<int?>(height),
      'rotation': serializer.toJson<int>(rotation),
      'mirrored': serializer.toJson<bool>(mirrored),
      'checksum': serializer.toJson<String?>(checksum),
      'status': serializer.toJson<String>(status),
    };
  }

  MediaRow copyWith({
    String? id,
    String? tripId,
    String? kind,
    String? relativePath,
    Value<int?> captureUtcUs = const Value.absent(),
    Value<int?> width = const Value.absent(),
    Value<int?> height = const Value.absent(),
    int? rotation,
    bool? mirrored,
    Value<String?> checksum = const Value.absent(),
    String? status,
  }) => MediaRow(
    id: id ?? this.id,
    tripId: tripId ?? this.tripId,
    kind: kind ?? this.kind,
    relativePath: relativePath ?? this.relativePath,
    captureUtcUs: captureUtcUs.present ? captureUtcUs.value : this.captureUtcUs,
    width: width.present ? width.value : this.width,
    height: height.present ? height.value : this.height,
    rotation: rotation ?? this.rotation,
    mirrored: mirrored ?? this.mirrored,
    checksum: checksum.present ? checksum.value : this.checksum,
    status: status ?? this.status,
  );
  MediaRow copyWithCompanion(MediaCompanion data) {
    return MediaRow(
      id: data.id.present ? data.id.value : this.id,
      tripId: data.tripId.present ? data.tripId.value : this.tripId,
      kind: data.kind.present ? data.kind.value : this.kind,
      relativePath: data.relativePath.present
          ? data.relativePath.value
          : this.relativePath,
      captureUtcUs: data.captureUtcUs.present
          ? data.captureUtcUs.value
          : this.captureUtcUs,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      rotation: data.rotation.present ? data.rotation.value : this.rotation,
      mirrored: data.mirrored.present ? data.mirrored.value : this.mirrored,
      checksum: data.checksum.present ? data.checksum.value : this.checksum,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MediaRow(')
          ..write('id: $id, ')
          ..write('tripId: $tripId, ')
          ..write('kind: $kind, ')
          ..write('relativePath: $relativePath, ')
          ..write('captureUtcUs: $captureUtcUs, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('rotation: $rotation, ')
          ..write('mirrored: $mirrored, ')
          ..write('checksum: $checksum, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tripId,
    kind,
    relativePath,
    captureUtcUs,
    width,
    height,
    rotation,
    mirrored,
    checksum,
    status,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MediaRow &&
          other.id == this.id &&
          other.tripId == this.tripId &&
          other.kind == this.kind &&
          other.relativePath == this.relativePath &&
          other.captureUtcUs == this.captureUtcUs &&
          other.width == this.width &&
          other.height == this.height &&
          other.rotation == this.rotation &&
          other.mirrored == this.mirrored &&
          other.checksum == this.checksum &&
          other.status == this.status);
}

class MediaCompanion extends UpdateCompanion<MediaRow> {
  final Value<String> id;
  final Value<String> tripId;
  final Value<String> kind;
  final Value<String> relativePath;
  final Value<int?> captureUtcUs;
  final Value<int?> width;
  final Value<int?> height;
  final Value<int> rotation;
  final Value<bool> mirrored;
  final Value<String?> checksum;
  final Value<String> status;
  final Value<int> rowid;
  const MediaCompanion({
    this.id = const Value.absent(),
    this.tripId = const Value.absent(),
    this.kind = const Value.absent(),
    this.relativePath = const Value.absent(),
    this.captureUtcUs = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.rotation = const Value.absent(),
    this.mirrored = const Value.absent(),
    this.checksum = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MediaCompanion.insert({
    required String id,
    required String tripId,
    required String kind,
    required String relativePath,
    this.captureUtcUs = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.rotation = const Value.absent(),
    this.mirrored = const Value.absent(),
    this.checksum = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       tripId = Value(tripId),
       kind = Value(kind),
       relativePath = Value(relativePath);
  static Insertable<MediaRow> custom({
    Expression<String>? id,
    Expression<String>? tripId,
    Expression<String>? kind,
    Expression<String>? relativePath,
    Expression<int>? captureUtcUs,
    Expression<int>? width,
    Expression<int>? height,
    Expression<int>? rotation,
    Expression<bool>? mirrored,
    Expression<String>? checksum,
    Expression<String>? status,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tripId != null) 'trip_id': tripId,
      if (kind != null) 'kind': kind,
      if (relativePath != null) 'relative_path': relativePath,
      if (captureUtcUs != null) 'capture_utc_us': captureUtcUs,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (rotation != null) 'rotation': rotation,
      if (mirrored != null) 'mirrored': mirrored,
      if (checksum != null) 'checksum': checksum,
      if (status != null) 'status': status,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MediaCompanion copyWith({
    Value<String>? id,
    Value<String>? tripId,
    Value<String>? kind,
    Value<String>? relativePath,
    Value<int?>? captureUtcUs,
    Value<int?>? width,
    Value<int?>? height,
    Value<int>? rotation,
    Value<bool>? mirrored,
    Value<String?>? checksum,
    Value<String>? status,
    Value<int>? rowid,
  }) {
    return MediaCompanion(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      kind: kind ?? this.kind,
      relativePath: relativePath ?? this.relativePath,
      captureUtcUs: captureUtcUs ?? this.captureUtcUs,
      width: width ?? this.width,
      height: height ?? this.height,
      rotation: rotation ?? this.rotation,
      mirrored: mirrored ?? this.mirrored,
      checksum: checksum ?? this.checksum,
      status: status ?? this.status,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (tripId.present) {
      map['trip_id'] = Variable<String>(tripId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (relativePath.present) {
      map['relative_path'] = Variable<String>(relativePath.value);
    }
    if (captureUtcUs.present) {
      map['capture_utc_us'] = Variable<int>(captureUtcUs.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (rotation.present) {
      map['rotation'] = Variable<int>(rotation.value);
    }
    if (mirrored.present) {
      map['mirrored'] = Variable<bool>(mirrored.value);
    }
    if (checksum.present) {
      map['checksum'] = Variable<String>(checksum.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MediaCompanion(')
          ..write('id: $id, ')
          ..write('tripId: $tripId, ')
          ..write('kind: $kind, ')
          ..write('relativePath: $relativePath, ')
          ..write('captureUtcUs: $captureUtcUs, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('rotation: $rotation, ')
          ..write('mirrored: $mirrored, ')
          ..write('checksum: $checksum, ')
          ..write('status: $status, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FixesTable extends Fixes with TableInfo<$FixesTable, FixRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FixesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _segmentIdMeta = const VerificationMeta(
    'segmentId',
  );
  @override
  late final GeneratedColumn<String> segmentId = GeneratedColumn<String>(
    'segment_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES segment (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _localUsMeta = const VerificationMeta(
    'localUs',
  );
  @override
  late final GeneratedColumn<int> localUs = GeneratedColumn<int>(
    'local_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _measuredUtcUsMeta = const VerificationMeta(
    'measuredUtcUs',
  );
  @override
  late final GeneratedColumn<int> measuredUtcUs = GeneratedColumn<int>(
    'measured_utc_us',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
    'lat',
    aliasedName,
    false,
    check: () => ComparableExpr(lat).isBetweenValues(-90, 90),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lonMeta = const VerificationMeta('lon');
  @override
  late final GeneratedColumn<double> lon = GeneratedColumn<double>(
    'lon',
    aliasedName,
    false,
    check: () => ComparableExpr(lon).isBetweenValues(-180, 180),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _haccMMeta = const VerificationMeta('haccM');
  @override
  late final GeneratedColumn<double> haccM = GeneratedColumn<double>(
    'hacc_m',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _altitudeMMeta = const VerificationMeta(
    'altitudeM',
  );
  @override
  late final GeneratedColumn<double> altitudeM = GeneratedColumn<double>(
    'altitude_m',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _speedMpsMeta = const VerificationMeta(
    'speedMps',
  );
  @override
  late final GeneratedColumn<double> speedMps = GeneratedColumn<double>(
    'speed_mps',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _courseDegMeta = const VerificationMeta(
    'courseDeg',
  );
  @override
  late final GeneratedColumn<double> courseDeg = GeneratedColumn<double>(
    'course_deg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _validMeta = const VerificationMeta('valid');
  @override
  late final GeneratedColumn<bool> valid = GeneratedColumn<bool>(
    'valid',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("valid" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    segmentId,
    localUs,
    measuredUtcUs,
    lat,
    lon,
    haccM,
    altitudeM,
    speedMps,
    courseDeg,
    valid,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fix';
  @override
  VerificationContext validateIntegrity(
    Insertable<FixRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('segment_id')) {
      context.handle(
        _segmentIdMeta,
        segmentId.isAcceptableOrUnknown(data['segment_id']!, _segmentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_segmentIdMeta);
    }
    if (data.containsKey('local_us')) {
      context.handle(
        _localUsMeta,
        localUs.isAcceptableOrUnknown(data['local_us']!, _localUsMeta),
      );
    } else if (isInserting) {
      context.missing(_localUsMeta);
    }
    if (data.containsKey('measured_utc_us')) {
      context.handle(
        _measuredUtcUsMeta,
        measuredUtcUs.isAcceptableOrUnknown(
          data['measured_utc_us']!,
          _measuredUtcUsMeta,
        ),
      );
    }
    if (data.containsKey('lat')) {
      context.handle(
        _latMeta,
        lat.isAcceptableOrUnknown(data['lat']!, _latMeta),
      );
    } else if (isInserting) {
      context.missing(_latMeta);
    }
    if (data.containsKey('lon')) {
      context.handle(
        _lonMeta,
        lon.isAcceptableOrUnknown(data['lon']!, _lonMeta),
      );
    } else if (isInserting) {
      context.missing(_lonMeta);
    }
    if (data.containsKey('hacc_m')) {
      context.handle(
        _haccMMeta,
        haccM.isAcceptableOrUnknown(data['hacc_m']!, _haccMMeta),
      );
    } else if (isInserting) {
      context.missing(_haccMMeta);
    }
    if (data.containsKey('altitude_m')) {
      context.handle(
        _altitudeMMeta,
        altitudeM.isAcceptableOrUnknown(data['altitude_m']!, _altitudeMMeta),
      );
    }
    if (data.containsKey('speed_mps')) {
      context.handle(
        _speedMpsMeta,
        speedMps.isAcceptableOrUnknown(data['speed_mps']!, _speedMpsMeta),
      );
    }
    if (data.containsKey('course_deg')) {
      context.handle(
        _courseDegMeta,
        courseDeg.isAcceptableOrUnknown(data['course_deg']!, _courseDegMeta),
      );
    }
    if (data.containsKey('valid')) {
      context.handle(
        _validMeta,
        valid.isAcceptableOrUnknown(data['valid']!, _validMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FixRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FixRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      segmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}segment_id'],
      )!,
      localUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}local_us'],
      )!,
      measuredUtcUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}measured_utc_us'],
      ),
      lat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat'],
      )!,
      lon: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lon'],
      )!,
      haccM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}hacc_m'],
      )!,
      altitudeM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}altitude_m'],
      ),
      speedMps: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}speed_mps'],
      ),
      courseDeg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}course_deg'],
      ),
      valid: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}valid'],
      )!,
    );
  }

  @override
  $FixesTable createAlias(String alias) {
    return $FixesTable(attachedDatabase, alias);
  }
}

class FixRow extends DataClass implements Insertable<FixRow> {
  final String id;
  final String segmentId;
  final int localUs;
  final int? measuredUtcUs;
  final double lat;
  final double lon;
  final double haccM;
  final double? altitudeM;
  final double? speedMps;
  final double? courseDeg;
  final bool valid;
  const FixRow({
    required this.id,
    required this.segmentId,
    required this.localUs,
    this.measuredUtcUs,
    required this.lat,
    required this.lon,
    required this.haccM,
    this.altitudeM,
    this.speedMps,
    this.courseDeg,
    required this.valid,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['segment_id'] = Variable<String>(segmentId);
    map['local_us'] = Variable<int>(localUs);
    if (!nullToAbsent || measuredUtcUs != null) {
      map['measured_utc_us'] = Variable<int>(measuredUtcUs);
    }
    map['lat'] = Variable<double>(lat);
    map['lon'] = Variable<double>(lon);
    map['hacc_m'] = Variable<double>(haccM);
    if (!nullToAbsent || altitudeM != null) {
      map['altitude_m'] = Variable<double>(altitudeM);
    }
    if (!nullToAbsent || speedMps != null) {
      map['speed_mps'] = Variable<double>(speedMps);
    }
    if (!nullToAbsent || courseDeg != null) {
      map['course_deg'] = Variable<double>(courseDeg);
    }
    map['valid'] = Variable<bool>(valid);
    return map;
  }

  FixesCompanion toCompanion(bool nullToAbsent) {
    return FixesCompanion(
      id: Value(id),
      segmentId: Value(segmentId),
      localUs: Value(localUs),
      measuredUtcUs: measuredUtcUs == null && nullToAbsent
          ? const Value.absent()
          : Value(measuredUtcUs),
      lat: Value(lat),
      lon: Value(lon),
      haccM: Value(haccM),
      altitudeM: altitudeM == null && nullToAbsent
          ? const Value.absent()
          : Value(altitudeM),
      speedMps: speedMps == null && nullToAbsent
          ? const Value.absent()
          : Value(speedMps),
      courseDeg: courseDeg == null && nullToAbsent
          ? const Value.absent()
          : Value(courseDeg),
      valid: Value(valid),
    );
  }

  factory FixRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FixRow(
      id: serializer.fromJson<String>(json['id']),
      segmentId: serializer.fromJson<String>(json['segmentId']),
      localUs: serializer.fromJson<int>(json['localUs']),
      measuredUtcUs: serializer.fromJson<int?>(json['measuredUtcUs']),
      lat: serializer.fromJson<double>(json['lat']),
      lon: serializer.fromJson<double>(json['lon']),
      haccM: serializer.fromJson<double>(json['haccM']),
      altitudeM: serializer.fromJson<double?>(json['altitudeM']),
      speedMps: serializer.fromJson<double?>(json['speedMps']),
      courseDeg: serializer.fromJson<double?>(json['courseDeg']),
      valid: serializer.fromJson<bool>(json['valid']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'segmentId': serializer.toJson<String>(segmentId),
      'localUs': serializer.toJson<int>(localUs),
      'measuredUtcUs': serializer.toJson<int?>(measuredUtcUs),
      'lat': serializer.toJson<double>(lat),
      'lon': serializer.toJson<double>(lon),
      'haccM': serializer.toJson<double>(haccM),
      'altitudeM': serializer.toJson<double?>(altitudeM),
      'speedMps': serializer.toJson<double?>(speedMps),
      'courseDeg': serializer.toJson<double?>(courseDeg),
      'valid': serializer.toJson<bool>(valid),
    };
  }

  FixRow copyWith({
    String? id,
    String? segmentId,
    int? localUs,
    Value<int?> measuredUtcUs = const Value.absent(),
    double? lat,
    double? lon,
    double? haccM,
    Value<double?> altitudeM = const Value.absent(),
    Value<double?> speedMps = const Value.absent(),
    Value<double?> courseDeg = const Value.absent(),
    bool? valid,
  }) => FixRow(
    id: id ?? this.id,
    segmentId: segmentId ?? this.segmentId,
    localUs: localUs ?? this.localUs,
    measuredUtcUs: measuredUtcUs.present
        ? measuredUtcUs.value
        : this.measuredUtcUs,
    lat: lat ?? this.lat,
    lon: lon ?? this.lon,
    haccM: haccM ?? this.haccM,
    altitudeM: altitudeM.present ? altitudeM.value : this.altitudeM,
    speedMps: speedMps.present ? speedMps.value : this.speedMps,
    courseDeg: courseDeg.present ? courseDeg.value : this.courseDeg,
    valid: valid ?? this.valid,
  );
  FixRow copyWithCompanion(FixesCompanion data) {
    return FixRow(
      id: data.id.present ? data.id.value : this.id,
      segmentId: data.segmentId.present ? data.segmentId.value : this.segmentId,
      localUs: data.localUs.present ? data.localUs.value : this.localUs,
      measuredUtcUs: data.measuredUtcUs.present
          ? data.measuredUtcUs.value
          : this.measuredUtcUs,
      lat: data.lat.present ? data.lat.value : this.lat,
      lon: data.lon.present ? data.lon.value : this.lon,
      haccM: data.haccM.present ? data.haccM.value : this.haccM,
      altitudeM: data.altitudeM.present ? data.altitudeM.value : this.altitudeM,
      speedMps: data.speedMps.present ? data.speedMps.value : this.speedMps,
      courseDeg: data.courseDeg.present ? data.courseDeg.value : this.courseDeg,
      valid: data.valid.present ? data.valid.value : this.valid,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FixRow(')
          ..write('id: $id, ')
          ..write('segmentId: $segmentId, ')
          ..write('localUs: $localUs, ')
          ..write('measuredUtcUs: $measuredUtcUs, ')
          ..write('lat: $lat, ')
          ..write('lon: $lon, ')
          ..write('haccM: $haccM, ')
          ..write('altitudeM: $altitudeM, ')
          ..write('speedMps: $speedMps, ')
          ..write('courseDeg: $courseDeg, ')
          ..write('valid: $valid')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    segmentId,
    localUs,
    measuredUtcUs,
    lat,
    lon,
    haccM,
    altitudeM,
    speedMps,
    courseDeg,
    valid,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FixRow &&
          other.id == this.id &&
          other.segmentId == this.segmentId &&
          other.localUs == this.localUs &&
          other.measuredUtcUs == this.measuredUtcUs &&
          other.lat == this.lat &&
          other.lon == this.lon &&
          other.haccM == this.haccM &&
          other.altitudeM == this.altitudeM &&
          other.speedMps == this.speedMps &&
          other.courseDeg == this.courseDeg &&
          other.valid == this.valid);
}

class FixesCompanion extends UpdateCompanion<FixRow> {
  final Value<String> id;
  final Value<String> segmentId;
  final Value<int> localUs;
  final Value<int?> measuredUtcUs;
  final Value<double> lat;
  final Value<double> lon;
  final Value<double> haccM;
  final Value<double?> altitudeM;
  final Value<double?> speedMps;
  final Value<double?> courseDeg;
  final Value<bool> valid;
  final Value<int> rowid;
  const FixesCompanion({
    this.id = const Value.absent(),
    this.segmentId = const Value.absent(),
    this.localUs = const Value.absent(),
    this.measuredUtcUs = const Value.absent(),
    this.lat = const Value.absent(),
    this.lon = const Value.absent(),
    this.haccM = const Value.absent(),
    this.altitudeM = const Value.absent(),
    this.speedMps = const Value.absent(),
    this.courseDeg = const Value.absent(),
    this.valid = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FixesCompanion.insert({
    required String id,
    required String segmentId,
    required int localUs,
    this.measuredUtcUs = const Value.absent(),
    required double lat,
    required double lon,
    required double haccM,
    this.altitudeM = const Value.absent(),
    this.speedMps = const Value.absent(),
    this.courseDeg = const Value.absent(),
    this.valid = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       segmentId = Value(segmentId),
       localUs = Value(localUs),
       lat = Value(lat),
       lon = Value(lon),
       haccM = Value(haccM);
  static Insertable<FixRow> custom({
    Expression<String>? id,
    Expression<String>? segmentId,
    Expression<int>? localUs,
    Expression<int>? measuredUtcUs,
    Expression<double>? lat,
    Expression<double>? lon,
    Expression<double>? haccM,
    Expression<double>? altitudeM,
    Expression<double>? speedMps,
    Expression<double>? courseDeg,
    Expression<bool>? valid,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (segmentId != null) 'segment_id': segmentId,
      if (localUs != null) 'local_us': localUs,
      if (measuredUtcUs != null) 'measured_utc_us': measuredUtcUs,
      if (lat != null) 'lat': lat,
      if (lon != null) 'lon': lon,
      if (haccM != null) 'hacc_m': haccM,
      if (altitudeM != null) 'altitude_m': altitudeM,
      if (speedMps != null) 'speed_mps': speedMps,
      if (courseDeg != null) 'course_deg': courseDeg,
      if (valid != null) 'valid': valid,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FixesCompanion copyWith({
    Value<String>? id,
    Value<String>? segmentId,
    Value<int>? localUs,
    Value<int?>? measuredUtcUs,
    Value<double>? lat,
    Value<double>? lon,
    Value<double>? haccM,
    Value<double?>? altitudeM,
    Value<double?>? speedMps,
    Value<double?>? courseDeg,
    Value<bool>? valid,
    Value<int>? rowid,
  }) {
    return FixesCompanion(
      id: id ?? this.id,
      segmentId: segmentId ?? this.segmentId,
      localUs: localUs ?? this.localUs,
      measuredUtcUs: measuredUtcUs ?? this.measuredUtcUs,
      lat: lat ?? this.lat,
      lon: lon ?? this.lon,
      haccM: haccM ?? this.haccM,
      altitudeM: altitudeM ?? this.altitudeM,
      speedMps: speedMps ?? this.speedMps,
      courseDeg: courseDeg ?? this.courseDeg,
      valid: valid ?? this.valid,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (segmentId.present) {
      map['segment_id'] = Variable<String>(segmentId.value);
    }
    if (localUs.present) {
      map['local_us'] = Variable<int>(localUs.value);
    }
    if (measuredUtcUs.present) {
      map['measured_utc_us'] = Variable<int>(measuredUtcUs.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lon.present) {
      map['lon'] = Variable<double>(lon.value);
    }
    if (haccM.present) {
      map['hacc_m'] = Variable<double>(haccM.value);
    }
    if (altitudeM.present) {
      map['altitude_m'] = Variable<double>(altitudeM.value);
    }
    if (speedMps.present) {
      map['speed_mps'] = Variable<double>(speedMps.value);
    }
    if (courseDeg.present) {
      map['course_deg'] = Variable<double>(courseDeg.value);
    }
    if (valid.present) {
      map['valid'] = Variable<bool>(valid.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FixesCompanion(')
          ..write('id: $id, ')
          ..write('segmentId: $segmentId, ')
          ..write('localUs: $localUs, ')
          ..write('measuredUtcUs: $measuredUtcUs, ')
          ..write('lat: $lat, ')
          ..write('lon: $lon, ')
          ..write('haccM: $haccM, ')
          ..write('altitudeM: $altitudeM, ')
          ..write('speedMps: $speedMps, ')
          ..write('courseDeg: $courseDeg, ')
          ..write('valid: $valid, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ModelsTable extends Models with TableInfo<$ModelsTable, ModelRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ModelsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _familyMeta = const VerificationMeta('family');
  @override
  late final GeneratedColumn<String> family = GeneratedColumn<String>(
    'family',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<String> version = GeneratedColumn<String>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelsJsonMeta = const VerificationMeta(
    'labelsJson',
  );
  @override
  late final GeneratedColumn<String> labelsJson = GeneratedColumn<String>(
    'labels_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _preprocessingJsonMeta = const VerificationMeta(
    'preprocessingJson',
  );
  @override
  late final GeneratedColumn<String> preprocessingJson =
      GeneratedColumn<String>(
        'preprocessing_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _licenceRefMeta = const VerificationMeta(
    'licenceRef',
  );
  @override
  late final GeneratedColumn<String> licenceRef = GeneratedColumn<String>(
    'licence_ref',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    family,
    version,
    sha256,
    labelsJson,
    preprocessingJson,
    licenceRef,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'model';
  @override
  VerificationContext validateIntegrity(
    Insertable<ModelRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('family')) {
      context.handle(
        _familyMeta,
        family.isAcceptableOrUnknown(data['family']!, _familyMeta),
      );
    } else if (isInserting) {
      context.missing(_familyMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('labels_json')) {
      context.handle(
        _labelsJsonMeta,
        labelsJson.isAcceptableOrUnknown(data['labels_json']!, _labelsJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_labelsJsonMeta);
    }
    if (data.containsKey('preprocessing_json')) {
      context.handle(
        _preprocessingJsonMeta,
        preprocessingJson.isAcceptableOrUnknown(
          data['preprocessing_json']!,
          _preprocessingJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_preprocessingJsonMeta);
    }
    if (data.containsKey('licence_ref')) {
      context.handle(
        _licenceRefMeta,
        licenceRef.isAcceptableOrUnknown(data['licence_ref']!, _licenceRefMeta),
      );
    } else if (isInserting) {
      context.missing(_licenceRefMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ModelRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ModelRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      family: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}family'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version'],
      )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      )!,
      labelsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}labels_json'],
      )!,
      preprocessingJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preprocessing_json'],
      )!,
      licenceRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}licence_ref'],
      )!,
    );
  }

  @override
  $ModelsTable createAlias(String alias) {
    return $ModelsTable(attachedDatabase, alias);
  }
}

class ModelRow extends DataClass implements Insertable<ModelRow> {
  final String id;
  final String family;
  final String version;
  final String sha256;
  final String labelsJson;
  final String preprocessingJson;
  final String licenceRef;
  const ModelRow({
    required this.id,
    required this.family,
    required this.version,
    required this.sha256,
    required this.labelsJson,
    required this.preprocessingJson,
    required this.licenceRef,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['family'] = Variable<String>(family);
    map['version'] = Variable<String>(version);
    map['sha256'] = Variable<String>(sha256);
    map['labels_json'] = Variable<String>(labelsJson);
    map['preprocessing_json'] = Variable<String>(preprocessingJson);
    map['licence_ref'] = Variable<String>(licenceRef);
    return map;
  }

  ModelsCompanion toCompanion(bool nullToAbsent) {
    return ModelsCompanion(
      id: Value(id),
      family: Value(family),
      version: Value(version),
      sha256: Value(sha256),
      labelsJson: Value(labelsJson),
      preprocessingJson: Value(preprocessingJson),
      licenceRef: Value(licenceRef),
    );
  }

  factory ModelRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ModelRow(
      id: serializer.fromJson<String>(json['id']),
      family: serializer.fromJson<String>(json['family']),
      version: serializer.fromJson<String>(json['version']),
      sha256: serializer.fromJson<String>(json['sha256']),
      labelsJson: serializer.fromJson<String>(json['labelsJson']),
      preprocessingJson: serializer.fromJson<String>(json['preprocessingJson']),
      licenceRef: serializer.fromJson<String>(json['licenceRef']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'family': serializer.toJson<String>(family),
      'version': serializer.toJson<String>(version),
      'sha256': serializer.toJson<String>(sha256),
      'labelsJson': serializer.toJson<String>(labelsJson),
      'preprocessingJson': serializer.toJson<String>(preprocessingJson),
      'licenceRef': serializer.toJson<String>(licenceRef),
    };
  }

  ModelRow copyWith({
    String? id,
    String? family,
    String? version,
    String? sha256,
    String? labelsJson,
    String? preprocessingJson,
    String? licenceRef,
  }) => ModelRow(
    id: id ?? this.id,
    family: family ?? this.family,
    version: version ?? this.version,
    sha256: sha256 ?? this.sha256,
    labelsJson: labelsJson ?? this.labelsJson,
    preprocessingJson: preprocessingJson ?? this.preprocessingJson,
    licenceRef: licenceRef ?? this.licenceRef,
  );
  ModelRow copyWithCompanion(ModelsCompanion data) {
    return ModelRow(
      id: data.id.present ? data.id.value : this.id,
      family: data.family.present ? data.family.value : this.family,
      version: data.version.present ? data.version.value : this.version,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      labelsJson: data.labelsJson.present
          ? data.labelsJson.value
          : this.labelsJson,
      preprocessingJson: data.preprocessingJson.present
          ? data.preprocessingJson.value
          : this.preprocessingJson,
      licenceRef: data.licenceRef.present
          ? data.licenceRef.value
          : this.licenceRef,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ModelRow(')
          ..write('id: $id, ')
          ..write('family: $family, ')
          ..write('version: $version, ')
          ..write('sha256: $sha256, ')
          ..write('labelsJson: $labelsJson, ')
          ..write('preprocessingJson: $preprocessingJson, ')
          ..write('licenceRef: $licenceRef')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    family,
    version,
    sha256,
    labelsJson,
    preprocessingJson,
    licenceRef,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ModelRow &&
          other.id == this.id &&
          other.family == this.family &&
          other.version == this.version &&
          other.sha256 == this.sha256 &&
          other.labelsJson == this.labelsJson &&
          other.preprocessingJson == this.preprocessingJson &&
          other.licenceRef == this.licenceRef);
}

class ModelsCompanion extends UpdateCompanion<ModelRow> {
  final Value<String> id;
  final Value<String> family;
  final Value<String> version;
  final Value<String> sha256;
  final Value<String> labelsJson;
  final Value<String> preprocessingJson;
  final Value<String> licenceRef;
  final Value<int> rowid;
  const ModelsCompanion({
    this.id = const Value.absent(),
    this.family = const Value.absent(),
    this.version = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.labelsJson = const Value.absent(),
    this.preprocessingJson = const Value.absent(),
    this.licenceRef = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ModelsCompanion.insert({
    required String id,
    required String family,
    required String version,
    required String sha256,
    required String labelsJson,
    required String preprocessingJson,
    required String licenceRef,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       family = Value(family),
       version = Value(version),
       sha256 = Value(sha256),
       labelsJson = Value(labelsJson),
       preprocessingJson = Value(preprocessingJson),
       licenceRef = Value(licenceRef);
  static Insertable<ModelRow> custom({
    Expression<String>? id,
    Expression<String>? family,
    Expression<String>? version,
    Expression<String>? sha256,
    Expression<String>? labelsJson,
    Expression<String>? preprocessingJson,
    Expression<String>? licenceRef,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (family != null) 'family': family,
      if (version != null) 'version': version,
      if (sha256 != null) 'sha256': sha256,
      if (labelsJson != null) 'labels_json': labelsJson,
      if (preprocessingJson != null) 'preprocessing_json': preprocessingJson,
      if (licenceRef != null) 'licence_ref': licenceRef,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ModelsCompanion copyWith({
    Value<String>? id,
    Value<String>? family,
    Value<String>? version,
    Value<String>? sha256,
    Value<String>? labelsJson,
    Value<String>? preprocessingJson,
    Value<String>? licenceRef,
    Value<int>? rowid,
  }) {
    return ModelsCompanion(
      id: id ?? this.id,
      family: family ?? this.family,
      version: version ?? this.version,
      sha256: sha256 ?? this.sha256,
      labelsJson: labelsJson ?? this.labelsJson,
      preprocessingJson: preprocessingJson ?? this.preprocessingJson,
      licenceRef: licenceRef ?? this.licenceRef,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (family.present) {
      map['family'] = Variable<String>(family.value);
    }
    if (version.present) {
      map['version'] = Variable<String>(version.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (labelsJson.present) {
      map['labels_json'] = Variable<String>(labelsJson.value);
    }
    if (preprocessingJson.present) {
      map['preprocessing_json'] = Variable<String>(preprocessingJson.value);
    }
    if (licenceRef.present) {
      map['licence_ref'] = Variable<String>(licenceRef.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ModelsCompanion(')
          ..write('id: $id, ')
          ..write('family: $family, ')
          ..write('version: $version, ')
          ..write('sha256: $sha256, ')
          ..write('labelsJson: $labelsJson, ')
          ..write('preprocessingJson: $preprocessingJson, ')
          ..write('licenceRef: $licenceRef, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AnalysisRunsTable extends AnalysisRuns
    with TableInfo<$AnalysisRunsTable, AnalysisRunRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnalysisRunsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tripIdMeta = const VerificationMeta('tripId');
  @override
  late final GeneratedColumn<String> tripId = GeneratedColumn<String>(
    'trip_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES trip (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _modelIdMeta = const VerificationMeta(
    'modelId',
  );
  @override
  late final GeneratedColumn<String> modelId = GeneratedColumn<String>(
    'model_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES model (id)',
    ),
  );
  static const VerificationMeta _settingsJsonMeta = const VerificationMeta(
    'settingsJson',
  );
  @override
  late final GeneratedColumn<String> settingsJson = GeneratedColumn<String>(
    'settings_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _checkpointUsMeta = const VerificationMeta(
    'checkpointUs',
  );
  @override
  late final GeneratedColumn<int> checkpointUs = GeneratedColumn<int>(
    'checkpoint_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdUtcUsMeta = const VerificationMeta(
    'createdUtcUs',
  );
  @override
  late final GeneratedColumn<int> createdUtcUs = GeneratedColumn<int>(
    'created_utc_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tripId,
    modelId,
    settingsJson,
    state,
    checkpointUs,
    createdUtcUs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'analysis_run';
  @override
  VerificationContext validateIntegrity(
    Insertable<AnalysisRunRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('trip_id')) {
      context.handle(
        _tripIdMeta,
        tripId.isAcceptableOrUnknown(data['trip_id']!, _tripIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tripIdMeta);
    }
    if (data.containsKey('model_id')) {
      context.handle(
        _modelIdMeta,
        modelId.isAcceptableOrUnknown(data['model_id']!, _modelIdMeta),
      );
    } else if (isInserting) {
      context.missing(_modelIdMeta);
    }
    if (data.containsKey('settings_json')) {
      context.handle(
        _settingsJsonMeta,
        settingsJson.isAcceptableOrUnknown(
          data['settings_json']!,
          _settingsJsonMeta,
        ),
      );
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('checkpoint_us')) {
      context.handle(
        _checkpointUsMeta,
        checkpointUs.isAcceptableOrUnknown(
          data['checkpoint_us']!,
          _checkpointUsMeta,
        ),
      );
    }
    if (data.containsKey('created_utc_us')) {
      context.handle(
        _createdUtcUsMeta,
        createdUtcUs.isAcceptableOrUnknown(
          data['created_utc_us']!,
          _createdUtcUsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdUtcUsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AnalysisRunRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AnalysisRunRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      tripId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trip_id'],
      )!,
      modelId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model_id'],
      )!,
      settingsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}settings_json'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      checkpointUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}checkpoint_us'],
      )!,
      createdUtcUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_utc_us'],
      )!,
    );
  }

  @override
  $AnalysisRunsTable createAlias(String alias) {
    return $AnalysisRunsTable(attachedDatabase, alias);
  }
}

class AnalysisRunRow extends DataClass implements Insertable<AnalysisRunRow> {
  final String id;
  final String tripId;
  final String modelId;
  final String settingsJson;
  final String state;
  final int checkpointUs;
  final int createdUtcUs;
  const AnalysisRunRow({
    required this.id,
    required this.tripId,
    required this.modelId,
    required this.settingsJson,
    required this.state,
    required this.checkpointUs,
    required this.createdUtcUs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['trip_id'] = Variable<String>(tripId);
    map['model_id'] = Variable<String>(modelId);
    map['settings_json'] = Variable<String>(settingsJson);
    map['state'] = Variable<String>(state);
    map['checkpoint_us'] = Variable<int>(checkpointUs);
    map['created_utc_us'] = Variable<int>(createdUtcUs);
    return map;
  }

  AnalysisRunsCompanion toCompanion(bool nullToAbsent) {
    return AnalysisRunsCompanion(
      id: Value(id),
      tripId: Value(tripId),
      modelId: Value(modelId),
      settingsJson: Value(settingsJson),
      state: Value(state),
      checkpointUs: Value(checkpointUs),
      createdUtcUs: Value(createdUtcUs),
    );
  }

  factory AnalysisRunRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AnalysisRunRow(
      id: serializer.fromJson<String>(json['id']),
      tripId: serializer.fromJson<String>(json['tripId']),
      modelId: serializer.fromJson<String>(json['modelId']),
      settingsJson: serializer.fromJson<String>(json['settingsJson']),
      state: serializer.fromJson<String>(json['state']),
      checkpointUs: serializer.fromJson<int>(json['checkpointUs']),
      createdUtcUs: serializer.fromJson<int>(json['createdUtcUs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'tripId': serializer.toJson<String>(tripId),
      'modelId': serializer.toJson<String>(modelId),
      'settingsJson': serializer.toJson<String>(settingsJson),
      'state': serializer.toJson<String>(state),
      'checkpointUs': serializer.toJson<int>(checkpointUs),
      'createdUtcUs': serializer.toJson<int>(createdUtcUs),
    };
  }

  AnalysisRunRow copyWith({
    String? id,
    String? tripId,
    String? modelId,
    String? settingsJson,
    String? state,
    int? checkpointUs,
    int? createdUtcUs,
  }) => AnalysisRunRow(
    id: id ?? this.id,
    tripId: tripId ?? this.tripId,
    modelId: modelId ?? this.modelId,
    settingsJson: settingsJson ?? this.settingsJson,
    state: state ?? this.state,
    checkpointUs: checkpointUs ?? this.checkpointUs,
    createdUtcUs: createdUtcUs ?? this.createdUtcUs,
  );
  AnalysisRunRow copyWithCompanion(AnalysisRunsCompanion data) {
    return AnalysisRunRow(
      id: data.id.present ? data.id.value : this.id,
      tripId: data.tripId.present ? data.tripId.value : this.tripId,
      modelId: data.modelId.present ? data.modelId.value : this.modelId,
      settingsJson: data.settingsJson.present
          ? data.settingsJson.value
          : this.settingsJson,
      state: data.state.present ? data.state.value : this.state,
      checkpointUs: data.checkpointUs.present
          ? data.checkpointUs.value
          : this.checkpointUs,
      createdUtcUs: data.createdUtcUs.present
          ? data.createdUtcUs.value
          : this.createdUtcUs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AnalysisRunRow(')
          ..write('id: $id, ')
          ..write('tripId: $tripId, ')
          ..write('modelId: $modelId, ')
          ..write('settingsJson: $settingsJson, ')
          ..write('state: $state, ')
          ..write('checkpointUs: $checkpointUs, ')
          ..write('createdUtcUs: $createdUtcUs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tripId,
    modelId,
    settingsJson,
    state,
    checkpointUs,
    createdUtcUs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AnalysisRunRow &&
          other.id == this.id &&
          other.tripId == this.tripId &&
          other.modelId == this.modelId &&
          other.settingsJson == this.settingsJson &&
          other.state == this.state &&
          other.checkpointUs == this.checkpointUs &&
          other.createdUtcUs == this.createdUtcUs);
}

class AnalysisRunsCompanion extends UpdateCompanion<AnalysisRunRow> {
  final Value<String> id;
  final Value<String> tripId;
  final Value<String> modelId;
  final Value<String> settingsJson;
  final Value<String> state;
  final Value<int> checkpointUs;
  final Value<int> createdUtcUs;
  final Value<int> rowid;
  const AnalysisRunsCompanion({
    this.id = const Value.absent(),
    this.tripId = const Value.absent(),
    this.modelId = const Value.absent(),
    this.settingsJson = const Value.absent(),
    this.state = const Value.absent(),
    this.checkpointUs = const Value.absent(),
    this.createdUtcUs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AnalysisRunsCompanion.insert({
    required String id,
    required String tripId,
    required String modelId,
    this.settingsJson = const Value.absent(),
    required String state,
    this.checkpointUs = const Value.absent(),
    required int createdUtcUs,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       tripId = Value(tripId),
       modelId = Value(modelId),
       state = Value(state),
       createdUtcUs = Value(createdUtcUs);
  static Insertable<AnalysisRunRow> custom({
    Expression<String>? id,
    Expression<String>? tripId,
    Expression<String>? modelId,
    Expression<String>? settingsJson,
    Expression<String>? state,
    Expression<int>? checkpointUs,
    Expression<int>? createdUtcUs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tripId != null) 'trip_id': tripId,
      if (modelId != null) 'model_id': modelId,
      if (settingsJson != null) 'settings_json': settingsJson,
      if (state != null) 'state': state,
      if (checkpointUs != null) 'checkpoint_us': checkpointUs,
      if (createdUtcUs != null) 'created_utc_us': createdUtcUs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AnalysisRunsCompanion copyWith({
    Value<String>? id,
    Value<String>? tripId,
    Value<String>? modelId,
    Value<String>? settingsJson,
    Value<String>? state,
    Value<int>? checkpointUs,
    Value<int>? createdUtcUs,
    Value<int>? rowid,
  }) {
    return AnalysisRunsCompanion(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      modelId: modelId ?? this.modelId,
      settingsJson: settingsJson ?? this.settingsJson,
      state: state ?? this.state,
      checkpointUs: checkpointUs ?? this.checkpointUs,
      createdUtcUs: createdUtcUs ?? this.createdUtcUs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (tripId.present) {
      map['trip_id'] = Variable<String>(tripId.value);
    }
    if (modelId.present) {
      map['model_id'] = Variable<String>(modelId.value);
    }
    if (settingsJson.present) {
      map['settings_json'] = Variable<String>(settingsJson.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (checkpointUs.present) {
      map['checkpoint_us'] = Variable<int>(checkpointUs.value);
    }
    if (createdUtcUs.present) {
      map['created_utc_us'] = Variable<int>(createdUtcUs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnalysisRunsCompanion(')
          ..write('id: $id, ')
          ..write('tripId: $tripId, ')
          ..write('modelId: $modelId, ')
          ..write('settingsJson: $settingsJson, ')
          ..write('state: $state, ')
          ..write('checkpointUs: $checkpointUs, ')
          ..write('createdUtcUs: $createdUtcUs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FramesTable extends Frames with TableInfo<$FramesTable, FrameRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FramesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _runIdMeta = const VerificationMeta('runId');
  @override
  late final GeneratedColumn<String> runId = GeneratedColumn<String>(
    'run_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES analysis_run (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _segmentIdMeta = const VerificationMeta(
    'segmentId',
  );
  @override
  late final GeneratedColumn<String> segmentId = GeneratedColumn<String>(
    'segment_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES segment (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _localUsMeta = const VerificationMeta(
    'localUs',
  );
  @override
  late final GeneratedColumn<int> localUs = GeneratedColumn<int>(
    'local_us',
    aliasedName,
    false,
    check: () => ComparableExpr(localUs).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationUsMeta = const VerificationMeta(
    'durationUs',
  );
  @override
  late final GeneratedColumn<int> durationUs = GeneratedColumn<int>(
    'duration_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('analysed'),
  );
  static const VerificationMeta _sourcePtsMeta = const VerificationMeta(
    'sourcePts',
  );
  @override
  late final GeneratedColumn<int> sourcePts = GeneratedColumn<int>(
    'source_pts',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    runId,
    segmentId,
    localUs,
    durationUs,
    status,
    sourcePts,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'frame';
  @override
  VerificationContext validateIntegrity(
    Insertable<FrameRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('run_id')) {
      context.handle(
        _runIdMeta,
        runId.isAcceptableOrUnknown(data['run_id']!, _runIdMeta),
      );
    } else if (isInserting) {
      context.missing(_runIdMeta);
    }
    if (data.containsKey('segment_id')) {
      context.handle(
        _segmentIdMeta,
        segmentId.isAcceptableOrUnknown(data['segment_id']!, _segmentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_segmentIdMeta);
    }
    if (data.containsKey('local_us')) {
      context.handle(
        _localUsMeta,
        localUs.isAcceptableOrUnknown(data['local_us']!, _localUsMeta),
      );
    } else if (isInserting) {
      context.missing(_localUsMeta);
    }
    if (data.containsKey('duration_us')) {
      context.handle(
        _durationUsMeta,
        durationUs.isAcceptableOrUnknown(data['duration_us']!, _durationUsMeta),
      );
    } else if (isInserting) {
      context.missing(_durationUsMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('source_pts')) {
      context.handle(
        _sourcePtsMeta,
        sourcePts.isAcceptableOrUnknown(data['source_pts']!, _sourcePtsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {runId, segmentId, localUs},
  ];
  @override
  FrameRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FrameRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      runId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}run_id'],
      )!,
      segmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}segment_id'],
      )!,
      localUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}local_us'],
      )!,
      durationUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_us'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      sourcePts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_pts'],
      ),
    );
  }

  @override
  $FramesTable createAlias(String alias) {
    return $FramesTable(attachedDatabase, alias);
  }
}

class FrameRow extends DataClass implements Insertable<FrameRow> {
  final String id;
  final String runId;
  final String segmentId;
  final int localUs;
  final int durationUs;
  final String status;
  final int? sourcePts;
  const FrameRow({
    required this.id,
    required this.runId,
    required this.segmentId,
    required this.localUs,
    required this.durationUs,
    required this.status,
    this.sourcePts,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['run_id'] = Variable<String>(runId);
    map['segment_id'] = Variable<String>(segmentId);
    map['local_us'] = Variable<int>(localUs);
    map['duration_us'] = Variable<int>(durationUs);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || sourcePts != null) {
      map['source_pts'] = Variable<int>(sourcePts);
    }
    return map;
  }

  FramesCompanion toCompanion(bool nullToAbsent) {
    return FramesCompanion(
      id: Value(id),
      runId: Value(runId),
      segmentId: Value(segmentId),
      localUs: Value(localUs),
      durationUs: Value(durationUs),
      status: Value(status),
      sourcePts: sourcePts == null && nullToAbsent
          ? const Value.absent()
          : Value(sourcePts),
    );
  }

  factory FrameRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FrameRow(
      id: serializer.fromJson<String>(json['id']),
      runId: serializer.fromJson<String>(json['runId']),
      segmentId: serializer.fromJson<String>(json['segmentId']),
      localUs: serializer.fromJson<int>(json['localUs']),
      durationUs: serializer.fromJson<int>(json['durationUs']),
      status: serializer.fromJson<String>(json['status']),
      sourcePts: serializer.fromJson<int?>(json['sourcePts']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'runId': serializer.toJson<String>(runId),
      'segmentId': serializer.toJson<String>(segmentId),
      'localUs': serializer.toJson<int>(localUs),
      'durationUs': serializer.toJson<int>(durationUs),
      'status': serializer.toJson<String>(status),
      'sourcePts': serializer.toJson<int?>(sourcePts),
    };
  }

  FrameRow copyWith({
    String? id,
    String? runId,
    String? segmentId,
    int? localUs,
    int? durationUs,
    String? status,
    Value<int?> sourcePts = const Value.absent(),
  }) => FrameRow(
    id: id ?? this.id,
    runId: runId ?? this.runId,
    segmentId: segmentId ?? this.segmentId,
    localUs: localUs ?? this.localUs,
    durationUs: durationUs ?? this.durationUs,
    status: status ?? this.status,
    sourcePts: sourcePts.present ? sourcePts.value : this.sourcePts,
  );
  FrameRow copyWithCompanion(FramesCompanion data) {
    return FrameRow(
      id: data.id.present ? data.id.value : this.id,
      runId: data.runId.present ? data.runId.value : this.runId,
      segmentId: data.segmentId.present ? data.segmentId.value : this.segmentId,
      localUs: data.localUs.present ? data.localUs.value : this.localUs,
      durationUs: data.durationUs.present
          ? data.durationUs.value
          : this.durationUs,
      status: data.status.present ? data.status.value : this.status,
      sourcePts: data.sourcePts.present ? data.sourcePts.value : this.sourcePts,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FrameRow(')
          ..write('id: $id, ')
          ..write('runId: $runId, ')
          ..write('segmentId: $segmentId, ')
          ..write('localUs: $localUs, ')
          ..write('durationUs: $durationUs, ')
          ..write('status: $status, ')
          ..write('sourcePts: $sourcePts')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, runId, segmentId, localUs, durationUs, status, sourcePts);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FrameRow &&
          other.id == this.id &&
          other.runId == this.runId &&
          other.segmentId == this.segmentId &&
          other.localUs == this.localUs &&
          other.durationUs == this.durationUs &&
          other.status == this.status &&
          other.sourcePts == this.sourcePts);
}

class FramesCompanion extends UpdateCompanion<FrameRow> {
  final Value<String> id;
  final Value<String> runId;
  final Value<String> segmentId;
  final Value<int> localUs;
  final Value<int> durationUs;
  final Value<String> status;
  final Value<int?> sourcePts;
  final Value<int> rowid;
  const FramesCompanion({
    this.id = const Value.absent(),
    this.runId = const Value.absent(),
    this.segmentId = const Value.absent(),
    this.localUs = const Value.absent(),
    this.durationUs = const Value.absent(),
    this.status = const Value.absent(),
    this.sourcePts = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FramesCompanion.insert({
    required String id,
    required String runId,
    required String segmentId,
    required int localUs,
    required int durationUs,
    this.status = const Value.absent(),
    this.sourcePts = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       runId = Value(runId),
       segmentId = Value(segmentId),
       localUs = Value(localUs),
       durationUs = Value(durationUs);
  static Insertable<FrameRow> custom({
    Expression<String>? id,
    Expression<String>? runId,
    Expression<String>? segmentId,
    Expression<int>? localUs,
    Expression<int>? durationUs,
    Expression<String>? status,
    Expression<int>? sourcePts,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (runId != null) 'run_id': runId,
      if (segmentId != null) 'segment_id': segmentId,
      if (localUs != null) 'local_us': localUs,
      if (durationUs != null) 'duration_us': durationUs,
      if (status != null) 'status': status,
      if (sourcePts != null) 'source_pts': sourcePts,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FramesCompanion copyWith({
    Value<String>? id,
    Value<String>? runId,
    Value<String>? segmentId,
    Value<int>? localUs,
    Value<int>? durationUs,
    Value<String>? status,
    Value<int?>? sourcePts,
    Value<int>? rowid,
  }) {
    return FramesCompanion(
      id: id ?? this.id,
      runId: runId ?? this.runId,
      segmentId: segmentId ?? this.segmentId,
      localUs: localUs ?? this.localUs,
      durationUs: durationUs ?? this.durationUs,
      status: status ?? this.status,
      sourcePts: sourcePts ?? this.sourcePts,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (runId.present) {
      map['run_id'] = Variable<String>(runId.value);
    }
    if (segmentId.present) {
      map['segment_id'] = Variable<String>(segmentId.value);
    }
    if (localUs.present) {
      map['local_us'] = Variable<int>(localUs.value);
    }
    if (durationUs.present) {
      map['duration_us'] = Variable<int>(durationUs.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (sourcePts.present) {
      map['source_pts'] = Variable<int>(sourcePts.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FramesCompanion(')
          ..write('id: $id, ')
          ..write('runId: $runId, ')
          ..write('segmentId: $segmentId, ')
          ..write('localUs: $localUs, ')
          ..write('durationUs: $durationUs, ')
          ..write('status: $status, ')
          ..write('sourcePts: $sourcePts, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TracksTable extends Tracks with TableInfo<$TracksTable, TrackRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TracksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _runIdMeta = const VerificationMeta('runId');
  @override
  late final GeneratedColumn<String> runId = GeneratedColumn<String>(
    'run_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES analysis_run (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _segmentIdMeta = const VerificationMeta(
    'segmentId',
  );
  @override
  late final GeneratedColumn<String> segmentId = GeneratedColumn<String>(
    'segment_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES segment (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _classIdMeta = const VerificationMeta(
    'classId',
  );
  @override
  late final GeneratedColumn<int> classId = GeneratedColumn<int>(
    'class_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _firstUsMeta = const VerificationMeta(
    'firstUs',
  );
  @override
  late final GeneratedColumn<int> firstUs = GeneratedColumn<int>(
    'first_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastUsMeta = const VerificationMeta('lastUs');
  @override
  late final GeneratedColumn<int> lastUs = GeneratedColumn<int>(
    'last_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hitsMeta = const VerificationMeta('hits');
  @override
  late final GeneratedColumn<int> hits = GeneratedColumn<int>(
    'hits',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _representativeDetectionIdMeta =
      const VerificationMeta('representativeDetectionId');
  @override
  late final GeneratedColumn<String> representativeDetectionId =
      GeneratedColumn<String>(
        'representative_detection_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _thumbnailPathMeta = const VerificationMeta(
    'thumbnailPath',
  );
  @override
  late final GeneratedColumn<String> thumbnailPath = GeneratedColumn<String>(
    'thumbnail_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    runId,
    segmentId,
    classId,
    firstUs,
    lastUs,
    hits,
    representativeDetectionId,
    thumbnailPath,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'track';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrackRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('run_id')) {
      context.handle(
        _runIdMeta,
        runId.isAcceptableOrUnknown(data['run_id']!, _runIdMeta),
      );
    } else if (isInserting) {
      context.missing(_runIdMeta);
    }
    if (data.containsKey('segment_id')) {
      context.handle(
        _segmentIdMeta,
        segmentId.isAcceptableOrUnknown(data['segment_id']!, _segmentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_segmentIdMeta);
    }
    if (data.containsKey('class_id')) {
      context.handle(
        _classIdMeta,
        classId.isAcceptableOrUnknown(data['class_id']!, _classIdMeta),
      );
    } else if (isInserting) {
      context.missing(_classIdMeta);
    }
    if (data.containsKey('first_us')) {
      context.handle(
        _firstUsMeta,
        firstUs.isAcceptableOrUnknown(data['first_us']!, _firstUsMeta),
      );
    } else if (isInserting) {
      context.missing(_firstUsMeta);
    }
    if (data.containsKey('last_us')) {
      context.handle(
        _lastUsMeta,
        lastUs.isAcceptableOrUnknown(data['last_us']!, _lastUsMeta),
      );
    } else if (isInserting) {
      context.missing(_lastUsMeta);
    }
    if (data.containsKey('hits')) {
      context.handle(
        _hitsMeta,
        hits.isAcceptableOrUnknown(data['hits']!, _hitsMeta),
      );
    } else if (isInserting) {
      context.missing(_hitsMeta);
    }
    if (data.containsKey('representative_detection_id')) {
      context.handle(
        _representativeDetectionIdMeta,
        representativeDetectionId.isAcceptableOrUnknown(
          data['representative_detection_id']!,
          _representativeDetectionIdMeta,
        ),
      );
    }
    if (data.containsKey('thumbnail_path')) {
      context.handle(
        _thumbnailPathMeta,
        thumbnailPath.isAcceptableOrUnknown(
          data['thumbnail_path']!,
          _thumbnailPathMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TrackRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrackRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      runId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}run_id'],
      )!,
      segmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}segment_id'],
      )!,
      classId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}class_id'],
      )!,
      firstUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}first_us'],
      )!,
      lastUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_us'],
      )!,
      hits: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hits'],
      )!,
      representativeDetectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}representative_detection_id'],
      ),
      thumbnailPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumbnail_path'],
      ),
    );
  }

  @override
  $TracksTable createAlias(String alias) {
    return $TracksTable(attachedDatabase, alias);
  }
}

class TrackRow extends DataClass implements Insertable<TrackRow> {
  final String id;
  final String runId;
  final String segmentId;
  final int classId;
  final int firstUs;
  final int lastUs;
  final int hits;
  final String? representativeDetectionId;
  final String? thumbnailPath;
  const TrackRow({
    required this.id,
    required this.runId,
    required this.segmentId,
    required this.classId,
    required this.firstUs,
    required this.lastUs,
    required this.hits,
    this.representativeDetectionId,
    this.thumbnailPath,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['run_id'] = Variable<String>(runId);
    map['segment_id'] = Variable<String>(segmentId);
    map['class_id'] = Variable<int>(classId);
    map['first_us'] = Variable<int>(firstUs);
    map['last_us'] = Variable<int>(lastUs);
    map['hits'] = Variable<int>(hits);
    if (!nullToAbsent || representativeDetectionId != null) {
      map['representative_detection_id'] = Variable<String>(
        representativeDetectionId,
      );
    }
    if (!nullToAbsent || thumbnailPath != null) {
      map['thumbnail_path'] = Variable<String>(thumbnailPath);
    }
    return map;
  }

  TracksCompanion toCompanion(bool nullToAbsent) {
    return TracksCompanion(
      id: Value(id),
      runId: Value(runId),
      segmentId: Value(segmentId),
      classId: Value(classId),
      firstUs: Value(firstUs),
      lastUs: Value(lastUs),
      hits: Value(hits),
      representativeDetectionId:
          representativeDetectionId == null && nullToAbsent
          ? const Value.absent()
          : Value(representativeDetectionId),
      thumbnailPath: thumbnailPath == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbnailPath),
    );
  }

  factory TrackRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrackRow(
      id: serializer.fromJson<String>(json['id']),
      runId: serializer.fromJson<String>(json['runId']),
      segmentId: serializer.fromJson<String>(json['segmentId']),
      classId: serializer.fromJson<int>(json['classId']),
      firstUs: serializer.fromJson<int>(json['firstUs']),
      lastUs: serializer.fromJson<int>(json['lastUs']),
      hits: serializer.fromJson<int>(json['hits']),
      representativeDetectionId: serializer.fromJson<String?>(
        json['representativeDetectionId'],
      ),
      thumbnailPath: serializer.fromJson<String?>(json['thumbnailPath']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'runId': serializer.toJson<String>(runId),
      'segmentId': serializer.toJson<String>(segmentId),
      'classId': serializer.toJson<int>(classId),
      'firstUs': serializer.toJson<int>(firstUs),
      'lastUs': serializer.toJson<int>(lastUs),
      'hits': serializer.toJson<int>(hits),
      'representativeDetectionId': serializer.toJson<String?>(
        representativeDetectionId,
      ),
      'thumbnailPath': serializer.toJson<String?>(thumbnailPath),
    };
  }

  TrackRow copyWith({
    String? id,
    String? runId,
    String? segmentId,
    int? classId,
    int? firstUs,
    int? lastUs,
    int? hits,
    Value<String?> representativeDetectionId = const Value.absent(),
    Value<String?> thumbnailPath = const Value.absent(),
  }) => TrackRow(
    id: id ?? this.id,
    runId: runId ?? this.runId,
    segmentId: segmentId ?? this.segmentId,
    classId: classId ?? this.classId,
    firstUs: firstUs ?? this.firstUs,
    lastUs: lastUs ?? this.lastUs,
    hits: hits ?? this.hits,
    representativeDetectionId: representativeDetectionId.present
        ? representativeDetectionId.value
        : this.representativeDetectionId,
    thumbnailPath: thumbnailPath.present
        ? thumbnailPath.value
        : this.thumbnailPath,
  );
  TrackRow copyWithCompanion(TracksCompanion data) {
    return TrackRow(
      id: data.id.present ? data.id.value : this.id,
      runId: data.runId.present ? data.runId.value : this.runId,
      segmentId: data.segmentId.present ? data.segmentId.value : this.segmentId,
      classId: data.classId.present ? data.classId.value : this.classId,
      firstUs: data.firstUs.present ? data.firstUs.value : this.firstUs,
      lastUs: data.lastUs.present ? data.lastUs.value : this.lastUs,
      hits: data.hits.present ? data.hits.value : this.hits,
      representativeDetectionId: data.representativeDetectionId.present
          ? data.representativeDetectionId.value
          : this.representativeDetectionId,
      thumbnailPath: data.thumbnailPath.present
          ? data.thumbnailPath.value
          : this.thumbnailPath,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrackRow(')
          ..write('id: $id, ')
          ..write('runId: $runId, ')
          ..write('segmentId: $segmentId, ')
          ..write('classId: $classId, ')
          ..write('firstUs: $firstUs, ')
          ..write('lastUs: $lastUs, ')
          ..write('hits: $hits, ')
          ..write('representativeDetectionId: $representativeDetectionId, ')
          ..write('thumbnailPath: $thumbnailPath')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    runId,
    segmentId,
    classId,
    firstUs,
    lastUs,
    hits,
    representativeDetectionId,
    thumbnailPath,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrackRow &&
          other.id == this.id &&
          other.runId == this.runId &&
          other.segmentId == this.segmentId &&
          other.classId == this.classId &&
          other.firstUs == this.firstUs &&
          other.lastUs == this.lastUs &&
          other.hits == this.hits &&
          other.representativeDetectionId == this.representativeDetectionId &&
          other.thumbnailPath == this.thumbnailPath);
}

class TracksCompanion extends UpdateCompanion<TrackRow> {
  final Value<String> id;
  final Value<String> runId;
  final Value<String> segmentId;
  final Value<int> classId;
  final Value<int> firstUs;
  final Value<int> lastUs;
  final Value<int> hits;
  final Value<String?> representativeDetectionId;
  final Value<String?> thumbnailPath;
  final Value<int> rowid;
  const TracksCompanion({
    this.id = const Value.absent(),
    this.runId = const Value.absent(),
    this.segmentId = const Value.absent(),
    this.classId = const Value.absent(),
    this.firstUs = const Value.absent(),
    this.lastUs = const Value.absent(),
    this.hits = const Value.absent(),
    this.representativeDetectionId = const Value.absent(),
    this.thumbnailPath = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TracksCompanion.insert({
    required String id,
    required String runId,
    required String segmentId,
    required int classId,
    required int firstUs,
    required int lastUs,
    required int hits,
    this.representativeDetectionId = const Value.absent(),
    this.thumbnailPath = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       runId = Value(runId),
       segmentId = Value(segmentId),
       classId = Value(classId),
       firstUs = Value(firstUs),
       lastUs = Value(lastUs),
       hits = Value(hits);
  static Insertable<TrackRow> custom({
    Expression<String>? id,
    Expression<String>? runId,
    Expression<String>? segmentId,
    Expression<int>? classId,
    Expression<int>? firstUs,
    Expression<int>? lastUs,
    Expression<int>? hits,
    Expression<String>? representativeDetectionId,
    Expression<String>? thumbnailPath,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (runId != null) 'run_id': runId,
      if (segmentId != null) 'segment_id': segmentId,
      if (classId != null) 'class_id': classId,
      if (firstUs != null) 'first_us': firstUs,
      if (lastUs != null) 'last_us': lastUs,
      if (hits != null) 'hits': hits,
      if (representativeDetectionId != null)
        'representative_detection_id': representativeDetectionId,
      if (thumbnailPath != null) 'thumbnail_path': thumbnailPath,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TracksCompanion copyWith({
    Value<String>? id,
    Value<String>? runId,
    Value<String>? segmentId,
    Value<int>? classId,
    Value<int>? firstUs,
    Value<int>? lastUs,
    Value<int>? hits,
    Value<String?>? representativeDetectionId,
    Value<String?>? thumbnailPath,
    Value<int>? rowid,
  }) {
    return TracksCompanion(
      id: id ?? this.id,
      runId: runId ?? this.runId,
      segmentId: segmentId ?? this.segmentId,
      classId: classId ?? this.classId,
      firstUs: firstUs ?? this.firstUs,
      lastUs: lastUs ?? this.lastUs,
      hits: hits ?? this.hits,
      representativeDetectionId:
          representativeDetectionId ?? this.representativeDetectionId,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (runId.present) {
      map['run_id'] = Variable<String>(runId.value);
    }
    if (segmentId.present) {
      map['segment_id'] = Variable<String>(segmentId.value);
    }
    if (classId.present) {
      map['class_id'] = Variable<int>(classId.value);
    }
    if (firstUs.present) {
      map['first_us'] = Variable<int>(firstUs.value);
    }
    if (lastUs.present) {
      map['last_us'] = Variable<int>(lastUs.value);
    }
    if (hits.present) {
      map['hits'] = Variable<int>(hits.value);
    }
    if (representativeDetectionId.present) {
      map['representative_detection_id'] = Variable<String>(
        representativeDetectionId.value,
      );
    }
    if (thumbnailPath.present) {
      map['thumbnail_path'] = Variable<String>(thumbnailPath.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TracksCompanion(')
          ..write('id: $id, ')
          ..write('runId: $runId, ')
          ..write('segmentId: $segmentId, ')
          ..write('classId: $classId, ')
          ..write('firstUs: $firstUs, ')
          ..write('lastUs: $lastUs, ')
          ..write('hits: $hits, ')
          ..write('representativeDetectionId: $representativeDetectionId, ')
          ..write('thumbnailPath: $thumbnailPath, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DetectionsTable extends Detections
    with TableInfo<$DetectionsTable, DetectionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DetectionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _frameIdMeta = const VerificationMeta(
    'frameId',
  );
  @override
  late final GeneratedColumn<String> frameId = GeneratedColumn<String>(
    'frame_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES frame (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  @override
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>(
    'track_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _classIdMeta = const VerificationMeta(
    'classId',
  );
  @override
  late final GeneratedColumn<int> classId = GeneratedColumn<int>(
    'class_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  @override
  late final GeneratedColumn<double> confidence = GeneratedColumn<double>(
    'confidence',
    aliasedName,
    false,
    check: () => ComparableExpr(confidence).isBetweenValues(0, 1),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _xMeta = const VerificationMeta('x');
  @override
  late final GeneratedColumn<double> x = GeneratedColumn<double>(
    'x',
    aliasedName,
    false,
    check: () => ComparableExpr(x).isBetweenValues(0, 1),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _yMeta = const VerificationMeta('y');
  @override
  late final GeneratedColumn<double> y = GeneratedColumn<double>(
    'y',
    aliasedName,
    false,
    check: () => ComparableExpr(y).isBetweenValues(0, 1),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wMeta = const VerificationMeta('w');
  @override
  late final GeneratedColumn<double> w = GeneratedColumn<double>(
    'w',
    aliasedName,
    false,
    check: () => ComparableExpr(w).isBetweenValues(0, 1),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hMeta = const VerificationMeta('h');
  @override
  late final GeneratedColumn<double> h = GeneratedColumn<double>(
    'h',
    aliasedName,
    false,
    check: () => ComparableExpr(h).isBetweenValues(0, 1),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    frameId,
    trackId,
    classId,
    confidence,
    x,
    y,
    w,
    h,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'detection';
  @override
  VerificationContext validateIntegrity(
    Insertable<DetectionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('frame_id')) {
      context.handle(
        _frameIdMeta,
        frameId.isAcceptableOrUnknown(data['frame_id']!, _frameIdMeta),
      );
    } else if (isInserting) {
      context.missing(_frameIdMeta);
    }
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
    }
    if (data.containsKey('class_id')) {
      context.handle(
        _classIdMeta,
        classId.isAcceptableOrUnknown(data['class_id']!, _classIdMeta),
      );
    } else if (isInserting) {
      context.missing(_classIdMeta);
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    } else if (isInserting) {
      context.missing(_confidenceMeta);
    }
    if (data.containsKey('x')) {
      context.handle(_xMeta, x.isAcceptableOrUnknown(data['x']!, _xMeta));
    } else if (isInserting) {
      context.missing(_xMeta);
    }
    if (data.containsKey('y')) {
      context.handle(_yMeta, y.isAcceptableOrUnknown(data['y']!, _yMeta));
    } else if (isInserting) {
      context.missing(_yMeta);
    }
    if (data.containsKey('w')) {
      context.handle(_wMeta, w.isAcceptableOrUnknown(data['w']!, _wMeta));
    } else if (isInserting) {
      context.missing(_wMeta);
    }
    if (data.containsKey('h')) {
      context.handle(_hMeta, h.isAcceptableOrUnknown(data['h']!, _hMeta));
    } else if (isInserting) {
      context.missing(_hMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DetectionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DetectionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      frameId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}frame_id'],
      )!,
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}track_id'],
      ),
      classId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}class_id'],
      )!,
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}confidence'],
      )!,
      x: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}x'],
      )!,
      y: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}y'],
      )!,
      w: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}w'],
      )!,
      h: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}h'],
      )!,
    );
  }

  @override
  $DetectionsTable createAlias(String alias) {
    return $DetectionsTable(attachedDatabase, alias);
  }
}

class DetectionRow extends DataClass implements Insertable<DetectionRow> {
  final String id;
  final String frameId;
  final String? trackId;
  final int classId;
  final double confidence;
  final double x;
  final double y;
  final double w;
  final double h;
  const DetectionRow({
    required this.id,
    required this.frameId,
    this.trackId,
    required this.classId,
    required this.confidence,
    required this.x,
    required this.y,
    required this.w,
    required this.h,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['frame_id'] = Variable<String>(frameId);
    if (!nullToAbsent || trackId != null) {
      map['track_id'] = Variable<String>(trackId);
    }
    map['class_id'] = Variable<int>(classId);
    map['confidence'] = Variable<double>(confidence);
    map['x'] = Variable<double>(x);
    map['y'] = Variable<double>(y);
    map['w'] = Variable<double>(w);
    map['h'] = Variable<double>(h);
    return map;
  }

  DetectionsCompanion toCompanion(bool nullToAbsent) {
    return DetectionsCompanion(
      id: Value(id),
      frameId: Value(frameId),
      trackId: trackId == null && nullToAbsent
          ? const Value.absent()
          : Value(trackId),
      classId: Value(classId),
      confidence: Value(confidence),
      x: Value(x),
      y: Value(y),
      w: Value(w),
      h: Value(h),
    );
  }

  factory DetectionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DetectionRow(
      id: serializer.fromJson<String>(json['id']),
      frameId: serializer.fromJson<String>(json['frameId']),
      trackId: serializer.fromJson<String?>(json['trackId']),
      classId: serializer.fromJson<int>(json['classId']),
      confidence: serializer.fromJson<double>(json['confidence']),
      x: serializer.fromJson<double>(json['x']),
      y: serializer.fromJson<double>(json['y']),
      w: serializer.fromJson<double>(json['w']),
      h: serializer.fromJson<double>(json['h']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'frameId': serializer.toJson<String>(frameId),
      'trackId': serializer.toJson<String?>(trackId),
      'classId': serializer.toJson<int>(classId),
      'confidence': serializer.toJson<double>(confidence),
      'x': serializer.toJson<double>(x),
      'y': serializer.toJson<double>(y),
      'w': serializer.toJson<double>(w),
      'h': serializer.toJson<double>(h),
    };
  }

  DetectionRow copyWith({
    String? id,
    String? frameId,
    Value<String?> trackId = const Value.absent(),
    int? classId,
    double? confidence,
    double? x,
    double? y,
    double? w,
    double? h,
  }) => DetectionRow(
    id: id ?? this.id,
    frameId: frameId ?? this.frameId,
    trackId: trackId.present ? trackId.value : this.trackId,
    classId: classId ?? this.classId,
    confidence: confidence ?? this.confidence,
    x: x ?? this.x,
    y: y ?? this.y,
    w: w ?? this.w,
    h: h ?? this.h,
  );
  DetectionRow copyWithCompanion(DetectionsCompanion data) {
    return DetectionRow(
      id: data.id.present ? data.id.value : this.id,
      frameId: data.frameId.present ? data.frameId.value : this.frameId,
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      classId: data.classId.present ? data.classId.value : this.classId,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      x: data.x.present ? data.x.value : this.x,
      y: data.y.present ? data.y.value : this.y,
      w: data.w.present ? data.w.value : this.w,
      h: data.h.present ? data.h.value : this.h,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DetectionRow(')
          ..write('id: $id, ')
          ..write('frameId: $frameId, ')
          ..write('trackId: $trackId, ')
          ..write('classId: $classId, ')
          ..write('confidence: $confidence, ')
          ..write('x: $x, ')
          ..write('y: $y, ')
          ..write('w: $w, ')
          ..write('h: $h')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, frameId, trackId, classId, confidence, x, y, w, h);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DetectionRow &&
          other.id == this.id &&
          other.frameId == this.frameId &&
          other.trackId == this.trackId &&
          other.classId == this.classId &&
          other.confidence == this.confidence &&
          other.x == this.x &&
          other.y == this.y &&
          other.w == this.w &&
          other.h == this.h);
}

class DetectionsCompanion extends UpdateCompanion<DetectionRow> {
  final Value<String> id;
  final Value<String> frameId;
  final Value<String?> trackId;
  final Value<int> classId;
  final Value<double> confidence;
  final Value<double> x;
  final Value<double> y;
  final Value<double> w;
  final Value<double> h;
  final Value<int> rowid;
  const DetectionsCompanion({
    this.id = const Value.absent(),
    this.frameId = const Value.absent(),
    this.trackId = const Value.absent(),
    this.classId = const Value.absent(),
    this.confidence = const Value.absent(),
    this.x = const Value.absent(),
    this.y = const Value.absent(),
    this.w = const Value.absent(),
    this.h = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DetectionsCompanion.insert({
    required String id,
    required String frameId,
    this.trackId = const Value.absent(),
    required int classId,
    required double confidence,
    required double x,
    required double y,
    required double w,
    required double h,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       frameId = Value(frameId),
       classId = Value(classId),
       confidence = Value(confidence),
       x = Value(x),
       y = Value(y),
       w = Value(w),
       h = Value(h);
  static Insertable<DetectionRow> custom({
    Expression<String>? id,
    Expression<String>? frameId,
    Expression<String>? trackId,
    Expression<int>? classId,
    Expression<double>? confidence,
    Expression<double>? x,
    Expression<double>? y,
    Expression<double>? w,
    Expression<double>? h,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (frameId != null) 'frame_id': frameId,
      if (trackId != null) 'track_id': trackId,
      if (classId != null) 'class_id': classId,
      if (confidence != null) 'confidence': confidence,
      if (x != null) 'x': x,
      if (y != null) 'y': y,
      if (w != null) 'w': w,
      if (h != null) 'h': h,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DetectionsCompanion copyWith({
    Value<String>? id,
    Value<String>? frameId,
    Value<String?>? trackId,
    Value<int>? classId,
    Value<double>? confidence,
    Value<double>? x,
    Value<double>? y,
    Value<double>? w,
    Value<double>? h,
    Value<int>? rowid,
  }) {
    return DetectionsCompanion(
      id: id ?? this.id,
      frameId: frameId ?? this.frameId,
      trackId: trackId ?? this.trackId,
      classId: classId ?? this.classId,
      confidence: confidence ?? this.confidence,
      x: x ?? this.x,
      y: y ?? this.y,
      w: w ?? this.w,
      h: h ?? this.h,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (frameId.present) {
      map['frame_id'] = Variable<String>(frameId.value);
    }
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
    }
    if (classId.present) {
      map['class_id'] = Variable<int>(classId.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<double>(confidence.value);
    }
    if (x.present) {
      map['x'] = Variable<double>(x.value);
    }
    if (y.present) {
      map['y'] = Variable<double>(y.value);
    }
    if (w.present) {
      map['w'] = Variable<double>(w.value);
    }
    if (h.present) {
      map['h'] = Variable<double>(h.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DetectionsCompanion(')
          ..write('id: $id, ')
          ..write('frameId: $frameId, ')
          ..write('trackId: $trackId, ')
          ..write('classId: $classId, ')
          ..write('confidence: $confidence, ')
          ..write('x: $x, ')
          ..write('y: $y, ')
          ..write('w: $w, ')
          ..write('h: $h, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ObservationsTable extends Observations
    with TableInfo<$ObservationsTable, ObservationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ObservationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tripIdMeta = const VerificationMeta('tripId');
  @override
  late final GeneratedColumn<String> tripId = GeneratedColumn<String>(
    'trip_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES trip (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _runIdMeta = const VerificationMeta('runId');
  @override
  late final GeneratedColumn<String> runId = GeneratedColumn<String>(
    'run_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES analysis_run (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _detectionIdMeta = const VerificationMeta(
    'detectionId',
  );
  @override
  late final GeneratedColumn<String> detectionId = GeneratedColumn<String>(
    'detection_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fixAIdMeta = const VerificationMeta('fixAId');
  @override
  late final GeneratedColumn<String> fixAId = GeneratedColumn<String>(
    'fix_a_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fixBIdMeta = const VerificationMeta('fixBId');
  @override
  late final GeneratedColumn<String> fixBId = GeneratedColumn<String>(
    'fix_b_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
    'method',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _observerLonMeta = const VerificationMeta(
    'observerLon',
  );
  @override
  late final GeneratedColumn<double> observerLon = GeneratedColumn<double>(
    'observer_lon',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _observerLatMeta = const VerificationMeta(
    'observerLat',
  );
  @override
  late final GeneratedColumn<double> observerLat = GeneratedColumn<double>(
    'observer_lat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ageUsMeta = const VerificationMeta('ageUs');
  @override
  late final GeneratedColumn<int> ageUs = GeneratedColumn<int>(
    'age_us',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _qualityMeta = const VerificationMeta(
    'quality',
  );
  @override
  late final GeneratedColumn<double> quality = GeneratedColumn<double>(
    'quality',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tripId,
    runId,
    detectionId,
    fixAId,
    fixBId,
    method,
    observerLon,
    observerLat,
    ageUs,
    quality,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'observation';
  @override
  VerificationContext validateIntegrity(
    Insertable<ObservationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('trip_id')) {
      context.handle(
        _tripIdMeta,
        tripId.isAcceptableOrUnknown(data['trip_id']!, _tripIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tripIdMeta);
    }
    if (data.containsKey('run_id')) {
      context.handle(
        _runIdMeta,
        runId.isAcceptableOrUnknown(data['run_id']!, _runIdMeta),
      );
    } else if (isInserting) {
      context.missing(_runIdMeta);
    }
    if (data.containsKey('detection_id')) {
      context.handle(
        _detectionIdMeta,
        detectionId.isAcceptableOrUnknown(
          data['detection_id']!,
          _detectionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_detectionIdMeta);
    }
    if (data.containsKey('fix_a_id')) {
      context.handle(
        _fixAIdMeta,
        fixAId.isAcceptableOrUnknown(data['fix_a_id']!, _fixAIdMeta),
      );
    }
    if (data.containsKey('fix_b_id')) {
      context.handle(
        _fixBIdMeta,
        fixBId.isAcceptableOrUnknown(data['fix_b_id']!, _fixBIdMeta),
      );
    }
    if (data.containsKey('method')) {
      context.handle(
        _methodMeta,
        method.isAcceptableOrUnknown(data['method']!, _methodMeta),
      );
    }
    if (data.containsKey('observer_lon')) {
      context.handle(
        _observerLonMeta,
        observerLon.isAcceptableOrUnknown(
          data['observer_lon']!,
          _observerLonMeta,
        ),
      );
    }
    if (data.containsKey('observer_lat')) {
      context.handle(
        _observerLatMeta,
        observerLat.isAcceptableOrUnknown(
          data['observer_lat']!,
          _observerLatMeta,
        ),
      );
    }
    if (data.containsKey('age_us')) {
      context.handle(
        _ageUsMeta,
        ageUs.isAcceptableOrUnknown(data['age_us']!, _ageUsMeta),
      );
    }
    if (data.containsKey('quality')) {
      context.handle(
        _qualityMeta,
        quality.isAcceptableOrUnknown(data['quality']!, _qualityMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ObservationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ObservationRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      tripId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trip_id'],
      )!,
      runId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}run_id'],
      )!,
      detectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detection_id'],
      )!,
      fixAId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fix_a_id'],
      ),
      fixBId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fix_b_id'],
      ),
      method: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}method'],
      ),
      observerLon: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}observer_lon'],
      ),
      observerLat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}observer_lat'],
      ),
      ageUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}age_us'],
      ),
      quality: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quality'],
      ),
    );
  }

  @override
  $ObservationsTable createAlias(String alias) {
    return $ObservationsTable(attachedDatabase, alias);
  }
}

class ObservationRow extends DataClass implements Insertable<ObservationRow> {
  final String id;
  final String tripId;
  final String runId;
  final String detectionId;
  final String? fixAId;
  final String? fixBId;
  final String? method;
  final double? observerLon;
  final double? observerLat;
  final int? ageUs;
  final double? quality;
  const ObservationRow({
    required this.id,
    required this.tripId,
    required this.runId,
    required this.detectionId,
    this.fixAId,
    this.fixBId,
    this.method,
    this.observerLon,
    this.observerLat,
    this.ageUs,
    this.quality,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['trip_id'] = Variable<String>(tripId);
    map['run_id'] = Variable<String>(runId);
    map['detection_id'] = Variable<String>(detectionId);
    if (!nullToAbsent || fixAId != null) {
      map['fix_a_id'] = Variable<String>(fixAId);
    }
    if (!nullToAbsent || fixBId != null) {
      map['fix_b_id'] = Variable<String>(fixBId);
    }
    if (!nullToAbsent || method != null) {
      map['method'] = Variable<String>(method);
    }
    if (!nullToAbsent || observerLon != null) {
      map['observer_lon'] = Variable<double>(observerLon);
    }
    if (!nullToAbsent || observerLat != null) {
      map['observer_lat'] = Variable<double>(observerLat);
    }
    if (!nullToAbsent || ageUs != null) {
      map['age_us'] = Variable<int>(ageUs);
    }
    if (!nullToAbsent || quality != null) {
      map['quality'] = Variable<double>(quality);
    }
    return map;
  }

  ObservationsCompanion toCompanion(bool nullToAbsent) {
    return ObservationsCompanion(
      id: Value(id),
      tripId: Value(tripId),
      runId: Value(runId),
      detectionId: Value(detectionId),
      fixAId: fixAId == null && nullToAbsent
          ? const Value.absent()
          : Value(fixAId),
      fixBId: fixBId == null && nullToAbsent
          ? const Value.absent()
          : Value(fixBId),
      method: method == null && nullToAbsent
          ? const Value.absent()
          : Value(method),
      observerLon: observerLon == null && nullToAbsent
          ? const Value.absent()
          : Value(observerLon),
      observerLat: observerLat == null && nullToAbsent
          ? const Value.absent()
          : Value(observerLat),
      ageUs: ageUs == null && nullToAbsent
          ? const Value.absent()
          : Value(ageUs),
      quality: quality == null && nullToAbsent
          ? const Value.absent()
          : Value(quality),
    );
  }

  factory ObservationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ObservationRow(
      id: serializer.fromJson<String>(json['id']),
      tripId: serializer.fromJson<String>(json['tripId']),
      runId: serializer.fromJson<String>(json['runId']),
      detectionId: serializer.fromJson<String>(json['detectionId']),
      fixAId: serializer.fromJson<String?>(json['fixAId']),
      fixBId: serializer.fromJson<String?>(json['fixBId']),
      method: serializer.fromJson<String?>(json['method']),
      observerLon: serializer.fromJson<double?>(json['observerLon']),
      observerLat: serializer.fromJson<double?>(json['observerLat']),
      ageUs: serializer.fromJson<int?>(json['ageUs']),
      quality: serializer.fromJson<double?>(json['quality']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'tripId': serializer.toJson<String>(tripId),
      'runId': serializer.toJson<String>(runId),
      'detectionId': serializer.toJson<String>(detectionId),
      'fixAId': serializer.toJson<String?>(fixAId),
      'fixBId': serializer.toJson<String?>(fixBId),
      'method': serializer.toJson<String?>(method),
      'observerLon': serializer.toJson<double?>(observerLon),
      'observerLat': serializer.toJson<double?>(observerLat),
      'ageUs': serializer.toJson<int?>(ageUs),
      'quality': serializer.toJson<double?>(quality),
    };
  }

  ObservationRow copyWith({
    String? id,
    String? tripId,
    String? runId,
    String? detectionId,
    Value<String?> fixAId = const Value.absent(),
    Value<String?> fixBId = const Value.absent(),
    Value<String?> method = const Value.absent(),
    Value<double?> observerLon = const Value.absent(),
    Value<double?> observerLat = const Value.absent(),
    Value<int?> ageUs = const Value.absent(),
    Value<double?> quality = const Value.absent(),
  }) => ObservationRow(
    id: id ?? this.id,
    tripId: tripId ?? this.tripId,
    runId: runId ?? this.runId,
    detectionId: detectionId ?? this.detectionId,
    fixAId: fixAId.present ? fixAId.value : this.fixAId,
    fixBId: fixBId.present ? fixBId.value : this.fixBId,
    method: method.present ? method.value : this.method,
    observerLon: observerLon.present ? observerLon.value : this.observerLon,
    observerLat: observerLat.present ? observerLat.value : this.observerLat,
    ageUs: ageUs.present ? ageUs.value : this.ageUs,
    quality: quality.present ? quality.value : this.quality,
  );
  ObservationRow copyWithCompanion(ObservationsCompanion data) {
    return ObservationRow(
      id: data.id.present ? data.id.value : this.id,
      tripId: data.tripId.present ? data.tripId.value : this.tripId,
      runId: data.runId.present ? data.runId.value : this.runId,
      detectionId: data.detectionId.present
          ? data.detectionId.value
          : this.detectionId,
      fixAId: data.fixAId.present ? data.fixAId.value : this.fixAId,
      fixBId: data.fixBId.present ? data.fixBId.value : this.fixBId,
      method: data.method.present ? data.method.value : this.method,
      observerLon: data.observerLon.present
          ? data.observerLon.value
          : this.observerLon,
      observerLat: data.observerLat.present
          ? data.observerLat.value
          : this.observerLat,
      ageUs: data.ageUs.present ? data.ageUs.value : this.ageUs,
      quality: data.quality.present ? data.quality.value : this.quality,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ObservationRow(')
          ..write('id: $id, ')
          ..write('tripId: $tripId, ')
          ..write('runId: $runId, ')
          ..write('detectionId: $detectionId, ')
          ..write('fixAId: $fixAId, ')
          ..write('fixBId: $fixBId, ')
          ..write('method: $method, ')
          ..write('observerLon: $observerLon, ')
          ..write('observerLat: $observerLat, ')
          ..write('ageUs: $ageUs, ')
          ..write('quality: $quality')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tripId,
    runId,
    detectionId,
    fixAId,
    fixBId,
    method,
    observerLon,
    observerLat,
    ageUs,
    quality,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ObservationRow &&
          other.id == this.id &&
          other.tripId == this.tripId &&
          other.runId == this.runId &&
          other.detectionId == this.detectionId &&
          other.fixAId == this.fixAId &&
          other.fixBId == this.fixBId &&
          other.method == this.method &&
          other.observerLon == this.observerLon &&
          other.observerLat == this.observerLat &&
          other.ageUs == this.ageUs &&
          other.quality == this.quality);
}

class ObservationsCompanion extends UpdateCompanion<ObservationRow> {
  final Value<String> id;
  final Value<String> tripId;
  final Value<String> runId;
  final Value<String> detectionId;
  final Value<String?> fixAId;
  final Value<String?> fixBId;
  final Value<String?> method;
  final Value<double?> observerLon;
  final Value<double?> observerLat;
  final Value<int?> ageUs;
  final Value<double?> quality;
  final Value<int> rowid;
  const ObservationsCompanion({
    this.id = const Value.absent(),
    this.tripId = const Value.absent(),
    this.runId = const Value.absent(),
    this.detectionId = const Value.absent(),
    this.fixAId = const Value.absent(),
    this.fixBId = const Value.absent(),
    this.method = const Value.absent(),
    this.observerLon = const Value.absent(),
    this.observerLat = const Value.absent(),
    this.ageUs = const Value.absent(),
    this.quality = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ObservationsCompanion.insert({
    required String id,
    required String tripId,
    required String runId,
    required String detectionId,
    this.fixAId = const Value.absent(),
    this.fixBId = const Value.absent(),
    this.method = const Value.absent(),
    this.observerLon = const Value.absent(),
    this.observerLat = const Value.absent(),
    this.ageUs = const Value.absent(),
    this.quality = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       tripId = Value(tripId),
       runId = Value(runId),
       detectionId = Value(detectionId);
  static Insertable<ObservationRow> custom({
    Expression<String>? id,
    Expression<String>? tripId,
    Expression<String>? runId,
    Expression<String>? detectionId,
    Expression<String>? fixAId,
    Expression<String>? fixBId,
    Expression<String>? method,
    Expression<double>? observerLon,
    Expression<double>? observerLat,
    Expression<int>? ageUs,
    Expression<double>? quality,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tripId != null) 'trip_id': tripId,
      if (runId != null) 'run_id': runId,
      if (detectionId != null) 'detection_id': detectionId,
      if (fixAId != null) 'fix_a_id': fixAId,
      if (fixBId != null) 'fix_b_id': fixBId,
      if (method != null) 'method': method,
      if (observerLon != null) 'observer_lon': observerLon,
      if (observerLat != null) 'observer_lat': observerLat,
      if (ageUs != null) 'age_us': ageUs,
      if (quality != null) 'quality': quality,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ObservationsCompanion copyWith({
    Value<String>? id,
    Value<String>? tripId,
    Value<String>? runId,
    Value<String>? detectionId,
    Value<String?>? fixAId,
    Value<String?>? fixBId,
    Value<String?>? method,
    Value<double?>? observerLon,
    Value<double?>? observerLat,
    Value<int?>? ageUs,
    Value<double?>? quality,
    Value<int>? rowid,
  }) {
    return ObservationsCompanion(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      runId: runId ?? this.runId,
      detectionId: detectionId ?? this.detectionId,
      fixAId: fixAId ?? this.fixAId,
      fixBId: fixBId ?? this.fixBId,
      method: method ?? this.method,
      observerLon: observerLon ?? this.observerLon,
      observerLat: observerLat ?? this.observerLat,
      ageUs: ageUs ?? this.ageUs,
      quality: quality ?? this.quality,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (tripId.present) {
      map['trip_id'] = Variable<String>(tripId.value);
    }
    if (runId.present) {
      map['run_id'] = Variable<String>(runId.value);
    }
    if (detectionId.present) {
      map['detection_id'] = Variable<String>(detectionId.value);
    }
    if (fixAId.present) {
      map['fix_a_id'] = Variable<String>(fixAId.value);
    }
    if (fixBId.present) {
      map['fix_b_id'] = Variable<String>(fixBId.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (observerLon.present) {
      map['observer_lon'] = Variable<double>(observerLon.value);
    }
    if (observerLat.present) {
      map['observer_lat'] = Variable<double>(observerLat.value);
    }
    if (ageUs.present) {
      map['age_us'] = Variable<int>(ageUs.value);
    }
    if (quality.present) {
      map['quality'] = Variable<double>(quality.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ObservationsCompanion(')
          ..write('id: $id, ')
          ..write('tripId: $tripId, ')
          ..write('runId: $runId, ')
          ..write('detectionId: $detectionId, ')
          ..write('fixAId: $fixAId, ')
          ..write('fixBId: $fixBId, ')
          ..write('method: $method, ')
          ..write('observerLon: $observerLon, ')
          ..write('observerLat: $observerLat, ')
          ..write('ageUs: $ageUs, ')
          ..write('quality: $quality, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AssetRevisionsTable extends AssetRevisions
    with TableInfo<$AssetRevisionsTable, AssetRevisionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AssetRevisionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tripIdMeta = const VerificationMeta('tripId');
  @override
  late final GeneratedColumn<String> tripId = GeneratedColumn<String>(
    'trip_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES trip (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _observationKeyMeta = const VerificationMeta(
    'observationKey',
  );
  @override
  late final GeneratedColumn<String> observationKey = GeneratedColumn<String>(
    'observation_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _previousRevisionIdMeta =
      const VerificationMeta('previousRevisionId');
  @override
  late final GeneratedColumn<String> previousRevisionId =
      GeneratedColumn<String>(
        'previous_revision_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lonMeta = const VerificationMeta('lon');
  @override
  late final GeneratedColumn<double> lon = GeneratedColumn<double>(
    'lon',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
    'lat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdUtcUsMeta = const VerificationMeta(
    'createdUtcUs',
  );
  @override
  late final GeneratedColumn<int> createdUtcUs = GeneratedColumn<int>(
    'created_utc_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tripId,
    observationKey,
    previousRevisionId,
    label,
    lon,
    lat,
    source,
    note,
    createdUtcUs,
    seq,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'asset_revision';
  @override
  VerificationContext validateIntegrity(
    Insertable<AssetRevisionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('trip_id')) {
      context.handle(
        _tripIdMeta,
        tripId.isAcceptableOrUnknown(data['trip_id']!, _tripIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tripIdMeta);
    }
    if (data.containsKey('observation_key')) {
      context.handle(
        _observationKeyMeta,
        observationKey.isAcceptableOrUnknown(
          data['observation_key']!,
          _observationKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_observationKeyMeta);
    }
    if (data.containsKey('previous_revision_id')) {
      context.handle(
        _previousRevisionIdMeta,
        previousRevisionId.isAcceptableOrUnknown(
          data['previous_revision_id']!,
          _previousRevisionIdMeta,
        ),
      );
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('lon')) {
      context.handle(
        _lonMeta,
        lon.isAcceptableOrUnknown(data['lon']!, _lonMeta),
      );
    }
    if (data.containsKey('lat')) {
      context.handle(
        _latMeta,
        lat.isAcceptableOrUnknown(data['lat']!, _latMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('created_utc_us')) {
      context.handle(
        _createdUtcUsMeta,
        createdUtcUs.isAcceptableOrUnknown(
          data['created_utc_us']!,
          _createdUtcUsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdUtcUsMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    } else if (isInserting) {
      context.missing(_seqMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AssetRevisionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AssetRevisionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      tripId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trip_id'],
      )!,
      observationKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}observation_key'],
      )!,
      previousRevisionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}previous_revision_id'],
      ),
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      ),
      lon: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lon'],
      ),
      lat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdUtcUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_utc_us'],
      )!,
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
    );
  }

  @override
  $AssetRevisionsTable createAlias(String alias) {
    return $AssetRevisionsTable(attachedDatabase, alias);
  }
}

class AssetRevisionRow extends DataClass
    implements Insertable<AssetRevisionRow> {
  final String id;
  final String tripId;
  final String observationKey;
  final String? previousRevisionId;
  final String? label;
  final double? lon;
  final double? lat;
  final String source;
  final String? note;
  final int createdUtcUs;

  /// Insertion order, so that same-millisecond edits keep their sequence.
  final int seq;
  const AssetRevisionRow({
    required this.id,
    required this.tripId,
    required this.observationKey,
    this.previousRevisionId,
    this.label,
    this.lon,
    this.lat,
    required this.source,
    this.note,
    required this.createdUtcUs,
    required this.seq,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['trip_id'] = Variable<String>(tripId);
    map['observation_key'] = Variable<String>(observationKey);
    if (!nullToAbsent || previousRevisionId != null) {
      map['previous_revision_id'] = Variable<String>(previousRevisionId);
    }
    if (!nullToAbsent || label != null) {
      map['label'] = Variable<String>(label);
    }
    if (!nullToAbsent || lon != null) {
      map['lon'] = Variable<double>(lon);
    }
    if (!nullToAbsent || lat != null) {
      map['lat'] = Variable<double>(lat);
    }
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_utc_us'] = Variable<int>(createdUtcUs);
    map['seq'] = Variable<int>(seq);
    return map;
  }

  AssetRevisionsCompanion toCompanion(bool nullToAbsent) {
    return AssetRevisionsCompanion(
      id: Value(id),
      tripId: Value(tripId),
      observationKey: Value(observationKey),
      previousRevisionId: previousRevisionId == null && nullToAbsent
          ? const Value.absent()
          : Value(previousRevisionId),
      label: label == null && nullToAbsent
          ? const Value.absent()
          : Value(label),
      lon: lon == null && nullToAbsent ? const Value.absent() : Value(lon),
      lat: lat == null && nullToAbsent ? const Value.absent() : Value(lat),
      source: Value(source),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdUtcUs: Value(createdUtcUs),
      seq: Value(seq),
    );
  }

  factory AssetRevisionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AssetRevisionRow(
      id: serializer.fromJson<String>(json['id']),
      tripId: serializer.fromJson<String>(json['tripId']),
      observationKey: serializer.fromJson<String>(json['observationKey']),
      previousRevisionId: serializer.fromJson<String?>(
        json['previousRevisionId'],
      ),
      label: serializer.fromJson<String?>(json['label']),
      lon: serializer.fromJson<double?>(json['lon']),
      lat: serializer.fromJson<double?>(json['lat']),
      source: serializer.fromJson<String>(json['source']),
      note: serializer.fromJson<String?>(json['note']),
      createdUtcUs: serializer.fromJson<int>(json['createdUtcUs']),
      seq: serializer.fromJson<int>(json['seq']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'tripId': serializer.toJson<String>(tripId),
      'observationKey': serializer.toJson<String>(observationKey),
      'previousRevisionId': serializer.toJson<String?>(previousRevisionId),
      'label': serializer.toJson<String?>(label),
      'lon': serializer.toJson<double?>(lon),
      'lat': serializer.toJson<double?>(lat),
      'source': serializer.toJson<String>(source),
      'note': serializer.toJson<String?>(note),
      'createdUtcUs': serializer.toJson<int>(createdUtcUs),
      'seq': serializer.toJson<int>(seq),
    };
  }

  AssetRevisionRow copyWith({
    String? id,
    String? tripId,
    String? observationKey,
    Value<String?> previousRevisionId = const Value.absent(),
    Value<String?> label = const Value.absent(),
    Value<double?> lon = const Value.absent(),
    Value<double?> lat = const Value.absent(),
    String? source,
    Value<String?> note = const Value.absent(),
    int? createdUtcUs,
    int? seq,
  }) => AssetRevisionRow(
    id: id ?? this.id,
    tripId: tripId ?? this.tripId,
    observationKey: observationKey ?? this.observationKey,
    previousRevisionId: previousRevisionId.present
        ? previousRevisionId.value
        : this.previousRevisionId,
    label: label.present ? label.value : this.label,
    lon: lon.present ? lon.value : this.lon,
    lat: lat.present ? lat.value : this.lat,
    source: source ?? this.source,
    note: note.present ? note.value : this.note,
    createdUtcUs: createdUtcUs ?? this.createdUtcUs,
    seq: seq ?? this.seq,
  );
  AssetRevisionRow copyWithCompanion(AssetRevisionsCompanion data) {
    return AssetRevisionRow(
      id: data.id.present ? data.id.value : this.id,
      tripId: data.tripId.present ? data.tripId.value : this.tripId,
      observationKey: data.observationKey.present
          ? data.observationKey.value
          : this.observationKey,
      previousRevisionId: data.previousRevisionId.present
          ? data.previousRevisionId.value
          : this.previousRevisionId,
      label: data.label.present ? data.label.value : this.label,
      lon: data.lon.present ? data.lon.value : this.lon,
      lat: data.lat.present ? data.lat.value : this.lat,
      source: data.source.present ? data.source.value : this.source,
      note: data.note.present ? data.note.value : this.note,
      createdUtcUs: data.createdUtcUs.present
          ? data.createdUtcUs.value
          : this.createdUtcUs,
      seq: data.seq.present ? data.seq.value : this.seq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AssetRevisionRow(')
          ..write('id: $id, ')
          ..write('tripId: $tripId, ')
          ..write('observationKey: $observationKey, ')
          ..write('previousRevisionId: $previousRevisionId, ')
          ..write('label: $label, ')
          ..write('lon: $lon, ')
          ..write('lat: $lat, ')
          ..write('source: $source, ')
          ..write('note: $note, ')
          ..write('createdUtcUs: $createdUtcUs, ')
          ..write('seq: $seq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tripId,
    observationKey,
    previousRevisionId,
    label,
    lon,
    lat,
    source,
    note,
    createdUtcUs,
    seq,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AssetRevisionRow &&
          other.id == this.id &&
          other.tripId == this.tripId &&
          other.observationKey == this.observationKey &&
          other.previousRevisionId == this.previousRevisionId &&
          other.label == this.label &&
          other.lon == this.lon &&
          other.lat == this.lat &&
          other.source == this.source &&
          other.note == this.note &&
          other.createdUtcUs == this.createdUtcUs &&
          other.seq == this.seq);
}

class AssetRevisionsCompanion extends UpdateCompanion<AssetRevisionRow> {
  final Value<String> id;
  final Value<String> tripId;
  final Value<String> observationKey;
  final Value<String?> previousRevisionId;
  final Value<String?> label;
  final Value<double?> lon;
  final Value<double?> lat;
  final Value<String> source;
  final Value<String?> note;
  final Value<int> createdUtcUs;
  final Value<int> seq;
  final Value<int> rowid;
  const AssetRevisionsCompanion({
    this.id = const Value.absent(),
    this.tripId = const Value.absent(),
    this.observationKey = const Value.absent(),
    this.previousRevisionId = const Value.absent(),
    this.label = const Value.absent(),
    this.lon = const Value.absent(),
    this.lat = const Value.absent(),
    this.source = const Value.absent(),
    this.note = const Value.absent(),
    this.createdUtcUs = const Value.absent(),
    this.seq = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AssetRevisionsCompanion.insert({
    required String id,
    required String tripId,
    required String observationKey,
    this.previousRevisionId = const Value.absent(),
    this.label = const Value.absent(),
    this.lon = const Value.absent(),
    this.lat = const Value.absent(),
    required String source,
    this.note = const Value.absent(),
    required int createdUtcUs,
    required int seq,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       tripId = Value(tripId),
       observationKey = Value(observationKey),
       source = Value(source),
       createdUtcUs = Value(createdUtcUs),
       seq = Value(seq);
  static Insertable<AssetRevisionRow> custom({
    Expression<String>? id,
    Expression<String>? tripId,
    Expression<String>? observationKey,
    Expression<String>? previousRevisionId,
    Expression<String>? label,
    Expression<double>? lon,
    Expression<double>? lat,
    Expression<String>? source,
    Expression<String>? note,
    Expression<int>? createdUtcUs,
    Expression<int>? seq,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tripId != null) 'trip_id': tripId,
      if (observationKey != null) 'observation_key': observationKey,
      if (previousRevisionId != null)
        'previous_revision_id': previousRevisionId,
      if (label != null) 'label': label,
      if (lon != null) 'lon': lon,
      if (lat != null) 'lat': lat,
      if (source != null) 'source': source,
      if (note != null) 'note': note,
      if (createdUtcUs != null) 'created_utc_us': createdUtcUs,
      if (seq != null) 'seq': seq,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AssetRevisionsCompanion copyWith({
    Value<String>? id,
    Value<String>? tripId,
    Value<String>? observationKey,
    Value<String?>? previousRevisionId,
    Value<String?>? label,
    Value<double?>? lon,
    Value<double?>? lat,
    Value<String>? source,
    Value<String?>? note,
    Value<int>? createdUtcUs,
    Value<int>? seq,
    Value<int>? rowid,
  }) {
    return AssetRevisionsCompanion(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      observationKey: observationKey ?? this.observationKey,
      previousRevisionId: previousRevisionId ?? this.previousRevisionId,
      label: label ?? this.label,
      lon: lon ?? this.lon,
      lat: lat ?? this.lat,
      source: source ?? this.source,
      note: note ?? this.note,
      createdUtcUs: createdUtcUs ?? this.createdUtcUs,
      seq: seq ?? this.seq,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (tripId.present) {
      map['trip_id'] = Variable<String>(tripId.value);
    }
    if (observationKey.present) {
      map['observation_key'] = Variable<String>(observationKey.value);
    }
    if (previousRevisionId.present) {
      map['previous_revision_id'] = Variable<String>(previousRevisionId.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (lon.present) {
      map['lon'] = Variable<double>(lon.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdUtcUs.present) {
      map['created_utc_us'] = Variable<int>(createdUtcUs.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AssetRevisionsCompanion(')
          ..write('id: $id, ')
          ..write('tripId: $tripId, ')
          ..write('observationKey: $observationKey, ')
          ..write('previousRevisionId: $previousRevisionId, ')
          ..write('label: $label, ')
          ..write('lon: $lon, ')
          ..write('lat: $lat, ')
          ..write('source: $source, ')
          ..write('note: $note, ')
          ..write('createdUtcUs: $createdUtcUs, ')
          ..write('seq: $seq, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EventsTable extends Events with TableInfo<$EventsTable, EventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _tripIdMeta = const VerificationMeta('tripId');
  @override
  late final GeneratedColumn<String> tripId = GeneratedColumn<String>(
    'trip_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES trip (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _segmentIdMeta = const VerificationMeta(
    'segmentId',
  );
  @override
  late final GeneratedColumn<String> segmentId = GeneratedColumn<String>(
    'segment_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sequenceMeta = const VerificationMeta(
    'sequence',
  );
  @override
  late final GeneratedColumn<int> sequence = GeneratedColumn<int>(
    'sequence',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localUsMeta = const VerificationMeta(
    'localUs',
  );
  @override
  late final GeneratedColumn<int> localUs = GeneratedColumn<int>(
    'local_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _detailsJsonMeta = const VerificationMeta(
    'detailsJson',
  );
  @override
  late final GeneratedColumn<String> detailsJson = GeneratedColumn<String>(
    'details_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tripId,
    segmentId,
    sequence,
    kind,
    localUs,
    detailsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'event';
  @override
  VerificationContext validateIntegrity(
    Insertable<EventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('trip_id')) {
      context.handle(
        _tripIdMeta,
        tripId.isAcceptableOrUnknown(data['trip_id']!, _tripIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tripIdMeta);
    }
    if (data.containsKey('segment_id')) {
      context.handle(
        _segmentIdMeta,
        segmentId.isAcceptableOrUnknown(data['segment_id']!, _segmentIdMeta),
      );
    }
    if (data.containsKey('sequence')) {
      context.handle(
        _sequenceMeta,
        sequence.isAcceptableOrUnknown(data['sequence']!, _sequenceMeta),
      );
    } else if (isInserting) {
      context.missing(_sequenceMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('local_us')) {
      context.handle(
        _localUsMeta,
        localUs.isAcceptableOrUnknown(data['local_us']!, _localUsMeta),
      );
    }
    if (data.containsKey('details_json')) {
      context.handle(
        _detailsJsonMeta,
        detailsJson.isAcceptableOrUnknown(
          data['details_json']!,
          _detailsJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {tripId, sequence},
  ];
  @override
  EventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EventRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      tripId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trip_id'],
      )!,
      segmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}segment_id'],
      ),
      sequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sequence'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      localUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}local_us'],
      )!,
      detailsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}details_json'],
      )!,
    );
  }

  @override
  $EventsTable createAlias(String alias) {
    return $EventsTable(attachedDatabase, alias);
  }
}

class EventRow extends DataClass implements Insertable<EventRow> {
  final int id;
  final String tripId;
  final String? segmentId;
  final int sequence;
  final String kind;
  final int localUs;
  final String detailsJson;
  const EventRow({
    required this.id,
    required this.tripId,
    this.segmentId,
    required this.sequence,
    required this.kind,
    required this.localUs,
    required this.detailsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['trip_id'] = Variable<String>(tripId);
    if (!nullToAbsent || segmentId != null) {
      map['segment_id'] = Variable<String>(segmentId);
    }
    map['sequence'] = Variable<int>(sequence);
    map['kind'] = Variable<String>(kind);
    map['local_us'] = Variable<int>(localUs);
    map['details_json'] = Variable<String>(detailsJson);
    return map;
  }

  EventsCompanion toCompanion(bool nullToAbsent) {
    return EventsCompanion(
      id: Value(id),
      tripId: Value(tripId),
      segmentId: segmentId == null && nullToAbsent
          ? const Value.absent()
          : Value(segmentId),
      sequence: Value(sequence),
      kind: Value(kind),
      localUs: Value(localUs),
      detailsJson: Value(detailsJson),
    );
  }

  factory EventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EventRow(
      id: serializer.fromJson<int>(json['id']),
      tripId: serializer.fromJson<String>(json['tripId']),
      segmentId: serializer.fromJson<String?>(json['segmentId']),
      sequence: serializer.fromJson<int>(json['sequence']),
      kind: serializer.fromJson<String>(json['kind']),
      localUs: serializer.fromJson<int>(json['localUs']),
      detailsJson: serializer.fromJson<String>(json['detailsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'tripId': serializer.toJson<String>(tripId),
      'segmentId': serializer.toJson<String?>(segmentId),
      'sequence': serializer.toJson<int>(sequence),
      'kind': serializer.toJson<String>(kind),
      'localUs': serializer.toJson<int>(localUs),
      'detailsJson': serializer.toJson<String>(detailsJson),
    };
  }

  EventRow copyWith({
    int? id,
    String? tripId,
    Value<String?> segmentId = const Value.absent(),
    int? sequence,
    String? kind,
    int? localUs,
    String? detailsJson,
  }) => EventRow(
    id: id ?? this.id,
    tripId: tripId ?? this.tripId,
    segmentId: segmentId.present ? segmentId.value : this.segmentId,
    sequence: sequence ?? this.sequence,
    kind: kind ?? this.kind,
    localUs: localUs ?? this.localUs,
    detailsJson: detailsJson ?? this.detailsJson,
  );
  EventRow copyWithCompanion(EventsCompanion data) {
    return EventRow(
      id: data.id.present ? data.id.value : this.id,
      tripId: data.tripId.present ? data.tripId.value : this.tripId,
      segmentId: data.segmentId.present ? data.segmentId.value : this.segmentId,
      sequence: data.sequence.present ? data.sequence.value : this.sequence,
      kind: data.kind.present ? data.kind.value : this.kind,
      localUs: data.localUs.present ? data.localUs.value : this.localUs,
      detailsJson: data.detailsJson.present
          ? data.detailsJson.value
          : this.detailsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EventRow(')
          ..write('id: $id, ')
          ..write('tripId: $tripId, ')
          ..write('segmentId: $segmentId, ')
          ..write('sequence: $sequence, ')
          ..write('kind: $kind, ')
          ..write('localUs: $localUs, ')
          ..write('detailsJson: $detailsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, tripId, segmentId, sequence, kind, localUs, detailsJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EventRow &&
          other.id == this.id &&
          other.tripId == this.tripId &&
          other.segmentId == this.segmentId &&
          other.sequence == this.sequence &&
          other.kind == this.kind &&
          other.localUs == this.localUs &&
          other.detailsJson == this.detailsJson);
}

class EventsCompanion extends UpdateCompanion<EventRow> {
  final Value<int> id;
  final Value<String> tripId;
  final Value<String?> segmentId;
  final Value<int> sequence;
  final Value<String> kind;
  final Value<int> localUs;
  final Value<String> detailsJson;
  const EventsCompanion({
    this.id = const Value.absent(),
    this.tripId = const Value.absent(),
    this.segmentId = const Value.absent(),
    this.sequence = const Value.absent(),
    this.kind = const Value.absent(),
    this.localUs = const Value.absent(),
    this.detailsJson = const Value.absent(),
  });
  EventsCompanion.insert({
    this.id = const Value.absent(),
    required String tripId,
    this.segmentId = const Value.absent(),
    required int sequence,
    required String kind,
    this.localUs = const Value.absent(),
    this.detailsJson = const Value.absent(),
  }) : tripId = Value(tripId),
       sequence = Value(sequence),
       kind = Value(kind);
  static Insertable<EventRow> custom({
    Expression<int>? id,
    Expression<String>? tripId,
    Expression<String>? segmentId,
    Expression<int>? sequence,
    Expression<String>? kind,
    Expression<int>? localUs,
    Expression<String>? detailsJson,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tripId != null) 'trip_id': tripId,
      if (segmentId != null) 'segment_id': segmentId,
      if (sequence != null) 'sequence': sequence,
      if (kind != null) 'kind': kind,
      if (localUs != null) 'local_us': localUs,
      if (detailsJson != null) 'details_json': detailsJson,
    });
  }

  EventsCompanion copyWith({
    Value<int>? id,
    Value<String>? tripId,
    Value<String?>? segmentId,
    Value<int>? sequence,
    Value<String>? kind,
    Value<int>? localUs,
    Value<String>? detailsJson,
  }) {
    return EventsCompanion(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      segmentId: segmentId ?? this.segmentId,
      sequence: sequence ?? this.sequence,
      kind: kind ?? this.kind,
      localUs: localUs ?? this.localUs,
      detailsJson: detailsJson ?? this.detailsJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (tripId.present) {
      map['trip_id'] = Variable<String>(tripId.value);
    }
    if (segmentId.present) {
      map['segment_id'] = Variable<String>(segmentId.value);
    }
    if (sequence.present) {
      map['sequence'] = Variable<int>(sequence.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (localUs.present) {
      map['local_us'] = Variable<int>(localUs.value);
    }
    if (detailsJson.present) {
      map['details_json'] = Variable<String>(detailsJson.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventsCompanion(')
          ..write('id: $id, ')
          ..write('tripId: $tripId, ')
          ..write('segmentId: $segmentId, ')
          ..write('sequence: $sequence, ')
          ..write('kind: $kind, ')
          ..write('localUs: $localUs, ')
          ..write('detailsJson: $detailsJson')
          ..write(')'))
        .toString();
  }
}

class $ImportCursorsTable extends ImportCursors
    with TableInfo<$ImportCursorsTable, ImportCursorRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ImportCursorsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _journalIdMeta = const VerificationMeta(
    'journalId',
  );
  @override
  late final GeneratedColumn<String> journalId = GeneratedColumn<String>(
    'journal_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastCommittedSequenceMeta =
      const VerificationMeta('lastCommittedSequence');
  @override
  late final GeneratedColumn<int> lastCommittedSequence = GeneratedColumn<int>(
    'last_committed_sequence',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _byteOffsetMeta = const VerificationMeta(
    'byteOffset',
  );
  @override
  late final GeneratedColumn<int> byteOffset = GeneratedColumn<int>(
    'byte_offset',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    journalId,
    lastCommittedSequence,
    byteOffset,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'import_cursor';
  @override
  VerificationContext validateIntegrity(
    Insertable<ImportCursorRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('journal_id')) {
      context.handle(
        _journalIdMeta,
        journalId.isAcceptableOrUnknown(data['journal_id']!, _journalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_journalIdMeta);
    }
    if (data.containsKey('last_committed_sequence')) {
      context.handle(
        _lastCommittedSequenceMeta,
        lastCommittedSequence.isAcceptableOrUnknown(
          data['last_committed_sequence']!,
          _lastCommittedSequenceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastCommittedSequenceMeta);
    }
    if (data.containsKey('byte_offset')) {
      context.handle(
        _byteOffsetMeta,
        byteOffset.isAcceptableOrUnknown(data['byte_offset']!, _byteOffsetMeta),
      );
    } else if (isInserting) {
      context.missing(_byteOffsetMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {journalId};
  @override
  ImportCursorRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ImportCursorRow(
      journalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}journal_id'],
      )!,
      lastCommittedSequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_committed_sequence'],
      )!,
      byteOffset: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}byte_offset'],
      )!,
    );
  }

  @override
  $ImportCursorsTable createAlias(String alias) {
    return $ImportCursorsTable(attachedDatabase, alias);
  }
}

class ImportCursorRow extends DataClass implements Insertable<ImportCursorRow> {
  final String journalId;
  final int lastCommittedSequence;
  final int byteOffset;
  const ImportCursorRow({
    required this.journalId,
    required this.lastCommittedSequence,
    required this.byteOffset,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['journal_id'] = Variable<String>(journalId);
    map['last_committed_sequence'] = Variable<int>(lastCommittedSequence);
    map['byte_offset'] = Variable<int>(byteOffset);
    return map;
  }

  ImportCursorsCompanion toCompanion(bool nullToAbsent) {
    return ImportCursorsCompanion(
      journalId: Value(journalId),
      lastCommittedSequence: Value(lastCommittedSequence),
      byteOffset: Value(byteOffset),
    );
  }

  factory ImportCursorRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ImportCursorRow(
      journalId: serializer.fromJson<String>(json['journalId']),
      lastCommittedSequence: serializer.fromJson<int>(
        json['lastCommittedSequence'],
      ),
      byteOffset: serializer.fromJson<int>(json['byteOffset']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'journalId': serializer.toJson<String>(journalId),
      'lastCommittedSequence': serializer.toJson<int>(lastCommittedSequence),
      'byteOffset': serializer.toJson<int>(byteOffset),
    };
  }

  ImportCursorRow copyWith({
    String? journalId,
    int? lastCommittedSequence,
    int? byteOffset,
  }) => ImportCursorRow(
    journalId: journalId ?? this.journalId,
    lastCommittedSequence: lastCommittedSequence ?? this.lastCommittedSequence,
    byteOffset: byteOffset ?? this.byteOffset,
  );
  ImportCursorRow copyWithCompanion(ImportCursorsCompanion data) {
    return ImportCursorRow(
      journalId: data.journalId.present ? data.journalId.value : this.journalId,
      lastCommittedSequence: data.lastCommittedSequence.present
          ? data.lastCommittedSequence.value
          : this.lastCommittedSequence,
      byteOffset: data.byteOffset.present
          ? data.byteOffset.value
          : this.byteOffset,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ImportCursorRow(')
          ..write('journalId: $journalId, ')
          ..write('lastCommittedSequence: $lastCommittedSequence, ')
          ..write('byteOffset: $byteOffset')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(journalId, lastCommittedSequence, byteOffset);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ImportCursorRow &&
          other.journalId == this.journalId &&
          other.lastCommittedSequence == this.lastCommittedSequence &&
          other.byteOffset == this.byteOffset);
}

class ImportCursorsCompanion extends UpdateCompanion<ImportCursorRow> {
  final Value<String> journalId;
  final Value<int> lastCommittedSequence;
  final Value<int> byteOffset;
  final Value<int> rowid;
  const ImportCursorsCompanion({
    this.journalId = const Value.absent(),
    this.lastCommittedSequence = const Value.absent(),
    this.byteOffset = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ImportCursorsCompanion.insert({
    required String journalId,
    required int lastCommittedSequence,
    required int byteOffset,
    this.rowid = const Value.absent(),
  }) : journalId = Value(journalId),
       lastCommittedSequence = Value(lastCommittedSequence),
       byteOffset = Value(byteOffset);
  static Insertable<ImportCursorRow> custom({
    Expression<String>? journalId,
    Expression<int>? lastCommittedSequence,
    Expression<int>? byteOffset,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (journalId != null) 'journal_id': journalId,
      if (lastCommittedSequence != null)
        'last_committed_sequence': lastCommittedSequence,
      if (byteOffset != null) 'byte_offset': byteOffset,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ImportCursorsCompanion copyWith({
    Value<String>? journalId,
    Value<int>? lastCommittedSequence,
    Value<int>? byteOffset,
    Value<int>? rowid,
  }) {
    return ImportCursorsCompanion(
      journalId: journalId ?? this.journalId,
      lastCommittedSequence:
          lastCommittedSequence ?? this.lastCommittedSequence,
      byteOffset: byteOffset ?? this.byteOffset,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (journalId.present) {
      map['journal_id'] = Variable<String>(journalId.value);
    }
    if (lastCommittedSequence.present) {
      map['last_committed_sequence'] = Variable<int>(
        lastCommittedSequence.value,
      );
    }
    if (byteOffset.present) {
      map['byte_offset'] = Variable<int>(byteOffset.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ImportCursorsCompanion(')
          ..write('journalId: $journalId, ')
          ..write('lastCommittedSequence: $lastCommittedSequence, ')
          ..write('byteOffset: $byteOffset, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PendingDeletesTable extends PendingDeletes
    with TableInfo<$PendingDeletesTable, PendingDeleteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingDeletesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _relativePathMeta = const VerificationMeta(
    'relativePath',
  );
  @override
  late final GeneratedColumn<String> relativePath = GeneratedColumn<String>(
    'relative_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [relativePath];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_delete';
  @override
  VerificationContext validateIntegrity(
    Insertable<PendingDeleteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('relative_path')) {
      context.handle(
        _relativePathMeta,
        relativePath.isAcceptableOrUnknown(
          data['relative_path']!,
          _relativePathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_relativePathMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {relativePath};
  @override
  PendingDeleteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingDeleteRow(
      relativePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relative_path'],
      )!,
    );
  }

  @override
  $PendingDeletesTable createAlias(String alias) {
    return $PendingDeletesTable(attachedDatabase, alias);
  }
}

class PendingDeleteRow extends DataClass
    implements Insertable<PendingDeleteRow> {
  final String relativePath;
  const PendingDeleteRow({required this.relativePath});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['relative_path'] = Variable<String>(relativePath);
    return map;
  }

  PendingDeletesCompanion toCompanion(bool nullToAbsent) {
    return PendingDeletesCompanion(relativePath: Value(relativePath));
  }

  factory PendingDeleteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingDeleteRow(
      relativePath: serializer.fromJson<String>(json['relativePath']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'relativePath': serializer.toJson<String>(relativePath),
    };
  }

  PendingDeleteRow copyWith({String? relativePath}) =>
      PendingDeleteRow(relativePath: relativePath ?? this.relativePath);
  PendingDeleteRow copyWithCompanion(PendingDeletesCompanion data) {
    return PendingDeleteRow(
      relativePath: data.relativePath.present
          ? data.relativePath.value
          : this.relativePath,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingDeleteRow(')
          ..write('relativePath: $relativePath')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => relativePath.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingDeleteRow && other.relativePath == this.relativePath);
}

class PendingDeletesCompanion extends UpdateCompanion<PendingDeleteRow> {
  final Value<String> relativePath;
  final Value<int> rowid;
  const PendingDeletesCompanion({
    this.relativePath = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PendingDeletesCompanion.insert({
    required String relativePath,
    this.rowid = const Value.absent(),
  }) : relativePath = Value(relativePath);
  static Insertable<PendingDeleteRow> custom({
    Expression<String>? relativePath,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (relativePath != null) 'relative_path': relativePath,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PendingDeletesCompanion copyWith({
    Value<String>? relativePath,
    Value<int>? rowid,
  }) {
    return PendingDeletesCompanion(
      relativePath: relativePath ?? this.relativePath,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (relativePath.present) {
      map['relative_path'] = Variable<String>(relativePath.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingDeletesCompanion(')
          ..write('relativePath: $relativePath, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PreferencesTable extends Preferences
    with TableInfo<$PreferencesTable, PreferenceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PreferencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'preference';
  @override
  VerificationContext validateIntegrity(
    Insertable<PreferenceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  PreferenceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PreferenceRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $PreferencesTable createAlias(String alias) {
    return $PreferencesTable(attachedDatabase, alias);
  }
}

class PreferenceRow extends DataClass implements Insertable<PreferenceRow> {
  final String key;
  final String value;
  const PreferenceRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  PreferencesCompanion toCompanion(bool nullToAbsent) {
    return PreferencesCompanion(key: Value(key), value: Value(value));
  }

  factory PreferenceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PreferenceRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  PreferenceRow copyWith({String? key, String? value}) =>
      PreferenceRow(key: key ?? this.key, value: value ?? this.value);
  PreferenceRow copyWithCompanion(PreferencesCompanion data) {
    return PreferenceRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PreferenceRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PreferenceRow &&
          other.key == this.key &&
          other.value == this.value);
}

class PreferencesCompanion extends UpdateCompanion<PreferenceRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const PreferencesCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PreferencesCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<PreferenceRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PreferencesCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return PreferencesCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PreferencesCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $TripsTable trips = $TripsTable(this);
  late final $SegmentsTable segments = $SegmentsTable(this);
  late final $ClockAnchorsTable clockAnchors = $ClockAnchorsTable(this);
  late final $MediaTable media = $MediaTable(this);
  late final $FixesTable fixes = $FixesTable(this);
  late final $ModelsTable models = $ModelsTable(this);
  late final $AnalysisRunsTable analysisRuns = $AnalysisRunsTable(this);
  late final $FramesTable frames = $FramesTable(this);
  late final $TracksTable tracks = $TracksTable(this);
  late final $DetectionsTable detections = $DetectionsTable(this);
  late final $ObservationsTable observations = $ObservationsTable(this);
  late final $AssetRevisionsTable assetRevisions = $AssetRevisionsTable(this);
  late final $EventsTable events = $EventsTable(this);
  late final $ImportCursorsTable importCursors = $ImportCursorsTable(this);
  late final $PendingDeletesTable pendingDeletes = $PendingDeletesTable(this);
  late final $PreferencesTable preferences = $PreferencesTable(this);
  late final Index segmentTrip = Index(
    'segment_trip',
    'CREATE INDEX segment_trip ON segment (trip_id)',
  );
  late final Index fixSegmentTime = Index(
    'fix_segment_time',
    'CREATE INDEX fix_segment_time ON fix (segment_id, local_us)',
  );
  late final Index frameRun = Index(
    'frame_run',
    'CREATE INDEX frame_run ON frame (run_id)',
  );
  late final Index trackRun = Index(
    'track_run',
    'CREATE INDEX track_run ON track (run_id)',
  );
  late final Index detectionFrame = Index(
    'detection_frame',
    'CREATE INDEX detection_frame ON detection (frame_id)',
  );
  late final Index detectionTrack = Index(
    'detection_track',
    'CREATE INDEX detection_track ON detection (track_id, frame_id)',
  );
  late final Index observationTrip = Index(
    'observation_trip',
    'CREATE INDEX observation_trip ON observation (trip_id, detection_id)',
  );
  late final Index revisionTrip = Index(
    'revision_trip',
    'CREATE INDEX revision_trip ON asset_revision (trip_id, observation_key)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    trips,
    segments,
    clockAnchors,
    media,
    fixes,
    models,
    analysisRuns,
    frames,
    tracks,
    detections,
    observations,
    assetRevisions,
    events,
    importCursors,
    pendingDeletes,
    preferences,
    segmentTrip,
    fixSegmentTime,
    frameRun,
    trackRun,
    detectionFrame,
    detectionTrack,
    observationTrip,
    revisionTrip,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'trip',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('segment', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'segment',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('clock_anchor', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'trip',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('media', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'segment',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('fix', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'trip',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('analysis_run', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'analysis_run',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('frame', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'segment',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('frame', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'analysis_run',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('track', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'segment',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('track', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'frame',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('detection', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'trip',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('observation', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'analysis_run',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('observation', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'trip',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('asset_revision', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'trip',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('event', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$TripsTableCreateCompanionBuilder = TripsCompanion Function({
  required String id,
  required String mode,
  required String title,
  required int startedUtcUs,
  required String state,
  Value<String> analysisState,
  Value<int> durationUs,
  Value<double> distanceM,
  Value<bool> isDemo,
  Value<String?> activeRunId,
  Value<String> settingsJson,
  Value<String?> sourceNote,
  Value<String?> thumbnailPath,
  Value<int> rowid,
});
typedef $$TripsTableUpdateCompanionBuilder = TripsCompanion Function({
  Value<String> id,
  Value<String> mode,
  Value<String> title,
  Value<int> startedUtcUs,
  Value<String> state,
  Value<String> analysisState,
  Value<int> durationUs,
  Value<double> distanceM,
  Value<bool> isDemo,
  Value<String?> activeRunId,
  Value<String> settingsJson,
  Value<String?> sourceNote,
  Value<String?> thumbnailPath,
  Value<int> rowid,
});

final class $$TripsTableReferences
    extends BaseReferences<_$AppDatabase, $TripsTable, TripRow> {
  $$TripsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SegmentsTable, List<SegmentRow>>
  _segmentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.segments,
    aliasName: 'trip__id__segment__trip_id',
  );

  $$SegmentsTableProcessedTableManager get segmentsRefs {
    final manager = $$SegmentsTableTableManager(
      $_db,
      $_db.segments,
    ).filter((f) => f.tripId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_segmentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MediaTable, List<MediaRow>> _mediaRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.media,
    aliasName: 'trip__id__media__trip_id',
  );

  $$MediaTableProcessedTableManager get mediaRefs {
    final manager = $$MediaTableTableManager(
      $_db,
      $_db.media,
    ).filter((f) => f.tripId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_mediaRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AnalysisRunsTable, List<AnalysisRunRow>>
  _analysisRunsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.analysisRuns,
    aliasName: 'trip__id__analysis_run__trip_id',
  );

  $$AnalysisRunsTableProcessedTableManager get analysisRunsRefs {
    final manager = $$AnalysisRunsTableTableManager(
      $_db,
      $_db.analysisRuns,
    ).filter((f) => f.tripId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_analysisRunsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ObservationsTable, List<ObservationRow>>
  _observationsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.observations,
    aliasName: 'trip__id__observation__trip_id',
  );

  $$ObservationsTableProcessedTableManager get observationsRefs {
    final manager = $$ObservationsTableTableManager(
      $_db,
      $_db.observations,
    ).filter((f) => f.tripId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_observationsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AssetRevisionsTable, List<AssetRevisionRow>>
  _assetRevisionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.assetRevisions,
    aliasName: 'trip__id__asset_revision__trip_id',
  );

  $$AssetRevisionsTableProcessedTableManager get assetRevisionsRefs {
    final manager = $$AssetRevisionsTableTableManager(
      $_db,
      $_db.assetRevisions,
    ).filter((f) => f.tripId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_assetRevisionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EventsTable, List<EventRow>> _eventsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.events,
    aliasName: 'trip__id__event__trip_id',
  );

  $$EventsTableProcessedTableManager get eventsRefs {
    final manager = $$EventsTableTableManager(
      $_db,
      $_db.events,
    ).filter((f) => f.tripId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_eventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TripsTableFilterComposer extends Composer<_$AppDatabase, $TripsTable> {
  $$TripsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedUtcUs => $composableBuilder(
    column: $table.startedUtcUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get analysisState => $composableBuilder(
    column: $table.analysisState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationUs => $composableBuilder(
    column: $table.durationUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get distanceM => $composableBuilder(
    column: $table.distanceM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDemo => $composableBuilder(
    column: $table.isDemo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activeRunId => $composableBuilder(
    column: $table.activeRunId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get settingsJson => $composableBuilder(
    column: $table.settingsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceNote => $composableBuilder(
    column: $table.sourceNote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> segmentsRefs(
    Expression<bool> Function($$SegmentsTableFilterComposer f) f,
  ) {
    final $$SegmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.segments,
      getReferencedColumn: (t) => t.tripId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SegmentsTableFilterComposer(
            $db: $db,
            $table: $db.segments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> mediaRefs(
    Expression<bool> Function($$MediaTableFilterComposer f) f,
  ) {
    final $$MediaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.media,
      getReferencedColumn: (t) => t.tripId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaTableFilterComposer(
            $db: $db,
            $table: $db.media,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> analysisRunsRefs(
    Expression<bool> Function($$AnalysisRunsTableFilterComposer f) f,
  ) {
    final $$AnalysisRunsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.analysisRuns,
      getReferencedColumn: (t) => t.tripId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisRunsTableFilterComposer(
            $db: $db,
            $table: $db.analysisRuns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> observationsRefs(
    Expression<bool> Function($$ObservationsTableFilterComposer f) f,
  ) {
    final $$ObservationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.observations,
      getReferencedColumn: (t) => t.tripId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ObservationsTableFilterComposer(
            $db: $db,
            $table: $db.observations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> assetRevisionsRefs(
    Expression<bool> Function($$AssetRevisionsTableFilterComposer f) f,
  ) {
    final $$AssetRevisionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.assetRevisions,
      getReferencedColumn: (t) => t.tripId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetRevisionsTableFilterComposer(
            $db: $db,
            $table: $db.assetRevisions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> eventsRefs(
    Expression<bool> Function($$EventsTableFilterComposer f) f,
  ) {
    final $$EventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.events,
      getReferencedColumn: (t) => t.tripId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventsTableFilterComposer(
            $db: $db,
            $table: $db.events,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TripsTableOrderingComposer
    extends Composer<_$AppDatabase, $TripsTable> {
  $$TripsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedUtcUs => $composableBuilder(
    column: $table.startedUtcUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get analysisState => $composableBuilder(
    column: $table.analysisState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationUs => $composableBuilder(
    column: $table.durationUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get distanceM => $composableBuilder(
    column: $table.distanceM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDemo => $composableBuilder(
    column: $table.isDemo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activeRunId => $composableBuilder(
    column: $table.activeRunId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get settingsJson => $composableBuilder(
    column: $table.settingsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceNote => $composableBuilder(
    column: $table.sourceNote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TripsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TripsTable> {
  $$TripsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get startedUtcUs => $composableBuilder(
    column: $table.startedUtcUs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<String> get analysisState => $composableBuilder(
    column: $table.analysisState,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationUs => $composableBuilder(
    column: $table.durationUs,
    builder: (column) => column,
  );

  GeneratedColumn<double> get distanceM =>
      $composableBuilder(column: $table.distanceM, builder: (column) => column);

  GeneratedColumn<bool> get isDemo =>
      $composableBuilder(column: $table.isDemo, builder: (column) => column);

  GeneratedColumn<String> get activeRunId => $composableBuilder(
    column: $table.activeRunId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get settingsJson => $composableBuilder(
    column: $table.settingsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceNote => $composableBuilder(
    column: $table.sourceNote,
    builder: (column) => column,
  );

  GeneratedColumn<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => column,
  );

  Expression<T> segmentsRefs<T extends Object>(
    Expression<T> Function($$SegmentsTableAnnotationComposer a) f,
  ) {
    final $$SegmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.segments,
      getReferencedColumn: (t) => t.tripId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SegmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.segments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> mediaRefs<T extends Object>(
    Expression<T> Function($$MediaTableAnnotationComposer a) f,
  ) {
    final $$MediaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.media,
      getReferencedColumn: (t) => t.tripId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaTableAnnotationComposer(
            $db: $db,
            $table: $db.media,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> analysisRunsRefs<T extends Object>(
    Expression<T> Function($$AnalysisRunsTableAnnotationComposer a) f,
  ) {
    final $$AnalysisRunsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.analysisRuns,
      getReferencedColumn: (t) => t.tripId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisRunsTableAnnotationComposer(
            $db: $db,
            $table: $db.analysisRuns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> observationsRefs<T extends Object>(
    Expression<T> Function($$ObservationsTableAnnotationComposer a) f,
  ) {
    final $$ObservationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.observations,
      getReferencedColumn: (t) => t.tripId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ObservationsTableAnnotationComposer(
            $db: $db,
            $table: $db.observations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> assetRevisionsRefs<T extends Object>(
    Expression<T> Function($$AssetRevisionsTableAnnotationComposer a) f,
  ) {
    final $$AssetRevisionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.assetRevisions,
      getReferencedColumn: (t) => t.tripId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetRevisionsTableAnnotationComposer(
            $db: $db,
            $table: $db.assetRevisions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> eventsRefs<T extends Object>(
    Expression<T> Function($$EventsTableAnnotationComposer a) f,
  ) {
    final $$EventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.events,
      getReferencedColumn: (t) => t.tripId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventsTableAnnotationComposer(
            $db: $db,
            $table: $db.events,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TripsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TripsTable,
          TripRow,
          $$TripsTableFilterComposer,
          $$TripsTableOrderingComposer,
          $$TripsTableAnnotationComposer,
          $$TripsTableCreateCompanionBuilder,
          $$TripsTableUpdateCompanionBuilder,
          (TripRow, $$TripsTableReferences),
          TripRow,
          PrefetchHooks Function({
            bool segmentsRefs,
            bool mediaRefs,
            bool analysisRunsRefs,
            bool observationsRefs,
            bool assetRevisionsRefs,
            bool eventsRefs,
          })
        > {
  $$TripsTableTableManager(_$AppDatabase db, $TripsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TripsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TripsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TripsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> startedUtcUs = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<String> analysisState = const Value.absent(),
                Value<int> durationUs = const Value.absent(),
                Value<double> distanceM = const Value.absent(),
                Value<bool> isDemo = const Value.absent(),
                Value<String?> activeRunId = const Value.absent(),
                Value<String> settingsJson = const Value.absent(),
                Value<String?> sourceNote = const Value.absent(),
                Value<String?> thumbnailPath = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TripsCompanion(
                id: id,
                mode: mode,
                title: title,
                startedUtcUs: startedUtcUs,
                state: state,
                analysisState: analysisState,
                durationUs: durationUs,
                distanceM: distanceM,
                isDemo: isDemo,
                activeRunId: activeRunId,
                settingsJson: settingsJson,
                sourceNote: sourceNote,
                thumbnailPath: thumbnailPath,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String mode,
                required String title,
                required int startedUtcUs,
                required String state,
                Value<String> analysisState = const Value.absent(),
                Value<int> durationUs = const Value.absent(),
                Value<double> distanceM = const Value.absent(),
                Value<bool> isDemo = const Value.absent(),
                Value<String?> activeRunId = const Value.absent(),
                Value<String> settingsJson = const Value.absent(),
                Value<String?> sourceNote = const Value.absent(),
                Value<String?> thumbnailPath = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TripsCompanion.insert(
                id: id,
                mode: mode,
                title: title,
                startedUtcUs: startedUtcUs,
                state: state,
                analysisState: analysisState,
                durationUs: durationUs,
                distanceM: distanceM,
                isDemo: isDemo,
                activeRunId: activeRunId,
                settingsJson: settingsJson,
                sourceNote: sourceNote,
                thumbnailPath: thumbnailPath,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TripsTable, TripRow>(table),
                  $$TripsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                segmentsRefs = false,
                mediaRefs = false,
                analysisRunsRefs = false,
                observationsRefs = false,
                assetRevisionsRefs = false,
                eventsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (segmentsRefs) db.segments,
                    if (mediaRefs) db.media,
                    if (analysisRunsRefs) db.analysisRuns,
                    if (observationsRefs) db.observations,
                    if (assetRevisionsRefs) db.assetRevisions,
                    if (eventsRefs) db.events,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (segmentsRefs)
                        await $_getPrefetchedDataByColumns<
                          TripRow,
                          $TripsTable,
                          SegmentRow,
                          $SegmentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TripsTableReferences
                              ._segmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TripsTableReferences(
                                db,
                                table,
                                p0,
                              ).segmentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'trip_id',
                          typedResults: items,
                        ),
                      if (mediaRefs)
                        await $_getPrefetchedDataByColumns<
                          TripRow,
                          $TripsTable,
                          MediaRow,
                          $MediaTable
                        >(
                          currentTable: table,
                          referencedTable: $$TripsTableReferences
                              ._mediaRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TripsTableReferences(db, table, p0).mediaRefs,
                          currentColumn: 'id',
                          referencedColumn: 'trip_id',
                          typedResults: items,
                        ),
                      if (analysisRunsRefs)
                        await $_getPrefetchedDataByColumns<
                          TripRow,
                          $TripsTable,
                          AnalysisRunRow,
                          $AnalysisRunsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TripsTableReferences
                              ._analysisRunsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TripsTableReferences(
                                db,
                                table,
                                p0,
                              ).analysisRunsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'trip_id',
                          typedResults: items,
                        ),
                      if (observationsRefs)
                        await $_getPrefetchedDataByColumns<
                          TripRow,
                          $TripsTable,
                          ObservationRow,
                          $ObservationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TripsTableReferences
                              ._observationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TripsTableReferences(
                                db,
                                table,
                                p0,
                              ).observationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'trip_id',
                          typedResults: items,
                        ),
                      if (assetRevisionsRefs)
                        await $_getPrefetchedDataByColumns<
                          TripRow,
                          $TripsTable,
                          AssetRevisionRow,
                          $AssetRevisionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TripsTableReferences
                              ._assetRevisionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TripsTableReferences(
                                db,
                                table,
                                p0,
                              ).assetRevisionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'trip_id',
                          typedResults: items,
                        ),
                      if (eventsRefs)
                        await $_getPrefetchedDataByColumns<
                          TripRow,
                          $TripsTable,
                          EventRow,
                          $EventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TripsTableReferences
                              ._eventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TripsTableReferences(db, table, p0).eventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'trip_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TripsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TripsTable,
      TripRow,
      $$TripsTableFilterComposer,
      $$TripsTableOrderingComposer,
      $$TripsTableAnnotationComposer,
      $$TripsTableCreateCompanionBuilder,
      $$TripsTableUpdateCompanionBuilder,
      (TripRow, $$TripsTableReferences),
      TripRow,
      PrefetchHooks Function({
        bool segmentsRefs,
        bool mediaRefs,
        bool analysisRunsRefs,
        bool observationsRefs,
        bool assetRevisionsRefs,
        bool eventsRefs,
      })
    >;
typedef $$SegmentsTableCreateCompanionBuilder = SegmentsCompanion Function({
  required String id,
  required String tripId,
  required int ordinal,
  Value<int> continuityId,
  Value<String?> mediaId,
  required int startUs,
  required int durationUs,
  Value<int?> firstPtsValue,
  Value<int?> timescale,
  Value<int> firstHostUs,
  Value<int?> startedUtcUs,
  Value<String> state,
  Value<int> rowid,
});
typedef $$SegmentsTableUpdateCompanionBuilder = SegmentsCompanion Function({
  Value<String> id,
  Value<String> tripId,
  Value<int> ordinal,
  Value<int> continuityId,
  Value<String?> mediaId,
  Value<int> startUs,
  Value<int> durationUs,
  Value<int?> firstPtsValue,
  Value<int?> timescale,
  Value<int> firstHostUs,
  Value<int?> startedUtcUs,
  Value<String> state,
  Value<int> rowid,
});

final class $$SegmentsTableReferences
    extends BaseReferences<_$AppDatabase, $SegmentsTable, SegmentRow> {
  $$SegmentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TripsTable _tripIdTable(_$AppDatabase db) =>
      db.trips.createAlias('segment__trip_id__trip__id');

  $$TripsTableProcessedTableManager get tripId {
    final $_column = $_itemColumn<String>('trip_id')!;

    final manager = $$TripsTableTableManager(
      $_db,
      $_db.trips,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tripIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ClockAnchorsTable, List<ClockAnchorRow>>
  _clockAnchorsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.clockAnchors,
    aliasName: 'segment__id__clock_anchor__segment_id',
  );

  $$ClockAnchorsTableProcessedTableManager get clockAnchorsRefs {
    final manager = $$ClockAnchorsTableTableManager(
      $_db,
      $_db.clockAnchors,
    ).filter((f) => f.segmentId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_clockAnchorsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FixesTable, List<FixRow>> _fixesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.fixes,
    aliasName: 'segment__id__fix__segment_id',
  );

  $$FixesTableProcessedTableManager get fixesRefs {
    final manager = $$FixesTableTableManager(
      $_db,
      $_db.fixes,
    ).filter((f) => f.segmentId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_fixesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FramesTable, List<FrameRow>> _framesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.frames,
    aliasName: 'segment__id__frame__segment_id',
  );

  $$FramesTableProcessedTableManager get framesRefs {
    final manager = $$FramesTableTableManager(
      $_db,
      $_db.frames,
    ).filter((f) => f.segmentId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_framesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TracksTable, List<TrackRow>> _tracksRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.tracks,
    aliasName: 'segment__id__track__segment_id',
  );

  $$TracksTableProcessedTableManager get tracksRefs {
    final manager = $$TracksTableTableManager(
      $_db,
      $_db.tracks,
    ).filter((f) => f.segmentId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_tracksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SegmentsTableFilterComposer
    extends Composer<_$AppDatabase, $SegmentsTable> {
  $$SegmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ordinal => $composableBuilder(
    column: $table.ordinal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get continuityId => $composableBuilder(
    column: $table.continuityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startUs => $composableBuilder(
    column: $table.startUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationUs => $composableBuilder(
    column: $table.durationUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get firstPtsValue => $composableBuilder(
    column: $table.firstPtsValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timescale => $composableBuilder(
    column: $table.timescale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get firstHostUs => $composableBuilder(
    column: $table.firstHostUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedUtcUs => $composableBuilder(
    column: $table.startedUtcUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  $$TripsTableFilterComposer get tripId {
    final $$TripsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tripId,
      referencedTable: $db.trips,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TripsTableFilterComposer(
            $db: $db,
            $table: $db.trips,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> clockAnchorsRefs(
    Expression<bool> Function($$ClockAnchorsTableFilterComposer f) f,
  ) {
    final $$ClockAnchorsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.clockAnchors,
      getReferencedColumn: (t) => t.segmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClockAnchorsTableFilterComposer(
            $db: $db,
            $table: $db.clockAnchors,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> fixesRefs(
    Expression<bool> Function($$FixesTableFilterComposer f) f,
  ) {
    final $$FixesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fixes,
      getReferencedColumn: (t) => t.segmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FixesTableFilterComposer(
            $db: $db,
            $table: $db.fixes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> framesRefs(
    Expression<bool> Function($$FramesTableFilterComposer f) f,
  ) {
    final $$FramesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.frames,
      getReferencedColumn: (t) => t.segmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FramesTableFilterComposer(
            $db: $db,
            $table: $db.frames,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> tracksRefs(
    Expression<bool> Function($$TracksTableFilterComposer f) f,
  ) {
    final $$TracksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.segmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableFilterComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SegmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $SegmentsTable> {
  $$SegmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ordinal => $composableBuilder(
    column: $table.ordinal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get continuityId => $composableBuilder(
    column: $table.continuityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startUs => $composableBuilder(
    column: $table.startUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationUs => $composableBuilder(
    column: $table.durationUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get firstPtsValue => $composableBuilder(
    column: $table.firstPtsValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timescale => $composableBuilder(
    column: $table.timescale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get firstHostUs => $composableBuilder(
    column: $table.firstHostUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedUtcUs => $composableBuilder(
    column: $table.startedUtcUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  $$TripsTableOrderingComposer get tripId {
    final $$TripsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tripId,
      referencedTable: $db.trips,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TripsTableOrderingComposer(
            $db: $db,
            $table: $db.trips,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SegmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SegmentsTable> {
  $$SegmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get ordinal =>
      $composableBuilder(column: $table.ordinal, builder: (column) => column);

  GeneratedColumn<int> get continuityId => $composableBuilder(
    column: $table.continuityId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mediaId =>
      $composableBuilder(column: $table.mediaId, builder: (column) => column);

  GeneratedColumn<int> get startUs =>
      $composableBuilder(column: $table.startUs, builder: (column) => column);

  GeneratedColumn<int> get durationUs => $composableBuilder(
    column: $table.durationUs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get firstPtsValue => $composableBuilder(
    column: $table.firstPtsValue,
    builder: (column) => column,
  );

  GeneratedColumn<int> get timescale =>
      $composableBuilder(column: $table.timescale, builder: (column) => column);

  GeneratedColumn<int> get firstHostUs => $composableBuilder(
    column: $table.firstHostUs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startedUtcUs => $composableBuilder(
    column: $table.startedUtcUs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  $$TripsTableAnnotationComposer get tripId {
    final $$TripsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tripId,
      referencedTable: $db.trips,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TripsTableAnnotationComposer(
            $db: $db,
            $table: $db.trips,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> clockAnchorsRefs<T extends Object>(
    Expression<T> Function($$ClockAnchorsTableAnnotationComposer a) f,
  ) {
    final $$ClockAnchorsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.clockAnchors,
      getReferencedColumn: (t) => t.segmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClockAnchorsTableAnnotationComposer(
            $db: $db,
            $table: $db.clockAnchors,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> fixesRefs<T extends Object>(
    Expression<T> Function($$FixesTableAnnotationComposer a) f,
  ) {
    final $$FixesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fixes,
      getReferencedColumn: (t) => t.segmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FixesTableAnnotationComposer(
            $db: $db,
            $table: $db.fixes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> framesRefs<T extends Object>(
    Expression<T> Function($$FramesTableAnnotationComposer a) f,
  ) {
    final $$FramesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.frames,
      getReferencedColumn: (t) => t.segmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FramesTableAnnotationComposer(
            $db: $db,
            $table: $db.frames,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> tracksRefs<T extends Object>(
    Expression<T> Function($$TracksTableAnnotationComposer a) f,
  ) {
    final $$TracksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.segmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableAnnotationComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SegmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SegmentsTable,
          SegmentRow,
          $$SegmentsTableFilterComposer,
          $$SegmentsTableOrderingComposer,
          $$SegmentsTableAnnotationComposer,
          $$SegmentsTableCreateCompanionBuilder,
          $$SegmentsTableUpdateCompanionBuilder,
          (SegmentRow, $$SegmentsTableReferences),
          SegmentRow,
          PrefetchHooks Function({
            bool tripId,
            bool clockAnchorsRefs,
            bool fixesRefs,
            bool framesRefs,
            bool tracksRefs,
          })
        > {
  $$SegmentsTableTableManager(_$AppDatabase db, $SegmentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SegmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SegmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SegmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> tripId = const Value.absent(),
                Value<int> ordinal = const Value.absent(),
                Value<int> continuityId = const Value.absent(),
                Value<String?> mediaId = const Value.absent(),
                Value<int> startUs = const Value.absent(),
                Value<int> durationUs = const Value.absent(),
                Value<int?> firstPtsValue = const Value.absent(),
                Value<int?> timescale = const Value.absent(),
                Value<int> firstHostUs = const Value.absent(),
                Value<int?> startedUtcUs = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SegmentsCompanion(
                id: id,
                tripId: tripId,
                ordinal: ordinal,
                continuityId: continuityId,
                mediaId: mediaId,
                startUs: startUs,
                durationUs: durationUs,
                firstPtsValue: firstPtsValue,
                timescale: timescale,
                firstHostUs: firstHostUs,
                startedUtcUs: startedUtcUs,
                state: state,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String tripId,
                required int ordinal,
                Value<int> continuityId = const Value.absent(),
                Value<String?> mediaId = const Value.absent(),
                required int startUs,
                required int durationUs,
                Value<int?> firstPtsValue = const Value.absent(),
                Value<int?> timescale = const Value.absent(),
                Value<int> firstHostUs = const Value.absent(),
                Value<int?> startedUtcUs = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SegmentsCompanion.insert(
                id: id,
                tripId: tripId,
                ordinal: ordinal,
                continuityId: continuityId,
                mediaId: mediaId,
                startUs: startUs,
                durationUs: durationUs,
                firstPtsValue: firstPtsValue,
                timescale: timescale,
                firstHostUs: firstHostUs,
                startedUtcUs: startedUtcUs,
                state: state,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SegmentsTable, SegmentRow>(table),
                  $$SegmentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                tripId = false,
                clockAnchorsRefs = false,
                fixesRefs = false,
                framesRefs = false,
                tracksRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (clockAnchorsRefs) db.clockAnchors,
                    if (fixesRefs) db.fixes,
                    if (framesRefs) db.frames,
                    if (tracksRefs) db.tracks,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (tripId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.tripId,
                            referencedTable: $$SegmentsTableReferences
                                ._tripIdTable(db),
                            referencedColumn: $$SegmentsTableReferences
                                ._tripIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (clockAnchorsRefs)
                        await $_getPrefetchedDataByColumns<
                          SegmentRow,
                          $SegmentsTable,
                          ClockAnchorRow,
                          $ClockAnchorsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SegmentsTableReferences
                              ._clockAnchorsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SegmentsTableReferences(
                                db,
                                table,
                                p0,
                              ).clockAnchorsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'segment_id',
                          typedResults: items,
                        ),
                      if (fixesRefs)
                        await $_getPrefetchedDataByColumns<
                          SegmentRow,
                          $SegmentsTable,
                          FixRow,
                          $FixesTable
                        >(
                          currentTable: table,
                          referencedTable: $$SegmentsTableReferences
                              ._fixesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SegmentsTableReferences(
                                db,
                                table,
                                p0,
                              ).fixesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'segment_id',
                          typedResults: items,
                        ),
                      if (framesRefs)
                        await $_getPrefetchedDataByColumns<
                          SegmentRow,
                          $SegmentsTable,
                          FrameRow,
                          $FramesTable
                        >(
                          currentTable: table,
                          referencedTable: $$SegmentsTableReferences
                              ._framesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SegmentsTableReferences(
                                db,
                                table,
                                p0,
                              ).framesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'segment_id',
                          typedResults: items,
                        ),
                      if (tracksRefs)
                        await $_getPrefetchedDataByColumns<
                          SegmentRow,
                          $SegmentsTable,
                          TrackRow,
                          $TracksTable
                        >(
                          currentTable: table,
                          referencedTable: $$SegmentsTableReferences
                              ._tracksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SegmentsTableReferences(
                                db,
                                table,
                                p0,
                              ).tracksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'segment_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SegmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SegmentsTable,
      SegmentRow,
      $$SegmentsTableFilterComposer,
      $$SegmentsTableOrderingComposer,
      $$SegmentsTableAnnotationComposer,
      $$SegmentsTableCreateCompanionBuilder,
      $$SegmentsTableUpdateCompanionBuilder,
      (SegmentRow, $$SegmentsTableReferences),
      SegmentRow,
      PrefetchHooks Function({
        bool tripId,
        bool clockAnchorsRefs,
        bool fixesRefs,
        bool framesRefs,
        bool tracksRefs,
      })
    >;
typedef $$ClockAnchorsTableCreateCompanionBuilder =
    ClockAnchorsCompanion Function({
      Value<int> id,
      required String segmentId,
      required int hostUs,
      required int utcUs,
      Value<int> calibrationId,
      Value<int> uncertaintyUs,
    });
typedef $$ClockAnchorsTableUpdateCompanionBuilder =
    ClockAnchorsCompanion Function({
      Value<int> id,
      Value<String> segmentId,
      Value<int> hostUs,
      Value<int> utcUs,
      Value<int> calibrationId,
      Value<int> uncertaintyUs,
    });

final class $$ClockAnchorsTableReferences
    extends BaseReferences<_$AppDatabase, $ClockAnchorsTable, ClockAnchorRow> {
  $$ClockAnchorsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SegmentsTable _segmentIdTable(_$AppDatabase db) =>
      db.segments.createAlias('clock_anchor__segment_id__segment__id');

  $$SegmentsTableProcessedTableManager get segmentId {
    final $_column = $_itemColumn<String>('segment_id')!;

    final manager = $$SegmentsTableTableManager(
      $_db,
      $_db.segments,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_segmentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ClockAnchorsTableFilterComposer
    extends Composer<_$AppDatabase, $ClockAnchorsTable> {
  $$ClockAnchorsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hostUs => $composableBuilder(
    column: $table.hostUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get utcUs => $composableBuilder(
    column: $table.utcUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get calibrationId => $composableBuilder(
    column: $table.calibrationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get uncertaintyUs => $composableBuilder(
    column: $table.uncertaintyUs,
    builder: (column) => ColumnFilters(column),
  );

  $$SegmentsTableFilterComposer get segmentId {
    final $$SegmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.segmentId,
      referencedTable: $db.segments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SegmentsTableFilterComposer(
            $db: $db,
            $table: $db.segments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ClockAnchorsTableOrderingComposer
    extends Composer<_$AppDatabase, $ClockAnchorsTable> {
  $$ClockAnchorsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hostUs => $composableBuilder(
    column: $table.hostUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get utcUs => $composableBuilder(
    column: $table.utcUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get calibrationId => $composableBuilder(
    column: $table.calibrationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get uncertaintyUs => $composableBuilder(
    column: $table.uncertaintyUs,
    builder: (column) => ColumnOrderings(column),
  );

  $$SegmentsTableOrderingComposer get segmentId {
    final $$SegmentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.segmentId,
      referencedTable: $db.segments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SegmentsTableOrderingComposer(
            $db: $db,
            $table: $db.segments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ClockAnchorsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ClockAnchorsTable> {
  $$ClockAnchorsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get hostUs =>
      $composableBuilder(column: $table.hostUs, builder: (column) => column);

  GeneratedColumn<int> get utcUs =>
      $composableBuilder(column: $table.utcUs, builder: (column) => column);

  GeneratedColumn<int> get calibrationId => $composableBuilder(
    column: $table.calibrationId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get uncertaintyUs => $composableBuilder(
    column: $table.uncertaintyUs,
    builder: (column) => column,
  );

  $$SegmentsTableAnnotationComposer get segmentId {
    final $$SegmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.segmentId,
      referencedTable: $db.segments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SegmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.segments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ClockAnchorsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ClockAnchorsTable,
          ClockAnchorRow,
          $$ClockAnchorsTableFilterComposer,
          $$ClockAnchorsTableOrderingComposer,
          $$ClockAnchorsTableAnnotationComposer,
          $$ClockAnchorsTableCreateCompanionBuilder,
          $$ClockAnchorsTableUpdateCompanionBuilder,
          (ClockAnchorRow, $$ClockAnchorsTableReferences),
          ClockAnchorRow,
          PrefetchHooks Function({bool segmentId})
        > {
  $$ClockAnchorsTableTableManager(_$AppDatabase db, $ClockAnchorsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClockAnchorsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ClockAnchorsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClockAnchorsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> segmentId = const Value.absent(),
                Value<int> hostUs = const Value.absent(),
                Value<int> utcUs = const Value.absent(),
                Value<int> calibrationId = const Value.absent(),
                Value<int> uncertaintyUs = const Value.absent(),
              }) => ClockAnchorsCompanion(
                id: id,
                segmentId: segmentId,
                hostUs: hostUs,
                utcUs: utcUs,
                calibrationId: calibrationId,
                uncertaintyUs: uncertaintyUs,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String segmentId,
                required int hostUs,
                required int utcUs,
                Value<int> calibrationId = const Value.absent(),
                Value<int> uncertaintyUs = const Value.absent(),
              }) => ClockAnchorsCompanion.insert(
                id: id,
                segmentId: segmentId,
                hostUs: hostUs,
                utcUs: utcUs,
                calibrationId: calibrationId,
                uncertaintyUs: uncertaintyUs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ClockAnchorsTable, ClockAnchorRow>(table),
                  $$ClockAnchorsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({segmentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (segmentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.segmentId,
                        referencedTable: $$ClockAnchorsTableReferences
                            ._segmentIdTable(db),
                        referencedColumn: $$ClockAnchorsTableReferences
                            ._segmentIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ClockAnchorsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ClockAnchorsTable,
      ClockAnchorRow,
      $$ClockAnchorsTableFilterComposer,
      $$ClockAnchorsTableOrderingComposer,
      $$ClockAnchorsTableAnnotationComposer,
      $$ClockAnchorsTableCreateCompanionBuilder,
      $$ClockAnchorsTableUpdateCompanionBuilder,
      (ClockAnchorRow, $$ClockAnchorsTableReferences),
      ClockAnchorRow,
      PrefetchHooks Function({bool segmentId})
    >;
typedef $$MediaTableCreateCompanionBuilder = MediaCompanion Function({
  required String id,
  required String tripId,
  required String kind,
  required String relativePath,
  Value<int?> captureUtcUs,
  Value<int?> width,
  Value<int?> height,
  Value<int> rotation,
  Value<bool> mirrored,
  Value<String?> checksum,
  Value<String> status,
  Value<int> rowid,
});
typedef $$MediaTableUpdateCompanionBuilder = MediaCompanion Function({
  Value<String> id,
  Value<String> tripId,
  Value<String> kind,
  Value<String> relativePath,
  Value<int?> captureUtcUs,
  Value<int?> width,
  Value<int?> height,
  Value<int> rotation,
  Value<bool> mirrored,
  Value<String?> checksum,
  Value<String> status,
  Value<int> rowid,
});

final class $$MediaTableReferences
    extends BaseReferences<_$AppDatabase, $MediaTable, MediaRow> {
  $$MediaTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TripsTable _tripIdTable(_$AppDatabase db) =>
      db.trips.createAlias('media__trip_id__trip__id');

  $$TripsTableProcessedTableManager get tripId {
    final $_column = $_itemColumn<String>('trip_id')!;

    final manager = $$TripsTableTableManager(
      $_db,
      $_db.trips,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tripIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MediaTableFilterComposer extends Composer<_$AppDatabase, $MediaTable> {
  $$MediaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get captureUtcUs => $composableBuilder(
    column: $table.captureUtcUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rotation => $composableBuilder(
    column: $table.rotation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get mirrored => $composableBuilder(
    column: $table.mirrored,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get checksum => $composableBuilder(
    column: $table.checksum,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  $$TripsTableFilterComposer get tripId {
    final $$TripsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tripId,
      referencedTable: $db.trips,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TripsTableFilterComposer(
            $db: $db,
            $table: $db.trips,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MediaTableOrderingComposer
    extends Composer<_$AppDatabase, $MediaTable> {
  $$MediaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get captureUtcUs => $composableBuilder(
    column: $table.captureUtcUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rotation => $composableBuilder(
    column: $table.rotation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get mirrored => $composableBuilder(
    column: $table.mirrored,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get checksum => $composableBuilder(
    column: $table.checksum,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  $$TripsTableOrderingComposer get tripId {
    final $$TripsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tripId,
      referencedTable: $db.trips,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TripsTableOrderingComposer(
            $db: $db,
            $table: $db.trips,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MediaTableAnnotationComposer
    extends Composer<_$AppDatabase, $MediaTable> {
  $$MediaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => column,
  );

  GeneratedColumn<int> get captureUtcUs => $composableBuilder(
    column: $table.captureUtcUs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<int> get rotation =>
      $composableBuilder(column: $table.rotation, builder: (column) => column);

  GeneratedColumn<bool> get mirrored =>
      $composableBuilder(column: $table.mirrored, builder: (column) => column);

  GeneratedColumn<String> get checksum =>
      $composableBuilder(column: $table.checksum, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  $$TripsTableAnnotationComposer get tripId {
    final $$TripsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tripId,
      referencedTable: $db.trips,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TripsTableAnnotationComposer(
            $db: $db,
            $table: $db.trips,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MediaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MediaTable,
          MediaRow,
          $$MediaTableFilterComposer,
          $$MediaTableOrderingComposer,
          $$MediaTableAnnotationComposer,
          $$MediaTableCreateCompanionBuilder,
          $$MediaTableUpdateCompanionBuilder,
          (MediaRow, $$MediaTableReferences),
          MediaRow,
          PrefetchHooks Function({bool tripId})
        > {
  $$MediaTableTableManager(_$AppDatabase db, $MediaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MediaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MediaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MediaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> tripId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> relativePath = const Value.absent(),
                Value<int?> captureUtcUs = const Value.absent(),
                Value<int?> width = const Value.absent(),
                Value<int?> height = const Value.absent(),
                Value<int> rotation = const Value.absent(),
                Value<bool> mirrored = const Value.absent(),
                Value<String?> checksum = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MediaCompanion(
                id: id,
                tripId: tripId,
                kind: kind,
                relativePath: relativePath,
                captureUtcUs: captureUtcUs,
                width: width,
                height: height,
                rotation: rotation,
                mirrored: mirrored,
                checksum: checksum,
                status: status,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String tripId,
                required String kind,
                required String relativePath,
                Value<int?> captureUtcUs = const Value.absent(),
                Value<int?> width = const Value.absent(),
                Value<int?> height = const Value.absent(),
                Value<int> rotation = const Value.absent(),
                Value<bool> mirrored = const Value.absent(),
                Value<String?> checksum = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MediaCompanion.insert(
                id: id,
                tripId: tripId,
                kind: kind,
                relativePath: relativePath,
                captureUtcUs: captureUtcUs,
                width: width,
                height: height,
                rotation: rotation,
                mirrored: mirrored,
                checksum: checksum,
                status: status,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MediaTable, MediaRow>(table),
                  $$MediaTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({tripId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (tripId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.tripId,
                        referencedTable: $$MediaTableReferences._tripIdTable(
                          db,
                        ),
                        referencedColumn: $$MediaTableReferences
                            ._tripIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MediaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MediaTable,
      MediaRow,
      $$MediaTableFilterComposer,
      $$MediaTableOrderingComposer,
      $$MediaTableAnnotationComposer,
      $$MediaTableCreateCompanionBuilder,
      $$MediaTableUpdateCompanionBuilder,
      (MediaRow, $$MediaTableReferences),
      MediaRow,
      PrefetchHooks Function({bool tripId})
    >;
typedef $$FixesTableCreateCompanionBuilder = FixesCompanion Function({
  required String id,
  required String segmentId,
  required int localUs,
  Value<int?> measuredUtcUs,
  required double lat,
  required double lon,
  required double haccM,
  Value<double?> altitudeM,
  Value<double?> speedMps,
  Value<double?> courseDeg,
  Value<bool> valid,
  Value<int> rowid,
});
typedef $$FixesTableUpdateCompanionBuilder = FixesCompanion Function({
  Value<String> id,
  Value<String> segmentId,
  Value<int> localUs,
  Value<int?> measuredUtcUs,
  Value<double> lat,
  Value<double> lon,
  Value<double> haccM,
  Value<double?> altitudeM,
  Value<double?> speedMps,
  Value<double?> courseDeg,
  Value<bool> valid,
  Value<int> rowid,
});

final class $$FixesTableReferences
    extends BaseReferences<_$AppDatabase, $FixesTable, FixRow> {
  $$FixesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SegmentsTable _segmentIdTable(_$AppDatabase db) =>
      db.segments.createAlias('fix__segment_id__segment__id');

  $$SegmentsTableProcessedTableManager get segmentId {
    final $_column = $_itemColumn<String>('segment_id')!;

    final manager = $$SegmentsTableTableManager(
      $_db,
      $_db.segments,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_segmentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FixesTableFilterComposer extends Composer<_$AppDatabase, $FixesTable> {
  $$FixesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get localUs => $composableBuilder(
    column: $table.localUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get measuredUtcUs => $composableBuilder(
    column: $table.measuredUtcUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lon => $composableBuilder(
    column: $table.lon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get haccM => $composableBuilder(
    column: $table.haccM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get altitudeM => $composableBuilder(
    column: $table.altitudeM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get speedMps => $composableBuilder(
    column: $table.speedMps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get courseDeg => $composableBuilder(
    column: $table.courseDeg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get valid => $composableBuilder(
    column: $table.valid,
    builder: (column) => ColumnFilters(column),
  );

  $$SegmentsTableFilterComposer get segmentId {
    final $$SegmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.segmentId,
      referencedTable: $db.segments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SegmentsTableFilterComposer(
            $db: $db,
            $table: $db.segments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FixesTableOrderingComposer
    extends Composer<_$AppDatabase, $FixesTable> {
  $$FixesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get localUs => $composableBuilder(
    column: $table.localUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get measuredUtcUs => $composableBuilder(
    column: $table.measuredUtcUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lon => $composableBuilder(
    column: $table.lon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get haccM => $composableBuilder(
    column: $table.haccM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get altitudeM => $composableBuilder(
    column: $table.altitudeM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get speedMps => $composableBuilder(
    column: $table.speedMps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get courseDeg => $composableBuilder(
    column: $table.courseDeg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get valid => $composableBuilder(
    column: $table.valid,
    builder: (column) => ColumnOrderings(column),
  );

  $$SegmentsTableOrderingComposer get segmentId {
    final $$SegmentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.segmentId,
      referencedTable: $db.segments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SegmentsTableOrderingComposer(
            $db: $db,
            $table: $db.segments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FixesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FixesTable> {
  $$FixesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get localUs =>
      $composableBuilder(column: $table.localUs, builder: (column) => column);

  GeneratedColumn<int> get measuredUtcUs => $composableBuilder(
    column: $table.measuredUtcUs,
    builder: (column) => column,
  );

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lon =>
      $composableBuilder(column: $table.lon, builder: (column) => column);

  GeneratedColumn<double> get haccM =>
      $composableBuilder(column: $table.haccM, builder: (column) => column);

  GeneratedColumn<double> get altitudeM =>
      $composableBuilder(column: $table.altitudeM, builder: (column) => column);

  GeneratedColumn<double> get speedMps =>
      $composableBuilder(column: $table.speedMps, builder: (column) => column);

  GeneratedColumn<double> get courseDeg =>
      $composableBuilder(column: $table.courseDeg, builder: (column) => column);

  GeneratedColumn<bool> get valid =>
      $composableBuilder(column: $table.valid, builder: (column) => column);

  $$SegmentsTableAnnotationComposer get segmentId {
    final $$SegmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.segmentId,
      referencedTable: $db.segments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SegmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.segments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FixesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FixesTable,
          FixRow,
          $$FixesTableFilterComposer,
          $$FixesTableOrderingComposer,
          $$FixesTableAnnotationComposer,
          $$FixesTableCreateCompanionBuilder,
          $$FixesTableUpdateCompanionBuilder,
          (FixRow, $$FixesTableReferences),
          FixRow,
          PrefetchHooks Function({bool segmentId})
        > {
  $$FixesTableTableManager(_$AppDatabase db, $FixesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FixesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FixesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FixesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> segmentId = const Value.absent(),
                Value<int> localUs = const Value.absent(),
                Value<int?> measuredUtcUs = const Value.absent(),
                Value<double> lat = const Value.absent(),
                Value<double> lon = const Value.absent(),
                Value<double> haccM = const Value.absent(),
                Value<double?> altitudeM = const Value.absent(),
                Value<double?> speedMps = const Value.absent(),
                Value<double?> courseDeg = const Value.absent(),
                Value<bool> valid = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FixesCompanion(
                id: id,
                segmentId: segmentId,
                localUs: localUs,
                measuredUtcUs: measuredUtcUs,
                lat: lat,
                lon: lon,
                haccM: haccM,
                altitudeM: altitudeM,
                speedMps: speedMps,
                courseDeg: courseDeg,
                valid: valid,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String segmentId,
                required int localUs,
                Value<int?> measuredUtcUs = const Value.absent(),
                required double lat,
                required double lon,
                required double haccM,
                Value<double?> altitudeM = const Value.absent(),
                Value<double?> speedMps = const Value.absent(),
                Value<double?> courseDeg = const Value.absent(),
                Value<bool> valid = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FixesCompanion.insert(
                id: id,
                segmentId: segmentId,
                localUs: localUs,
                measuredUtcUs: measuredUtcUs,
                lat: lat,
                lon: lon,
                haccM: haccM,
                altitudeM: altitudeM,
                speedMps: speedMps,
                courseDeg: courseDeg,
                valid: valid,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FixesTable, FixRow>(table),
                  $$FixesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({segmentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (segmentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.segmentId,
                        referencedTable: $$FixesTableReferences._segmentIdTable(
                          db,
                        ),
                        referencedColumn: $$FixesTableReferences
                            ._segmentIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$FixesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FixesTable,
      FixRow,
      $$FixesTableFilterComposer,
      $$FixesTableOrderingComposer,
      $$FixesTableAnnotationComposer,
      $$FixesTableCreateCompanionBuilder,
      $$FixesTableUpdateCompanionBuilder,
      (FixRow, $$FixesTableReferences),
      FixRow,
      PrefetchHooks Function({bool segmentId})
    >;
typedef $$ModelsTableCreateCompanionBuilder = ModelsCompanion Function({
  required String id,
  required String family,
  required String version,
  required String sha256,
  required String labelsJson,
  required String preprocessingJson,
  required String licenceRef,
  Value<int> rowid,
});
typedef $$ModelsTableUpdateCompanionBuilder = ModelsCompanion Function({
  Value<String> id,
  Value<String> family,
  Value<String> version,
  Value<String> sha256,
  Value<String> labelsJson,
  Value<String> preprocessingJson,
  Value<String> licenceRef,
  Value<int> rowid,
});

final class $$ModelsTableReferences
    extends BaseReferences<_$AppDatabase, $ModelsTable, ModelRow> {
  $$ModelsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$AnalysisRunsTable, List<AnalysisRunRow>>
  _analysisRunsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.analysisRuns,
    aliasName: 'model__id__analysis_run__model_id',
  );

  $$AnalysisRunsTableProcessedTableManager get analysisRunsRefs {
    final manager = $$AnalysisRunsTableTableManager(
      $_db,
      $_db.analysisRuns,
    ).filter((f) => f.modelId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_analysisRunsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ModelsTableFilterComposer
    extends Composer<_$AppDatabase, $ModelsTable> {
  $$ModelsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get family => $composableBuilder(
    column: $table.family,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get labelsJson => $composableBuilder(
    column: $table.labelsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get preprocessingJson => $composableBuilder(
    column: $table.preprocessingJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get licenceRef => $composableBuilder(
    column: $table.licenceRef,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> analysisRunsRefs(
    Expression<bool> Function($$AnalysisRunsTableFilterComposer f) f,
  ) {
    final $$AnalysisRunsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.analysisRuns,
      getReferencedColumn: (t) => t.modelId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisRunsTableFilterComposer(
            $db: $db,
            $table: $db.analysisRuns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ModelsTableOrderingComposer
    extends Composer<_$AppDatabase, $ModelsTable> {
  $$ModelsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get family => $composableBuilder(
    column: $table.family,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get labelsJson => $composableBuilder(
    column: $table.labelsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get preprocessingJson => $composableBuilder(
    column: $table.preprocessingJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get licenceRef => $composableBuilder(
    column: $table.licenceRef,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ModelsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ModelsTable> {
  $$ModelsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get family =>
      $composableBuilder(column: $table.family, builder: (column) => column);

  GeneratedColumn<String> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<String> get labelsJson => $composableBuilder(
    column: $table.labelsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get preprocessingJson => $composableBuilder(
    column: $table.preprocessingJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get licenceRef => $composableBuilder(
    column: $table.licenceRef,
    builder: (column) => column,
  );

  Expression<T> analysisRunsRefs<T extends Object>(
    Expression<T> Function($$AnalysisRunsTableAnnotationComposer a) f,
  ) {
    final $$AnalysisRunsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.analysisRuns,
      getReferencedColumn: (t) => t.modelId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisRunsTableAnnotationComposer(
            $db: $db,
            $table: $db.analysisRuns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ModelsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ModelsTable,
          ModelRow,
          $$ModelsTableFilterComposer,
          $$ModelsTableOrderingComposer,
          $$ModelsTableAnnotationComposer,
          $$ModelsTableCreateCompanionBuilder,
          $$ModelsTableUpdateCompanionBuilder,
          (ModelRow, $$ModelsTableReferences),
          ModelRow,
          PrefetchHooks Function({bool analysisRunsRefs})
        > {
  $$ModelsTableTableManager(_$AppDatabase db, $ModelsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ModelsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ModelsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ModelsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> family = const Value.absent(),
                Value<String> version = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<String> labelsJson = const Value.absent(),
                Value<String> preprocessingJson = const Value.absent(),
                Value<String> licenceRef = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ModelsCompanion(
                id: id,
                family: family,
                version: version,
                sha256: sha256,
                labelsJson: labelsJson,
                preprocessingJson: preprocessingJson,
                licenceRef: licenceRef,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String family,
                required String version,
                required String sha256,
                required String labelsJson,
                required String preprocessingJson,
                required String licenceRef,
                Value<int> rowid = const Value.absent(),
              }) => ModelsCompanion.insert(
                id: id,
                family: family,
                version: version,
                sha256: sha256,
                labelsJson: labelsJson,
                preprocessingJson: preprocessingJson,
                licenceRef: licenceRef,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ModelsTable, ModelRow>(table),
                  $$ModelsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({analysisRunsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (analysisRunsRefs) db.analysisRuns],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (analysisRunsRefs)
                    await $_getPrefetchedDataByColumns<
                      ModelRow,
                      $ModelsTable,
                      AnalysisRunRow,
                      $AnalysisRunsTable
                    >(
                      currentTable: table,
                      referencedTable: $$ModelsTableReferences
                          ._analysisRunsRefsTable(db),
                      managerFromTypedResult: (p0) => $$ModelsTableReferences(
                        db,
                        table,
                        p0,
                      ).analysisRunsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'model_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ModelsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ModelsTable,
      ModelRow,
      $$ModelsTableFilterComposer,
      $$ModelsTableOrderingComposer,
      $$ModelsTableAnnotationComposer,
      $$ModelsTableCreateCompanionBuilder,
      $$ModelsTableUpdateCompanionBuilder,
      (ModelRow, $$ModelsTableReferences),
      ModelRow,
      PrefetchHooks Function({bool analysisRunsRefs})
    >;
typedef $$AnalysisRunsTableCreateCompanionBuilder =
    AnalysisRunsCompanion Function({
      required String id,
      required String tripId,
      required String modelId,
      Value<String> settingsJson,
      required String state,
      Value<int> checkpointUs,
      required int createdUtcUs,
      Value<int> rowid,
    });
typedef $$AnalysisRunsTableUpdateCompanionBuilder =
    AnalysisRunsCompanion Function({
      Value<String> id,
      Value<String> tripId,
      Value<String> modelId,
      Value<String> settingsJson,
      Value<String> state,
      Value<int> checkpointUs,
      Value<int> createdUtcUs,
      Value<int> rowid,
    });

final class $$AnalysisRunsTableReferences
    extends BaseReferences<_$AppDatabase, $AnalysisRunsTable, AnalysisRunRow> {
  $$AnalysisRunsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TripsTable _tripIdTable(_$AppDatabase db) =>
      db.trips.createAlias('analysis_run__trip_id__trip__id');

  $$TripsTableProcessedTableManager get tripId {
    final $_column = $_itemColumn<String>('trip_id')!;

    final manager = $$TripsTableTableManager(
      $_db,
      $_db.trips,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tripIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ModelsTable _modelIdTable(_$AppDatabase db) =>
      db.models.createAlias('analysis_run__model_id__model__id');

  $$ModelsTableProcessedTableManager get modelId {
    final $_column = $_itemColumn<String>('model_id')!;

    final manager = $$ModelsTableTableManager(
      $_db,
      $_db.models,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_modelIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$FramesTable, List<FrameRow>> _framesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.frames,
    aliasName: 'analysis_run__id__frame__run_id',
  );

  $$FramesTableProcessedTableManager get framesRefs {
    final manager = $$FramesTableTableManager(
      $_db,
      $_db.frames,
    ).filter((f) => f.runId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_framesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TracksTable, List<TrackRow>> _tracksRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.tracks,
    aliasName: 'analysis_run__id__track__run_id',
  );

  $$TracksTableProcessedTableManager get tracksRefs {
    final manager = $$TracksTableTableManager(
      $_db,
      $_db.tracks,
    ).filter((f) => f.runId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_tracksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ObservationsTable, List<ObservationRow>>
  _observationsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.observations,
    aliasName: 'analysis_run__id__observation__run_id',
  );

  $$ObservationsTableProcessedTableManager get observationsRefs {
    final manager = $$ObservationsTableTableManager(
      $_db,
      $_db.observations,
    ).filter((f) => f.runId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_observationsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AnalysisRunsTableFilterComposer
    extends Composer<_$AppDatabase, $AnalysisRunsTable> {
  $$AnalysisRunsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get settingsJson => $composableBuilder(
    column: $table.settingsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get checkpointUs => $composableBuilder(
    column: $table.checkpointUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdUtcUs => $composableBuilder(
    column: $table.createdUtcUs,
    builder: (column) => ColumnFilters(column),
  );

  $$TripsTableFilterComposer get tripId {
    final $$TripsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tripId,
      referencedTable: $db.trips,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TripsTableFilterComposer(
            $db: $db,
            $table: $db.trips,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ModelsTableFilterComposer get modelId {
    final $$ModelsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.modelId,
      referencedTable: $db.models,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ModelsTableFilterComposer(
            $db: $db,
            $table: $db.models,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> framesRefs(
    Expression<bool> Function($$FramesTableFilterComposer f) f,
  ) {
    final $$FramesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.frames,
      getReferencedColumn: (t) => t.runId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FramesTableFilterComposer(
            $db: $db,
            $table: $db.frames,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> tracksRefs(
    Expression<bool> Function($$TracksTableFilterComposer f) f,
  ) {
    final $$TracksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.runId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableFilterComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> observationsRefs(
    Expression<bool> Function($$ObservationsTableFilterComposer f) f,
  ) {
    final $$ObservationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.observations,
      getReferencedColumn: (t) => t.runId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ObservationsTableFilterComposer(
            $db: $db,
            $table: $db.observations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AnalysisRunsTableOrderingComposer
    extends Composer<_$AppDatabase, $AnalysisRunsTable> {
  $$AnalysisRunsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get settingsJson => $composableBuilder(
    column: $table.settingsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get checkpointUs => $composableBuilder(
    column: $table.checkpointUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdUtcUs => $composableBuilder(
    column: $table.createdUtcUs,
    builder: (column) => ColumnOrderings(column),
  );

  $$TripsTableOrderingComposer get tripId {
    final $$TripsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tripId,
      referencedTable: $db.trips,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TripsTableOrderingComposer(
            $db: $db,
            $table: $db.trips,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ModelsTableOrderingComposer get modelId {
    final $$ModelsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.modelId,
      referencedTable: $db.models,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ModelsTableOrderingComposer(
            $db: $db,
            $table: $db.models,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnalysisRunsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AnalysisRunsTable> {
  $$AnalysisRunsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get settingsJson => $composableBuilder(
    column: $table.settingsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<int> get checkpointUs => $composableBuilder(
    column: $table.checkpointUs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdUtcUs => $composableBuilder(
    column: $table.createdUtcUs,
    builder: (column) => column,
  );

  $$TripsTableAnnotationComposer get tripId {
    final $$TripsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tripId,
      referencedTable: $db.trips,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TripsTableAnnotationComposer(
            $db: $db,
            $table: $db.trips,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ModelsTableAnnotationComposer get modelId {
    final $$ModelsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.modelId,
      referencedTable: $db.models,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ModelsTableAnnotationComposer(
            $db: $db,
            $table: $db.models,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> framesRefs<T extends Object>(
    Expression<T> Function($$FramesTableAnnotationComposer a) f,
  ) {
    final $$FramesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.frames,
      getReferencedColumn: (t) => t.runId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FramesTableAnnotationComposer(
            $db: $db,
            $table: $db.frames,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> tracksRefs<T extends Object>(
    Expression<T> Function($$TracksTableAnnotationComposer a) f,
  ) {
    final $$TracksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.runId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableAnnotationComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> observationsRefs<T extends Object>(
    Expression<T> Function($$ObservationsTableAnnotationComposer a) f,
  ) {
    final $$ObservationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.observations,
      getReferencedColumn: (t) => t.runId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ObservationsTableAnnotationComposer(
            $db: $db,
            $table: $db.observations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AnalysisRunsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AnalysisRunsTable,
          AnalysisRunRow,
          $$AnalysisRunsTableFilterComposer,
          $$AnalysisRunsTableOrderingComposer,
          $$AnalysisRunsTableAnnotationComposer,
          $$AnalysisRunsTableCreateCompanionBuilder,
          $$AnalysisRunsTableUpdateCompanionBuilder,
          (AnalysisRunRow, $$AnalysisRunsTableReferences),
          AnalysisRunRow,
          PrefetchHooks Function({
            bool tripId,
            bool modelId,
            bool framesRefs,
            bool tracksRefs,
            bool observationsRefs,
          })
        > {
  $$AnalysisRunsTableTableManager(_$AppDatabase db, $AnalysisRunsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnalysisRunsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AnalysisRunsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AnalysisRunsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> tripId = const Value.absent(),
                Value<String> modelId = const Value.absent(),
                Value<String> settingsJson = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<int> checkpointUs = const Value.absent(),
                Value<int> createdUtcUs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AnalysisRunsCompanion(
                id: id,
                tripId: tripId,
                modelId: modelId,
                settingsJson: settingsJson,
                state: state,
                checkpointUs: checkpointUs,
                createdUtcUs: createdUtcUs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String tripId,
                required String modelId,
                Value<String> settingsJson = const Value.absent(),
                required String state,
                Value<int> checkpointUs = const Value.absent(),
                required int createdUtcUs,
                Value<int> rowid = const Value.absent(),
              }) => AnalysisRunsCompanion.insert(
                id: id,
                tripId: tripId,
                modelId: modelId,
                settingsJson: settingsJson,
                state: state,
                checkpointUs: checkpointUs,
                createdUtcUs: createdUtcUs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AnalysisRunsTable, AnalysisRunRow>(table),
                  $$AnalysisRunsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                tripId = false,
                modelId = false,
                framesRefs = false,
                tracksRefs = false,
                observationsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (framesRefs) db.frames,
                    if (tracksRefs) db.tracks,
                    if (observationsRefs) db.observations,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (tripId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.tripId,
                            referencedTable: $$AnalysisRunsTableReferences
                                ._tripIdTable(db),
                            referencedColumn: $$AnalysisRunsTableReferences
                                ._tripIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (modelId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.modelId,
                            referencedTable: $$AnalysisRunsTableReferences
                                ._modelIdTable(db),
                            referencedColumn: $$AnalysisRunsTableReferences
                                ._modelIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (framesRefs)
                        await $_getPrefetchedDataByColumns<
                          AnalysisRunRow,
                          $AnalysisRunsTable,
                          FrameRow,
                          $FramesTable
                        >(
                          currentTable: table,
                          referencedTable: $$AnalysisRunsTableReferences
                              ._framesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AnalysisRunsTableReferences(
                                db,
                                table,
                                p0,
                              ).framesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'run_id',
                          typedResults: items,
                        ),
                      if (tracksRefs)
                        await $_getPrefetchedDataByColumns<
                          AnalysisRunRow,
                          $AnalysisRunsTable,
                          TrackRow,
                          $TracksTable
                        >(
                          currentTable: table,
                          referencedTable: $$AnalysisRunsTableReferences
                              ._tracksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AnalysisRunsTableReferences(
                                db,
                                table,
                                p0,
                              ).tracksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'run_id',
                          typedResults: items,
                        ),
                      if (observationsRefs)
                        await $_getPrefetchedDataByColumns<
                          AnalysisRunRow,
                          $AnalysisRunsTable,
                          ObservationRow,
                          $ObservationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$AnalysisRunsTableReferences
                              ._observationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AnalysisRunsTableReferences(
                                db,
                                table,
                                p0,
                              ).observationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'run_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$AnalysisRunsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AnalysisRunsTable,
      AnalysisRunRow,
      $$AnalysisRunsTableFilterComposer,
      $$AnalysisRunsTableOrderingComposer,
      $$AnalysisRunsTableAnnotationComposer,
      $$AnalysisRunsTableCreateCompanionBuilder,
      $$AnalysisRunsTableUpdateCompanionBuilder,
      (AnalysisRunRow, $$AnalysisRunsTableReferences),
      AnalysisRunRow,
      PrefetchHooks Function({
        bool tripId,
        bool modelId,
        bool framesRefs,
        bool tracksRefs,
        bool observationsRefs,
      })
    >;
typedef $$FramesTableCreateCompanionBuilder = FramesCompanion Function({
  required String id,
  required String runId,
  required String segmentId,
  required int localUs,
  required int durationUs,
  Value<String> status,
  Value<int?> sourcePts,
  Value<int> rowid,
});
typedef $$FramesTableUpdateCompanionBuilder = FramesCompanion Function({
  Value<String> id,
  Value<String> runId,
  Value<String> segmentId,
  Value<int> localUs,
  Value<int> durationUs,
  Value<String> status,
  Value<int?> sourcePts,
  Value<int> rowid,
});

final class $$FramesTableReferences
    extends BaseReferences<_$AppDatabase, $FramesTable, FrameRow> {
  $$FramesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AnalysisRunsTable _runIdTable(_$AppDatabase db) =>
      db.analysisRuns.createAlias('frame__run_id__analysis_run__id');

  $$AnalysisRunsTableProcessedTableManager get runId {
    final $_column = $_itemColumn<String>('run_id')!;

    final manager = $$AnalysisRunsTableTableManager(
      $_db,
      $_db.analysisRuns,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_runIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SegmentsTable _segmentIdTable(_$AppDatabase db) =>
      db.segments.createAlias('frame__segment_id__segment__id');

  $$SegmentsTableProcessedTableManager get segmentId {
    final $_column = $_itemColumn<String>('segment_id')!;

    final manager = $$SegmentsTableTableManager(
      $_db,
      $_db.segments,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_segmentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$DetectionsTable, List<DetectionRow>>
  _detectionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.detections,
    aliasName: 'frame__id__detection__frame_id',
  );

  $$DetectionsTableProcessedTableManager get detectionsRefs {
    final manager = $$DetectionsTableTableManager(
      $_db,
      $_db.detections,
    ).filter((f) => f.frameId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_detectionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FramesTableFilterComposer
    extends Composer<_$AppDatabase, $FramesTable> {
  $$FramesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get localUs => $composableBuilder(
    column: $table.localUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationUs => $composableBuilder(
    column: $table.durationUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sourcePts => $composableBuilder(
    column: $table.sourcePts,
    builder: (column) => ColumnFilters(column),
  );

  $$AnalysisRunsTableFilterComposer get runId {
    final $$AnalysisRunsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.runId,
      referencedTable: $db.analysisRuns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisRunsTableFilterComposer(
            $db: $db,
            $table: $db.analysisRuns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SegmentsTableFilterComposer get segmentId {
    final $$SegmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.segmentId,
      referencedTable: $db.segments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SegmentsTableFilterComposer(
            $db: $db,
            $table: $db.segments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> detectionsRefs(
    Expression<bool> Function($$DetectionsTableFilterComposer f) f,
  ) {
    final $$DetectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.detections,
      getReferencedColumn: (t) => t.frameId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DetectionsTableFilterComposer(
            $db: $db,
            $table: $db.detections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FramesTableOrderingComposer
    extends Composer<_$AppDatabase, $FramesTable> {
  $$FramesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get localUs => $composableBuilder(
    column: $table.localUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationUs => $composableBuilder(
    column: $table.durationUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sourcePts => $composableBuilder(
    column: $table.sourcePts,
    builder: (column) => ColumnOrderings(column),
  );

  $$AnalysisRunsTableOrderingComposer get runId {
    final $$AnalysisRunsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.runId,
      referencedTable: $db.analysisRuns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisRunsTableOrderingComposer(
            $db: $db,
            $table: $db.analysisRuns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SegmentsTableOrderingComposer get segmentId {
    final $$SegmentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.segmentId,
      referencedTable: $db.segments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SegmentsTableOrderingComposer(
            $db: $db,
            $table: $db.segments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FramesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FramesTable> {
  $$FramesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get localUs =>
      $composableBuilder(column: $table.localUs, builder: (column) => column);

  GeneratedColumn<int> get durationUs => $composableBuilder(
    column: $table.durationUs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get sourcePts =>
      $composableBuilder(column: $table.sourcePts, builder: (column) => column);

  $$AnalysisRunsTableAnnotationComposer get runId {
    final $$AnalysisRunsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.runId,
      referencedTable: $db.analysisRuns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisRunsTableAnnotationComposer(
            $db: $db,
            $table: $db.analysisRuns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SegmentsTableAnnotationComposer get segmentId {
    final $$SegmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.segmentId,
      referencedTable: $db.segments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SegmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.segments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> detectionsRefs<T extends Object>(
    Expression<T> Function($$DetectionsTableAnnotationComposer a) f,
  ) {
    final $$DetectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.detections,
      getReferencedColumn: (t) => t.frameId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DetectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.detections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FramesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FramesTable,
          FrameRow,
          $$FramesTableFilterComposer,
          $$FramesTableOrderingComposer,
          $$FramesTableAnnotationComposer,
          $$FramesTableCreateCompanionBuilder,
          $$FramesTableUpdateCompanionBuilder,
          (FrameRow, $$FramesTableReferences),
          FrameRow,
          PrefetchHooks Function({
            bool runId,
            bool segmentId,
            bool detectionsRefs,
          })
        > {
  $$FramesTableTableManager(_$AppDatabase db, $FramesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FramesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FramesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FramesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> runId = const Value.absent(),
                Value<String> segmentId = const Value.absent(),
                Value<int> localUs = const Value.absent(),
                Value<int> durationUs = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int?> sourcePts = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FramesCompanion(
                id: id,
                runId: runId,
                segmentId: segmentId,
                localUs: localUs,
                durationUs: durationUs,
                status: status,
                sourcePts: sourcePts,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String runId,
                required String segmentId,
                required int localUs,
                required int durationUs,
                Value<String> status = const Value.absent(),
                Value<int?> sourcePts = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FramesCompanion.insert(
                id: id,
                runId: runId,
                segmentId: segmentId,
                localUs: localUs,
                durationUs: durationUs,
                status: status,
                sourcePts: sourcePts,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FramesTable, FrameRow>(table),
                  $$FramesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({runId = false, segmentId = false, detectionsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (detectionsRefs) db.detections],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (runId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.runId,
                            referencedTable: $$FramesTableReferences
                                ._runIdTable(db),
                            referencedColumn: $$FramesTableReferences
                                ._runIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (segmentId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.segmentId,
                            referencedTable: $$FramesTableReferences
                                ._segmentIdTable(db),
                            referencedColumn: $$FramesTableReferences
                                ._segmentIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (detectionsRefs)
                        await $_getPrefetchedDataByColumns<
                          FrameRow,
                          $FramesTable,
                          DetectionRow,
                          $DetectionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$FramesTableReferences
                              ._detectionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FramesTableReferences(
                                db,
                                table,
                                p0,
                              ).detectionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'frame_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$FramesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FramesTable,
      FrameRow,
      $$FramesTableFilterComposer,
      $$FramesTableOrderingComposer,
      $$FramesTableAnnotationComposer,
      $$FramesTableCreateCompanionBuilder,
      $$FramesTableUpdateCompanionBuilder,
      (FrameRow, $$FramesTableReferences),
      FrameRow,
      PrefetchHooks Function({bool runId, bool segmentId, bool detectionsRefs})
    >;
typedef $$TracksTableCreateCompanionBuilder = TracksCompanion Function({
  required String id,
  required String runId,
  required String segmentId,
  required int classId,
  required int firstUs,
  required int lastUs,
  required int hits,
  Value<String?> representativeDetectionId,
  Value<String?> thumbnailPath,
  Value<int> rowid,
});
typedef $$TracksTableUpdateCompanionBuilder = TracksCompanion Function({
  Value<String> id,
  Value<String> runId,
  Value<String> segmentId,
  Value<int> classId,
  Value<int> firstUs,
  Value<int> lastUs,
  Value<int> hits,
  Value<String?> representativeDetectionId,
  Value<String?> thumbnailPath,
  Value<int> rowid,
});

final class $$TracksTableReferences
    extends BaseReferences<_$AppDatabase, $TracksTable, TrackRow> {
  $$TracksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AnalysisRunsTable _runIdTable(_$AppDatabase db) =>
      db.analysisRuns.createAlias('track__run_id__analysis_run__id');

  $$AnalysisRunsTableProcessedTableManager get runId {
    final $_column = $_itemColumn<String>('run_id')!;

    final manager = $$AnalysisRunsTableTableManager(
      $_db,
      $_db.analysisRuns,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_runIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SegmentsTable _segmentIdTable(_$AppDatabase db) =>
      db.segments.createAlias('track__segment_id__segment__id');

  $$SegmentsTableProcessedTableManager get segmentId {
    final $_column = $_itemColumn<String>('segment_id')!;

    final manager = $$SegmentsTableTableManager(
      $_db,
      $_db.segments,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_segmentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TracksTableFilterComposer
    extends Composer<_$AppDatabase, $TracksTable> {
  $$TracksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get classId => $composableBuilder(
    column: $table.classId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get firstUs => $composableBuilder(
    column: $table.firstUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastUs => $composableBuilder(
    column: $table.lastUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hits => $composableBuilder(
    column: $table.hits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get representativeDetectionId => $composableBuilder(
    column: $table.representativeDetectionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => ColumnFilters(column),
  );

  $$AnalysisRunsTableFilterComposer get runId {
    final $$AnalysisRunsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.runId,
      referencedTable: $db.analysisRuns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisRunsTableFilterComposer(
            $db: $db,
            $table: $db.analysisRuns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SegmentsTableFilterComposer get segmentId {
    final $$SegmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.segmentId,
      referencedTable: $db.segments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SegmentsTableFilterComposer(
            $db: $db,
            $table: $db.segments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TracksTableOrderingComposer
    extends Composer<_$AppDatabase, $TracksTable> {
  $$TracksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get classId => $composableBuilder(
    column: $table.classId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get firstUs => $composableBuilder(
    column: $table.firstUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastUs => $composableBuilder(
    column: $table.lastUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hits => $composableBuilder(
    column: $table.hits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get representativeDetectionId => $composableBuilder(
    column: $table.representativeDetectionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => ColumnOrderings(column),
  );

  $$AnalysisRunsTableOrderingComposer get runId {
    final $$AnalysisRunsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.runId,
      referencedTable: $db.analysisRuns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisRunsTableOrderingComposer(
            $db: $db,
            $table: $db.analysisRuns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SegmentsTableOrderingComposer get segmentId {
    final $$SegmentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.segmentId,
      referencedTable: $db.segments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SegmentsTableOrderingComposer(
            $db: $db,
            $table: $db.segments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TracksTableAnnotationComposer
    extends Composer<_$AppDatabase, $TracksTable> {
  $$TracksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get classId =>
      $composableBuilder(column: $table.classId, builder: (column) => column);

  GeneratedColumn<int> get firstUs =>
      $composableBuilder(column: $table.firstUs, builder: (column) => column);

  GeneratedColumn<int> get lastUs =>
      $composableBuilder(column: $table.lastUs, builder: (column) => column);

  GeneratedColumn<int> get hits =>
      $composableBuilder(column: $table.hits, builder: (column) => column);

  GeneratedColumn<String> get representativeDetectionId => $composableBuilder(
    column: $table.representativeDetectionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => column,
  );

  $$AnalysisRunsTableAnnotationComposer get runId {
    final $$AnalysisRunsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.runId,
      referencedTable: $db.analysisRuns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisRunsTableAnnotationComposer(
            $db: $db,
            $table: $db.analysisRuns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SegmentsTableAnnotationComposer get segmentId {
    final $$SegmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.segmentId,
      referencedTable: $db.segments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SegmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.segments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TracksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TracksTable,
          TrackRow,
          $$TracksTableFilterComposer,
          $$TracksTableOrderingComposer,
          $$TracksTableAnnotationComposer,
          $$TracksTableCreateCompanionBuilder,
          $$TracksTableUpdateCompanionBuilder,
          (TrackRow, $$TracksTableReferences),
          TrackRow,
          PrefetchHooks Function({bool runId, bool segmentId})
        > {
  $$TracksTableTableManager(_$AppDatabase db, $TracksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TracksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TracksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TracksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> runId = const Value.absent(),
                Value<String> segmentId = const Value.absent(),
                Value<int> classId = const Value.absent(),
                Value<int> firstUs = const Value.absent(),
                Value<int> lastUs = const Value.absent(),
                Value<int> hits = const Value.absent(),
                Value<String?> representativeDetectionId = const Value.absent(),
                Value<String?> thumbnailPath = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TracksCompanion(
                id: id,
                runId: runId,
                segmentId: segmentId,
                classId: classId,
                firstUs: firstUs,
                lastUs: lastUs,
                hits: hits,
                representativeDetectionId: representativeDetectionId,
                thumbnailPath: thumbnailPath,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String runId,
                required String segmentId,
                required int classId,
                required int firstUs,
                required int lastUs,
                required int hits,
                Value<String?> representativeDetectionId = const Value.absent(),
                Value<String?> thumbnailPath = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TracksCompanion.insert(
                id: id,
                runId: runId,
                segmentId: segmentId,
                classId: classId,
                firstUs: firstUs,
                lastUs: lastUs,
                hits: hits,
                representativeDetectionId: representativeDetectionId,
                thumbnailPath: thumbnailPath,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TracksTable, TrackRow>(table),
                  $$TracksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({runId = false, segmentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (runId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.runId,
                        referencedTable: $$TracksTableReferences._runIdTable(
                          db,
                        ),
                        referencedColumn: $$TracksTableReferences
                            ._runIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (segmentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.segmentId,
                        referencedTable: $$TracksTableReferences
                            ._segmentIdTable(db),
                        referencedColumn: $$TracksTableReferences
                            ._segmentIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$TracksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TracksTable,
      TrackRow,
      $$TracksTableFilterComposer,
      $$TracksTableOrderingComposer,
      $$TracksTableAnnotationComposer,
      $$TracksTableCreateCompanionBuilder,
      $$TracksTableUpdateCompanionBuilder,
      (TrackRow, $$TracksTableReferences),
      TrackRow,
      PrefetchHooks Function({bool runId, bool segmentId})
    >;
typedef $$DetectionsTableCreateCompanionBuilder = DetectionsCompanion Function({
  required String id,
  required String frameId,
  Value<String?> trackId,
  required int classId,
  required double confidence,
  required double x,
  required double y,
  required double w,
  required double h,
  Value<int> rowid,
});
typedef $$DetectionsTableUpdateCompanionBuilder = DetectionsCompanion Function({
  Value<String> id,
  Value<String> frameId,
  Value<String?> trackId,
  Value<int> classId,
  Value<double> confidence,
  Value<double> x,
  Value<double> y,
  Value<double> w,
  Value<double> h,
  Value<int> rowid,
});

final class $$DetectionsTableReferences
    extends BaseReferences<_$AppDatabase, $DetectionsTable, DetectionRow> {
  $$DetectionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FramesTable _frameIdTable(_$AppDatabase db) =>
      db.frames.createAlias('detection__frame_id__frame__id');

  $$FramesTableProcessedTableManager get frameId {
    final $_column = $_itemColumn<String>('frame_id')!;

    final manager = $$FramesTableTableManager(
      $_db,
      $_db.frames,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_frameIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DetectionsTableFilterComposer
    extends Composer<_$AppDatabase, $DetectionsTable> {
  $$DetectionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trackId => $composableBuilder(
    column: $table.trackId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get classId => $composableBuilder(
    column: $table.classId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get x => $composableBuilder(
    column: $table.x,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get y => $composableBuilder(
    column: $table.y,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get w => $composableBuilder(
    column: $table.w,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get h => $composableBuilder(
    column: $table.h,
    builder: (column) => ColumnFilters(column),
  );

  $$FramesTableFilterComposer get frameId {
    final $$FramesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.frameId,
      referencedTable: $db.frames,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FramesTableFilterComposer(
            $db: $db,
            $table: $db.frames,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DetectionsTableOrderingComposer
    extends Composer<_$AppDatabase, $DetectionsTable> {
  $$DetectionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trackId => $composableBuilder(
    column: $table.trackId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get classId => $composableBuilder(
    column: $table.classId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get x => $composableBuilder(
    column: $table.x,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get y => $composableBuilder(
    column: $table.y,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get w => $composableBuilder(
    column: $table.w,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get h => $composableBuilder(
    column: $table.h,
    builder: (column) => ColumnOrderings(column),
  );

  $$FramesTableOrderingComposer get frameId {
    final $$FramesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.frameId,
      referencedTable: $db.frames,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FramesTableOrderingComposer(
            $db: $db,
            $table: $db.frames,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DetectionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DetectionsTable> {
  $$DetectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get trackId =>
      $composableBuilder(column: $table.trackId, builder: (column) => column);

  GeneratedColumn<int> get classId =>
      $composableBuilder(column: $table.classId, builder: (column) => column);

  GeneratedColumn<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<double> get x =>
      $composableBuilder(column: $table.x, builder: (column) => column);

  GeneratedColumn<double> get y =>
      $composableBuilder(column: $table.y, builder: (column) => column);

  GeneratedColumn<double> get w =>
      $composableBuilder(column: $table.w, builder: (column) => column);

  GeneratedColumn<double> get h =>
      $composableBuilder(column: $table.h, builder: (column) => column);

  $$FramesTableAnnotationComposer get frameId {
    final $$FramesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.frameId,
      referencedTable: $db.frames,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FramesTableAnnotationComposer(
            $db: $db,
            $table: $db.frames,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DetectionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DetectionsTable,
          DetectionRow,
          $$DetectionsTableFilterComposer,
          $$DetectionsTableOrderingComposer,
          $$DetectionsTableAnnotationComposer,
          $$DetectionsTableCreateCompanionBuilder,
          $$DetectionsTableUpdateCompanionBuilder,
          (DetectionRow, $$DetectionsTableReferences),
          DetectionRow,
          PrefetchHooks Function({bool frameId})
        > {
  $$DetectionsTableTableManager(_$AppDatabase db, $DetectionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DetectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DetectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DetectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> frameId = const Value.absent(),
                Value<String?> trackId = const Value.absent(),
                Value<int> classId = const Value.absent(),
                Value<double> confidence = const Value.absent(),
                Value<double> x = const Value.absent(),
                Value<double> y = const Value.absent(),
                Value<double> w = const Value.absent(),
                Value<double> h = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DetectionsCompanion(
                id: id,
                frameId: frameId,
                trackId: trackId,
                classId: classId,
                confidence: confidence,
                x: x,
                y: y,
                w: w,
                h: h,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String frameId,
                Value<String?> trackId = const Value.absent(),
                required int classId,
                required double confidence,
                required double x,
                required double y,
                required double w,
                required double h,
                Value<int> rowid = const Value.absent(),
              }) => DetectionsCompanion.insert(
                id: id,
                frameId: frameId,
                trackId: trackId,
                classId: classId,
                confidence: confidence,
                x: x,
                y: y,
                w: w,
                h: h,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DetectionsTable, DetectionRow>(table),
                  $$DetectionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({frameId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (frameId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.frameId,
                        referencedTable: $$DetectionsTableReferences
                            ._frameIdTable(db),
                        referencedColumn: $$DetectionsTableReferences
                            ._frameIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DetectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DetectionsTable,
      DetectionRow,
      $$DetectionsTableFilterComposer,
      $$DetectionsTableOrderingComposer,
      $$DetectionsTableAnnotationComposer,
      $$DetectionsTableCreateCompanionBuilder,
      $$DetectionsTableUpdateCompanionBuilder,
      (DetectionRow, $$DetectionsTableReferences),
      DetectionRow,
      PrefetchHooks Function({bool frameId})
    >;
typedef $$ObservationsTableCreateCompanionBuilder =
    ObservationsCompanion Function({
      required String id,
      required String tripId,
      required String runId,
      required String detectionId,
      Value<String?> fixAId,
      Value<String?> fixBId,
      Value<String?> method,
      Value<double?> observerLon,
      Value<double?> observerLat,
      Value<int?> ageUs,
      Value<double?> quality,
      Value<int> rowid,
    });
typedef $$ObservationsTableUpdateCompanionBuilder =
    ObservationsCompanion Function({
      Value<String> id,
      Value<String> tripId,
      Value<String> runId,
      Value<String> detectionId,
      Value<String?> fixAId,
      Value<String?> fixBId,
      Value<String?> method,
      Value<double?> observerLon,
      Value<double?> observerLat,
      Value<int?> ageUs,
      Value<double?> quality,
      Value<int> rowid,
    });

final class $$ObservationsTableReferences
    extends BaseReferences<_$AppDatabase, $ObservationsTable, ObservationRow> {
  $$ObservationsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TripsTable _tripIdTable(_$AppDatabase db) =>
      db.trips.createAlias('observation__trip_id__trip__id');

  $$TripsTableProcessedTableManager get tripId {
    final $_column = $_itemColumn<String>('trip_id')!;

    final manager = $$TripsTableTableManager(
      $_db,
      $_db.trips,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tripIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $AnalysisRunsTable _runIdTable(_$AppDatabase db) =>
      db.analysisRuns.createAlias('observation__run_id__analysis_run__id');

  $$AnalysisRunsTableProcessedTableManager get runId {
    final $_column = $_itemColumn<String>('run_id')!;

    final manager = $$AnalysisRunsTableTableManager(
      $_db,
      $_db.analysisRuns,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_runIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ObservationsTableFilterComposer
    extends Composer<_$AppDatabase, $ObservationsTable> {
  $$ObservationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detectionId => $composableBuilder(
    column: $table.detectionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fixAId => $composableBuilder(
    column: $table.fixAId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fixBId => $composableBuilder(
    column: $table.fixBId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get observerLon => $composableBuilder(
    column: $table.observerLon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get observerLat => $composableBuilder(
    column: $table.observerLat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ageUs => $composableBuilder(
    column: $table.ageUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quality => $composableBuilder(
    column: $table.quality,
    builder: (column) => ColumnFilters(column),
  );

  $$TripsTableFilterComposer get tripId {
    final $$TripsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tripId,
      referencedTable: $db.trips,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TripsTableFilterComposer(
            $db: $db,
            $table: $db.trips,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AnalysisRunsTableFilterComposer get runId {
    final $$AnalysisRunsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.runId,
      referencedTable: $db.analysisRuns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisRunsTableFilterComposer(
            $db: $db,
            $table: $db.analysisRuns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ObservationsTableOrderingComposer
    extends Composer<_$AppDatabase, $ObservationsTable> {
  $$ObservationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detectionId => $composableBuilder(
    column: $table.detectionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fixAId => $composableBuilder(
    column: $table.fixAId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fixBId => $composableBuilder(
    column: $table.fixBId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get observerLon => $composableBuilder(
    column: $table.observerLon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get observerLat => $composableBuilder(
    column: $table.observerLat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ageUs => $composableBuilder(
    column: $table.ageUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quality => $composableBuilder(
    column: $table.quality,
    builder: (column) => ColumnOrderings(column),
  );

  $$TripsTableOrderingComposer get tripId {
    final $$TripsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tripId,
      referencedTable: $db.trips,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TripsTableOrderingComposer(
            $db: $db,
            $table: $db.trips,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AnalysisRunsTableOrderingComposer get runId {
    final $$AnalysisRunsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.runId,
      referencedTable: $db.analysisRuns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisRunsTableOrderingComposer(
            $db: $db,
            $table: $db.analysisRuns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ObservationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ObservationsTable> {
  $$ObservationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get detectionId => $composableBuilder(
    column: $table.detectionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fixAId =>
      $composableBuilder(column: $table.fixAId, builder: (column) => column);

  GeneratedColumn<String> get fixBId =>
      $composableBuilder(column: $table.fixBId, builder: (column) => column);

  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<double> get observerLon => $composableBuilder(
    column: $table.observerLon,
    builder: (column) => column,
  );

  GeneratedColumn<double> get observerLat => $composableBuilder(
    column: $table.observerLat,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ageUs =>
      $composableBuilder(column: $table.ageUs, builder: (column) => column);

  GeneratedColumn<double> get quality =>
      $composableBuilder(column: $table.quality, builder: (column) => column);

  $$TripsTableAnnotationComposer get tripId {
    final $$TripsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tripId,
      referencedTable: $db.trips,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TripsTableAnnotationComposer(
            $db: $db,
            $table: $db.trips,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AnalysisRunsTableAnnotationComposer get runId {
    final $$AnalysisRunsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.runId,
      referencedTable: $db.analysisRuns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisRunsTableAnnotationComposer(
            $db: $db,
            $table: $db.analysisRuns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ObservationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ObservationsTable,
          ObservationRow,
          $$ObservationsTableFilterComposer,
          $$ObservationsTableOrderingComposer,
          $$ObservationsTableAnnotationComposer,
          $$ObservationsTableCreateCompanionBuilder,
          $$ObservationsTableUpdateCompanionBuilder,
          (ObservationRow, $$ObservationsTableReferences),
          ObservationRow,
          PrefetchHooks Function({bool tripId, bool runId})
        > {
  $$ObservationsTableTableManager(_$AppDatabase db, $ObservationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ObservationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ObservationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ObservationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> tripId = const Value.absent(),
                Value<String> runId = const Value.absent(),
                Value<String> detectionId = const Value.absent(),
                Value<String?> fixAId = const Value.absent(),
                Value<String?> fixBId = const Value.absent(),
                Value<String?> method = const Value.absent(),
                Value<double?> observerLon = const Value.absent(),
                Value<double?> observerLat = const Value.absent(),
                Value<int?> ageUs = const Value.absent(),
                Value<double?> quality = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ObservationsCompanion(
                id: id,
                tripId: tripId,
                runId: runId,
                detectionId: detectionId,
                fixAId: fixAId,
                fixBId: fixBId,
                method: method,
                observerLon: observerLon,
                observerLat: observerLat,
                ageUs: ageUs,
                quality: quality,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String tripId,
                required String runId,
                required String detectionId,
                Value<String?> fixAId = const Value.absent(),
                Value<String?> fixBId = const Value.absent(),
                Value<String?> method = const Value.absent(),
                Value<double?> observerLon = const Value.absent(),
                Value<double?> observerLat = const Value.absent(),
                Value<int?> ageUs = const Value.absent(),
                Value<double?> quality = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ObservationsCompanion.insert(
                id: id,
                tripId: tripId,
                runId: runId,
                detectionId: detectionId,
                fixAId: fixAId,
                fixBId: fixBId,
                method: method,
                observerLon: observerLon,
                observerLat: observerLat,
                ageUs: ageUs,
                quality: quality,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ObservationsTable, ObservationRow>(table),
                  $$ObservationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({tripId = false, runId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (tripId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.tripId,
                        referencedTable: $$ObservationsTableReferences
                            ._tripIdTable(db),
                        referencedColumn: $$ObservationsTableReferences
                            ._tripIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (runId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.runId,
                        referencedTable: $$ObservationsTableReferences
                            ._runIdTable(db),
                        referencedColumn: $$ObservationsTableReferences
                            ._runIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ObservationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ObservationsTable,
      ObservationRow,
      $$ObservationsTableFilterComposer,
      $$ObservationsTableOrderingComposer,
      $$ObservationsTableAnnotationComposer,
      $$ObservationsTableCreateCompanionBuilder,
      $$ObservationsTableUpdateCompanionBuilder,
      (ObservationRow, $$ObservationsTableReferences),
      ObservationRow,
      PrefetchHooks Function({bool tripId, bool runId})
    >;
typedef $$AssetRevisionsTableCreateCompanionBuilder =
    AssetRevisionsCompanion Function({
      required String id,
      required String tripId,
      required String observationKey,
      Value<String?> previousRevisionId,
      Value<String?> label,
      Value<double?> lon,
      Value<double?> lat,
      required String source,
      Value<String?> note,
      required int createdUtcUs,
      required int seq,
      Value<int> rowid,
    });
typedef $$AssetRevisionsTableUpdateCompanionBuilder =
    AssetRevisionsCompanion Function({
      Value<String> id,
      Value<String> tripId,
      Value<String> observationKey,
      Value<String?> previousRevisionId,
      Value<String?> label,
      Value<double?> lon,
      Value<double?> lat,
      Value<String> source,
      Value<String?> note,
      Value<int> createdUtcUs,
      Value<int> seq,
      Value<int> rowid,
    });

final class $$AssetRevisionsTableReferences
    extends
        BaseReferences<_$AppDatabase, $AssetRevisionsTable, AssetRevisionRow> {
  $$AssetRevisionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TripsTable _tripIdTable(_$AppDatabase db) =>
      db.trips.createAlias('asset_revision__trip_id__trip__id');

  $$TripsTableProcessedTableManager get tripId {
    final $_column = $_itemColumn<String>('trip_id')!;

    final manager = $$TripsTableTableManager(
      $_db,
      $_db.trips,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tripIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AssetRevisionsTableFilterComposer
    extends Composer<_$AppDatabase, $AssetRevisionsTable> {
  $$AssetRevisionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get observationKey => $composableBuilder(
    column: $table.observationKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get previousRevisionId => $composableBuilder(
    column: $table.previousRevisionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lon => $composableBuilder(
    column: $table.lon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdUtcUs => $composableBuilder(
    column: $table.createdUtcUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  $$TripsTableFilterComposer get tripId {
    final $$TripsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tripId,
      referencedTable: $db.trips,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TripsTableFilterComposer(
            $db: $db,
            $table: $db.trips,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AssetRevisionsTableOrderingComposer
    extends Composer<_$AppDatabase, $AssetRevisionsTable> {
  $$AssetRevisionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get observationKey => $composableBuilder(
    column: $table.observationKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get previousRevisionId => $composableBuilder(
    column: $table.previousRevisionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lon => $composableBuilder(
    column: $table.lon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdUtcUs => $composableBuilder(
    column: $table.createdUtcUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  $$TripsTableOrderingComposer get tripId {
    final $$TripsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tripId,
      referencedTable: $db.trips,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TripsTableOrderingComposer(
            $db: $db,
            $table: $db.trips,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AssetRevisionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AssetRevisionsTable> {
  $$AssetRevisionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get observationKey => $composableBuilder(
    column: $table.observationKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get previousRevisionId => $composableBuilder(
    column: $table.previousRevisionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<double> get lon =>
      $composableBuilder(column: $table.lon, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get createdUtcUs => $composableBuilder(
    column: $table.createdUtcUs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  $$TripsTableAnnotationComposer get tripId {
    final $$TripsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tripId,
      referencedTable: $db.trips,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TripsTableAnnotationComposer(
            $db: $db,
            $table: $db.trips,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AssetRevisionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AssetRevisionsTable,
          AssetRevisionRow,
          $$AssetRevisionsTableFilterComposer,
          $$AssetRevisionsTableOrderingComposer,
          $$AssetRevisionsTableAnnotationComposer,
          $$AssetRevisionsTableCreateCompanionBuilder,
          $$AssetRevisionsTableUpdateCompanionBuilder,
          (AssetRevisionRow, $$AssetRevisionsTableReferences),
          AssetRevisionRow,
          PrefetchHooks Function({bool tripId})
        > {
  $$AssetRevisionsTableTableManager(
    _$AppDatabase db,
    $AssetRevisionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AssetRevisionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AssetRevisionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AssetRevisionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> tripId = const Value.absent(),
                Value<String> observationKey = const Value.absent(),
                Value<String?> previousRevisionId = const Value.absent(),
                Value<String?> label = const Value.absent(),
                Value<double?> lon = const Value.absent(),
                Value<double?> lat = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> createdUtcUs = const Value.absent(),
                Value<int> seq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AssetRevisionsCompanion(
                id: id,
                tripId: tripId,
                observationKey: observationKey,
                previousRevisionId: previousRevisionId,
                label: label,
                lon: lon,
                lat: lat,
                source: source,
                note: note,
                createdUtcUs: createdUtcUs,
                seq: seq,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String tripId,
                required String observationKey,
                Value<String?> previousRevisionId = const Value.absent(),
                Value<String?> label = const Value.absent(),
                Value<double?> lon = const Value.absent(),
                Value<double?> lat = const Value.absent(),
                required String source,
                Value<String?> note = const Value.absent(),
                required int createdUtcUs,
                required int seq,
                Value<int> rowid = const Value.absent(),
              }) => AssetRevisionsCompanion.insert(
                id: id,
                tripId: tripId,
                observationKey: observationKey,
                previousRevisionId: previousRevisionId,
                label: label,
                lon: lon,
                lat: lat,
                source: source,
                note: note,
                createdUtcUs: createdUtcUs,
                seq: seq,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AssetRevisionsTable, AssetRevisionRow>(table),
                  $$AssetRevisionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({tripId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (tripId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.tripId,
                        referencedTable: $$AssetRevisionsTableReferences
                            ._tripIdTable(db),
                        referencedColumn: $$AssetRevisionsTableReferences
                            ._tripIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AssetRevisionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AssetRevisionsTable,
      AssetRevisionRow,
      $$AssetRevisionsTableFilterComposer,
      $$AssetRevisionsTableOrderingComposer,
      $$AssetRevisionsTableAnnotationComposer,
      $$AssetRevisionsTableCreateCompanionBuilder,
      $$AssetRevisionsTableUpdateCompanionBuilder,
      (AssetRevisionRow, $$AssetRevisionsTableReferences),
      AssetRevisionRow,
      PrefetchHooks Function({bool tripId})
    >;
typedef $$EventsTableCreateCompanionBuilder = EventsCompanion Function({
  Value<int> id,
  required String tripId,
  Value<String?> segmentId,
  required int sequence,
  required String kind,
  Value<int> localUs,
  Value<String> detailsJson,
});
typedef $$EventsTableUpdateCompanionBuilder = EventsCompanion Function({
  Value<int> id,
  Value<String> tripId,
  Value<String?> segmentId,
  Value<int> sequence,
  Value<String> kind,
  Value<int> localUs,
  Value<String> detailsJson,
});

final class $$EventsTableReferences
    extends BaseReferences<_$AppDatabase, $EventsTable, EventRow> {
  $$EventsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TripsTable _tripIdTable(_$AppDatabase db) =>
      db.trips.createAlias('event__trip_id__trip__id');

  $$TripsTableProcessedTableManager get tripId {
    final $_column = $_itemColumn<String>('trip_id')!;

    final manager = $$TripsTableTableManager(
      $_db,
      $_db.trips,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tripIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EventsTableFilterComposer
    extends Composer<_$AppDatabase, $EventsTable> {
  $$EventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get segmentId => $composableBuilder(
    column: $table.segmentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get localUs => $composableBuilder(
    column: $table.localUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detailsJson => $composableBuilder(
    column: $table.detailsJson,
    builder: (column) => ColumnFilters(column),
  );

  $$TripsTableFilterComposer get tripId {
    final $$TripsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tripId,
      referencedTable: $db.trips,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TripsTableFilterComposer(
            $db: $db,
            $table: $db.trips,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EventsTableOrderingComposer
    extends Composer<_$AppDatabase, $EventsTable> {
  $$EventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get segmentId => $composableBuilder(
    column: $table.segmentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get localUs => $composableBuilder(
    column: $table.localUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detailsJson => $composableBuilder(
    column: $table.detailsJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$TripsTableOrderingComposer get tripId {
    final $$TripsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tripId,
      referencedTable: $db.trips,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TripsTableOrderingComposer(
            $db: $db,
            $table: $db.trips,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EventsTable> {
  $$EventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get segmentId =>
      $composableBuilder(column: $table.segmentId, builder: (column) => column);

  GeneratedColumn<int> get sequence =>
      $composableBuilder(column: $table.sequence, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get localUs =>
      $composableBuilder(column: $table.localUs, builder: (column) => column);

  GeneratedColumn<String> get detailsJson => $composableBuilder(
    column: $table.detailsJson,
    builder: (column) => column,
  );

  $$TripsTableAnnotationComposer get tripId {
    final $$TripsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tripId,
      referencedTable: $db.trips,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TripsTableAnnotationComposer(
            $db: $db,
            $table: $db.trips,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EventsTable,
          EventRow,
          $$EventsTableFilterComposer,
          $$EventsTableOrderingComposer,
          $$EventsTableAnnotationComposer,
          $$EventsTableCreateCompanionBuilder,
          $$EventsTableUpdateCompanionBuilder,
          (EventRow, $$EventsTableReferences),
          EventRow,
          PrefetchHooks Function({bool tripId})
        > {
  $$EventsTableTableManager(_$AppDatabase db, $EventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> tripId = const Value.absent(),
                Value<String?> segmentId = const Value.absent(),
                Value<int> sequence = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> localUs = const Value.absent(),
                Value<String> detailsJson = const Value.absent(),
              }) => EventsCompanion(
                id: id,
                tripId: tripId,
                segmentId: segmentId,
                sequence: sequence,
                kind: kind,
                localUs: localUs,
                detailsJson: detailsJson,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String tripId,
                Value<String?> segmentId = const Value.absent(),
                required int sequence,
                required String kind,
                Value<int> localUs = const Value.absent(),
                Value<String> detailsJson = const Value.absent(),
              }) => EventsCompanion.insert(
                id: id,
                tripId: tripId,
                segmentId: segmentId,
                sequence: sequence,
                kind: kind,
                localUs: localUs,
                detailsJson: detailsJson,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EventsTable, EventRow>(table),
                  $$EventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({tripId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (tripId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.tripId,
                        referencedTable: $$EventsTableReferences._tripIdTable(
                          db,
                        ),
                        referencedColumn: $$EventsTableReferences
                            ._tripIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$EventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EventsTable,
      EventRow,
      $$EventsTableFilterComposer,
      $$EventsTableOrderingComposer,
      $$EventsTableAnnotationComposer,
      $$EventsTableCreateCompanionBuilder,
      $$EventsTableUpdateCompanionBuilder,
      (EventRow, $$EventsTableReferences),
      EventRow,
      PrefetchHooks Function({bool tripId})
    >;
typedef $$ImportCursorsTableCreateCompanionBuilder =
    ImportCursorsCompanion Function({
      required String journalId,
      required int lastCommittedSequence,
      required int byteOffset,
      Value<int> rowid,
    });
typedef $$ImportCursorsTableUpdateCompanionBuilder =
    ImportCursorsCompanion Function({
      Value<String> journalId,
      Value<int> lastCommittedSequence,
      Value<int> byteOffset,
      Value<int> rowid,
    });

class $$ImportCursorsTableFilterComposer
    extends Composer<_$AppDatabase, $ImportCursorsTable> {
  $$ImportCursorsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get journalId => $composableBuilder(
    column: $table.journalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastCommittedSequence => $composableBuilder(
    column: $table.lastCommittedSequence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get byteOffset => $composableBuilder(
    column: $table.byteOffset,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ImportCursorsTableOrderingComposer
    extends Composer<_$AppDatabase, $ImportCursorsTable> {
  $$ImportCursorsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get journalId => $composableBuilder(
    column: $table.journalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastCommittedSequence => $composableBuilder(
    column: $table.lastCommittedSequence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get byteOffset => $composableBuilder(
    column: $table.byteOffset,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ImportCursorsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ImportCursorsTable> {
  $$ImportCursorsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get journalId =>
      $composableBuilder(column: $table.journalId, builder: (column) => column);

  GeneratedColumn<int> get lastCommittedSequence => $composableBuilder(
    column: $table.lastCommittedSequence,
    builder: (column) => column,
  );

  GeneratedColumn<int> get byteOffset => $composableBuilder(
    column: $table.byteOffset,
    builder: (column) => column,
  );
}

class $$ImportCursorsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ImportCursorsTable,
          ImportCursorRow,
          $$ImportCursorsTableFilterComposer,
          $$ImportCursorsTableOrderingComposer,
          $$ImportCursorsTableAnnotationComposer,
          $$ImportCursorsTableCreateCompanionBuilder,
          $$ImportCursorsTableUpdateCompanionBuilder,
          (
            ImportCursorRow,
            BaseReferences<_$AppDatabase, $ImportCursorsTable, ImportCursorRow>,
          ),
          ImportCursorRow,
          PrefetchHooks Function()
        > {
  $$ImportCursorsTableTableManager(_$AppDatabase db, $ImportCursorsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ImportCursorsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ImportCursorsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ImportCursorsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> journalId = const Value.absent(),
                Value<int> lastCommittedSequence = const Value.absent(),
                Value<int> byteOffset = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ImportCursorsCompanion(
                journalId: journalId,
                lastCommittedSequence: lastCommittedSequence,
                byteOffset: byteOffset,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String journalId,
                required int lastCommittedSequence,
                required int byteOffset,
                Value<int> rowid = const Value.absent(),
              }) => ImportCursorsCompanion.insert(
                journalId: journalId,
                lastCommittedSequence: lastCommittedSequence,
                byteOffset: byteOffset,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ImportCursorsTable, ImportCursorRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ImportCursorsTable,
                    ImportCursorRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ImportCursorsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ImportCursorsTable,
      ImportCursorRow,
      $$ImportCursorsTableFilterComposer,
      $$ImportCursorsTableOrderingComposer,
      $$ImportCursorsTableAnnotationComposer,
      $$ImportCursorsTableCreateCompanionBuilder,
      $$ImportCursorsTableUpdateCompanionBuilder,
      (
        ImportCursorRow,
        BaseReferences<_$AppDatabase, $ImportCursorsTable, ImportCursorRow>,
      ),
      ImportCursorRow,
      PrefetchHooks Function()
    >;
typedef $$PendingDeletesTableCreateCompanionBuilder =
    PendingDeletesCompanion Function({
      required String relativePath,
      Value<int> rowid,
    });
typedef $$PendingDeletesTableUpdateCompanionBuilder =
    PendingDeletesCompanion Function({
      Value<String> relativePath,
      Value<int> rowid,
    });

class $$PendingDeletesTableFilterComposer
    extends Composer<_$AppDatabase, $PendingDeletesTable> {
  $$PendingDeletesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PendingDeletesTableOrderingComposer
    extends Composer<_$AppDatabase, $PendingDeletesTable> {
  $$PendingDeletesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PendingDeletesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PendingDeletesTable> {
  $$PendingDeletesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => column,
  );
}

class $$PendingDeletesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PendingDeletesTable,
          PendingDeleteRow,
          $$PendingDeletesTableFilterComposer,
          $$PendingDeletesTableOrderingComposer,
          $$PendingDeletesTableAnnotationComposer,
          $$PendingDeletesTableCreateCompanionBuilder,
          $$PendingDeletesTableUpdateCompanionBuilder,
          (
            PendingDeleteRow,
            BaseReferences<
              _$AppDatabase,
              $PendingDeletesTable,
              PendingDeleteRow
            >,
          ),
          PendingDeleteRow,
          PrefetchHooks Function()
        > {
  $$PendingDeletesTableTableManager(
    _$AppDatabase db,
    $PendingDeletesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendingDeletesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PendingDeletesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PendingDeletesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> relativePath = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingDeletesCompanion(
                relativePath: relativePath,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String relativePath,
                Value<int> rowid = const Value.absent(),
              }) => PendingDeletesCompanion.insert(
                relativePath: relativePath,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PendingDeletesTable, PendingDeleteRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PendingDeletesTable,
                    PendingDeleteRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PendingDeletesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PendingDeletesTable,
      PendingDeleteRow,
      $$PendingDeletesTableFilterComposer,
      $$PendingDeletesTableOrderingComposer,
      $$PendingDeletesTableAnnotationComposer,
      $$PendingDeletesTableCreateCompanionBuilder,
      $$PendingDeletesTableUpdateCompanionBuilder,
      (
        PendingDeleteRow,
        BaseReferences<_$AppDatabase, $PendingDeletesTable, PendingDeleteRow>,
      ),
      PendingDeleteRow,
      PrefetchHooks Function()
    >;
typedef $$PreferencesTableCreateCompanionBuilder =
    PreferencesCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$PreferencesTableUpdateCompanionBuilder =
    PreferencesCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$PreferencesTableFilterComposer
    extends Composer<_$AppDatabase, $PreferencesTable> {
  $$PreferencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PreferencesTableOrderingComposer
    extends Composer<_$AppDatabase, $PreferencesTable> {
  $$PreferencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PreferencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PreferencesTable> {
  $$PreferencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$PreferencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PreferencesTable,
          PreferenceRow,
          $$PreferencesTableFilterComposer,
          $$PreferencesTableOrderingComposer,
          $$PreferencesTableAnnotationComposer,
          $$PreferencesTableCreateCompanionBuilder,
          $$PreferencesTableUpdateCompanionBuilder,
          (
            PreferenceRow,
            BaseReferences<_$AppDatabase, $PreferencesTable, PreferenceRow>,
          ),
          PreferenceRow,
          PrefetchHooks Function()
        > {
  $$PreferencesTableTableManager(_$AppDatabase db, $PreferencesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PreferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PreferencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => PreferencesCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => PreferencesCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PreferencesTable, PreferenceRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PreferencesTable,
                    PreferenceRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PreferencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PreferencesTable,
      PreferenceRow,
      $$PreferencesTableFilterComposer,
      $$PreferencesTableOrderingComposer,
      $$PreferencesTableAnnotationComposer,
      $$PreferencesTableCreateCompanionBuilder,
      $$PreferencesTableUpdateCompanionBuilder,
      (
        PreferenceRow,
        BaseReferences<_$AppDatabase, $PreferencesTable, PreferenceRow>,
      ),
      PreferenceRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$TripsTableTableManager get trips =>
      $$TripsTableTableManager(_db, _db.trips);
  $$SegmentsTableTableManager get segments =>
      $$SegmentsTableTableManager(_db, _db.segments);
  $$ClockAnchorsTableTableManager get clockAnchors =>
      $$ClockAnchorsTableTableManager(_db, _db.clockAnchors);
  $$MediaTableTableManager get media =>
      $$MediaTableTableManager(_db, _db.media);
  $$FixesTableTableManager get fixes =>
      $$FixesTableTableManager(_db, _db.fixes);
  $$ModelsTableTableManager get models =>
      $$ModelsTableTableManager(_db, _db.models);
  $$AnalysisRunsTableTableManager get analysisRuns =>
      $$AnalysisRunsTableTableManager(_db, _db.analysisRuns);
  $$FramesTableTableManager get frames =>
      $$FramesTableTableManager(_db, _db.frames);
  $$TracksTableTableManager get tracks =>
      $$TracksTableTableManager(_db, _db.tracks);
  $$DetectionsTableTableManager get detections =>
      $$DetectionsTableTableManager(_db, _db.detections);
  $$ObservationsTableTableManager get observations =>
      $$ObservationsTableTableManager(_db, _db.observations);
  $$AssetRevisionsTableTableManager get assetRevisions =>
      $$AssetRevisionsTableTableManager(_db, _db.assetRevisions);
  $$EventsTableTableManager get events =>
      $$EventsTableTableManager(_db, _db.events);
  $$ImportCursorsTableTableManager get importCursors =>
      $$ImportCursorsTableTableManager(_db, _db.importCursors);
  $$PendingDeletesTableTableManager get pendingDeletes =>
      $$PendingDeletesTableTableManager(_db, _db.pendingDeletes);
  $$PreferencesTableTableManager get preferences =>
      $$PreferencesTableTableManager(_db, _db.preferences);
}
