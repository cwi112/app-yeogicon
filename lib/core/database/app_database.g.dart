// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $GifticonsTable extends Gifticons
    with TableInfo<$GifticonsTable, GifticonRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GifticonsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shopMeta = const VerificationMeta('shop');
  @override
  late final GeneratedColumn<String> shop = GeneratedColumn<String>(
    'shop',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _barcodeMeta = const VerificationMeta(
    'barcode',
  );
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
    'barcode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<BarcodeFormat, String>
  barcodeFormat = GeneratedColumn<String>(
    'barcode_format',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: Constant(BarcodeFormat.code128.name),
  ).withConverter<BarcodeFormat>($GifticonsTable.$converterbarcodeFormat);
  @override
  late final GeneratedColumnWithTypeConverter<GifticonCategory, String>
  category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: Constant(GifticonCategory.other.name),
  ).withConverter<GifticonCategory>($GifticonsTable.$convertercategory);
  @override
  late final GeneratedColumnWithTypeConverter<GifticonStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(GifticonStatus.available.name),
      ).withConverter<GifticonStatus>($GifticonsTable.$converterstatus);
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<DateTime> expiresAt = GeneratedColumn<DateTime>(
    'expires_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _registeredAtMeta = const VerificationMeta(
    'registeredAt',
  );
  @override
  late final GeneratedColumn<DateTime> registeredAt = GeneratedColumn<DateTime>(
    'registered_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usedAtMeta = const VerificationMeta('usedAt');
  @override
  late final GeneratedColumn<DateTime> usedAt = GeneratedColumn<DateTime>(
    'used_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imagePathMeta = const VerificationMeta(
    'imagePath',
  );
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
    'image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _memoMeta = const VerificationMeta('memo');
  @override
  late final GeneratedColumn<String> memo = GeneratedColumn<String>(
    'memo',
    aliasedName,
    true,
    type: DriftSqlType.string,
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    shop,
    name,
    barcode,
    barcodeFormat,
    category,
    status,
    expiresAt,
    registeredAt,
    usedAt,
    imagePath,
    amount,
    memo,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'gifticons';
  @override
  VerificationContext validateIntegrity(
    Insertable<GifticonRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('shop')) {
      context.handle(
        _shopMeta,
        shop.isAcceptableOrUnknown(data['shop']!, _shopMeta),
      );
    } else if (isInserting) {
      context.missing(_shopMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('barcode')) {
      context.handle(
        _barcodeMeta,
        barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta),
      );
    } else if (isInserting) {
      context.missing(_barcodeMeta);
    }
    if (data.containsKey('expires_at')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta),
      );
    } else if (isInserting) {
      context.missing(_expiresAtMeta);
    }
    if (data.containsKey('registered_at')) {
      context.handle(
        _registeredAtMeta,
        registeredAt.isAcceptableOrUnknown(
          data['registered_at']!,
          _registeredAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_registeredAtMeta);
    }
    if (data.containsKey('used_at')) {
      context.handle(
        _usedAtMeta,
        usedAt.isAcceptableOrUnknown(data['used_at']!, _usedAtMeta),
      );
    }
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    if (data.containsKey('memo')) {
      context.handle(
        _memoMeta,
        memo.isAcceptableOrUnknown(data['memo']!, _memoMeta),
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GifticonRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GifticonRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      shop: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shop'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      barcode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barcode'],
      )!,
      barcodeFormat: $GifticonsTable.$converterbarcodeFormat.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}barcode_format'],
        )!,
      ),
      category: $GifticonsTable.$convertercategory.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}category'],
        )!,
      ),
      status: $GifticonsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expires_at'],
      )!,
      registeredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}registered_at'],
      )!,
      usedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}used_at'],
      ),
      imagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_path'],
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      ),
      memo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}memo'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $GifticonsTable createAlias(String alias) {
    return $GifticonsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<BarcodeFormat, String, String>
  $converterbarcodeFormat = const EnumNameConverter<BarcodeFormat>(
    BarcodeFormat.values,
  );
  static JsonTypeConverter2<GifticonCategory, String, String>
  $convertercategory = const EnumNameConverter<GifticonCategory>(
    GifticonCategory.values,
  );
  static JsonTypeConverter2<GifticonStatus, String, String> $converterstatus =
      const EnumNameConverter<GifticonStatus>(GifticonStatus.values);
}

