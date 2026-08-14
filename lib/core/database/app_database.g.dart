// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ComicsTable extends Comics with TableInfo<$ComicsTable, ComicRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ComicsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _sourceUrlMeta = const VerificationMeta(
    'sourceUrl',
  );
  @override
  late final GeneratedColumn<String> sourceUrl = GeneratedColumn<String>(
    'source_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _coverUrlMeta = const VerificationMeta(
    'coverUrl',
  );
  @override
  late final GeneratedColumn<String> coverUrl = GeneratedColumn<String>(
    'cover_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    sourceUrl,
    sourceId,
    coverUrl,
    isArchived,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'comics';
  @override
  VerificationContext validateIntegrity(
    Insertable<ComicRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('source_url')) {
      context.handle(
        _sourceUrlMeta,
        sourceUrl.isAcceptableOrUnknown(data['source_url']!, _sourceUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceUrlMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('cover_url')) {
      context.handle(
        _coverUrlMeta,
        coverUrl.isAcceptableOrUnknown(data['cover_url']!, _coverUrlMeta),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {sourceId, sourceUrl},
  ];
  @override
  ComicRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ComicRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      sourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_url'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      coverUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_url'],
      ),
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ComicsTable createAlias(String alias) {
    return $ComicsTable(attachedDatabase, alias);
  }
}

class ComicRow extends DataClass implements Insertable<ComicRow> {
  final String id;
  final String title;
  final String sourceUrl;
  final String sourceId;
  final String? coverUrl;
  final bool isArchived;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ComicRow({
    required this.id,
    required this.title,
    required this.sourceUrl,
    required this.sourceId,
    this.coverUrl,
    required this.isArchived,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['source_url'] = Variable<String>(sourceUrl);
    map['source_id'] = Variable<String>(sourceId);
    if (!nullToAbsent || coverUrl != null) {
      map['cover_url'] = Variable<String>(coverUrl);
    }
    map['is_archived'] = Variable<bool>(isArchived);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ComicsCompanion toCompanion(bool nullToAbsent) {
    return ComicsCompanion(
      id: Value(id),
      title: Value(title),
      sourceUrl: Value(sourceUrl),
      sourceId: Value(sourceId),
      coverUrl: coverUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(coverUrl),
      isArchived: Value(isArchived),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ComicRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ComicRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      sourceUrl: serializer.fromJson<String>(json['sourceUrl']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      coverUrl: serializer.fromJson<String?>(json['coverUrl']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'sourceUrl': serializer.toJson<String>(sourceUrl),
      'sourceId': serializer.toJson<String>(sourceId),
      'coverUrl': serializer.toJson<String?>(coverUrl),
      'isArchived': serializer.toJson<bool>(isArchived),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ComicRow copyWith({
    String? id,
    String? title,
    String? sourceUrl,
    String? sourceId,
    Value<String?> coverUrl = const Value.absent(),
    bool? isArchived,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ComicRow(
    id: id ?? this.id,
    title: title ?? this.title,
    sourceUrl: sourceUrl ?? this.sourceUrl,
    sourceId: sourceId ?? this.sourceId,
    coverUrl: coverUrl.present ? coverUrl.value : this.coverUrl,
    isArchived: isArchived ?? this.isArchived,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ComicRow copyWithCompanion(ComicsCompanion data) {
    return ComicRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      sourceUrl: data.sourceUrl.present ? data.sourceUrl.value : this.sourceUrl,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      coverUrl: data.coverUrl.present ? data.coverUrl.value : this.coverUrl,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ComicRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('sourceId: $sourceId, ')
          ..write('coverUrl: $coverUrl, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    sourceUrl,
    sourceId,
    coverUrl,
    isArchived,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ComicRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.sourceUrl == this.sourceUrl &&
          other.sourceId == this.sourceId &&
          other.coverUrl == this.coverUrl &&
          other.isArchived == this.isArchived &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ComicsCompanion extends UpdateCompanion<ComicRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> sourceUrl;
  final Value<String> sourceId;
  final Value<String?> coverUrl;
  final Value<bool> isArchived;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ComicsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.coverUrl = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ComicsCompanion.insert({
    required String id,
    required String title,
    required String sourceUrl,
    required String sourceId,
    this.coverUrl = const Value.absent(),
    this.isArchived = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       sourceUrl = Value(sourceUrl),
       sourceId = Value(sourceId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ComicRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? sourceUrl,
    Expression<String>? sourceId,
    Expression<String>? coverUrl,
    Expression<bool>? isArchived,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (sourceUrl != null) 'source_url': sourceUrl,
      if (sourceId != null) 'source_id': sourceId,
      if (coverUrl != null) 'cover_url': coverUrl,
      if (isArchived != null) 'is_archived': isArchived,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ComicsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? sourceUrl,
    Value<String>? sourceId,
    Value<String?>? coverUrl,
    Value<bool>? isArchived,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ComicsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      sourceId: sourceId ?? this.sourceId,
      coverUrl: coverUrl ?? this.coverUrl,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (sourceUrl.present) {
      map['source_url'] = Variable<String>(sourceUrl.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (coverUrl.present) {
      map['cover_url'] = Variable<String>(coverUrl.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ComicsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('sourceId: $sourceId, ')
          ..write('coverUrl: $coverUrl, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChaptersTable extends Chapters
    with TableInfo<$ChaptersTable, ChapterRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChaptersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _comicIdMeta = const VerificationMeta(
    'comicId',
  );
  @override
  late final GeneratedColumn<String> comicId = GeneratedColumn<String>(
    'comic_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES comics (id) ON DELETE CASCADE',
    ),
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
  static const VerificationMeta _sourceUrlMeta = const VerificationMeta(
    'sourceUrl',
  );
  @override
  late final GeneratedColumn<String> sourceUrl = GeneratedColumn<String>(
    'source_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterOrderMeta = const VerificationMeta(
    'chapterOrder',
  );
  @override
  late final GeneratedColumn<int> chapterOrder = GeneratedColumn<int>(
    'chapter_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parseStatusMeta = const VerificationMeta(
    'parseStatus',
  );
  @override
  late final GeneratedColumn<String> parseStatus = GeneratedColumn<String>(
    'parse_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('notParsed'),
  );
  static const VerificationMeta _parsedAtMeta = const VerificationMeta(
    'parsedAt',
  );
  @override
  late final GeneratedColumn<DateTime> parsedAt = GeneratedColumn<DateTime>(
    'parsed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    comicId,
    title,
    sourceUrl,
    chapterOrder,
    parseStatus,
    parsedAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chapters';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChapterRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('comic_id')) {
      context.handle(
        _comicIdMeta,
        comicId.isAcceptableOrUnknown(data['comic_id']!, _comicIdMeta),
      );
    } else if (isInserting) {
      context.missing(_comicIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('source_url')) {
      context.handle(
        _sourceUrlMeta,
        sourceUrl.isAcceptableOrUnknown(data['source_url']!, _sourceUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceUrlMeta);
    }
    if (data.containsKey('chapter_order')) {
      context.handle(
        _chapterOrderMeta,
        chapterOrder.isAcceptableOrUnknown(
          data['chapter_order']!,
          _chapterOrderMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_chapterOrderMeta);
    }
    if (data.containsKey('parse_status')) {
      context.handle(
        _parseStatusMeta,
        parseStatus.isAcceptableOrUnknown(
          data['parse_status']!,
          _parseStatusMeta,
        ),
      );
    }
    if (data.containsKey('parsed_at')) {
      context.handle(
        _parsedAtMeta,
        parsedAt.isAcceptableOrUnknown(data['parsed_at']!, _parsedAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {comicId, sourceUrl},
  ];
  @override
  ChapterRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChapterRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      comicId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comic_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      sourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_url'],
      )!,
      chapterOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapter_order'],
      )!,
      parseStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parse_status'],
      )!,
      parsedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}parsed_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ChaptersTable createAlias(String alias) {
    return $ChaptersTable(attachedDatabase, alias);
  }
}

class ChapterRow extends DataClass implements Insertable<ChapterRow> {
  final String id;
  final String comicId;
  final String title;
  final String sourceUrl;
  final int chapterOrder;
  final String parseStatus;
  final DateTime? parsedAt;
  final DateTime updatedAt;
  const ChapterRow({
    required this.id,
    required this.comicId,
    required this.title,
    required this.sourceUrl,
    required this.chapterOrder,
    required this.parseStatus,
    this.parsedAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['comic_id'] = Variable<String>(comicId);
    map['title'] = Variable<String>(title);
    map['source_url'] = Variable<String>(sourceUrl);
    map['chapter_order'] = Variable<int>(chapterOrder);
    map['parse_status'] = Variable<String>(parseStatus);
    if (!nullToAbsent || parsedAt != null) {
      map['parsed_at'] = Variable<DateTime>(parsedAt);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ChaptersCompanion toCompanion(bool nullToAbsent) {
    return ChaptersCompanion(
      id: Value(id),
      comicId: Value(comicId),
      title: Value(title),
      sourceUrl: Value(sourceUrl),
      chapterOrder: Value(chapterOrder),
      parseStatus: Value(parseStatus),
      parsedAt: parsedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(parsedAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ChapterRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChapterRow(
      id: serializer.fromJson<String>(json['id']),
      comicId: serializer.fromJson<String>(json['comicId']),
      title: serializer.fromJson<String>(json['title']),
      sourceUrl: serializer.fromJson<String>(json['sourceUrl']),
      chapterOrder: serializer.fromJson<int>(json['chapterOrder']),
      parseStatus: serializer.fromJson<String>(json['parseStatus']),
      parsedAt: serializer.fromJson<DateTime?>(json['parsedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'comicId': serializer.toJson<String>(comicId),
      'title': serializer.toJson<String>(title),
      'sourceUrl': serializer.toJson<String>(sourceUrl),
      'chapterOrder': serializer.toJson<int>(chapterOrder),
      'parseStatus': serializer.toJson<String>(parseStatus),
      'parsedAt': serializer.toJson<DateTime?>(parsedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ChapterRow copyWith({
    String? id,
    String? comicId,
    String? title,
    String? sourceUrl,
    int? chapterOrder,
    String? parseStatus,
    Value<DateTime?> parsedAt = const Value.absent(),
    DateTime? updatedAt,
  }) => ChapterRow(
    id: id ?? this.id,
    comicId: comicId ?? this.comicId,
    title: title ?? this.title,
    sourceUrl: sourceUrl ?? this.sourceUrl,
    chapterOrder: chapterOrder ?? this.chapterOrder,
    parseStatus: parseStatus ?? this.parseStatus,
    parsedAt: parsedAt.present ? parsedAt.value : this.parsedAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ChapterRow copyWithCompanion(ChaptersCompanion data) {
    return ChapterRow(
      id: data.id.present ? data.id.value : this.id,
      comicId: data.comicId.present ? data.comicId.value : this.comicId,
      title: data.title.present ? data.title.value : this.title,
      sourceUrl: data.sourceUrl.present ? data.sourceUrl.value : this.sourceUrl,
      chapterOrder: data.chapterOrder.present
          ? data.chapterOrder.value
          : this.chapterOrder,
      parseStatus: data.parseStatus.present
          ? data.parseStatus.value
          : this.parseStatus,
      parsedAt: data.parsedAt.present ? data.parsedAt.value : this.parsedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChapterRow(')
          ..write('id: $id, ')
          ..write('comicId: $comicId, ')
          ..write('title: $title, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('chapterOrder: $chapterOrder, ')
          ..write('parseStatus: $parseStatus, ')
          ..write('parsedAt: $parsedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    comicId,
    title,
    sourceUrl,
    chapterOrder,
    parseStatus,
    parsedAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChapterRow &&
          other.id == this.id &&
          other.comicId == this.comicId &&
          other.title == this.title &&
          other.sourceUrl == this.sourceUrl &&
          other.chapterOrder == this.chapterOrder &&
          other.parseStatus == this.parseStatus &&
          other.parsedAt == this.parsedAt &&
          other.updatedAt == this.updatedAt);
}

class ChaptersCompanion extends UpdateCompanion<ChapterRow> {
  final Value<String> id;
  final Value<String> comicId;
  final Value<String> title;
  final Value<String> sourceUrl;
  final Value<int> chapterOrder;
  final Value<String> parseStatus;
  final Value<DateTime?> parsedAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ChaptersCompanion({
    this.id = const Value.absent(),
    this.comicId = const Value.absent(),
    this.title = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.chapterOrder = const Value.absent(),
    this.parseStatus = const Value.absent(),
    this.parsedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChaptersCompanion.insert({
    required String id,
    required String comicId,
    required String title,
    required String sourceUrl,
    required int chapterOrder,
    this.parseStatus = const Value.absent(),
    this.parsedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       comicId = Value(comicId),
       title = Value(title),
       sourceUrl = Value(sourceUrl),
       chapterOrder = Value(chapterOrder);
  static Insertable<ChapterRow> custom({
    Expression<String>? id,
    Expression<String>? comicId,
    Expression<String>? title,
    Expression<String>? sourceUrl,
    Expression<int>? chapterOrder,
    Expression<String>? parseStatus,
    Expression<DateTime>? parsedAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (comicId != null) 'comic_id': comicId,
      if (title != null) 'title': title,
      if (sourceUrl != null) 'source_url': sourceUrl,
      if (chapterOrder != null) 'chapter_order': chapterOrder,
      if (parseStatus != null) 'parse_status': parseStatus,
      if (parsedAt != null) 'parsed_at': parsedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChaptersCompanion copyWith({
    Value<String>? id,
    Value<String>? comicId,
    Value<String>? title,
    Value<String>? sourceUrl,
    Value<int>? chapterOrder,
    Value<String>? parseStatus,
    Value<DateTime?>? parsedAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ChaptersCompanion(
      id: id ?? this.id,
      comicId: comicId ?? this.comicId,
      title: title ?? this.title,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      chapterOrder: chapterOrder ?? this.chapterOrder,
      parseStatus: parseStatus ?? this.parseStatus,
      parsedAt: parsedAt ?? this.parsedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (comicId.present) {
      map['comic_id'] = Variable<String>(comicId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (sourceUrl.present) {
      map['source_url'] = Variable<String>(sourceUrl.value);
    }
    if (chapterOrder.present) {
      map['chapter_order'] = Variable<int>(chapterOrder.value);
    }
    if (parseStatus.present) {
      map['parse_status'] = Variable<String>(parseStatus.value);
    }
    if (parsedAt.present) {
      map['parsed_at'] = Variable<DateTime>(parsedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChaptersCompanion(')
          ..write('id: $id, ')
          ..write('comicId: $comicId, ')
          ..write('title: $title, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('chapterOrder: $chapterOrder, ')
          ..write('parseStatus: $parseStatus, ')
          ..write('parsedAt: $parsedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ComicImagesTable extends ComicImages
    with TableInfo<$ComicImagesTable, ComicImageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ComicImagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterIdMeta = const VerificationMeta(
    'chapterId',
  );
  @override
  late final GeneratedColumn<String> chapterId = GeneratedColumn<String>(
    'chapter_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES chapters (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _imageOrderMeta = const VerificationMeta(
    'imageOrder',
  );
  @override
  late final GeneratedColumn<int> imageOrder = GeneratedColumn<int>(
    'image_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refererMeta = const VerificationMeta(
    'referer',
  );
  @override
  late final GeneratedColumn<String> referer = GeneratedColumn<String>(
    'referer',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _headersJsonMeta = const VerificationMeta(
    'headersJson',
  );
  @override
  late final GeneratedColumn<String> headersJson = GeneratedColumn<String>(
    'headers_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    chapterId,
    imageOrder,
    url,
    referer,
    headersJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'comic_images';
  @override
  VerificationContext validateIntegrity(
    Insertable<ComicImageRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('chapter_id')) {
      context.handle(
        _chapterIdMeta,
        chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_chapterIdMeta);
    }
    if (data.containsKey('image_order')) {
      context.handle(
        _imageOrderMeta,
        imageOrder.isAcceptableOrUnknown(data['image_order']!, _imageOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_imageOrderMeta);
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('referer')) {
      context.handle(
        _refererMeta,
        referer.isAcceptableOrUnknown(data['referer']!, _refererMeta),
      );
    }
    if (data.containsKey('headers_json')) {
      context.handle(
        _headersJsonMeta,
        headersJson.isAcceptableOrUnknown(
          data['headers_json']!,
          _headersJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {chapterId, imageOrder},
  ];
  @override
  ComicImageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ComicImageRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      chapterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapter_id'],
      )!,
      imageOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}image_order'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      referer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}referer'],
      ),
      headersJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}headers_json'],
      )!,
    );
  }

  @override
  $ComicImagesTable createAlias(String alias) {
    return $ComicImagesTable(attachedDatabase, alias);
  }
}

class ComicImageRow extends DataClass implements Insertable<ComicImageRow> {
  final String id;
  final String chapterId;
  final int imageOrder;
  final String url;
  final String? referer;
  final String headersJson;
  const ComicImageRow({
    required this.id,
    required this.chapterId,
    required this.imageOrder,
    required this.url,
    this.referer,
    required this.headersJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['chapter_id'] = Variable<String>(chapterId);
    map['image_order'] = Variable<int>(imageOrder);
    map['url'] = Variable<String>(url);
    if (!nullToAbsent || referer != null) {
      map['referer'] = Variable<String>(referer);
    }
    map['headers_json'] = Variable<String>(headersJson);
    return map;
  }

  ComicImagesCompanion toCompanion(bool nullToAbsent) {
    return ComicImagesCompanion(
      id: Value(id),
      chapterId: Value(chapterId),
      imageOrder: Value(imageOrder),
      url: Value(url),
      referer: referer == null && nullToAbsent
          ? const Value.absent()
          : Value(referer),
      headersJson: Value(headersJson),
    );
  }

  factory ComicImageRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ComicImageRow(
      id: serializer.fromJson<String>(json['id']),
      chapterId: serializer.fromJson<String>(json['chapterId']),
      imageOrder: serializer.fromJson<int>(json['imageOrder']),
      url: serializer.fromJson<String>(json['url']),
      referer: serializer.fromJson<String?>(json['referer']),
      headersJson: serializer.fromJson<String>(json['headersJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'chapterId': serializer.toJson<String>(chapterId),
      'imageOrder': serializer.toJson<int>(imageOrder),
      'url': serializer.toJson<String>(url),
      'referer': serializer.toJson<String?>(referer),
      'headersJson': serializer.toJson<String>(headersJson),
    };
  }

  ComicImageRow copyWith({
    String? id,
    String? chapterId,
    int? imageOrder,
    String? url,
    Value<String?> referer = const Value.absent(),
    String? headersJson,
  }) => ComicImageRow(
    id: id ?? this.id,
    chapterId: chapterId ?? this.chapterId,
    imageOrder: imageOrder ?? this.imageOrder,
    url: url ?? this.url,
    referer: referer.present ? referer.value : this.referer,
    headersJson: headersJson ?? this.headersJson,
  );
  ComicImageRow copyWithCompanion(ComicImagesCompanion data) {
    return ComicImageRow(
      id: data.id.present ? data.id.value : this.id,
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      imageOrder: data.imageOrder.present
          ? data.imageOrder.value
          : this.imageOrder,
      url: data.url.present ? data.url.value : this.url,
      referer: data.referer.present ? data.referer.value : this.referer,
      headersJson: data.headersJson.present
          ? data.headersJson.value
          : this.headersJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ComicImageRow(')
          ..write('id: $id, ')
          ..write('chapterId: $chapterId, ')
          ..write('imageOrder: $imageOrder, ')
          ..write('url: $url, ')
          ..write('referer: $referer, ')
          ..write('headersJson: $headersJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, chapterId, imageOrder, url, referer, headersJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ComicImageRow &&
          other.id == this.id &&
          other.chapterId == this.chapterId &&
          other.imageOrder == this.imageOrder &&
          other.url == this.url &&
          other.referer == this.referer &&
          other.headersJson == this.headersJson);
}

class ComicImagesCompanion extends UpdateCompanion<ComicImageRow> {
  final Value<String> id;
  final Value<String> chapterId;
  final Value<int> imageOrder;
  final Value<String> url;
  final Value<String?> referer;
  final Value<String> headersJson;
  final Value<int> rowid;
  const ComicImagesCompanion({
    this.id = const Value.absent(),
    this.chapterId = const Value.absent(),
    this.imageOrder = const Value.absent(),
    this.url = const Value.absent(),
    this.referer = const Value.absent(),
    this.headersJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ComicImagesCompanion.insert({
    required String id,
    required String chapterId,
    required int imageOrder,
    required String url,
    this.referer = const Value.absent(),
    this.headersJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       chapterId = Value(chapterId),
       imageOrder = Value(imageOrder),
       url = Value(url);
  static Insertable<ComicImageRow> custom({
    Expression<String>? id,
    Expression<String>? chapterId,
    Expression<int>? imageOrder,
    Expression<String>? url,
    Expression<String>? referer,
    Expression<String>? headersJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (chapterId != null) 'chapter_id': chapterId,
      if (imageOrder != null) 'image_order': imageOrder,
      if (url != null) 'url': url,
      if (referer != null) 'referer': referer,
      if (headersJson != null) 'headers_json': headersJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ComicImagesCompanion copyWith({
    Value<String>? id,
    Value<String>? chapterId,
    Value<int>? imageOrder,
    Value<String>? url,
    Value<String?>? referer,
    Value<String>? headersJson,
    Value<int>? rowid,
  }) {
    return ComicImagesCompanion(
      id: id ?? this.id,
      chapterId: chapterId ?? this.chapterId,
      imageOrder: imageOrder ?? this.imageOrder,
      url: url ?? this.url,
      referer: referer ?? this.referer,
      headersJson: headersJson ?? this.headersJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (chapterId.present) {
      map['chapter_id'] = Variable<String>(chapterId.value);
    }
    if (imageOrder.present) {
      map['image_order'] = Variable<int>(imageOrder.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (referer.present) {
      map['referer'] = Variable<String>(referer.value);
    }
    if (headersJson.present) {
      map['headers_json'] = Variable<String>(headersJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ComicImagesCompanion(')
          ..write('id: $id, ')
          ..write('chapterId: $chapterId, ')
          ..write('imageOrder: $imageOrder, ')
          ..write('url: $url, ')
          ..write('referer: $referer, ')
          ..write('headersJson: $headersJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReadingProgressTable extends ReadingProgress
    with TableInfo<$ReadingProgressTable, ReadingProgressRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _comicIdMeta = const VerificationMeta(
    'comicId',
  );
  @override
  late final GeneratedColumn<String> comicId = GeneratedColumn<String>(
    'comic_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES comics (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _chapterIdMeta = const VerificationMeta(
    'chapterId',
  );
  @override
  late final GeneratedColumn<String> chapterId = GeneratedColumn<String>(
    'chapter_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES chapters (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _lastImageIndexMeta = const VerificationMeta(
    'lastImageIndex',
  );
  @override
  late final GeneratedColumn<int> lastImageIndex = GeneratedColumn<int>(
    'last_image_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastScrollOffsetMeta = const VerificationMeta(
    'lastScrollOffset',
  );
  @override
  late final GeneratedColumn<double> lastScrollOffset = GeneratedColumn<double>(
    'last_scroll_offset',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    comicId,
    chapterId,
    lastImageIndex,
    lastScrollOffset,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReadingProgressRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('comic_id')) {
      context.handle(
        _comicIdMeta,
        comicId.isAcceptableOrUnknown(data['comic_id']!, _comicIdMeta),
      );
    } else if (isInserting) {
      context.missing(_comicIdMeta);
    }
    if (data.containsKey('chapter_id')) {
      context.handle(
        _chapterIdMeta,
        chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_chapterIdMeta);
    }
    if (data.containsKey('last_image_index')) {
      context.handle(
        _lastImageIndexMeta,
        lastImageIndex.isAcceptableOrUnknown(
          data['last_image_index']!,
          _lastImageIndexMeta,
        ),
      );
    }
    if (data.containsKey('last_scroll_offset')) {
      context.handle(
        _lastScrollOffsetMeta,
        lastScrollOffset.isAcceptableOrUnknown(
          data['last_scroll_offset']!,
          _lastScrollOffsetMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {comicId};
  @override
  ReadingProgressRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingProgressRow(
      comicId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comic_id'],
      )!,
      chapterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapter_id'],
      )!,
      lastImageIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_image_index'],
      )!,
      lastScrollOffset: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}last_scroll_offset'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ReadingProgressTable createAlias(String alias) {
    return $ReadingProgressTable(attachedDatabase, alias);
  }
}

class ReadingProgressRow extends DataClass
    implements Insertable<ReadingProgressRow> {
  final String comicId;
  final String chapterId;
  final int lastImageIndex;
  final double lastScrollOffset;
  final DateTime updatedAt;
  const ReadingProgressRow({
    required this.comicId,
    required this.chapterId,
    required this.lastImageIndex,
    required this.lastScrollOffset,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['comic_id'] = Variable<String>(comicId);
    map['chapter_id'] = Variable<String>(chapterId);
    map['last_image_index'] = Variable<int>(lastImageIndex);
    map['last_scroll_offset'] = Variable<double>(lastScrollOffset);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ReadingProgressCompanion toCompanion(bool nullToAbsent) {
    return ReadingProgressCompanion(
      comicId: Value(comicId),
      chapterId: Value(chapterId),
      lastImageIndex: Value(lastImageIndex),
      lastScrollOffset: Value(lastScrollOffset),
      updatedAt: Value(updatedAt),
    );
  }

  factory ReadingProgressRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingProgressRow(
      comicId: serializer.fromJson<String>(json['comicId']),
      chapterId: serializer.fromJson<String>(json['chapterId']),
      lastImageIndex: serializer.fromJson<int>(json['lastImageIndex']),
      lastScrollOffset: serializer.fromJson<double>(json['lastScrollOffset']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'comicId': serializer.toJson<String>(comicId),
      'chapterId': serializer.toJson<String>(chapterId),
      'lastImageIndex': serializer.toJson<int>(lastImageIndex),
      'lastScrollOffset': serializer.toJson<double>(lastScrollOffset),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ReadingProgressRow copyWith({
    String? comicId,
    String? chapterId,
    int? lastImageIndex,
    double? lastScrollOffset,
    DateTime? updatedAt,
  }) => ReadingProgressRow(
    comicId: comicId ?? this.comicId,
    chapterId: chapterId ?? this.chapterId,
    lastImageIndex: lastImageIndex ?? this.lastImageIndex,
    lastScrollOffset: lastScrollOffset ?? this.lastScrollOffset,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ReadingProgressRow copyWithCompanion(ReadingProgressCompanion data) {
    return ReadingProgressRow(
      comicId: data.comicId.present ? data.comicId.value : this.comicId,
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      lastImageIndex: data.lastImageIndex.present
          ? data.lastImageIndex.value
          : this.lastImageIndex,
      lastScrollOffset: data.lastScrollOffset.present
          ? data.lastScrollOffset.value
          : this.lastScrollOffset,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingProgressRow(')
          ..write('comicId: $comicId, ')
          ..write('chapterId: $chapterId, ')
          ..write('lastImageIndex: $lastImageIndex, ')
          ..write('lastScrollOffset: $lastScrollOffset, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    comicId,
    chapterId,
    lastImageIndex,
    lastScrollOffset,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingProgressRow &&
          other.comicId == this.comicId &&
          other.chapterId == this.chapterId &&
          other.lastImageIndex == this.lastImageIndex &&
          other.lastScrollOffset == this.lastScrollOffset &&
          other.updatedAt == this.updatedAt);
}

class ReadingProgressCompanion extends UpdateCompanion<ReadingProgressRow> {
  final Value<String> comicId;
  final Value<String> chapterId;
  final Value<int> lastImageIndex;
  final Value<double> lastScrollOffset;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ReadingProgressCompanion({
    this.comicId = const Value.absent(),
    this.chapterId = const Value.absent(),
    this.lastImageIndex = const Value.absent(),
    this.lastScrollOffset = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReadingProgressCompanion.insert({
    required String comicId,
    required String chapterId,
    this.lastImageIndex = const Value.absent(),
    this.lastScrollOffset = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : comicId = Value(comicId),
       chapterId = Value(chapterId),
       updatedAt = Value(updatedAt);
  static Insertable<ReadingProgressRow> custom({
    Expression<String>? comicId,
    Expression<String>? chapterId,
    Expression<int>? lastImageIndex,
    Expression<double>? lastScrollOffset,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (comicId != null) 'comic_id': comicId,
      if (chapterId != null) 'chapter_id': chapterId,
      if (lastImageIndex != null) 'last_image_index': lastImageIndex,
      if (lastScrollOffset != null) 'last_scroll_offset': lastScrollOffset,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReadingProgressCompanion copyWith({
    Value<String>? comicId,
    Value<String>? chapterId,
    Value<int>? lastImageIndex,
    Value<double>? lastScrollOffset,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ReadingProgressCompanion(
      comicId: comicId ?? this.comicId,
      chapterId: chapterId ?? this.chapterId,
      lastImageIndex: lastImageIndex ?? this.lastImageIndex,
      lastScrollOffset: lastScrollOffset ?? this.lastScrollOffset,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (comicId.present) {
      map['comic_id'] = Variable<String>(comicId.value);
    }
    if (chapterId.present) {
      map['chapter_id'] = Variable<String>(chapterId.value);
    }
    if (lastImageIndex.present) {
      map['last_image_index'] = Variable<int>(lastImageIndex.value);
    }
    if (lastScrollOffset.present) {
      map['last_scroll_offset'] = Variable<double>(lastScrollOffset.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingProgressCompanion(')
          ..write('comicId: $comicId, ')
          ..write('chapterId: $chapterId, ')
          ..write('lastImageIndex: $lastImageIndex, ')
          ..write('lastScrollOffset: $lastScrollOffset, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PendingReadingProgressTable extends PendingReadingProgress
    with TableInfo<$PendingReadingProgressTable, PendingReadingProgressRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingReadingProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _comicSourceIdMeta = const VerificationMeta(
    'comicSourceId',
  );
  @override
  late final GeneratedColumn<String> comicSourceId = GeneratedColumn<String>(
    'comic_source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _comicSourceUrlMeta = const VerificationMeta(
    'comicSourceUrl',
  );
  @override
  late final GeneratedColumn<String> comicSourceUrl = GeneratedColumn<String>(
    'comic_source_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterSourceUrlMeta = const VerificationMeta(
    'chapterSourceUrl',
  );
  @override
  late final GeneratedColumn<String> chapterSourceUrl = GeneratedColumn<String>(
    'chapter_source_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastImageIndexMeta = const VerificationMeta(
    'lastImageIndex',
  );
  @override
  late final GeneratedColumn<int> lastImageIndex = GeneratedColumn<int>(
    'last_image_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastScrollOffsetMeta = const VerificationMeta(
    'lastScrollOffset',
  );
  @override
  late final GeneratedColumn<double> lastScrollOffset = GeneratedColumn<double>(
    'last_scroll_offset',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    comicSourceId,
    comicSourceUrl,
    chapterSourceUrl,
    lastImageIndex,
    lastScrollOffset,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_reading_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<PendingReadingProgressRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('comic_source_id')) {
      context.handle(
        _comicSourceIdMeta,
        comicSourceId.isAcceptableOrUnknown(
          data['comic_source_id']!,
          _comicSourceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_comicSourceIdMeta);
    }
    if (data.containsKey('comic_source_url')) {
      context.handle(
        _comicSourceUrlMeta,
        comicSourceUrl.isAcceptableOrUnknown(
          data['comic_source_url']!,
          _comicSourceUrlMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_comicSourceUrlMeta);
    }
    if (data.containsKey('chapter_source_url')) {
      context.handle(
        _chapterSourceUrlMeta,
        chapterSourceUrl.isAcceptableOrUnknown(
          data['chapter_source_url']!,
          _chapterSourceUrlMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_chapterSourceUrlMeta);
    }
    if (data.containsKey('last_image_index')) {
      context.handle(
        _lastImageIndexMeta,
        lastImageIndex.isAcceptableOrUnknown(
          data['last_image_index']!,
          _lastImageIndexMeta,
        ),
      );
    }
    if (data.containsKey('last_scroll_offset')) {
      context.handle(
        _lastScrollOffsetMeta,
        lastScrollOffset.isAcceptableOrUnknown(
          data['last_scroll_offset']!,
          _lastScrollOffsetMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {comicSourceId, comicSourceUrl};
  @override
  PendingReadingProgressRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingReadingProgressRow(
      comicSourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comic_source_id'],
      )!,
      comicSourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comic_source_url'],
      )!,
      chapterSourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapter_source_url'],
      )!,
      lastImageIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_image_index'],
      )!,
      lastScrollOffset: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}last_scroll_offset'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PendingReadingProgressTable createAlias(String alias) {
    return $PendingReadingProgressTable(attachedDatabase, alias);
  }
}

class PendingReadingProgressRow extends DataClass
    implements Insertable<PendingReadingProgressRow> {
  final String comicSourceId;
  final String comicSourceUrl;
  final String chapterSourceUrl;
  final int lastImageIndex;
  final double lastScrollOffset;
  final DateTime updatedAt;
  const PendingReadingProgressRow({
    required this.comicSourceId,
    required this.comicSourceUrl,
    required this.chapterSourceUrl,
    required this.lastImageIndex,
    required this.lastScrollOffset,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['comic_source_id'] = Variable<String>(comicSourceId);
    map['comic_source_url'] = Variable<String>(comicSourceUrl);
    map['chapter_source_url'] = Variable<String>(chapterSourceUrl);
    map['last_image_index'] = Variable<int>(lastImageIndex);
    map['last_scroll_offset'] = Variable<double>(lastScrollOffset);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PendingReadingProgressCompanion toCompanion(bool nullToAbsent) {
    return PendingReadingProgressCompanion(
      comicSourceId: Value(comicSourceId),
      comicSourceUrl: Value(comicSourceUrl),
      chapterSourceUrl: Value(chapterSourceUrl),
      lastImageIndex: Value(lastImageIndex),
      lastScrollOffset: Value(lastScrollOffset),
      updatedAt: Value(updatedAt),
    );
  }

  factory PendingReadingProgressRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingReadingProgressRow(
      comicSourceId: serializer.fromJson<String>(json['comicSourceId']),
      comicSourceUrl: serializer.fromJson<String>(json['comicSourceUrl']),
      chapterSourceUrl: serializer.fromJson<String>(json['chapterSourceUrl']),
      lastImageIndex: serializer.fromJson<int>(json['lastImageIndex']),
      lastScrollOffset: serializer.fromJson<double>(json['lastScrollOffset']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'comicSourceId': serializer.toJson<String>(comicSourceId),
      'comicSourceUrl': serializer.toJson<String>(comicSourceUrl),
      'chapterSourceUrl': serializer.toJson<String>(chapterSourceUrl),
      'lastImageIndex': serializer.toJson<int>(lastImageIndex),
      'lastScrollOffset': serializer.toJson<double>(lastScrollOffset),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PendingReadingProgressRow copyWith({
    String? comicSourceId,
    String? comicSourceUrl,
    String? chapterSourceUrl,
    int? lastImageIndex,
    double? lastScrollOffset,
    DateTime? updatedAt,
  }) => PendingReadingProgressRow(
    comicSourceId: comicSourceId ?? this.comicSourceId,
    comicSourceUrl: comicSourceUrl ?? this.comicSourceUrl,
    chapterSourceUrl: chapterSourceUrl ?? this.chapterSourceUrl,
    lastImageIndex: lastImageIndex ?? this.lastImageIndex,
    lastScrollOffset: lastScrollOffset ?? this.lastScrollOffset,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PendingReadingProgressRow copyWithCompanion(
    PendingReadingProgressCompanion data,
  ) {
    return PendingReadingProgressRow(
      comicSourceId: data.comicSourceId.present
          ? data.comicSourceId.value
          : this.comicSourceId,
      comicSourceUrl: data.comicSourceUrl.present
          ? data.comicSourceUrl.value
          : this.comicSourceUrl,
      chapterSourceUrl: data.chapterSourceUrl.present
          ? data.chapterSourceUrl.value
          : this.chapterSourceUrl,
      lastImageIndex: data.lastImageIndex.present
          ? data.lastImageIndex.value
          : this.lastImageIndex,
      lastScrollOffset: data.lastScrollOffset.present
          ? data.lastScrollOffset.value
          : this.lastScrollOffset,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingReadingProgressRow(')
          ..write('comicSourceId: $comicSourceId, ')
          ..write('comicSourceUrl: $comicSourceUrl, ')
          ..write('chapterSourceUrl: $chapterSourceUrl, ')
          ..write('lastImageIndex: $lastImageIndex, ')
          ..write('lastScrollOffset: $lastScrollOffset, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    comicSourceId,
    comicSourceUrl,
    chapterSourceUrl,
    lastImageIndex,
    lastScrollOffset,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingReadingProgressRow &&
          other.comicSourceId == this.comicSourceId &&
          other.comicSourceUrl == this.comicSourceUrl &&
          other.chapterSourceUrl == this.chapterSourceUrl &&
          other.lastImageIndex == this.lastImageIndex &&
          other.lastScrollOffset == this.lastScrollOffset &&
          other.updatedAt == this.updatedAt);
}

class PendingReadingProgressCompanion
    extends UpdateCompanion<PendingReadingProgressRow> {
  final Value<String> comicSourceId;
  final Value<String> comicSourceUrl;
  final Value<String> chapterSourceUrl;
  final Value<int> lastImageIndex;
  final Value<double> lastScrollOffset;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const PendingReadingProgressCompanion({
    this.comicSourceId = const Value.absent(),
    this.comicSourceUrl = const Value.absent(),
    this.chapterSourceUrl = const Value.absent(),
    this.lastImageIndex = const Value.absent(),
    this.lastScrollOffset = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PendingReadingProgressCompanion.insert({
    required String comicSourceId,
    required String comicSourceUrl,
    required String chapterSourceUrl,
    this.lastImageIndex = const Value.absent(),
    this.lastScrollOffset = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : comicSourceId = Value(comicSourceId),
       comicSourceUrl = Value(comicSourceUrl),
       chapterSourceUrl = Value(chapterSourceUrl),
       updatedAt = Value(updatedAt);
  static Insertable<PendingReadingProgressRow> custom({
    Expression<String>? comicSourceId,
    Expression<String>? comicSourceUrl,
    Expression<String>? chapterSourceUrl,
    Expression<int>? lastImageIndex,
    Expression<double>? lastScrollOffset,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (comicSourceId != null) 'comic_source_id': comicSourceId,
      if (comicSourceUrl != null) 'comic_source_url': comicSourceUrl,
      if (chapterSourceUrl != null) 'chapter_source_url': chapterSourceUrl,
      if (lastImageIndex != null) 'last_image_index': lastImageIndex,
      if (lastScrollOffset != null) 'last_scroll_offset': lastScrollOffset,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PendingReadingProgressCompanion copyWith({
    Value<String>? comicSourceId,
    Value<String>? comicSourceUrl,
    Value<String>? chapterSourceUrl,
    Value<int>? lastImageIndex,
    Value<double>? lastScrollOffset,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return PendingReadingProgressCompanion(
      comicSourceId: comicSourceId ?? this.comicSourceId,
      comicSourceUrl: comicSourceUrl ?? this.comicSourceUrl,
      chapterSourceUrl: chapterSourceUrl ?? this.chapterSourceUrl,
      lastImageIndex: lastImageIndex ?? this.lastImageIndex,
      lastScrollOffset: lastScrollOffset ?? this.lastScrollOffset,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (comicSourceId.present) {
      map['comic_source_id'] = Variable<String>(comicSourceId.value);
    }
    if (comicSourceUrl.present) {
      map['comic_source_url'] = Variable<String>(comicSourceUrl.value);
    }
    if (chapterSourceUrl.present) {
      map['chapter_source_url'] = Variable<String>(chapterSourceUrl.value);
    }
    if (lastImageIndex.present) {
      map['last_image_index'] = Variable<int>(lastImageIndex.value);
    }
    if (lastScrollOffset.present) {
      map['last_scroll_offset'] = Variable<double>(lastScrollOffset.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingReadingProgressCompanion(')
          ..write('comicSourceId: $comicSourceId, ')
          ..write('comicSourceUrl: $comicSourceUrl, ')
          ..write('chapterSourceUrl: $chapterSourceUrl, ')
          ..write('lastImageIndex: $lastImageIndex, ')
          ..write('lastScrollOffset: $lastScrollOffset, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ComicsTable comics = $ComicsTable(this);
  late final $ChaptersTable chapters = $ChaptersTable(this);
  late final $ComicImagesTable comicImages = $ComicImagesTable(this);
  late final $ReadingProgressTable readingProgress = $ReadingProgressTable(
    this,
  );
  late final $PendingReadingProgressTable pendingReadingProgress =
      $PendingReadingProgressTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    comics,
    chapters,
    comicImages,
    readingProgress,
    pendingReadingProgress,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'comics',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('chapters', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'chapters',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('comic_images', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'comics',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('reading_progress', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'chapters',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('reading_progress', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ComicsTableCreateCompanionBuilder =
    ComicsCompanion Function({
      required String id,
      required String title,
      required String sourceUrl,
      required String sourceId,
      Value<String?> coverUrl,
      Value<bool> isArchived,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ComicsTableUpdateCompanionBuilder =
    ComicsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> sourceUrl,
      Value<String> sourceId,
      Value<String?> coverUrl,
      Value<bool> isArchived,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$ComicsTableReferences
    extends BaseReferences<_$AppDatabase, $ComicsTable, ComicRow> {
  $$ComicsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ChaptersTable, List<ChapterRow>>
  _chaptersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.chapters,
    aliasName: $_aliasNameGenerator(db.comics.id, db.chapters.comicId),
  );

  $$ChaptersTableProcessedTableManager get chaptersRefs {
    final manager = $$ChaptersTableTableManager(
      $_db,
      $_db.chapters,
    ).filter((f) => f.comicId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_chaptersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ReadingProgressTable, List<ReadingProgressRow>>
  _readingProgressRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.readingProgress,
    aliasName: $_aliasNameGenerator(db.comics.id, db.readingProgress.comicId),
  );

  $$ReadingProgressTableProcessedTableManager get readingProgressRefs {
    final manager = $$ReadingProgressTableTableManager(
      $_db,
      $_db.readingProgress,
    ).filter((f) => f.comicId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _readingProgressRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ComicsTableFilterComposer
    extends Composer<_$AppDatabase, $ComicsTable> {
  $$ComicsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverUrl => $composableBuilder(
    column: $table.coverUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> chaptersRefs(
    Expression<bool> Function($$ChaptersTableFilterComposer f) f,
  ) {
    final $$ChaptersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.chapters,
      getReferencedColumn: (t) => t.comicId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChaptersTableFilterComposer(
            $db: $db,
            $table: $db.chapters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> readingProgressRefs(
    Expression<bool> Function($$ReadingProgressTableFilterComposer f) f,
  ) {
    final $$ReadingProgressTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.readingProgress,
      getReferencedColumn: (t) => t.comicId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReadingProgressTableFilterComposer(
            $db: $db,
            $table: $db.readingProgress,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ComicsTableOrderingComposer
    extends Composer<_$AppDatabase, $ComicsTable> {
  $$ComicsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverUrl => $composableBuilder(
    column: $table.coverUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ComicsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ComicsTable> {
  $$ComicsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get sourceUrl =>
      $composableBuilder(column: $table.sourceUrl, builder: (column) => column);

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get coverUrl =>
      $composableBuilder(column: $table.coverUrl, builder: (column) => column);

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> chaptersRefs<T extends Object>(
    Expression<T> Function($$ChaptersTableAnnotationComposer a) f,
  ) {
    final $$ChaptersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.chapters,
      getReferencedColumn: (t) => t.comicId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChaptersTableAnnotationComposer(
            $db: $db,
            $table: $db.chapters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> readingProgressRefs<T extends Object>(
    Expression<T> Function($$ReadingProgressTableAnnotationComposer a) f,
  ) {
    final $$ReadingProgressTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.readingProgress,
      getReferencedColumn: (t) => t.comicId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReadingProgressTableAnnotationComposer(
            $db: $db,
            $table: $db.readingProgress,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ComicsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ComicsTable,
          ComicRow,
          $$ComicsTableFilterComposer,
          $$ComicsTableOrderingComposer,
          $$ComicsTableAnnotationComposer,
          $$ComicsTableCreateCompanionBuilder,
          $$ComicsTableUpdateCompanionBuilder,
          (ComicRow, $$ComicsTableReferences),
          ComicRow,
          PrefetchHooks Function({bool chaptersRefs, bool readingProgressRefs})
        > {
  $$ComicsTableTableManager(_$AppDatabase db, $ComicsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ComicsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ComicsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ComicsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> sourceUrl = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<String?> coverUrl = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ComicsCompanion(
                id: id,
                title: title,
                sourceUrl: sourceUrl,
                sourceId: sourceId,
                coverUrl: coverUrl,
                isArchived: isArchived,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String sourceUrl,
                required String sourceId,
                Value<String?> coverUrl = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ComicsCompanion.insert(
                id: id,
                title: title,
                sourceUrl: sourceUrl,
                sourceId: sourceId,
                coverUrl: coverUrl,
                isArchived: isArchived,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$ComicsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({chaptersRefs = false, readingProgressRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (chaptersRefs) db.chapters,
                    if (readingProgressRefs) db.readingProgress,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (chaptersRefs)
                        await $_getPrefetchedData<
                          ComicRow,
                          $ComicsTable,
                          ChapterRow
                        >(
                          currentTable: table,
                          referencedTable: $$ComicsTableReferences
                              ._chaptersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ComicsTableReferences(
                                db,
                                table,
                                p0,
                              ).chaptersRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.comicId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (readingProgressRefs)
                        await $_getPrefetchedData<
                          ComicRow,
                          $ComicsTable,
                          ReadingProgressRow
                        >(
                          currentTable: table,
                          referencedTable: $$ComicsTableReferences
                              ._readingProgressRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ComicsTableReferences(
                                db,
                                table,
                                p0,
                              ).readingProgressRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.comicId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ComicsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ComicsTable,
      ComicRow,
      $$ComicsTableFilterComposer,
      $$ComicsTableOrderingComposer,
      $$ComicsTableAnnotationComposer,
      $$ComicsTableCreateCompanionBuilder,
      $$ComicsTableUpdateCompanionBuilder,
      (ComicRow, $$ComicsTableReferences),
      ComicRow,
      PrefetchHooks Function({bool chaptersRefs, bool readingProgressRefs})
    >;
typedef $$ChaptersTableCreateCompanionBuilder =
    ChaptersCompanion Function({
      required String id,
      required String comicId,
      required String title,
      required String sourceUrl,
      required int chapterOrder,
      Value<String> parseStatus,
      Value<DateTime?> parsedAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$ChaptersTableUpdateCompanionBuilder =
    ChaptersCompanion Function({
      Value<String> id,
      Value<String> comicId,
      Value<String> title,
      Value<String> sourceUrl,
      Value<int> chapterOrder,
      Value<String> parseStatus,
      Value<DateTime?> parsedAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$ChaptersTableReferences
    extends BaseReferences<_$AppDatabase, $ChaptersTable, ChapterRow> {
  $$ChaptersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ComicsTable _comicIdTable(_$AppDatabase db) => db.comics.createAlias(
    $_aliasNameGenerator(db.chapters.comicId, db.comics.id),
  );

  $$ComicsTableProcessedTableManager get comicId {
    final $_column = $_itemColumn<String>('comic_id')!;

    final manager = $$ComicsTableTableManager(
      $_db,
      $_db.comics,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_comicIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ComicImagesTable, List<ComicImageRow>>
  _comicImagesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.comicImages,
    aliasName: $_aliasNameGenerator(db.chapters.id, db.comicImages.chapterId),
  );

  $$ComicImagesTableProcessedTableManager get comicImagesRefs {
    final manager = $$ComicImagesTableTableManager(
      $_db,
      $_db.comicImages,
    ).filter((f) => f.chapterId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_comicImagesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ReadingProgressTable, List<ReadingProgressRow>>
  _readingProgressRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.readingProgress,
    aliasName: $_aliasNameGenerator(
      db.chapters.id,
      db.readingProgress.chapterId,
    ),
  );

  $$ReadingProgressTableProcessedTableManager get readingProgressRefs {
    final manager = $$ReadingProgressTableTableManager(
      $_db,
      $_db.readingProgress,
    ).filter((f) => f.chapterId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _readingProgressRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ChaptersTableFilterComposer
    extends Composer<_$AppDatabase, $ChaptersTable> {
  $$ChaptersTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapterOrder => $composableBuilder(
    column: $table.chapterOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parseStatus => $composableBuilder(
    column: $table.parseStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get parsedAt => $composableBuilder(
    column: $table.parsedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ComicsTableFilterComposer get comicId {
    final $$ComicsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comicId,
      referencedTable: $db.comics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComicsTableFilterComposer(
            $db: $db,
            $table: $db.comics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> comicImagesRefs(
    Expression<bool> Function($$ComicImagesTableFilterComposer f) f,
  ) {
    final $$ComicImagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.comicImages,
      getReferencedColumn: (t) => t.chapterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComicImagesTableFilterComposer(
            $db: $db,
            $table: $db.comicImages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> readingProgressRefs(
    Expression<bool> Function($$ReadingProgressTableFilterComposer f) f,
  ) {
    final $$ReadingProgressTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.readingProgress,
      getReferencedColumn: (t) => t.chapterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReadingProgressTableFilterComposer(
            $db: $db,
            $table: $db.readingProgress,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ChaptersTableOrderingComposer
    extends Composer<_$AppDatabase, $ChaptersTable> {
  $$ChaptersTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapterOrder => $composableBuilder(
    column: $table.chapterOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parseStatus => $composableBuilder(
    column: $table.parseStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get parsedAt => $composableBuilder(
    column: $table.parsedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ComicsTableOrderingComposer get comicId {
    final $$ComicsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comicId,
      referencedTable: $db.comics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComicsTableOrderingComposer(
            $db: $db,
            $table: $db.comics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChaptersTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChaptersTable> {
  $$ChaptersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get sourceUrl =>
      $composableBuilder(column: $table.sourceUrl, builder: (column) => column);

  GeneratedColumn<int> get chapterOrder => $composableBuilder(
    column: $table.chapterOrder,
    builder: (column) => column,
  );

  GeneratedColumn<String> get parseStatus => $composableBuilder(
    column: $table.parseStatus,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get parsedAt =>
      $composableBuilder(column: $table.parsedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ComicsTableAnnotationComposer get comicId {
    final $$ComicsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comicId,
      referencedTable: $db.comics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComicsTableAnnotationComposer(
            $db: $db,
            $table: $db.comics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> comicImagesRefs<T extends Object>(
    Expression<T> Function($$ComicImagesTableAnnotationComposer a) f,
  ) {
    final $$ComicImagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.comicImages,
      getReferencedColumn: (t) => t.chapterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComicImagesTableAnnotationComposer(
            $db: $db,
            $table: $db.comicImages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> readingProgressRefs<T extends Object>(
    Expression<T> Function($$ReadingProgressTableAnnotationComposer a) f,
  ) {
    final $$ReadingProgressTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.readingProgress,
      getReferencedColumn: (t) => t.chapterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReadingProgressTableAnnotationComposer(
            $db: $db,
            $table: $db.readingProgress,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ChaptersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChaptersTable,
          ChapterRow,
          $$ChaptersTableFilterComposer,
          $$ChaptersTableOrderingComposer,
          $$ChaptersTableAnnotationComposer,
          $$ChaptersTableCreateCompanionBuilder,
          $$ChaptersTableUpdateCompanionBuilder,
          (ChapterRow, $$ChaptersTableReferences),
          ChapterRow,
          PrefetchHooks Function({
            bool comicId,
            bool comicImagesRefs,
            bool readingProgressRefs,
          })
        > {
  $$ChaptersTableTableManager(_$AppDatabase db, $ChaptersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChaptersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChaptersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChaptersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> comicId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> sourceUrl = const Value.absent(),
                Value<int> chapterOrder = const Value.absent(),
                Value<String> parseStatus = const Value.absent(),
                Value<DateTime?> parsedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChaptersCompanion(
                id: id,
                comicId: comicId,
                title: title,
                sourceUrl: sourceUrl,
                chapterOrder: chapterOrder,
                parseStatus: parseStatus,
                parsedAt: parsedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String comicId,
                required String title,
                required String sourceUrl,
                required int chapterOrder,
                Value<String> parseStatus = const Value.absent(),
                Value<DateTime?> parsedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChaptersCompanion.insert(
                id: id,
                comicId: comicId,
                title: title,
                sourceUrl: sourceUrl,
                chapterOrder: chapterOrder,
                parseStatus: parseStatus,
                parsedAt: parsedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ChaptersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                comicId = false,
                comicImagesRefs = false,
                readingProgressRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (comicImagesRefs) db.comicImages,
                    if (readingProgressRefs) db.readingProgress,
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
                        if (comicId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.comicId,
                                    referencedTable: $$ChaptersTableReferences
                                        ._comicIdTable(db),
                                    referencedColumn: $$ChaptersTableReferences
                                        ._comicIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (comicImagesRefs)
                        await $_getPrefetchedData<
                          ChapterRow,
                          $ChaptersTable,
                          ComicImageRow
                        >(
                          currentTable: table,
                          referencedTable: $$ChaptersTableReferences
                              ._comicImagesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChaptersTableReferences(
                                db,
                                table,
                                p0,
                              ).comicImagesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.chapterId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (readingProgressRefs)
                        await $_getPrefetchedData<
                          ChapterRow,
                          $ChaptersTable,
                          ReadingProgressRow
                        >(
                          currentTable: table,
                          referencedTable: $$ChaptersTableReferences
                              ._readingProgressRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChaptersTableReferences(
                                db,
                                table,
                                p0,
                              ).readingProgressRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.chapterId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ChaptersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChaptersTable,
      ChapterRow,
      $$ChaptersTableFilterComposer,
      $$ChaptersTableOrderingComposer,
      $$ChaptersTableAnnotationComposer,
      $$ChaptersTableCreateCompanionBuilder,
      $$ChaptersTableUpdateCompanionBuilder,
      (ChapterRow, $$ChaptersTableReferences),
      ChapterRow,
      PrefetchHooks Function({
        bool comicId,
        bool comicImagesRefs,
        bool readingProgressRefs,
      })
    >;
typedef $$ComicImagesTableCreateCompanionBuilder =
    ComicImagesCompanion Function({
      required String id,
      required String chapterId,
      required int imageOrder,
      required String url,
      Value<String?> referer,
      Value<String> headersJson,
      Value<int> rowid,
    });
typedef $$ComicImagesTableUpdateCompanionBuilder =
    ComicImagesCompanion Function({
      Value<String> id,
      Value<String> chapterId,
      Value<int> imageOrder,
      Value<String> url,
      Value<String?> referer,
      Value<String> headersJson,
      Value<int> rowid,
    });

final class $$ComicImagesTableReferences
    extends BaseReferences<_$AppDatabase, $ComicImagesTable, ComicImageRow> {
  $$ComicImagesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ChaptersTable _chapterIdTable(_$AppDatabase db) =>
      db.chapters.createAlias(
        $_aliasNameGenerator(db.comicImages.chapterId, db.chapters.id),
      );

  $$ChaptersTableProcessedTableManager get chapterId {
    final $_column = $_itemColumn<String>('chapter_id')!;

    final manager = $$ChaptersTableTableManager(
      $_db,
      $_db.chapters,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_chapterIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ComicImagesTableFilterComposer
    extends Composer<_$AppDatabase, $ComicImagesTable> {
  $$ComicImagesTableFilterComposer({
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

  ColumnFilters<int> get imageOrder => $composableBuilder(
    column: $table.imageOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referer => $composableBuilder(
    column: $table.referer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get headersJson => $composableBuilder(
    column: $table.headersJson,
    builder: (column) => ColumnFilters(column),
  );

  $$ChaptersTableFilterComposer get chapterId {
    final $$ChaptersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chapterId,
      referencedTable: $db.chapters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChaptersTableFilterComposer(
            $db: $db,
            $table: $db.chapters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ComicImagesTableOrderingComposer
    extends Composer<_$AppDatabase, $ComicImagesTable> {
  $$ComicImagesTableOrderingComposer({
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

  ColumnOrderings<int> get imageOrder => $composableBuilder(
    column: $table.imageOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referer => $composableBuilder(
    column: $table.referer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get headersJson => $composableBuilder(
    column: $table.headersJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$ChaptersTableOrderingComposer get chapterId {
    final $$ChaptersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chapterId,
      referencedTable: $db.chapters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChaptersTableOrderingComposer(
            $db: $db,
            $table: $db.chapters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ComicImagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ComicImagesTable> {
  $$ComicImagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get imageOrder => $composableBuilder(
    column: $table.imageOrder,
    builder: (column) => column,
  );

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get referer =>
      $composableBuilder(column: $table.referer, builder: (column) => column);

  GeneratedColumn<String> get headersJson => $composableBuilder(
    column: $table.headersJson,
    builder: (column) => column,
  );

  $$ChaptersTableAnnotationComposer get chapterId {
    final $$ChaptersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chapterId,
      referencedTable: $db.chapters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChaptersTableAnnotationComposer(
            $db: $db,
            $table: $db.chapters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ComicImagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ComicImagesTable,
          ComicImageRow,
          $$ComicImagesTableFilterComposer,
          $$ComicImagesTableOrderingComposer,
          $$ComicImagesTableAnnotationComposer,
          $$ComicImagesTableCreateCompanionBuilder,
          $$ComicImagesTableUpdateCompanionBuilder,
          (ComicImageRow, $$ComicImagesTableReferences),
          ComicImageRow,
          PrefetchHooks Function({bool chapterId})
        > {
  $$ComicImagesTableTableManager(_$AppDatabase db, $ComicImagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ComicImagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ComicImagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ComicImagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> chapterId = const Value.absent(),
                Value<int> imageOrder = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<String?> referer = const Value.absent(),
                Value<String> headersJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ComicImagesCompanion(
                id: id,
                chapterId: chapterId,
                imageOrder: imageOrder,
                url: url,
                referer: referer,
                headersJson: headersJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String chapterId,
                required int imageOrder,
                required String url,
                Value<String?> referer = const Value.absent(),
                Value<String> headersJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ComicImagesCompanion.insert(
                id: id,
                chapterId: chapterId,
                imageOrder: imageOrder,
                url: url,
                referer: referer,
                headersJson: headersJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ComicImagesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({chapterId = false}) {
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
                    if (chapterId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.chapterId,
                                referencedTable: $$ComicImagesTableReferences
                                    ._chapterIdTable(db),
                                referencedColumn: $$ComicImagesTableReferences
                                    ._chapterIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$ComicImagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ComicImagesTable,
      ComicImageRow,
      $$ComicImagesTableFilterComposer,
      $$ComicImagesTableOrderingComposer,
      $$ComicImagesTableAnnotationComposer,
      $$ComicImagesTableCreateCompanionBuilder,
      $$ComicImagesTableUpdateCompanionBuilder,
      (ComicImageRow, $$ComicImagesTableReferences),
      ComicImageRow,
      PrefetchHooks Function({bool chapterId})
    >;
typedef $$ReadingProgressTableCreateCompanionBuilder =
    ReadingProgressCompanion Function({
      required String comicId,
      required String chapterId,
      Value<int> lastImageIndex,
      Value<double> lastScrollOffset,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ReadingProgressTableUpdateCompanionBuilder =
    ReadingProgressCompanion Function({
      Value<String> comicId,
      Value<String> chapterId,
      Value<int> lastImageIndex,
      Value<double> lastScrollOffset,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$ReadingProgressTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ReadingProgressTable,
          ReadingProgressRow
        > {
  $$ReadingProgressTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ComicsTable _comicIdTable(_$AppDatabase db) => db.comics.createAlias(
    $_aliasNameGenerator(db.readingProgress.comicId, db.comics.id),
  );

  $$ComicsTableProcessedTableManager get comicId {
    final $_column = $_itemColumn<String>('comic_id')!;

    final manager = $$ComicsTableTableManager(
      $_db,
      $_db.comics,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_comicIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ChaptersTable _chapterIdTable(_$AppDatabase db) =>
      db.chapters.createAlias(
        $_aliasNameGenerator(db.readingProgress.chapterId, db.chapters.id),
      );

  $$ChaptersTableProcessedTableManager get chapterId {
    final $_column = $_itemColumn<String>('chapter_id')!;

    final manager = $$ChaptersTableTableManager(
      $_db,
      $_db.chapters,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_chapterIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReadingProgressTableFilterComposer
    extends Composer<_$AppDatabase, $ReadingProgressTable> {
  $$ReadingProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get lastImageIndex => $composableBuilder(
    column: $table.lastImageIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lastScrollOffset => $composableBuilder(
    column: $table.lastScrollOffset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ComicsTableFilterComposer get comicId {
    final $$ComicsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comicId,
      referencedTable: $db.comics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComicsTableFilterComposer(
            $db: $db,
            $table: $db.comics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ChaptersTableFilterComposer get chapterId {
    final $$ChaptersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chapterId,
      referencedTable: $db.chapters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChaptersTableFilterComposer(
            $db: $db,
            $table: $db.chapters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $ReadingProgressTable> {
  $$ReadingProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get lastImageIndex => $composableBuilder(
    column: $table.lastImageIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lastScrollOffset => $composableBuilder(
    column: $table.lastScrollOffset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ComicsTableOrderingComposer get comicId {
    final $$ComicsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comicId,
      referencedTable: $db.comics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComicsTableOrderingComposer(
            $db: $db,
            $table: $db.comics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ChaptersTableOrderingComposer get chapterId {
    final $$ChaptersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chapterId,
      referencedTable: $db.chapters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChaptersTableOrderingComposer(
            $db: $db,
            $table: $db.chapters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReadingProgressTable> {
  $$ReadingProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get lastImageIndex => $composableBuilder(
    column: $table.lastImageIndex,
    builder: (column) => column,
  );

  GeneratedColumn<double> get lastScrollOffset => $composableBuilder(
    column: $table.lastScrollOffset,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ComicsTableAnnotationComposer get comicId {
    final $$ComicsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comicId,
      referencedTable: $db.comics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComicsTableAnnotationComposer(
            $db: $db,
            $table: $db.comics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ChaptersTableAnnotationComposer get chapterId {
    final $$ChaptersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chapterId,
      referencedTable: $db.chapters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChaptersTableAnnotationComposer(
            $db: $db,
            $table: $db.chapters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingProgressTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReadingProgressTable,
          ReadingProgressRow,
          $$ReadingProgressTableFilterComposer,
          $$ReadingProgressTableOrderingComposer,
          $$ReadingProgressTableAnnotationComposer,
          $$ReadingProgressTableCreateCompanionBuilder,
          $$ReadingProgressTableUpdateCompanionBuilder,
          (ReadingProgressRow, $$ReadingProgressTableReferences),
          ReadingProgressRow,
          PrefetchHooks Function({bool comicId, bool chapterId})
        > {
  $$ReadingProgressTableTableManager(
    _$AppDatabase db,
    $ReadingProgressTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadingProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadingProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> comicId = const Value.absent(),
                Value<String> chapterId = const Value.absent(),
                Value<int> lastImageIndex = const Value.absent(),
                Value<double> lastScrollOffset = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReadingProgressCompanion(
                comicId: comicId,
                chapterId: chapterId,
                lastImageIndex: lastImageIndex,
                lastScrollOffset: lastScrollOffset,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String comicId,
                required String chapterId,
                Value<int> lastImageIndex = const Value.absent(),
                Value<double> lastScrollOffset = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ReadingProgressCompanion.insert(
                comicId: comicId,
                chapterId: chapterId,
                lastImageIndex: lastImageIndex,
                lastScrollOffset: lastScrollOffset,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ReadingProgressTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({comicId = false, chapterId = false}) {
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
                    if (comicId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.comicId,
                                referencedTable:
                                    $$ReadingProgressTableReferences
                                        ._comicIdTable(db),
                                referencedColumn:
                                    $$ReadingProgressTableReferences
                                        ._comicIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (chapterId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.chapterId,
                                referencedTable:
                                    $$ReadingProgressTableReferences
                                        ._chapterIdTable(db),
                                referencedColumn:
                                    $$ReadingProgressTableReferences
                                        ._chapterIdTable(db)
                                        .id,
                              )
                              as T;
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

typedef $$ReadingProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReadingProgressTable,
      ReadingProgressRow,
      $$ReadingProgressTableFilterComposer,
      $$ReadingProgressTableOrderingComposer,
      $$ReadingProgressTableAnnotationComposer,
      $$ReadingProgressTableCreateCompanionBuilder,
      $$ReadingProgressTableUpdateCompanionBuilder,
      (ReadingProgressRow, $$ReadingProgressTableReferences),
      ReadingProgressRow,
      PrefetchHooks Function({bool comicId, bool chapterId})
    >;
typedef $$PendingReadingProgressTableCreateCompanionBuilder =
    PendingReadingProgressCompanion Function({
      required String comicSourceId,
      required String comicSourceUrl,
      required String chapterSourceUrl,
      Value<int> lastImageIndex,
      Value<double> lastScrollOffset,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$PendingReadingProgressTableUpdateCompanionBuilder =
    PendingReadingProgressCompanion Function({
      Value<String> comicSourceId,
      Value<String> comicSourceUrl,
      Value<String> chapterSourceUrl,
      Value<int> lastImageIndex,
      Value<double> lastScrollOffset,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$PendingReadingProgressTableFilterComposer
    extends Composer<_$AppDatabase, $PendingReadingProgressTable> {
  $$PendingReadingProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get comicSourceId => $composableBuilder(
    column: $table.comicSourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get comicSourceUrl => $composableBuilder(
    column: $table.comicSourceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chapterSourceUrl => $composableBuilder(
    column: $table.chapterSourceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastImageIndex => $composableBuilder(
    column: $table.lastImageIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lastScrollOffset => $composableBuilder(
    column: $table.lastScrollOffset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PendingReadingProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $PendingReadingProgressTable> {
  $$PendingReadingProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get comicSourceId => $composableBuilder(
    column: $table.comicSourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get comicSourceUrl => $composableBuilder(
    column: $table.comicSourceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chapterSourceUrl => $composableBuilder(
    column: $table.chapterSourceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastImageIndex => $composableBuilder(
    column: $table.lastImageIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lastScrollOffset => $composableBuilder(
    column: $table.lastScrollOffset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PendingReadingProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $PendingReadingProgressTable> {
  $$PendingReadingProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get comicSourceId => $composableBuilder(
    column: $table.comicSourceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get comicSourceUrl => $composableBuilder(
    column: $table.comicSourceUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get chapterSourceUrl => $composableBuilder(
    column: $table.chapterSourceUrl,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastImageIndex => $composableBuilder(
    column: $table.lastImageIndex,
    builder: (column) => column,
  );

  GeneratedColumn<double> get lastScrollOffset => $composableBuilder(
    column: $table.lastScrollOffset,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PendingReadingProgressTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PendingReadingProgressTable,
          PendingReadingProgressRow,
          $$PendingReadingProgressTableFilterComposer,
          $$PendingReadingProgressTableOrderingComposer,
          $$PendingReadingProgressTableAnnotationComposer,
          $$PendingReadingProgressTableCreateCompanionBuilder,
          $$PendingReadingProgressTableUpdateCompanionBuilder,
          (
            PendingReadingProgressRow,
            BaseReferences<
              _$AppDatabase,
              $PendingReadingProgressTable,
              PendingReadingProgressRow
            >,
          ),
          PendingReadingProgressRow,
          PrefetchHooks Function()
        > {
  $$PendingReadingProgressTableTableManager(
    _$AppDatabase db,
    $PendingReadingProgressTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendingReadingProgressTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$PendingReadingProgressTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PendingReadingProgressTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> comicSourceId = const Value.absent(),
                Value<String> comicSourceUrl = const Value.absent(),
                Value<String> chapterSourceUrl = const Value.absent(),
                Value<int> lastImageIndex = const Value.absent(),
                Value<double> lastScrollOffset = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingReadingProgressCompanion(
                comicSourceId: comicSourceId,
                comicSourceUrl: comicSourceUrl,
                chapterSourceUrl: chapterSourceUrl,
                lastImageIndex: lastImageIndex,
                lastScrollOffset: lastScrollOffset,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String comicSourceId,
                required String comicSourceUrl,
                required String chapterSourceUrl,
                Value<int> lastImageIndex = const Value.absent(),
                Value<double> lastScrollOffset = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => PendingReadingProgressCompanion.insert(
                comicSourceId: comicSourceId,
                comicSourceUrl: comicSourceUrl,
                chapterSourceUrl: chapterSourceUrl,
                lastImageIndex: lastImageIndex,
                lastScrollOffset: lastScrollOffset,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PendingReadingProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PendingReadingProgressTable,
      PendingReadingProgressRow,
      $$PendingReadingProgressTableFilterComposer,
      $$PendingReadingProgressTableOrderingComposer,
      $$PendingReadingProgressTableAnnotationComposer,
      $$PendingReadingProgressTableCreateCompanionBuilder,
      $$PendingReadingProgressTableUpdateCompanionBuilder,
      (
        PendingReadingProgressRow,
        BaseReferences<
          _$AppDatabase,
          $PendingReadingProgressTable,
          PendingReadingProgressRow
        >,
      ),
      PendingReadingProgressRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ComicsTableTableManager get comics =>
      $$ComicsTableTableManager(_db, _db.comics);
  $$ChaptersTableTableManager get chapters =>
      $$ChaptersTableTableManager(_db, _db.chapters);
  $$ComicImagesTableTableManager get comicImages =>
      $$ComicImagesTableTableManager(_db, _db.comicImages);
  $$ReadingProgressTableTableManager get readingProgress =>
      $$ReadingProgressTableTableManager(_db, _db.readingProgress);
  $$PendingReadingProgressTableTableManager get pendingReadingProgress =>
      $$PendingReadingProgressTableTableManager(
        _db,
        _db.pendingReadingProgress,
      );
}