class GifticonRow extends DataClass implements Insertable<GifticonRow> {
  final String id;
  final String shop;
  final String name;
  final String barcode;
  final BarcodeFormat barcodeFormat;
  final GifticonCategory category;
  final GifticonStatus status;
  final DateTime expiresAt;
  final DateTime registeredAt;
  final DateTime? usedAt;
  final String? imagePath;
  final int? amount;
  final String? memo;
  final DateTime updatedAt;
  const GifticonRow({
    required this.id,
    required this.shop,
    required this.name,
    required this.barcode,
    required this.barcodeFormat,
    required this.category,
    required this.status,
    required this.expiresAt,
    required this.registeredAt,
    this.usedAt,
    this.imagePath,
    this.amount,
    this.memo,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['shop'] = Variable<String>(shop);
    map['name'] = Variable<String>(name);
    map['barcode'] = Variable<String>(barcode);
    {
      map['barcode_format'] = Variable<String>(
        $GifticonsTable.$converterbarcodeFormat.toSql(barcodeFormat),
      );
    }
    {
      map['category'] = Variable<String>(
        $GifticonsTable.$convertercategory.toSql(category),
      );
    }
    {
      map['status'] = Variable<String>(
        $GifticonsTable.$converterstatus.toSql(status),
      );
    }
    map['expires_at'] = Variable<DateTime>(expiresAt);
    map['registered_at'] = Variable<DateTime>(registeredAt);
    if (!nullToAbsent || usedAt != null) {
      map['used_at'] = Variable<DateTime>(usedAt);
    }
    if (!nullToAbsent || imagePath != null) {
      map['image_path'] = Variable<String>(imagePath);
    }
    if (!nullToAbsent || amount != null) {
      map['amount'] = Variable<int>(amount);
    }
    if (!nullToAbsent || memo != null) {
      map['memo'] = Variable<String>(memo);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  GifticonsCompanion toCompanion(bool nullToAbsent) {
    return GifticonsCompanion(
      id: Value(id),
      shop: Value(shop),
      name: Value(name),
      barcode: Value(barcode),
      barcodeFormat: Value(barcodeFormat),
      category: Value(category),
      status: Value(status),
      expiresAt: Value(expiresAt),
      registeredAt: Value(registeredAt),
      usedAt: usedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(usedAt),
      imagePath: imagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(imagePath),
      amount: amount == null && nullToAbsent
          ? const Value.absent()
          : Value(amount),
      memo: memo == null && nullToAbsent ? const Value.absent() : Value(memo),
      updatedAt: Value(updatedAt),
    );
  }

  factory GifticonRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GifticonRow(
      id: serializer.fromJson<String>(json['id']),
      shop: serializer.fromJson<String>(json['shop']),
      name: serializer.fromJson<String>(json['name']),
      barcode: serializer.fromJson<String>(json['barcode']),
      barcodeFormat: $GifticonsTable.$converterbarcodeFormat.fromJson(
        serializer.fromJson<String>(json['barcodeFormat']),
      ),
      category: $GifticonsTable.$convertercategory.fromJson(
        serializer.fromJson<String>(json['category']),
      ),
      status: $GifticonsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      expiresAt: serializer.fromJson<DateTime>(json['expiresAt']),
      registeredAt: serializer.fromJson<DateTime>(json['registeredAt']),
      usedAt: serializer.fromJson<DateTime?>(json['usedAt']),
      imagePath: serializer.fromJson<String?>(json['imagePath']),
      amount: serializer.fromJson<int?>(json['amount']),
      memo: serializer.fromJson<String?>(json['memo']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'shop': serializer.toJson<String>(shop),
      'name': serializer.toJson<String>(name),
      'barcode': serializer.toJson<String>(barcode),
      'barcodeFormat': serializer.toJson<String>(
        $GifticonsTable.$converterbarcodeFormat.toJson(barcodeFormat),
      ),
      'category': serializer.toJson<String>(
        $GifticonsTable.$convertercategory.toJson(category),
      ),
      'status': serializer.toJson<String>(
        $GifticonsTable.$converterstatus.toJson(status),
      ),
      'expiresAt': serializer.toJson<DateTime>(expiresAt),
      'registeredAt': serializer.toJson<DateTime>(registeredAt),
      'usedAt': serializer.toJson<DateTime?>(usedAt),
      'imagePath': serializer.toJson<String?>(imagePath),
      'amount': serializer.toJson<int?>(amount),
      'memo': serializer.toJson<String?>(memo),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  GifticonRow copyWith({
    String? id,
    String? shop,
    String? name,
    String? barcode,
    BarcodeFormat? barcodeFormat,
    GifticonCategory? category,
    GifticonStatus? status,
    DateTime? expiresAt,
    DateTime? registeredAt,
    Value<DateTime?> usedAt = const Value.absent(),
    Value<String?> imagePath = const Value.absent(),
    Value<int?> amount = const Value.absent(),
    Value<String?> memo = const Value.absent(),
    DateTime? updatedAt,
  }) => GifticonRow(
    id: id ?? this.id,
    shop: shop ?? this.shop,
    name: name ?? this.name,
    barcode: barcode ?? this.barcode,
    barcodeFormat: barcodeFormat ?? this.barcodeFormat,
    category: category ?? this.category,
    status: status ?? this.status,
    expiresAt: expiresAt ?? this.expiresAt,
    registeredAt: registeredAt ?? this.registeredAt,
    usedAt: usedAt.present ? usedAt.value : this.usedAt,
    imagePath: imagePath.present ? imagePath.value : this.imagePath,
    amount: amount.present ? amount.value : this.amount,
    memo: memo.present ? memo.value : this.memo,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  GifticonRow copyWithCompanion(GifticonsCompanion data) {
    return GifticonRow(
      id: data.id.present ? data.id.value : this.id,
      shop: data.shop.present ? data.shop.value : this.shop,
      name: data.name.present ? data.name.value : this.name,
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      barcodeFormat: data.barcodeFormat.present
          ? data.barcodeFormat.value
          : this.barcodeFormat,
      category: data.category.present ? data.category.value : this.category,
      status: data.status.present ? data.status.value : this.status,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
      registeredAt: data.registeredAt.present
          ? data.registeredAt.value
          : this.registeredAt,
      usedAt: data.usedAt.present ? data.usedAt.value : this.usedAt,
      imagePath: data.imagePath.present ? data.imagePath.value : this.imagePath,
      amount: data.amount.present ? data.amount.value : this.amount,
      memo: data.memo.present ? data.memo.value : this.memo,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GifticonRow(')
          ..write('id: $id, ')
          ..write('shop: $shop, ')
          ..write('name: $name, ')
          ..write('barcode: $barcode, ')
          ..write('barcodeFormat: $barcodeFormat, ')
          ..write('category: $category, ')
          ..write('status: $status, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('registeredAt: $registeredAt, ')
          ..write('usedAt: $usedAt, ')
          ..write('imagePath: $imagePath, ')
          ..write('amount: $amount, ')
          ..write('memo: $memo, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    shop,
    name,
    barcode,
    barcodeFormat,
    category,
    status,
    expiresAt,
    registeredAt,
    usedAt,
    imagePath,
    amount,
    memo,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GifticonRow &&
          other.id == this.id &&
          other.shop == this.shop &&
          other.name == this.name &&
          other.barcode == this.barcode &&
          other.barcodeFormat == this.barcodeFormat &&
          other.category == this.category &&
          other.status == this.status &&
          other.expiresAt == this.expiresAt &&
          other.registeredAt == this.registeredAt &&
          other.usedAt == this.usedAt &&
          other.imagePath == this.imagePath &&
          other.amount == this.amount &&
          other.memo == this.memo &&
          other.updatedAt == this.updatedAt);
}

class GifticonsCompanion extends UpdateCompanion<GifticonRow> {
  final Value<String> id;
  final Value<String> shop;
  final Value<String> name;
  final Value<String> barcode;
  final Value<BarcodeFormat> barcodeFormat;
  final Value<GifticonCategory> category;
  final Value<GifticonStatus> status;
  final Value<DateTime> expiresAt;
  final Value<DateTime> registeredAt;
  final Value<DateTime?> usedAt;
  final Value<String?> imagePath;
  final Value<int?> amount;
  final Value<String?> memo;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const GifticonsCompanion({
    this.id = const Value.absent(),
    this.shop = const Value.absent(),
    this.name = const Value.absent(),
    this.barcode = const Value.absent(),
    this.barcodeFormat = const Value.absent(),
    this.category = const Value.absent(),
    this.status = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.registeredAt = const Value.absent(),
    this.usedAt = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.amount = const Value.absent(),
    this.memo = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GifticonsCompanion.insert({
    required String id,
    required String shop,
    required String name,
    required String barcode,
    this.barcodeFormat = const Value.absent(),
    this.category = const Value.absent(),
    this.status = const Value.absent(),
    required DateTime expiresAt,
    required DateTime registeredAt,
    this.usedAt = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.amount = const Value.absent(),
    this.memo = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       shop = Value(shop),
       name = Value(name),
       barcode = Value(barcode),
       expiresAt = Value(expiresAt),
       registeredAt = Value(registeredAt),
       updatedAt = Value(updatedAt);
  static Insertable<GifticonRow> custom({
    Expression<String>? id,
    Expression<String>? shop,
    Expression<String>? name,
    Expression<String>? barcode,
    Expression<String>? barcodeFormat,
    Expression<String>? category,
    Expression<String>? status,
    Expression<DateTime>? expiresAt,
    Expression<DateTime>? registeredAt,
    Expression<DateTime>? usedAt,
    Expression<String>? imagePath,
    Expression<int>? amount,
    Expression<String>? memo,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (shop != null) 'shop': shop,
      if (name != null) 'name': name,
      if (barcode != null) 'barcode': barcode,
      if (barcodeFormat != null) 'barcode_format': barcodeFormat,
      if (category != null) 'category': category,
      if (status != null) 'status': status,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (registeredAt != null) 'registered_at': registeredAt,
      if (usedAt != null) 'used_at': usedAt,
      if (imagePath != null) 'image_path': imagePath,
      if (amount != null) 'amount': amount,
      if (memo != null) 'memo': memo,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GifticonsCompanion copyWith({
    Value<String>? id,
    Value<String>? shop,
    Value<String>? name,
    Value<String>? barcode,
    Value<BarcodeFormat>? barcodeFormat,
    Value<GifticonCategory>? category,
    Value<GifticonStatus>? status,
    Value<DateTime>? expiresAt,
    Value<DateTime>? registeredAt,
    Value<DateTime?>? usedAt,
    Value<String?>? imagePath,
    Value<int?>? amount,
    Value<String?>? memo,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return GifticonsCompanion(
      id: id ?? this.id,
      shop: shop ?? this.shop,
      name: name ?? this.name,
      barcode: barcode ?? this.barcode,
      barcodeFormat: barcodeFormat ?? this.barcodeFormat,
      category: category ?? this.category,
      status: status ?? this.status,
      expiresAt: expiresAt ?? this.expiresAt,
      registeredAt: registeredAt ?? this.registeredAt,
      usedAt: usedAt ?? this.usedAt,
      imagePath: imagePath ?? this.imagePath,
      amount: amount ?? this.amount,
      memo: memo ?? this.memo,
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
    if (shop.present) {
      map['shop'] = Variable<String>(shop.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (barcodeFormat.present) {
      map['barcode_format'] = Variable<String>(
        $GifticonsTable.$converterbarcodeFormat.toSql(barcodeFormat.value),
      );
    }
    if (category.present) {
      map['category'] = Variable<String>(
        $GifticonsTable.$convertercategory.toSql(category.value),
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $GifticonsTable.$converterstatus.toSql(status.value),
      );
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<DateTime>(expiresAt.value);
    }
    if (registeredAt.present) {
      map['registered_at'] = Variable<DateTime>(registeredAt.value);
    }
    if (usedAt.present) {
      map['used_at'] = Variable<DateTime>(usedAt.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (memo.present) {
      map['memo'] = Variable<String>(memo.value);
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
    return (StringBuffer('GifticonsCompanion(')
          ..write('id: $id, ')
          ..write('shop: $shop, ')
          ..write('name: $name, ')
          ..write('barcode: $barcode, ')
          ..write('barcodeFormat: $barcodeFormat, ')
          ..write('category: $category, ')
          ..write('status: $status, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('registeredAt: $registeredAt, ')
          ..write('usedAt: $usedAt, ')
          ..write('imagePath: $imagePath, ')
          ..write('amount: $amount, ')
          ..write('memo: $memo, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $GifticonsTable gifticons = $GifticonsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [gifticons];
}

typedef $$GifticonsTableCreateCompanionBuilder = GifticonsCompanion Function({
  required String id,
  required String shop,
  required String name,
  required String barcode,
  Value<BarcodeFormat> barcodeFormat,
  Value<GifticonCategory> category,
  Value<GifticonStatus> status,
  required DateTime expiresAt,
  required DateTime registeredAt,
  Value<DateTime?> usedAt,
  Value<String?> imagePath,
  Value<int?> amount,
  Value<String?> memo,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$GifticonsTableUpdateCompanionBuilder = GifticonsCompanion Function({
  Value<String> id,
  Value<String> shop,
  Value<String> name,
  Value<String> barcode,
  Value<BarcodeFormat> barcodeFormat,
  Value<GifticonCategory> category,
  Value<GifticonStatus> status,
  Value<DateTime> expiresAt,
  Value<DateTime> registeredAt,
  Value<DateTime?> usedAt,
  Value<String?> imagePath,
  Value<int?> amount,
  Value<String?> memo,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$GifticonsTableFilterComposer
    extends Composer<_$AppDatabase, $GifticonsTable> {
  $$GifticonsTableFilterComposer({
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

  ColumnFilters<String> get shop => $composableBuilder(
    column: $table.shop,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<BarcodeFormat, BarcodeFormat, String>
  get barcodeFormat => $composableBuilder(
    column: $table.barcodeFormat,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<GifticonCategory, GifticonCategory, String>
  get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<GifticonStatus, GifticonStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get registeredAt => $composableBuilder(
    column: $table.registeredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get usedAt => $composableBuilder(
    column: $table.usedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get memo => $composableBuilder(
    column: $table.memo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GifticonsTableOrderingComposer
    extends Composer<_$AppDatabase, $GifticonsTable> {
  $$GifticonsTableOrderingComposer({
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

  ColumnOrderings<String> get shop => $composableBuilder(
    column: $table.shop,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get barcodeFormat => $composableBuilder(
    column: $table.barcodeFormat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get registeredAt => $composableBuilder(
    column: $table.registeredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get usedAt => $composableBuilder(
    column: $table.usedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get memo => $composableBuilder(
    column: $table.memo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GifticonsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GifticonsTable> {
  $$GifticonsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get shop =>
      $composableBuilder(column: $table.shop, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumnWithTypeConverter<BarcodeFormat, String> get barcodeFormat =>
      $composableBuilder(
        column: $table.barcodeFormat,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<GifticonCategory, String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumnWithTypeConverter<GifticonStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);

  GeneratedColumn<DateTime> get registeredAt => $composableBuilder(
    column: $table.registeredAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get usedAt =>
      $composableBuilder(column: $table.usedAt, builder: (column) => column);

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get memo =>
      $composableBuilder(column: $table.memo, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$GifticonsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GifticonsTable,
          GifticonRow,
          $$GifticonsTableFilterComposer,
          $$GifticonsTableOrderingComposer,
          $$GifticonsTableAnnotationComposer,
          $$GifticonsTableCreateCompanionBuilder,
          $$GifticonsTableUpdateCompanionBuilder,
          (
            GifticonRow,
            BaseReferences<_$AppDatabase, $GifticonsTable, GifticonRow>,
          ),
          GifticonRow,
          PrefetchHooks Function()
        > {
  $$GifticonsTableTableManager(_$AppDatabase db, $GifticonsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GifticonsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GifticonsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GifticonsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> shop = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> barcode = const Value.absent(),
                Value<BarcodeFormat> barcodeFormat = const Value.absent(),
                Value<GifticonCategory> category = const Value.absent(),
                Value<GifticonStatus> status = const Value.absent(),
                Value<DateTime> expiresAt = const Value.absent(),
                Value<DateTime> registeredAt = const Value.absent(),
                Value<DateTime?> usedAt = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<int?> amount = const Value.absent(),
                Value<String?> memo = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GifticonsCompanion(
                id: id,
                shop: shop,
                name: name,
                barcode: barcode,
                barcodeFormat: barcodeFormat,
                category: category,
                status: status,
                expiresAt: expiresAt,
                registeredAt: registeredAt,
                usedAt: usedAt,
                imagePath: imagePath,
                amount: amount,
                memo: memo,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String shop,
                required String name,
                required String barcode,
                Value<BarcodeFormat> barcodeFormat = const Value.absent(),
                Value<GifticonCategory> category = const Value.absent(),
                Value<GifticonStatus> status = const Value.absent(),
                required DateTime expiresAt,
                required DateTime registeredAt,
                Value<DateTime?> usedAt = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<int?> amount = const Value.absent(),
                Value<String?> memo = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => GifticonsCompanion.insert(
                id: id,
                shop: shop,
                name: name,
                barcode: barcode,
                barcodeFormat: barcodeFormat,
                category: category,
                status: status,
                expiresAt: expiresAt,
                registeredAt: registeredAt,
                usedAt: usedAt,
                imagePath: imagePath,
                amount: amount,
                memo: memo,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GifticonsTable, GifticonRow>(table),
                  BaseReferences<_$AppDatabase, $GifticonsTable, GifticonRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GifticonsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GifticonsTable,
      GifticonRow,
      $$GifticonsTableFilterComposer,
      $$GifticonsTableOrderingComposer,
      $$GifticonsTableAnnotationComposer,
      $$GifticonsTableCreateCompanionBuilder,
      $$GifticonsTableUpdateCompanionBuilder,
      (
        GifticonRow,
        BaseReferences<_$AppDatabase, $GifticonsTable, GifticonRow>,
      ),
      GifticonRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$GifticonsTableTableManager get gifticons =>
      $$GifticonsTableTableManager(_db, _db.gifticons);
}
