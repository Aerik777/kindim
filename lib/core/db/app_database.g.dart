// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ProductsTable extends Products with TableInfo<$ProductsTable, Product> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _barcodeMeta = const VerificationMeta(
    'barcode',
  );
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
    'barcode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _brandMeta = const VerificationMeta('brand');
  @override
  late final GeneratedColumn<String> brand = GeneratedColumn<String>(
    'brand',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageUrlMeta = const VerificationMeta(
    'imageUrl',
  );
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
    'image_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ProductCategory, String>
  category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<ProductCategory>($ProductsTable.$convertercategory);
  static const VerificationMeta _packSizeGMeta = const VerificationMeta(
    'packSizeG',
  );
  @override
  late final GeneratedColumn<double> packSizeG = GeneratedColumn<double>(
    'pack_size_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _energyKcal100gMeta = const VerificationMeta(
    'energyKcal100g',
  );
  @override
  late final GeneratedColumn<double> energyKcal100g = GeneratedColumn<double>(
    'energy_kcal100g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sugars100gMeta = const VerificationMeta(
    'sugars100g',
  );
  @override
  late final GeneratedColumn<double> sugars100g = GeneratedColumn<double>(
    'sugars100g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fat100gMeta = const VerificationMeta(
    'fat100g',
  );
  @override
  late final GeneratedColumn<double> fat100g = GeneratedColumn<double>(
    'fat100g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _satFat100gMeta = const VerificationMeta(
    'satFat100g',
  );
  @override
  late final GeneratedColumn<double> satFat100g = GeneratedColumn<double>(
    'sat_fat100g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _salt100gMeta = const VerificationMeta(
    'salt100g',
  );
  @override
  late final GeneratedColumn<double> salt100g = GeneratedColumn<double>(
    'salt100g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _protein100gMeta = const VerificationMeta(
    'protein100g',
  );
  @override
  late final GeneratedColumn<double> protein100g = GeneratedColumn<double>(
    'protein100g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _carbs100gMeta = const VerificationMeta(
    'carbs100g',
  );
  @override
  late final GeneratedColumn<double> carbs100g = GeneratedColumn<double>(
    'carbs100g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fiber100gMeta = const VerificationMeta(
    'fiber100g',
  );
  @override
  late final GeneratedColumn<double> fiber100g = GeneratedColumn<double>(
    'fiber100g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ProductSource, String> source =
      GeneratedColumn<String>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ProductSource>($ProductsTable.$convertersource);
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    updatedAt,
    deletedAt,
    barcode,
    name,
    brand,
    imageUrl,
    category,
    packSizeG,
    energyKcal100g,
    sugars100g,
    fat100g,
    satFat100g,
    salt100g,
    protein100g,
    carbs100g,
    fiber100g,
    source,
    fetchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'products';
  @override
  VerificationContext validateIntegrity(
    Insertable<Product> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('barcode')) {
      context.handle(
        _barcodeMeta,
        barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('brand')) {
      context.handle(
        _brandMeta,
        brand.isAcceptableOrUnknown(data['brand']!, _brandMeta),
      );
    }
    if (data.containsKey('image_url')) {
      context.handle(
        _imageUrlMeta,
        imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta),
      );
    }
    if (data.containsKey('pack_size_g')) {
      context.handle(
        _packSizeGMeta,
        packSizeG.isAcceptableOrUnknown(data['pack_size_g']!, _packSizeGMeta),
      );
    }
    if (data.containsKey('energy_kcal100g')) {
      context.handle(
        _energyKcal100gMeta,
        energyKcal100g.isAcceptableOrUnknown(
          data['energy_kcal100g']!,
          _energyKcal100gMeta,
        ),
      );
    }
    if (data.containsKey('sugars100g')) {
      context.handle(
        _sugars100gMeta,
        sugars100g.isAcceptableOrUnknown(data['sugars100g']!, _sugars100gMeta),
      );
    }
    if (data.containsKey('fat100g')) {
      context.handle(
        _fat100gMeta,
        fat100g.isAcceptableOrUnknown(data['fat100g']!, _fat100gMeta),
      );
    }
    if (data.containsKey('sat_fat100g')) {
      context.handle(
        _satFat100gMeta,
        satFat100g.isAcceptableOrUnknown(data['sat_fat100g']!, _satFat100gMeta),
      );
    }
    if (data.containsKey('salt100g')) {
      context.handle(
        _salt100gMeta,
        salt100g.isAcceptableOrUnknown(data['salt100g']!, _salt100gMeta),
      );
    }
    if (data.containsKey('protein100g')) {
      context.handle(
        _protein100gMeta,
        protein100g.isAcceptableOrUnknown(
          data['protein100g']!,
          _protein100gMeta,
        ),
      );
    }
    if (data.containsKey('carbs100g')) {
      context.handle(
        _carbs100gMeta,
        carbs100g.isAcceptableOrUnknown(data['carbs100g']!, _carbs100gMeta),
      );
    }
    if (data.containsKey('fiber100g')) {
      context.handle(
        _fiber100gMeta,
        fiber100g.isAcceptableOrUnknown(data['fiber100g']!, _fiber100gMeta),
      );
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Product map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Product(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      barcode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barcode'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      brand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brand'],
      ),
      imageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_url'],
      ),
      category: $ProductsTable.$convertercategory.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}category'],
        )!,
      ),
      packSizeG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}pack_size_g'],
      ),
      energyKcal100g: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}energy_kcal100g'],
      ),
      sugars100g: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sugars100g'],
      ),
      fat100g: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fat100g'],
      ),
      satFat100g: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sat_fat100g'],
      ),
      salt100g: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}salt100g'],
      ),
      protein100g: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}protein100g'],
      ),
      carbs100g: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}carbs100g'],
      ),
      fiber100g: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fiber100g'],
      ),
      source: $ProductsTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source'],
        )!,
      ),
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      ),
    );
  }

  @override
  $ProductsTable createAlias(String alias) {
    return $ProductsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ProductCategory, String, String>
  $convertercategory = const EnumNameConverter<ProductCategory>(
    ProductCategory.values,
  );
  static JsonTypeConverter2<ProductSource, String, String> $convertersource =
      const EnumNameConverter<ProductSource>(ProductSource.values);
}

class Product extends DataClass implements Insertable<Product> {
  final String id;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String? barcode;
  final String name;
  final String? brand;
  final String? imageUrl;
  final ProductCategory category;
  final double? packSizeG;
  final double? energyKcal100g;
  final double? sugars100g;
  final double? fat100g;
  final double? satFat100g;
  final double? salt100g;
  final double? protein100g;
  final double? carbs100g;
  final double? fiber100g;
  final ProductSource source;
  final DateTime? fetchedAt;
  const Product({
    required this.id,
    required this.updatedAt,
    this.deletedAt,
    this.barcode,
    required this.name,
    this.brand,
    this.imageUrl,
    required this.category,
    this.packSizeG,
    this.energyKcal100g,
    this.sugars100g,
    this.fat100g,
    this.satFat100g,
    this.salt100g,
    this.protein100g,
    this.carbs100g,
    this.fiber100g,
    required this.source,
    this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    if (!nullToAbsent || barcode != null) {
      map['barcode'] = Variable<String>(barcode);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || brand != null) {
      map['brand'] = Variable<String>(brand);
    }
    if (!nullToAbsent || imageUrl != null) {
      map['image_url'] = Variable<String>(imageUrl);
    }
    {
      map['category'] = Variable<String>(
        $ProductsTable.$convertercategory.toSql(category),
      );
    }
    if (!nullToAbsent || packSizeG != null) {
      map['pack_size_g'] = Variable<double>(packSizeG);
    }
    if (!nullToAbsent || energyKcal100g != null) {
      map['energy_kcal100g'] = Variable<double>(energyKcal100g);
    }
    if (!nullToAbsent || sugars100g != null) {
      map['sugars100g'] = Variable<double>(sugars100g);
    }
    if (!nullToAbsent || fat100g != null) {
      map['fat100g'] = Variable<double>(fat100g);
    }
    if (!nullToAbsent || satFat100g != null) {
      map['sat_fat100g'] = Variable<double>(satFat100g);
    }
    if (!nullToAbsent || salt100g != null) {
      map['salt100g'] = Variable<double>(salt100g);
    }
    if (!nullToAbsent || protein100g != null) {
      map['protein100g'] = Variable<double>(protein100g);
    }
    if (!nullToAbsent || carbs100g != null) {
      map['carbs100g'] = Variable<double>(carbs100g);
    }
    if (!nullToAbsent || fiber100g != null) {
      map['fiber100g'] = Variable<double>(fiber100g);
    }
    {
      map['source'] = Variable<String>(
        $ProductsTable.$convertersource.toSql(source),
      );
    }
    if (!nullToAbsent || fetchedAt != null) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt);
    }
    return map;
  }

  ProductsCompanion toCompanion(bool nullToAbsent) {
    return ProductsCompanion(
      id: Value(id),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      barcode: barcode == null && nullToAbsent
          ? const Value.absent()
          : Value(barcode),
      name: Value(name),
      brand: brand == null && nullToAbsent
          ? const Value.absent()
          : Value(brand),
      imageUrl: imageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUrl),
      category: Value(category),
      packSizeG: packSizeG == null && nullToAbsent
          ? const Value.absent()
          : Value(packSizeG),
      energyKcal100g: energyKcal100g == null && nullToAbsent
          ? const Value.absent()
          : Value(energyKcal100g),
      sugars100g: sugars100g == null && nullToAbsent
          ? const Value.absent()
          : Value(sugars100g),
      fat100g: fat100g == null && nullToAbsent
          ? const Value.absent()
          : Value(fat100g),
      satFat100g: satFat100g == null && nullToAbsent
          ? const Value.absent()
          : Value(satFat100g),
      salt100g: salt100g == null && nullToAbsent
          ? const Value.absent()
          : Value(salt100g),
      protein100g: protein100g == null && nullToAbsent
          ? const Value.absent()
          : Value(protein100g),
      carbs100g: carbs100g == null && nullToAbsent
          ? const Value.absent()
          : Value(carbs100g),
      fiber100g: fiber100g == null && nullToAbsent
          ? const Value.absent()
          : Value(fiber100g),
      source: Value(source),
      fetchedAt: fetchedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(fetchedAt),
    );
  }

  factory Product.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Product(
      id: serializer.fromJson<String>(json['id']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      barcode: serializer.fromJson<String?>(json['barcode']),
      name: serializer.fromJson<String>(json['name']),
      brand: serializer.fromJson<String?>(json['brand']),
      imageUrl: serializer.fromJson<String?>(json['imageUrl']),
      category: $ProductsTable.$convertercategory.fromJson(
        serializer.fromJson<String>(json['category']),
      ),
      packSizeG: serializer.fromJson<double?>(json['packSizeG']),
      energyKcal100g: serializer.fromJson<double?>(json['energyKcal100g']),
      sugars100g: serializer.fromJson<double?>(json['sugars100g']),
      fat100g: serializer.fromJson<double?>(json['fat100g']),
      satFat100g: serializer.fromJson<double?>(json['satFat100g']),
      salt100g: serializer.fromJson<double?>(json['salt100g']),
      protein100g: serializer.fromJson<double?>(json['protein100g']),
      carbs100g: serializer.fromJson<double?>(json['carbs100g']),
      fiber100g: serializer.fromJson<double?>(json['fiber100g']),
      source: $ProductsTable.$convertersource.fromJson(
        serializer.fromJson<String>(json['source']),
      ),
      fetchedAt: serializer.fromJson<DateTime?>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'barcode': serializer.toJson<String?>(barcode),
      'name': serializer.toJson<String>(name),
      'brand': serializer.toJson<String?>(brand),
      'imageUrl': serializer.toJson<String?>(imageUrl),
      'category': serializer.toJson<String>(
        $ProductsTable.$convertercategory.toJson(category),
      ),
      'packSizeG': serializer.toJson<double?>(packSizeG),
      'energyKcal100g': serializer.toJson<double?>(energyKcal100g),
      'sugars100g': serializer.toJson<double?>(sugars100g),
      'fat100g': serializer.toJson<double?>(fat100g),
      'satFat100g': serializer.toJson<double?>(satFat100g),
      'salt100g': serializer.toJson<double?>(salt100g),
      'protein100g': serializer.toJson<double?>(protein100g),
      'carbs100g': serializer.toJson<double?>(carbs100g),
      'fiber100g': serializer.toJson<double?>(fiber100g),
      'source': serializer.toJson<String>(
        $ProductsTable.$convertersource.toJson(source),
      ),
      'fetchedAt': serializer.toJson<DateTime?>(fetchedAt),
    };
  }

  Product copyWith({
    String? id,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    Value<String?> barcode = const Value.absent(),
    String? name,
    Value<String?> brand = const Value.absent(),
    Value<String?> imageUrl = const Value.absent(),
    ProductCategory? category,
    Value<double?> packSizeG = const Value.absent(),
    Value<double?> energyKcal100g = const Value.absent(),
    Value<double?> sugars100g = const Value.absent(),
    Value<double?> fat100g = const Value.absent(),
    Value<double?> satFat100g = const Value.absent(),
    Value<double?> salt100g = const Value.absent(),
    Value<double?> protein100g = const Value.absent(),
    Value<double?> carbs100g = const Value.absent(),
    Value<double?> fiber100g = const Value.absent(),
    ProductSource? source,
    Value<DateTime?> fetchedAt = const Value.absent(),
  }) => Product(
    id: id ?? this.id,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    barcode: barcode.present ? barcode.value : this.barcode,
    name: name ?? this.name,
    brand: brand.present ? brand.value : this.brand,
    imageUrl: imageUrl.present ? imageUrl.value : this.imageUrl,
    category: category ?? this.category,
    packSizeG: packSizeG.present ? packSizeG.value : this.packSizeG,
    energyKcal100g: energyKcal100g.present
        ? energyKcal100g.value
        : this.energyKcal100g,
    sugars100g: sugars100g.present ? sugars100g.value : this.sugars100g,
    fat100g: fat100g.present ? fat100g.value : this.fat100g,
    satFat100g: satFat100g.present ? satFat100g.value : this.satFat100g,
    salt100g: salt100g.present ? salt100g.value : this.salt100g,
    protein100g: protein100g.present ? protein100g.value : this.protein100g,
    carbs100g: carbs100g.present ? carbs100g.value : this.carbs100g,
    fiber100g: fiber100g.present ? fiber100g.value : this.fiber100g,
    source: source ?? this.source,
    fetchedAt: fetchedAt.present ? fetchedAt.value : this.fetchedAt,
  );
  Product copyWithCompanion(ProductsCompanion data) {
    return Product(
      id: data.id.present ? data.id.value : this.id,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      name: data.name.present ? data.name.value : this.name,
      brand: data.brand.present ? data.brand.value : this.brand,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      category: data.category.present ? data.category.value : this.category,
      packSizeG: data.packSizeG.present ? data.packSizeG.value : this.packSizeG,
      energyKcal100g: data.energyKcal100g.present
          ? data.energyKcal100g.value
          : this.energyKcal100g,
      sugars100g: data.sugars100g.present
          ? data.sugars100g.value
          : this.sugars100g,
      fat100g: data.fat100g.present ? data.fat100g.value : this.fat100g,
      satFat100g: data.satFat100g.present
          ? data.satFat100g.value
          : this.satFat100g,
      salt100g: data.salt100g.present ? data.salt100g.value : this.salt100g,
      protein100g: data.protein100g.present
          ? data.protein100g.value
          : this.protein100g,
      carbs100g: data.carbs100g.present ? data.carbs100g.value : this.carbs100g,
      fiber100g: data.fiber100g.present ? data.fiber100g.value : this.fiber100g,
      source: data.source.present ? data.source.value : this.source,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Product(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('barcode: $barcode, ')
          ..write('name: $name, ')
          ..write('brand: $brand, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('category: $category, ')
          ..write('packSizeG: $packSizeG, ')
          ..write('energyKcal100g: $energyKcal100g, ')
          ..write('sugars100g: $sugars100g, ')
          ..write('fat100g: $fat100g, ')
          ..write('satFat100g: $satFat100g, ')
          ..write('salt100g: $salt100g, ')
          ..write('protein100g: $protein100g, ')
          ..write('carbs100g: $carbs100g, ')
          ..write('fiber100g: $fiber100g, ')
          ..write('source: $source, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    updatedAt,
    deletedAt,
    barcode,
    name,
    brand,
    imageUrl,
    category,
    packSizeG,
    energyKcal100g,
    sugars100g,
    fat100g,
    satFat100g,
    salt100g,
    protein100g,
    carbs100g,
    fiber100g,
    source,
    fetchedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Product &&
          other.id == this.id &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.barcode == this.barcode &&
          other.name == this.name &&
          other.brand == this.brand &&
          other.imageUrl == this.imageUrl &&
          other.category == this.category &&
          other.packSizeG == this.packSizeG &&
          other.energyKcal100g == this.energyKcal100g &&
          other.sugars100g == this.sugars100g &&
          other.fat100g == this.fat100g &&
          other.satFat100g == this.satFat100g &&
          other.salt100g == this.salt100g &&
          other.protein100g == this.protein100g &&
          other.carbs100g == this.carbs100g &&
          other.fiber100g == this.fiber100g &&
          other.source == this.source &&
          other.fetchedAt == this.fetchedAt);
}

class ProductsCompanion extends UpdateCompanion<Product> {
  final Value<String> id;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String?> barcode;
  final Value<String> name;
  final Value<String?> brand;
  final Value<String?> imageUrl;
  final Value<ProductCategory> category;
  final Value<double?> packSizeG;
  final Value<double?> energyKcal100g;
  final Value<double?> sugars100g;
  final Value<double?> fat100g;
  final Value<double?> satFat100g;
  final Value<double?> salt100g;
  final Value<double?> protein100g;
  final Value<double?> carbs100g;
  final Value<double?> fiber100g;
  final Value<ProductSource> source;
  final Value<DateTime?> fetchedAt;
  final Value<int> rowid;
  const ProductsCompanion({
    this.id = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.barcode = const Value.absent(),
    this.name = const Value.absent(),
    this.brand = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.category = const Value.absent(),
    this.packSizeG = const Value.absent(),
    this.energyKcal100g = const Value.absent(),
    this.sugars100g = const Value.absent(),
    this.fat100g = const Value.absent(),
    this.satFat100g = const Value.absent(),
    this.salt100g = const Value.absent(),
    this.protein100g = const Value.absent(),
    this.carbs100g = const Value.absent(),
    this.fiber100g = const Value.absent(),
    this.source = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductsCompanion.insert({
    this.id = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.barcode = const Value.absent(),
    required String name,
    this.brand = const Value.absent(),
    this.imageUrl = const Value.absent(),
    required ProductCategory category,
    this.packSizeG = const Value.absent(),
    this.energyKcal100g = const Value.absent(),
    this.sugars100g = const Value.absent(),
    this.fat100g = const Value.absent(),
    this.satFat100g = const Value.absent(),
    this.salt100g = const Value.absent(),
    this.protein100g = const Value.absent(),
    this.carbs100g = const Value.absent(),
    this.fiber100g = const Value.absent(),
    required ProductSource source,
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       category = Value(category),
       source = Value(source);
  static Insertable<Product> custom({
    Expression<String>? id,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? barcode,
    Expression<String>? name,
    Expression<String>? brand,
    Expression<String>? imageUrl,
    Expression<String>? category,
    Expression<double>? packSizeG,
    Expression<double>? energyKcal100g,
    Expression<double>? sugars100g,
    Expression<double>? fat100g,
    Expression<double>? satFat100g,
    Expression<double>? salt100g,
    Expression<double>? protein100g,
    Expression<double>? carbs100g,
    Expression<double>? fiber100g,
    Expression<String>? source,
    Expression<DateTime>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (barcode != null) 'barcode': barcode,
      if (name != null) 'name': name,
      if (brand != null) 'brand': brand,
      if (imageUrl != null) 'image_url': imageUrl,
      if (category != null) 'category': category,
      if (packSizeG != null) 'pack_size_g': packSizeG,
      if (energyKcal100g != null) 'energy_kcal100g': energyKcal100g,
      if (sugars100g != null) 'sugars100g': sugars100g,
      if (fat100g != null) 'fat100g': fat100g,
      if (satFat100g != null) 'sat_fat100g': satFat100g,
      if (salt100g != null) 'salt100g': salt100g,
      if (protein100g != null) 'protein100g': protein100g,
      if (carbs100g != null) 'carbs100g': carbs100g,
      if (fiber100g != null) 'fiber100g': fiber100g,
      if (source != null) 'source': source,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String?>? barcode,
    Value<String>? name,
    Value<String?>? brand,
    Value<String?>? imageUrl,
    Value<ProductCategory>? category,
    Value<double?>? packSizeG,
    Value<double?>? energyKcal100g,
    Value<double?>? sugars100g,
    Value<double?>? fat100g,
    Value<double?>? satFat100g,
    Value<double?>? salt100g,
    Value<double?>? protein100g,
    Value<double?>? carbs100g,
    Value<double?>? fiber100g,
    Value<ProductSource>? source,
    Value<DateTime?>? fetchedAt,
    Value<int>? rowid,
  }) {
    return ProductsCompanion(
      id: id ?? this.id,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      barcode: barcode ?? this.barcode,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      packSizeG: packSizeG ?? this.packSizeG,
      energyKcal100g: energyKcal100g ?? this.energyKcal100g,
      sugars100g: sugars100g ?? this.sugars100g,
      fat100g: fat100g ?? this.fat100g,
      satFat100g: satFat100g ?? this.satFat100g,
      salt100g: salt100g ?? this.salt100g,
      protein100g: protein100g ?? this.protein100g,
      carbs100g: carbs100g ?? this.carbs100g,
      fiber100g: fiber100g ?? this.fiber100g,
      source: source ?? this.source,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (brand.present) {
      map['brand'] = Variable<String>(brand.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(
        $ProductsTable.$convertercategory.toSql(category.value),
      );
    }
    if (packSizeG.present) {
      map['pack_size_g'] = Variable<double>(packSizeG.value);
    }
    if (energyKcal100g.present) {
      map['energy_kcal100g'] = Variable<double>(energyKcal100g.value);
    }
    if (sugars100g.present) {
      map['sugars100g'] = Variable<double>(sugars100g.value);
    }
    if (fat100g.present) {
      map['fat100g'] = Variable<double>(fat100g.value);
    }
    if (satFat100g.present) {
      map['sat_fat100g'] = Variable<double>(satFat100g.value);
    }
    if (salt100g.present) {
      map['salt100g'] = Variable<double>(salt100g.value);
    }
    if (protein100g.present) {
      map['protein100g'] = Variable<double>(protein100g.value);
    }
    if (carbs100g.present) {
      map['carbs100g'] = Variable<double>(carbs100g.value);
    }
    if (fiber100g.present) {
      map['fiber100g'] = Variable<double>(fiber100g.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(
        $ProductsTable.$convertersource.toSql(source.value),
      );
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductsCompanion(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('barcode: $barcode, ')
          ..write('name: $name, ')
          ..write('brand: $brand, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('category: $category, ')
          ..write('packSizeG: $packSizeG, ')
          ..write('energyKcal100g: $energyKcal100g, ')
          ..write('sugars100g: $sugars100g, ')
          ..write('fat100g: $fat100g, ')
          ..write('satFat100g: $satFat100g, ')
          ..write('salt100g: $salt100g, ')
          ..write('protein100g: $protein100g, ')
          ..write('carbs100g: $carbs100g, ')
          ..write('fiber100g: $fiber100g, ')
          ..write('source: $source, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PurchasesTable extends Purchases
    with TableInfo<$PurchasesTable, Purchase> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PurchasesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _barcodeMeta = const VerificationMeta(
    'barcode',
  );
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
    'barcode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _productNameMeta = const VerificationMeta(
    'productName',
  );
  @override
  late final GeneratedColumn<String> productName = GeneratedColumn<String>(
    'product_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ProductCategory, String>
  category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<ProductCategory>($PurchasesTable.$convertercategory);
  static const VerificationMeta _energyKcalMeta = const VerificationMeta(
    'energyKcal',
  );
  @override
  late final GeneratedColumn<double> energyKcal = GeneratedColumn<double>(
    'energy_kcal',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sugarsMeta = const VerificationMeta('sugars');
  @override
  late final GeneratedColumn<double> sugars = GeneratedColumn<double>(
    'sugars',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fatMeta = const VerificationMeta('fat');
  @override
  late final GeneratedColumn<double> fat = GeneratedColumn<double>(
    'fat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _satFatMeta = const VerificationMeta('satFat');
  @override
  late final GeneratedColumn<double> satFat = GeneratedColumn<double>(
    'sat_fat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _saltMeta = const VerificationMeta('salt');
  @override
  late final GeneratedColumn<double> salt = GeneratedColumn<double>(
    'salt',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _proteinMeta = const VerificationMeta(
    'protein',
  );
  @override
  late final GeneratedColumn<double> protein = GeneratedColumn<double>(
    'protein',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _carbsMeta = const VerificationMeta('carbs');
  @override
  late final GeneratedColumn<double> carbs = GeneratedColumn<double>(
    'carbs',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fiberMeta = const VerificationMeta('fiber');
  @override
  late final GeneratedColumn<double> fiber = GeneratedColumn<double>(
    'fiber',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _priceNprMeta = const VerificationMeta(
    'priceNpr',
  );
  @override
  late final GeneratedColumn<double> priceNpr = GeneratedColumn<double>(
    'price_npr',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _purchasedAtMeta = const VerificationMeta(
    'purchasedAt',
  );
  @override
  late final GeneratedColumn<DateTime> purchasedAt = GeneratedColumn<DateTime>(
    'purchased_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mfgDateMeta = const VerificationMeta(
    'mfgDate',
  );
  @override
  late final GeneratedColumn<DateTime> mfgDate = GeneratedColumn<DateTime>(
    'mfg_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expiryDateMeta = const VerificationMeta(
    'expiryDate',
  );
  @override
  late final GeneratedColumn<DateTime> expiryDate = GeneratedColumn<DateTime>(
    'expiry_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ExpiryKind, String> expiryKind =
      GeneratedColumn<String>(
        'expiry_kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('expiry'),
      ).withConverter<ExpiryKind>($PurchasesTable.$converterexpiryKind);
  @override
  late final GeneratedColumnWithTypeConverter<ExpirySource?, String>
  expirySource = GeneratedColumn<String>(
    'expiry_source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<ExpirySource?>($PurchasesTable.$converterexpirySourcen);
  static const VerificationMeta _consumedAtMeta = const VerificationMeta(
    'consumedAt',
  );
  @override
  late final GeneratedColumn<DateTime> consumedAt = GeneratedColumn<DateTime>(
    'consumed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notifIdMeta = const VerificationMeta(
    'notifId',
  );
  @override
  late final GeneratedColumn<int> notifId = GeneratedColumn<int>(
    'notif_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    updatedAt,
    deletedAt,
    productId,
    barcode,
    productName,
    category,
    energyKcal,
    sugars,
    fat,
    satFat,
    salt,
    protein,
    carbs,
    fiber,
    quantity,
    priceNpr,
    purchasedAt,
    mfgDate,
    expiryDate,
    expiryKind,
    expirySource,
    consumedAt,
    notifId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'purchases';
  @override
  VerificationContext validateIntegrity(
    Insertable<Purchase> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    }
    if (data.containsKey('barcode')) {
      context.handle(
        _barcodeMeta,
        barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta),
      );
    }
    if (data.containsKey('product_name')) {
      context.handle(
        _productNameMeta,
        productName.isAcceptableOrUnknown(
          data['product_name']!,
          _productNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_productNameMeta);
    }
    if (data.containsKey('energy_kcal')) {
      context.handle(
        _energyKcalMeta,
        energyKcal.isAcceptableOrUnknown(data['energy_kcal']!, _energyKcalMeta),
      );
    }
    if (data.containsKey('sugars')) {
      context.handle(
        _sugarsMeta,
        sugars.isAcceptableOrUnknown(data['sugars']!, _sugarsMeta),
      );
    }
    if (data.containsKey('fat')) {
      context.handle(
        _fatMeta,
        fat.isAcceptableOrUnknown(data['fat']!, _fatMeta),
      );
    }
    if (data.containsKey('sat_fat')) {
      context.handle(
        _satFatMeta,
        satFat.isAcceptableOrUnknown(data['sat_fat']!, _satFatMeta),
      );
    }
    if (data.containsKey('salt')) {
      context.handle(
        _saltMeta,
        salt.isAcceptableOrUnknown(data['salt']!, _saltMeta),
      );
    }
    if (data.containsKey('protein')) {
      context.handle(
        _proteinMeta,
        protein.isAcceptableOrUnknown(data['protein']!, _proteinMeta),
      );
    }
    if (data.containsKey('carbs')) {
      context.handle(
        _carbsMeta,
        carbs.isAcceptableOrUnknown(data['carbs']!, _carbsMeta),
      );
    }
    if (data.containsKey('fiber')) {
      context.handle(
        _fiberMeta,
        fiber.isAcceptableOrUnknown(data['fiber']!, _fiberMeta),
      );
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    }
    if (data.containsKey('price_npr')) {
      context.handle(
        _priceNprMeta,
        priceNpr.isAcceptableOrUnknown(data['price_npr']!, _priceNprMeta),
      );
    }
    if (data.containsKey('purchased_at')) {
      context.handle(
        _purchasedAtMeta,
        purchasedAt.isAcceptableOrUnknown(
          data['purchased_at']!,
          _purchasedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_purchasedAtMeta);
    }
    if (data.containsKey('mfg_date')) {
      context.handle(
        _mfgDateMeta,
        mfgDate.isAcceptableOrUnknown(data['mfg_date']!, _mfgDateMeta),
      );
    }
    if (data.containsKey('expiry_date')) {
      context.handle(
        _expiryDateMeta,
        expiryDate.isAcceptableOrUnknown(data['expiry_date']!, _expiryDateMeta),
      );
    }
    if (data.containsKey('consumed_at')) {
      context.handle(
        _consumedAtMeta,
        consumedAt.isAcceptableOrUnknown(data['consumed_at']!, _consumedAtMeta),
      );
    }
    if (data.containsKey('notif_id')) {
      context.handle(
        _notifIdMeta,
        notifId.isAcceptableOrUnknown(data['notif_id']!, _notifIdMeta),
      );
    } else if (isInserting) {
      context.missing(_notifIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Purchase map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Purchase(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      ),
      barcode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barcode'],
      ),
      productName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_name'],
      )!,
      category: $PurchasesTable.$convertercategory.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}category'],
        )!,
      ),
      energyKcal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}energy_kcal'],
      ),
      sugars: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sugars'],
      ),
      fat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fat'],
      ),
      satFat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sat_fat'],
      ),
      salt: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}salt'],
      ),
      protein: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}protein'],
      ),
      carbs: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}carbs'],
      ),
      fiber: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fiber'],
      ),
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
      priceNpr: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}price_npr'],
      ),
      purchasedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}purchased_at'],
      )!,
      mfgDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}mfg_date'],
      ),
      expiryDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expiry_date'],
      ),
      expiryKind: $PurchasesTable.$converterexpiryKind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}expiry_kind'],
        )!,
      ),
      expirySource: $PurchasesTable.$converterexpirySourcen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}expiry_source'],
        ),
      ),
      consumedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}consumed_at'],
      ),
      notifId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}notif_id'],
      )!,
    );
  }

  @override
  $PurchasesTable createAlias(String alias) {
    return $PurchasesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ProductCategory, String, String>
  $convertercategory = const EnumNameConverter<ProductCategory>(
    ProductCategory.values,
  );
  static JsonTypeConverter2<ExpiryKind, String, String> $converterexpiryKind =
      const EnumNameConverter<ExpiryKind>(ExpiryKind.values);
  static JsonTypeConverter2<ExpirySource, String, String>
  $converterexpirySource = const EnumNameConverter<ExpirySource>(
    ExpirySource.values,
  );
  static JsonTypeConverter2<ExpirySource?, String?, String?>
  $converterexpirySourcen = JsonTypeConverter2.asNullable(
    $converterexpirySource,
  );
}

class Purchase extends DataClass implements Insertable<Purchase> {
  final String id;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  /// No foreign key: the product may not exist on another synced device.
  final String? productId;
  final String? barcode;
  final String productName;
  final ProductCategory category;
  final double? energyKcal;
  final double? sugars;
  final double? fat;
  final double? satFat;
  final double? salt;
  final double? protein;
  final double? carbs;
  final double? fiber;
  final int quantity;
  final double? priceNpr;
  final DateTime purchasedAt;
  final DateTime? mfgDate;
  final DateTime? expiryDate;
  final ExpiryKind expiryKind;
  final ExpirySource? expirySource;
  final DateTime? consumedAt;

  /// Local only, never synced. Notification IDs are notifId*2 and notifId*2+1
  /// (plans.md §8.4). Use AppDatabase.nextNotifId() when inserting.
  final int notifId;
  const Purchase({
    required this.id,
    required this.updatedAt,
    this.deletedAt,
    this.productId,
    this.barcode,
    required this.productName,
    required this.category,
    this.energyKcal,
    this.sugars,
    this.fat,
    this.satFat,
    this.salt,
    this.protein,
    this.carbs,
    this.fiber,
    required this.quantity,
    this.priceNpr,
    required this.purchasedAt,
    this.mfgDate,
    this.expiryDate,
    required this.expiryKind,
    this.expirySource,
    this.consumedAt,
    required this.notifId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    if (!nullToAbsent || productId != null) {
      map['product_id'] = Variable<String>(productId);
    }
    if (!nullToAbsent || barcode != null) {
      map['barcode'] = Variable<String>(barcode);
    }
    map['product_name'] = Variable<String>(productName);
    {
      map['category'] = Variable<String>(
        $PurchasesTable.$convertercategory.toSql(category),
      );
    }
    if (!nullToAbsent || energyKcal != null) {
      map['energy_kcal'] = Variable<double>(energyKcal);
    }
    if (!nullToAbsent || sugars != null) {
      map['sugars'] = Variable<double>(sugars);
    }
    if (!nullToAbsent || fat != null) {
      map['fat'] = Variable<double>(fat);
    }
    if (!nullToAbsent || satFat != null) {
      map['sat_fat'] = Variable<double>(satFat);
    }
    if (!nullToAbsent || salt != null) {
      map['salt'] = Variable<double>(salt);
    }
    if (!nullToAbsent || protein != null) {
      map['protein'] = Variable<double>(protein);
    }
    if (!nullToAbsent || carbs != null) {
      map['carbs'] = Variable<double>(carbs);
    }
    if (!nullToAbsent || fiber != null) {
      map['fiber'] = Variable<double>(fiber);
    }
    map['quantity'] = Variable<int>(quantity);
    if (!nullToAbsent || priceNpr != null) {
      map['price_npr'] = Variable<double>(priceNpr);
    }
    map['purchased_at'] = Variable<DateTime>(purchasedAt);
    if (!nullToAbsent || mfgDate != null) {
      map['mfg_date'] = Variable<DateTime>(mfgDate);
    }
    if (!nullToAbsent || expiryDate != null) {
      map['expiry_date'] = Variable<DateTime>(expiryDate);
    }
    {
      map['expiry_kind'] = Variable<String>(
        $PurchasesTable.$converterexpiryKind.toSql(expiryKind),
      );
    }
    if (!nullToAbsent || expirySource != null) {
      map['expiry_source'] = Variable<String>(
        $PurchasesTable.$converterexpirySourcen.toSql(expirySource),
      );
    }
    if (!nullToAbsent || consumedAt != null) {
      map['consumed_at'] = Variable<DateTime>(consumedAt);
    }
    map['notif_id'] = Variable<int>(notifId);
    return map;
  }

  PurchasesCompanion toCompanion(bool nullToAbsent) {
    return PurchasesCompanion(
      id: Value(id),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      productId: productId == null && nullToAbsent
          ? const Value.absent()
          : Value(productId),
      barcode: barcode == null && nullToAbsent
          ? const Value.absent()
          : Value(barcode),
      productName: Value(productName),
      category: Value(category),
      energyKcal: energyKcal == null && nullToAbsent
          ? const Value.absent()
          : Value(energyKcal),
      sugars: sugars == null && nullToAbsent
          ? const Value.absent()
          : Value(sugars),
      fat: fat == null && nullToAbsent ? const Value.absent() : Value(fat),
      satFat: satFat == null && nullToAbsent
          ? const Value.absent()
          : Value(satFat),
      salt: salt == null && nullToAbsent ? const Value.absent() : Value(salt),
      protein: protein == null && nullToAbsent
          ? const Value.absent()
          : Value(protein),
      carbs: carbs == null && nullToAbsent
          ? const Value.absent()
          : Value(carbs),
      fiber: fiber == null && nullToAbsent
          ? const Value.absent()
          : Value(fiber),
      quantity: Value(quantity),
      priceNpr: priceNpr == null && nullToAbsent
          ? const Value.absent()
          : Value(priceNpr),
      purchasedAt: Value(purchasedAt),
      mfgDate: mfgDate == null && nullToAbsent
          ? const Value.absent()
          : Value(mfgDate),
      expiryDate: expiryDate == null && nullToAbsent
          ? const Value.absent()
          : Value(expiryDate),
      expiryKind: Value(expiryKind),
      expirySource: expirySource == null && nullToAbsent
          ? const Value.absent()
          : Value(expirySource),
      consumedAt: consumedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(consumedAt),
      notifId: Value(notifId),
    );
  }

  factory Purchase.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Purchase(
      id: serializer.fromJson<String>(json['id']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      productId: serializer.fromJson<String?>(json['productId']),
      barcode: serializer.fromJson<String?>(json['barcode']),
      productName: serializer.fromJson<String>(json['productName']),
      category: $PurchasesTable.$convertercategory.fromJson(
        serializer.fromJson<String>(json['category']),
      ),
      energyKcal: serializer.fromJson<double?>(json['energyKcal']),
      sugars: serializer.fromJson<double?>(json['sugars']),
      fat: serializer.fromJson<double?>(json['fat']),
      satFat: serializer.fromJson<double?>(json['satFat']),
      salt: serializer.fromJson<double?>(json['salt']),
      protein: serializer.fromJson<double?>(json['protein']),
      carbs: serializer.fromJson<double?>(json['carbs']),
      fiber: serializer.fromJson<double?>(json['fiber']),
      quantity: serializer.fromJson<int>(json['quantity']),
      priceNpr: serializer.fromJson<double?>(json['priceNpr']),
      purchasedAt: serializer.fromJson<DateTime>(json['purchasedAt']),
      mfgDate: serializer.fromJson<DateTime?>(json['mfgDate']),
      expiryDate: serializer.fromJson<DateTime?>(json['expiryDate']),
      expiryKind: $PurchasesTable.$converterexpiryKind.fromJson(
        serializer.fromJson<String>(json['expiryKind']),
      ),
      expirySource: $PurchasesTable.$converterexpirySourcen.fromJson(
        serializer.fromJson<String?>(json['expirySource']),
      ),
      consumedAt: serializer.fromJson<DateTime?>(json['consumedAt']),
      notifId: serializer.fromJson<int>(json['notifId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'productId': serializer.toJson<String?>(productId),
      'barcode': serializer.toJson<String?>(barcode),
      'productName': serializer.toJson<String>(productName),
      'category': serializer.toJson<String>(
        $PurchasesTable.$convertercategory.toJson(category),
      ),
      'energyKcal': serializer.toJson<double?>(energyKcal),
      'sugars': serializer.toJson<double?>(sugars),
      'fat': serializer.toJson<double?>(fat),
      'satFat': serializer.toJson<double?>(satFat),
      'salt': serializer.toJson<double?>(salt),
      'protein': serializer.toJson<double?>(protein),
      'carbs': serializer.toJson<double?>(carbs),
      'fiber': serializer.toJson<double?>(fiber),
      'quantity': serializer.toJson<int>(quantity),
      'priceNpr': serializer.toJson<double?>(priceNpr),
      'purchasedAt': serializer.toJson<DateTime>(purchasedAt),
      'mfgDate': serializer.toJson<DateTime?>(mfgDate),
      'expiryDate': serializer.toJson<DateTime?>(expiryDate),
      'expiryKind': serializer.toJson<String>(
        $PurchasesTable.$converterexpiryKind.toJson(expiryKind),
      ),
      'expirySource': serializer.toJson<String?>(
        $PurchasesTable.$converterexpirySourcen.toJson(expirySource),
      ),
      'consumedAt': serializer.toJson<DateTime?>(consumedAt),
      'notifId': serializer.toJson<int>(notifId),
    };
  }

  Purchase copyWith({
    String? id,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    Value<String?> productId = const Value.absent(),
    Value<String?> barcode = const Value.absent(),
    String? productName,
    ProductCategory? category,
    Value<double?> energyKcal = const Value.absent(),
    Value<double?> sugars = const Value.absent(),
    Value<double?> fat = const Value.absent(),
    Value<double?> satFat = const Value.absent(),
    Value<double?> salt = const Value.absent(),
    Value<double?> protein = const Value.absent(),
    Value<double?> carbs = const Value.absent(),
    Value<double?> fiber = const Value.absent(),
    int? quantity,
    Value<double?> priceNpr = const Value.absent(),
    DateTime? purchasedAt,
    Value<DateTime?> mfgDate = const Value.absent(),
    Value<DateTime?> expiryDate = const Value.absent(),
    ExpiryKind? expiryKind,
    Value<ExpirySource?> expirySource = const Value.absent(),
    Value<DateTime?> consumedAt = const Value.absent(),
    int? notifId,
  }) => Purchase(
    id: id ?? this.id,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    productId: productId.present ? productId.value : this.productId,
    barcode: barcode.present ? barcode.value : this.barcode,
    productName: productName ?? this.productName,
    category: category ?? this.category,
    energyKcal: energyKcal.present ? energyKcal.value : this.energyKcal,
    sugars: sugars.present ? sugars.value : this.sugars,
    fat: fat.present ? fat.value : this.fat,
    satFat: satFat.present ? satFat.value : this.satFat,
    salt: salt.present ? salt.value : this.salt,
    protein: protein.present ? protein.value : this.protein,
    carbs: carbs.present ? carbs.value : this.carbs,
    fiber: fiber.present ? fiber.value : this.fiber,
    quantity: quantity ?? this.quantity,
    priceNpr: priceNpr.present ? priceNpr.value : this.priceNpr,
    purchasedAt: purchasedAt ?? this.purchasedAt,
    mfgDate: mfgDate.present ? mfgDate.value : this.mfgDate,
    expiryDate: expiryDate.present ? expiryDate.value : this.expiryDate,
    expiryKind: expiryKind ?? this.expiryKind,
    expirySource: expirySource.present ? expirySource.value : this.expirySource,
    consumedAt: consumedAt.present ? consumedAt.value : this.consumedAt,
    notifId: notifId ?? this.notifId,
  );
  Purchase copyWithCompanion(PurchasesCompanion data) {
    return Purchase(
      id: data.id.present ? data.id.value : this.id,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      productId: data.productId.present ? data.productId.value : this.productId,
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      productName: data.productName.present
          ? data.productName.value
          : this.productName,
      category: data.category.present ? data.category.value : this.category,
      energyKcal: data.energyKcal.present
          ? data.energyKcal.value
          : this.energyKcal,
      sugars: data.sugars.present ? data.sugars.value : this.sugars,
      fat: data.fat.present ? data.fat.value : this.fat,
      satFat: data.satFat.present ? data.satFat.value : this.satFat,
      salt: data.salt.present ? data.salt.value : this.salt,
      protein: data.protein.present ? data.protein.value : this.protein,
      carbs: data.carbs.present ? data.carbs.value : this.carbs,
      fiber: data.fiber.present ? data.fiber.value : this.fiber,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      priceNpr: data.priceNpr.present ? data.priceNpr.value : this.priceNpr,
      purchasedAt: data.purchasedAt.present
          ? data.purchasedAt.value
          : this.purchasedAt,
      mfgDate: data.mfgDate.present ? data.mfgDate.value : this.mfgDate,
      expiryDate: data.expiryDate.present
          ? data.expiryDate.value
          : this.expiryDate,
      expiryKind: data.expiryKind.present
          ? data.expiryKind.value
          : this.expiryKind,
      expirySource: data.expirySource.present
          ? data.expirySource.value
          : this.expirySource,
      consumedAt: data.consumedAt.present
          ? data.consumedAt.value
          : this.consumedAt,
      notifId: data.notifId.present ? data.notifId.value : this.notifId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Purchase(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('productId: $productId, ')
          ..write('barcode: $barcode, ')
          ..write('productName: $productName, ')
          ..write('category: $category, ')
          ..write('energyKcal: $energyKcal, ')
          ..write('sugars: $sugars, ')
          ..write('fat: $fat, ')
          ..write('satFat: $satFat, ')
          ..write('salt: $salt, ')
          ..write('protein: $protein, ')
          ..write('carbs: $carbs, ')
          ..write('fiber: $fiber, ')
          ..write('quantity: $quantity, ')
          ..write('priceNpr: $priceNpr, ')
          ..write('purchasedAt: $purchasedAt, ')
          ..write('mfgDate: $mfgDate, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('expiryKind: $expiryKind, ')
          ..write('expirySource: $expirySource, ')
          ..write('consumedAt: $consumedAt, ')
          ..write('notifId: $notifId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    updatedAt,
    deletedAt,
    productId,
    barcode,
    productName,
    category,
    energyKcal,
    sugars,
    fat,
    satFat,
    salt,
    protein,
    carbs,
    fiber,
    quantity,
    priceNpr,
    purchasedAt,
    mfgDate,
    expiryDate,
    expiryKind,
    expirySource,
    consumedAt,
    notifId,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Purchase &&
          other.id == this.id &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.productId == this.productId &&
          other.barcode == this.barcode &&
          other.productName == this.productName &&
          other.category == this.category &&
          other.energyKcal == this.energyKcal &&
          other.sugars == this.sugars &&
          other.fat == this.fat &&
          other.satFat == this.satFat &&
          other.salt == this.salt &&
          other.protein == this.protein &&
          other.carbs == this.carbs &&
          other.fiber == this.fiber &&
          other.quantity == this.quantity &&
          other.priceNpr == this.priceNpr &&
          other.purchasedAt == this.purchasedAt &&
          other.mfgDate == this.mfgDate &&
          other.expiryDate == this.expiryDate &&
          other.expiryKind == this.expiryKind &&
          other.expirySource == this.expirySource &&
          other.consumedAt == this.consumedAt &&
          other.notifId == this.notifId);
}

class PurchasesCompanion extends UpdateCompanion<Purchase> {
  final Value<String> id;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String?> productId;
  final Value<String?> barcode;
  final Value<String> productName;
  final Value<ProductCategory> category;
  final Value<double?> energyKcal;
  final Value<double?> sugars;
  final Value<double?> fat;
  final Value<double?> satFat;
  final Value<double?> salt;
  final Value<double?> protein;
  final Value<double?> carbs;
  final Value<double?> fiber;
  final Value<int> quantity;
  final Value<double?> priceNpr;
  final Value<DateTime> purchasedAt;
  final Value<DateTime?> mfgDate;
  final Value<DateTime?> expiryDate;
  final Value<ExpiryKind> expiryKind;
  final Value<ExpirySource?> expirySource;
  final Value<DateTime?> consumedAt;
  final Value<int> notifId;
  final Value<int> rowid;
  const PurchasesCompanion({
    this.id = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.productId = const Value.absent(),
    this.barcode = const Value.absent(),
    this.productName = const Value.absent(),
    this.category = const Value.absent(),
    this.energyKcal = const Value.absent(),
    this.sugars = const Value.absent(),
    this.fat = const Value.absent(),
    this.satFat = const Value.absent(),
    this.salt = const Value.absent(),
    this.protein = const Value.absent(),
    this.carbs = const Value.absent(),
    this.fiber = const Value.absent(),
    this.quantity = const Value.absent(),
    this.priceNpr = const Value.absent(),
    this.purchasedAt = const Value.absent(),
    this.mfgDate = const Value.absent(),
    this.expiryDate = const Value.absent(),
    this.expiryKind = const Value.absent(),
    this.expirySource = const Value.absent(),
    this.consumedAt = const Value.absent(),
    this.notifId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PurchasesCompanion.insert({
    this.id = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.productId = const Value.absent(),
    this.barcode = const Value.absent(),
    required String productName,
    required ProductCategory category,
    this.energyKcal = const Value.absent(),
    this.sugars = const Value.absent(),
    this.fat = const Value.absent(),
    this.satFat = const Value.absent(),
    this.salt = const Value.absent(),
    this.protein = const Value.absent(),
    this.carbs = const Value.absent(),
    this.fiber = const Value.absent(),
    this.quantity = const Value.absent(),
    this.priceNpr = const Value.absent(),
    required DateTime purchasedAt,
    this.mfgDate = const Value.absent(),
    this.expiryDate = const Value.absent(),
    this.expiryKind = const Value.absent(),
    this.expirySource = const Value.absent(),
    this.consumedAt = const Value.absent(),
    required int notifId,
    this.rowid = const Value.absent(),
  }) : productName = Value(productName),
       category = Value(category),
       purchasedAt = Value(purchasedAt),
       notifId = Value(notifId);
  static Insertable<Purchase> custom({
    Expression<String>? id,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? productId,
    Expression<String>? barcode,
    Expression<String>? productName,
    Expression<String>? category,
    Expression<double>? energyKcal,
    Expression<double>? sugars,
    Expression<double>? fat,
    Expression<double>? satFat,
    Expression<double>? salt,
    Expression<double>? protein,
    Expression<double>? carbs,
    Expression<double>? fiber,
    Expression<int>? quantity,
    Expression<double>? priceNpr,
    Expression<DateTime>? purchasedAt,
    Expression<DateTime>? mfgDate,
    Expression<DateTime>? expiryDate,
    Expression<String>? expiryKind,
    Expression<String>? expirySource,
    Expression<DateTime>? consumedAt,
    Expression<int>? notifId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (productId != null) 'product_id': productId,
      if (barcode != null) 'barcode': barcode,
      if (productName != null) 'product_name': productName,
      if (category != null) 'category': category,
      if (energyKcal != null) 'energy_kcal': energyKcal,
      if (sugars != null) 'sugars': sugars,
      if (fat != null) 'fat': fat,
      if (satFat != null) 'sat_fat': satFat,
      if (salt != null) 'salt': salt,
      if (protein != null) 'protein': protein,
      if (carbs != null) 'carbs': carbs,
      if (fiber != null) 'fiber': fiber,
      if (quantity != null) 'quantity': quantity,
      if (priceNpr != null) 'price_npr': priceNpr,
      if (purchasedAt != null) 'purchased_at': purchasedAt,
      if (mfgDate != null) 'mfg_date': mfgDate,
      if (expiryDate != null) 'expiry_date': expiryDate,
      if (expiryKind != null) 'expiry_kind': expiryKind,
      if (expirySource != null) 'expiry_source': expirySource,
      if (consumedAt != null) 'consumed_at': consumedAt,
      if (notifId != null) 'notif_id': notifId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PurchasesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String?>? productId,
    Value<String?>? barcode,
    Value<String>? productName,
    Value<ProductCategory>? category,
    Value<double?>? energyKcal,
    Value<double?>? sugars,
    Value<double?>? fat,
    Value<double?>? satFat,
    Value<double?>? salt,
    Value<double?>? protein,
    Value<double?>? carbs,
    Value<double?>? fiber,
    Value<int>? quantity,
    Value<double?>? priceNpr,
    Value<DateTime>? purchasedAt,
    Value<DateTime?>? mfgDate,
    Value<DateTime?>? expiryDate,
    Value<ExpiryKind>? expiryKind,
    Value<ExpirySource?>? expirySource,
    Value<DateTime?>? consumedAt,
    Value<int>? notifId,
    Value<int>? rowid,
  }) {
    return PurchasesCompanion(
      id: id ?? this.id,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      productId: productId ?? this.productId,
      barcode: barcode ?? this.barcode,
      productName: productName ?? this.productName,
      category: category ?? this.category,
      energyKcal: energyKcal ?? this.energyKcal,
      sugars: sugars ?? this.sugars,
      fat: fat ?? this.fat,
      satFat: satFat ?? this.satFat,
      salt: salt ?? this.salt,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fiber: fiber ?? this.fiber,
      quantity: quantity ?? this.quantity,
      priceNpr: priceNpr ?? this.priceNpr,
      purchasedAt: purchasedAt ?? this.purchasedAt,
      mfgDate: mfgDate ?? this.mfgDate,
      expiryDate: expiryDate ?? this.expiryDate,
      expiryKind: expiryKind ?? this.expiryKind,
      expirySource: expirySource ?? this.expirySource,
      consumedAt: consumedAt ?? this.consumedAt,
      notifId: notifId ?? this.notifId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (productName.present) {
      map['product_name'] = Variable<String>(productName.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(
        $PurchasesTable.$convertercategory.toSql(category.value),
      );
    }
    if (energyKcal.present) {
      map['energy_kcal'] = Variable<double>(energyKcal.value);
    }
    if (sugars.present) {
      map['sugars'] = Variable<double>(sugars.value);
    }
    if (fat.present) {
      map['fat'] = Variable<double>(fat.value);
    }
    if (satFat.present) {
      map['sat_fat'] = Variable<double>(satFat.value);
    }
    if (salt.present) {
      map['salt'] = Variable<double>(salt.value);
    }
    if (protein.present) {
      map['protein'] = Variable<double>(protein.value);
    }
    if (carbs.present) {
      map['carbs'] = Variable<double>(carbs.value);
    }
    if (fiber.present) {
      map['fiber'] = Variable<double>(fiber.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (priceNpr.present) {
      map['price_npr'] = Variable<double>(priceNpr.value);
    }
    if (purchasedAt.present) {
      map['purchased_at'] = Variable<DateTime>(purchasedAt.value);
    }
    if (mfgDate.present) {
      map['mfg_date'] = Variable<DateTime>(mfgDate.value);
    }
    if (expiryDate.present) {
      map['expiry_date'] = Variable<DateTime>(expiryDate.value);
    }
    if (expiryKind.present) {
      map['expiry_kind'] = Variable<String>(
        $PurchasesTable.$converterexpiryKind.toSql(expiryKind.value),
      );
    }
    if (expirySource.present) {
      map['expiry_source'] = Variable<String>(
        $PurchasesTable.$converterexpirySourcen.toSql(expirySource.value),
      );
    }
    if (consumedAt.present) {
      map['consumed_at'] = Variable<DateTime>(consumedAt.value);
    }
    if (notifId.present) {
      map['notif_id'] = Variable<int>(notifId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PurchasesCompanion(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('productId: $productId, ')
          ..write('barcode: $barcode, ')
          ..write('productName: $productName, ')
          ..write('category: $category, ')
          ..write('energyKcal: $energyKcal, ')
          ..write('sugars: $sugars, ')
          ..write('fat: $fat, ')
          ..write('satFat: $satFat, ')
          ..write('salt: $salt, ')
          ..write('protein: $protein, ')
          ..write('carbs: $carbs, ')
          ..write('fiber: $fiber, ')
          ..write('quantity: $quantity, ')
          ..write('priceNpr: $priceNpr, ')
          ..write('purchasedAt: $purchasedAt, ')
          ..write('mfgDate: $mfgDate, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('expiryKind: $expiryKind, ')
          ..write('expirySource: $expirySource, ')
          ..write('consumedAt: $consumedAt, ')
          ..write('notifId: $notifId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HealthProfileTable extends HealthProfile
    with TableInfo<$HealthProfileTable, HealthProfileData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HealthProfileTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _birthYearMeta = const VerificationMeta(
    'birthYear',
  );
  @override
  late final GeneratedColumn<int> birthYear = GeneratedColumn<int>(
    'birth_year',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Sex, String> sex =
      GeneratedColumn<String>(
        'sex',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Sex>($HealthProfileTable.$convertersex);
  static const VerificationMeta _heightCmMeta = const VerificationMeta(
    'heightCm',
  );
  @override
  late final GeneratedColumn<double> heightCm = GeneratedColumn<double>(
    'height_cm',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ActivityLevel, String>
  activityLevel = GeneratedColumn<String>(
    'activity_level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<ActivityLevel>($HealthProfileTable.$converteractivityLevel);
  static const VerificationMeta _householdSizeMeta = const VerificationMeta(
    'householdSize',
  );
  @override
  late final GeneratedColumn<int> householdSize = GeneratedColumn<int>(
    'household_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<HealthCondition>, String>
  conditions =
      GeneratedColumn<String>(
        'conditions',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<HealthCondition>>(
        $HealthProfileTable.$converterconditions,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    updatedAt,
    deletedAt,
    birthYear,
    sex,
    heightCm,
    weightKg,
    activityLevel,
    householdSize,
    conditions,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'health_profile';
  @override
  VerificationContext validateIntegrity(
    Insertable<HealthProfileData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('birth_year')) {
      context.handle(
        _birthYearMeta,
        birthYear.isAcceptableOrUnknown(data['birth_year']!, _birthYearMeta),
      );
    } else if (isInserting) {
      context.missing(_birthYearMeta);
    }
    if (data.containsKey('height_cm')) {
      context.handle(
        _heightCmMeta,
        heightCm.isAcceptableOrUnknown(data['height_cm']!, _heightCmMeta),
      );
    } else if (isInserting) {
      context.missing(_heightCmMeta);
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    } else if (isInserting) {
      context.missing(_weightKgMeta);
    }
    if (data.containsKey('household_size')) {
      context.handle(
        _householdSizeMeta,
        householdSize.isAcceptableOrUnknown(
          data['household_size']!,
          _householdSizeMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HealthProfileData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HealthProfileData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      birthYear: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}birth_year'],
      )!,
      sex: $HealthProfileTable.$convertersex.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sex'],
        )!,
      ),
      heightCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}height_cm'],
      )!,
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      )!,
      activityLevel: $HealthProfileTable.$converteractivityLevel.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}activity_level'],
        )!,
      ),
      householdSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}household_size'],
      )!,
      conditions: $HealthProfileTable.$converterconditions.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}conditions'],
        )!,
      ),
    );
  }

  @override
  $HealthProfileTable createAlias(String alias) {
    return $HealthProfileTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Sex, String, String> $convertersex =
      const EnumNameConverter<Sex>(Sex.values);
  static JsonTypeConverter2<ActivityLevel, String, String>
  $converteractivityLevel = const EnumNameConverter<ActivityLevel>(
    ActivityLevel.values,
  );
  static TypeConverter<List<HealthCondition>, String> $converterconditions =
      const ConditionsConverter();
}

class HealthProfileData extends DataClass
    implements Insertable<HealthProfileData> {
  final String id;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final int birthYear;
  final Sex sex;
  final double heightCm;
  final double weightKg;
  final ActivityLevel activityLevel;
  final int householdSize;
  final List<HealthCondition> conditions;
  const HealthProfileData({
    required this.id,
    required this.updatedAt,
    this.deletedAt,
    required this.birthYear,
    required this.sex,
    required this.heightCm,
    required this.weightKg,
    required this.activityLevel,
    required this.householdSize,
    required this.conditions,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['birth_year'] = Variable<int>(birthYear);
    {
      map['sex'] = Variable<String>(
        $HealthProfileTable.$convertersex.toSql(sex),
      );
    }
    map['height_cm'] = Variable<double>(heightCm);
    map['weight_kg'] = Variable<double>(weightKg);
    {
      map['activity_level'] = Variable<String>(
        $HealthProfileTable.$converteractivityLevel.toSql(activityLevel),
      );
    }
    map['household_size'] = Variable<int>(householdSize);
    {
      map['conditions'] = Variable<String>(
        $HealthProfileTable.$converterconditions.toSql(conditions),
      );
    }
    return map;
  }

  HealthProfileCompanion toCompanion(bool nullToAbsent) {
    return HealthProfileCompanion(
      id: Value(id),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      birthYear: Value(birthYear),
      sex: Value(sex),
      heightCm: Value(heightCm),
      weightKg: Value(weightKg),
      activityLevel: Value(activityLevel),
      householdSize: Value(householdSize),
      conditions: Value(conditions),
    );
  }

  factory HealthProfileData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HealthProfileData(
      id: serializer.fromJson<String>(json['id']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      birthYear: serializer.fromJson<int>(json['birthYear']),
      sex: $HealthProfileTable.$convertersex.fromJson(
        serializer.fromJson<String>(json['sex']),
      ),
      heightCm: serializer.fromJson<double>(json['heightCm']),
      weightKg: serializer.fromJson<double>(json['weightKg']),
      activityLevel: $HealthProfileTable.$converteractivityLevel.fromJson(
        serializer.fromJson<String>(json['activityLevel']),
      ),
      householdSize: serializer.fromJson<int>(json['householdSize']),
      conditions: serializer.fromJson<List<HealthCondition>>(
        json['conditions'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'birthYear': serializer.toJson<int>(birthYear),
      'sex': serializer.toJson<String>(
        $HealthProfileTable.$convertersex.toJson(sex),
      ),
      'heightCm': serializer.toJson<double>(heightCm),
      'weightKg': serializer.toJson<double>(weightKg),
      'activityLevel': serializer.toJson<String>(
        $HealthProfileTable.$converteractivityLevel.toJson(activityLevel),
      ),
      'householdSize': serializer.toJson<int>(householdSize),
      'conditions': serializer.toJson<List<HealthCondition>>(conditions),
    };
  }

  HealthProfileData copyWith({
    String? id,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    int? birthYear,
    Sex? sex,
    double? heightCm,
    double? weightKg,
    ActivityLevel? activityLevel,
    int? householdSize,
    List<HealthCondition>? conditions,
  }) => HealthProfileData(
    id: id ?? this.id,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    birthYear: birthYear ?? this.birthYear,
    sex: sex ?? this.sex,
    heightCm: heightCm ?? this.heightCm,
    weightKg: weightKg ?? this.weightKg,
    activityLevel: activityLevel ?? this.activityLevel,
    householdSize: householdSize ?? this.householdSize,
    conditions: conditions ?? this.conditions,
  );
  HealthProfileData copyWithCompanion(HealthProfileCompanion data) {
    return HealthProfileData(
      id: data.id.present ? data.id.value : this.id,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      birthYear: data.birthYear.present ? data.birthYear.value : this.birthYear,
      sex: data.sex.present ? data.sex.value : this.sex,
      heightCm: data.heightCm.present ? data.heightCm.value : this.heightCm,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      activityLevel: data.activityLevel.present
          ? data.activityLevel.value
          : this.activityLevel,
      householdSize: data.householdSize.present
          ? data.householdSize.value
          : this.householdSize,
      conditions: data.conditions.present
          ? data.conditions.value
          : this.conditions,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HealthProfileData(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('birthYear: $birthYear, ')
          ..write('sex: $sex, ')
          ..write('heightCm: $heightCm, ')
          ..write('weightKg: $weightKg, ')
          ..write('activityLevel: $activityLevel, ')
          ..write('householdSize: $householdSize, ')
          ..write('conditions: $conditions')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    updatedAt,
    deletedAt,
    birthYear,
    sex,
    heightCm,
    weightKg,
    activityLevel,
    householdSize,
    conditions,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HealthProfileData &&
          other.id == this.id &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.birthYear == this.birthYear &&
          other.sex == this.sex &&
          other.heightCm == this.heightCm &&
          other.weightKg == this.weightKg &&
          other.activityLevel == this.activityLevel &&
          other.householdSize == this.householdSize &&
          other.conditions == this.conditions);
}

class HealthProfileCompanion extends UpdateCompanion<HealthProfileData> {
  final Value<String> id;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> birthYear;
  final Value<Sex> sex;
  final Value<double> heightCm;
  final Value<double> weightKg;
  final Value<ActivityLevel> activityLevel;
  final Value<int> householdSize;
  final Value<List<HealthCondition>> conditions;
  final Value<int> rowid;
  const HealthProfileCompanion({
    this.id = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.birthYear = const Value.absent(),
    this.sex = const Value.absent(),
    this.heightCm = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.activityLevel = const Value.absent(),
    this.householdSize = const Value.absent(),
    this.conditions = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HealthProfileCompanion.insert({
    this.id = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required int birthYear,
    required Sex sex,
    required double heightCm,
    required double weightKg,
    required ActivityLevel activityLevel,
    this.householdSize = const Value.absent(),
    this.conditions = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : birthYear = Value(birthYear),
       sex = Value(sex),
       heightCm = Value(heightCm),
       weightKg = Value(weightKg),
       activityLevel = Value(activityLevel);
  static Insertable<HealthProfileData> custom({
    Expression<String>? id,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? birthYear,
    Expression<String>? sex,
    Expression<double>? heightCm,
    Expression<double>? weightKg,
    Expression<String>? activityLevel,
    Expression<int>? householdSize,
    Expression<String>? conditions,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (birthYear != null) 'birth_year': birthYear,
      if (sex != null) 'sex': sex,
      if (heightCm != null) 'height_cm': heightCm,
      if (weightKg != null) 'weight_kg': weightKg,
      if (activityLevel != null) 'activity_level': activityLevel,
      if (householdSize != null) 'household_size': householdSize,
      if (conditions != null) 'conditions': conditions,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HealthProfileCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? birthYear,
    Value<Sex>? sex,
    Value<double>? heightCm,
    Value<double>? weightKg,
    Value<ActivityLevel>? activityLevel,
    Value<int>? householdSize,
    Value<List<HealthCondition>>? conditions,
    Value<int>? rowid,
  }) {
    return HealthProfileCompanion(
      id: id ?? this.id,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      birthYear: birthYear ?? this.birthYear,
      sex: sex ?? this.sex,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      activityLevel: activityLevel ?? this.activityLevel,
      householdSize: householdSize ?? this.householdSize,
      conditions: conditions ?? this.conditions,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (birthYear.present) {
      map['birth_year'] = Variable<int>(birthYear.value);
    }
    if (sex.present) {
      map['sex'] = Variable<String>(
        $HealthProfileTable.$convertersex.toSql(sex.value),
      );
    }
    if (heightCm.present) {
      map['height_cm'] = Variable<double>(heightCm.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (activityLevel.present) {
      map['activity_level'] = Variable<String>(
        $HealthProfileTable.$converteractivityLevel.toSql(activityLevel.value),
      );
    }
    if (householdSize.present) {
      map['household_size'] = Variable<int>(householdSize.value);
    }
    if (conditions.present) {
      map['conditions'] = Variable<String>(
        $HealthProfileTable.$converterconditions.toSql(conditions.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HealthProfileCompanion(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('birthYear: $birthYear, ')
          ..write('sex: $sex, ')
          ..write('heightCm: $heightCm, ')
          ..write('weightKg: $weightKg, ')
          ..write('activityLevel: $activityLevel, ')
          ..write('householdSize: $householdSize, ')
          ..write('conditions: $conditions, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncStateTable extends SyncState
    with TableInfo<$SyncStateTable, SyncStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncStateTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _syncedTableMeta = const VerificationMeta(
    'syncedTable',
  );
  @override
  late final GeneratedColumn<String> syncedTable = GeneratedColumn<String>(
    'table_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastPushAtMeta = const VerificationMeta(
    'lastPushAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastPushAt = GeneratedColumn<DateTime>(
    'last_push_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastPullCursorMeta = const VerificationMeta(
    'lastPullCursor',
  );
  @override
  late final GeneratedColumn<DateTime> lastPullCursor =
      GeneratedColumn<DateTime>(
        'last_pull_cursor',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    syncedTable,
    lastPushAt,
    lastPullCursor,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('table_name')) {
      context.handle(
        _syncedTableMeta,
        syncedTable.isAcceptableOrUnknown(
          data['table_name']!,
          _syncedTableMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_syncedTableMeta);
    }
    if (data.containsKey('last_push_at')) {
      context.handle(
        _lastPushAtMeta,
        lastPushAt.isAcceptableOrUnknown(
          data['last_push_at']!,
          _lastPushAtMeta,
        ),
      );
    }
    if (data.containsKey('last_pull_cursor')) {
      context.handle(
        _lastPullCursorMeta,
        lastPullCursor.isAcceptableOrUnknown(
          data['last_pull_cursor']!,
          _lastPullCursorMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {syncedTable};
  @override
  SyncStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncStateRow(
      syncedTable: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}table_name'],
      )!,
      lastPushAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_push_at'],
      ),
      lastPullCursor: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_pull_cursor'],
      ),
    );
  }

  @override
  $SyncStateTable createAlias(String alias) {
    return $SyncStateTable(attachedDatabase, alias);
  }
}

class SyncStateRow extends DataClass implements Insertable<SyncStateRow> {
  final String syncedTable;

  /// Device clock: local rows changed after this still need pushing.
  final DateTime? lastPushAt;

  /// Server clock: the highest server_updated_at already pulled.
  final DateTime? lastPullCursor;
  const SyncStateRow({
    required this.syncedTable,
    this.lastPushAt,
    this.lastPullCursor,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['table_name'] = Variable<String>(syncedTable);
    if (!nullToAbsent || lastPushAt != null) {
      map['last_push_at'] = Variable<DateTime>(lastPushAt);
    }
    if (!nullToAbsent || lastPullCursor != null) {
      map['last_pull_cursor'] = Variable<DateTime>(lastPullCursor);
    }
    return map;
  }

  SyncStateCompanion toCompanion(bool nullToAbsent) {
    return SyncStateCompanion(
      syncedTable: Value(syncedTable),
      lastPushAt: lastPushAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPushAt),
      lastPullCursor: lastPullCursor == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPullCursor),
    );
  }

  factory SyncStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncStateRow(
      syncedTable: serializer.fromJson<String>(json['syncedTable']),
      lastPushAt: serializer.fromJson<DateTime?>(json['lastPushAt']),
      lastPullCursor: serializer.fromJson<DateTime?>(json['lastPullCursor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'syncedTable': serializer.toJson<String>(syncedTable),
      'lastPushAt': serializer.toJson<DateTime?>(lastPushAt),
      'lastPullCursor': serializer.toJson<DateTime?>(lastPullCursor),
    };
  }

  SyncStateRow copyWith({
    String? syncedTable,
    Value<DateTime?> lastPushAt = const Value.absent(),
    Value<DateTime?> lastPullCursor = const Value.absent(),
  }) => SyncStateRow(
    syncedTable: syncedTable ?? this.syncedTable,
    lastPushAt: lastPushAt.present ? lastPushAt.value : this.lastPushAt,
    lastPullCursor: lastPullCursor.present
        ? lastPullCursor.value
        : this.lastPullCursor,
  );
  SyncStateRow copyWithCompanion(SyncStateCompanion data) {
    return SyncStateRow(
      syncedTable: data.syncedTable.present
          ? data.syncedTable.value
          : this.syncedTable,
      lastPushAt: data.lastPushAt.present
          ? data.lastPushAt.value
          : this.lastPushAt,
      lastPullCursor: data.lastPullCursor.present
          ? data.lastPullCursor.value
          : this.lastPullCursor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateRow(')
          ..write('syncedTable: $syncedTable, ')
          ..write('lastPushAt: $lastPushAt, ')
          ..write('lastPullCursor: $lastPullCursor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(syncedTable, lastPushAt, lastPullCursor);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncStateRow &&
          other.syncedTable == this.syncedTable &&
          other.lastPushAt == this.lastPushAt &&
          other.lastPullCursor == this.lastPullCursor);
}

class SyncStateCompanion extends UpdateCompanion<SyncStateRow> {
  final Value<String> syncedTable;
  final Value<DateTime?> lastPushAt;
  final Value<DateTime?> lastPullCursor;
  final Value<int> rowid;
  const SyncStateCompanion({
    this.syncedTable = const Value.absent(),
    this.lastPushAt = const Value.absent(),
    this.lastPullCursor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncStateCompanion.insert({
    required String syncedTable,
    this.lastPushAt = const Value.absent(),
    this.lastPullCursor = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : syncedTable = Value(syncedTable);
  static Insertable<SyncStateRow> custom({
    Expression<String>? syncedTable,
    Expression<DateTime>? lastPushAt,
    Expression<DateTime>? lastPullCursor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (syncedTable != null) 'table_name': syncedTable,
      if (lastPushAt != null) 'last_push_at': lastPushAt,
      if (lastPullCursor != null) 'last_pull_cursor': lastPullCursor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncStateCompanion copyWith({
    Value<String>? syncedTable,
    Value<DateTime?>? lastPushAt,
    Value<DateTime?>? lastPullCursor,
    Value<int>? rowid,
  }) {
    return SyncStateCompanion(
      syncedTable: syncedTable ?? this.syncedTable,
      lastPushAt: lastPushAt ?? this.lastPushAt,
      lastPullCursor: lastPullCursor ?? this.lastPullCursor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (syncedTable.present) {
      map['table_name'] = Variable<String>(syncedTable.value);
    }
    if (lastPushAt.present) {
      map['last_push_at'] = Variable<DateTime>(lastPushAt.value);
    }
    if (lastPullCursor.present) {
      map['last_pull_cursor'] = Variable<DateTime>(lastPullCursor.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateCompanion(')
          ..write('syncedTable: $syncedTable, ')
          ..write('lastPushAt: $lastPushAt, ')
          ..write('lastPullCursor: $lastPullCursor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ProductsTable products = $ProductsTable(this);
  late final $PurchasesTable purchases = $PurchasesTable(this);
  late final $HealthProfileTable healthProfile = $HealthProfileTable(this);
  late final $SyncStateTable syncState = $SyncStateTable(this);
  late final Index productsBarcodeActive = Index(
    'products_barcode_active',
    'CREATE UNIQUE INDEX products_barcode_active ON products (barcode) WHERE deleted_at IS NULL',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    products,
    purchases,
    healthProfile,
    syncState,
    productsBarcodeActive,
  ];
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$ProductsTableCreateCompanionBuilder = ProductsCompanion Function({
  Value<String> id,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String?> barcode,
  required String name,
  Value<String?> brand,
  Value<String?> imageUrl,
  required ProductCategory category,
  Value<double?> packSizeG,
  Value<double?> energyKcal100g,
  Value<double?> sugars100g,
  Value<double?> fat100g,
  Value<double?> satFat100g,
  Value<double?> salt100g,
  Value<double?> protein100g,
  Value<double?> carbs100g,
  Value<double?> fiber100g,
  required ProductSource source,
  Value<DateTime?> fetchedAt,
  Value<int> rowid,
});
typedef $$ProductsTableUpdateCompanionBuilder = ProductsCompanion Function({
  Value<String> id,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String?> barcode,
  Value<String> name,
  Value<String?> brand,
  Value<String?> imageUrl,
  Value<ProductCategory> category,
  Value<double?> packSizeG,
  Value<double?> energyKcal100g,
  Value<double?> sugars100g,
  Value<double?> fat100g,
  Value<double?> satFat100g,
  Value<double?> salt100g,
  Value<double?> protein100g,
  Value<double?> carbs100g,
  Value<double?> fiber100g,
  Value<ProductSource> source,
  Value<DateTime?> fetchedAt,
  Value<int> rowid,
});

class $$ProductsTableFilterComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableFilterComposer({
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

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ProductCategory, ProductCategory, String>
  get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<double> get packSizeG => $composableBuilder(
    column: $table.packSizeG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get energyKcal100g => $composableBuilder(
    column: $table.energyKcal100g,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sugars100g => $composableBuilder(
    column: $table.sugars100g,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fat100g => $composableBuilder(
    column: $table.fat100g,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get satFat100g => $composableBuilder(
    column: $table.satFat100g,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get salt100g => $composableBuilder(
    column: $table.salt100g,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get protein100g => $composableBuilder(
    column: $table.protein100g,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get carbs100g => $composableBuilder(
    column: $table.carbs100g,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fiber100g => $composableBuilder(
    column: $table.fiber100g,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ProductSource, ProductSource, String>
  get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProductsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get packSizeG => $composableBuilder(
    column: $table.packSizeG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get energyKcal100g => $composableBuilder(
    column: $table.energyKcal100g,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sugars100g => $composableBuilder(
    column: $table.sugars100g,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fat100g => $composableBuilder(
    column: $table.fat100g,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get satFat100g => $composableBuilder(
    column: $table.satFat100g,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get salt100g => $composableBuilder(
    column: $table.salt100g,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get protein100g => $composableBuilder(
    column: $table.protein100g,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get carbs100g => $composableBuilder(
    column: $table.carbs100g,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fiber100g => $composableBuilder(
    column: $table.fiber100g,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProductsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get brand =>
      $composableBuilder(column: $table.brand, builder: (column) => column);

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ProductCategory, String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<double> get packSizeG =>
      $composableBuilder(column: $table.packSizeG, builder: (column) => column);

  GeneratedColumn<double> get energyKcal100g => $composableBuilder(
    column: $table.energyKcal100g,
    builder: (column) => column,
  );

  GeneratedColumn<double> get sugars100g => $composableBuilder(
    column: $table.sugars100g,
    builder: (column) => column,
  );

  GeneratedColumn<double> get fat100g =>
      $composableBuilder(column: $table.fat100g, builder: (column) => column);

  GeneratedColumn<double> get satFat100g => $composableBuilder(
    column: $table.satFat100g,
    builder: (column) => column,
  );

  GeneratedColumn<double> get salt100g =>
      $composableBuilder(column: $table.salt100g, builder: (column) => column);

  GeneratedColumn<double> get protein100g => $composableBuilder(
    column: $table.protein100g,
    builder: (column) => column,
  );

  GeneratedColumn<double> get carbs100g =>
      $composableBuilder(column: $table.carbs100g, builder: (column) => column);

  GeneratedColumn<double> get fiber100g =>
      $composableBuilder(column: $table.fiber100g, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ProductSource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$ProductsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductsTable,
          Product,
          $$ProductsTableFilterComposer,
          $$ProductsTableOrderingComposer,
          $$ProductsTableAnnotationComposer,
          $$ProductsTableCreateCompanionBuilder,
          $$ProductsTableUpdateCompanionBuilder,
          (Product, BaseReferences<_$AppDatabase, $ProductsTable, Product>),
          Product,
          PrefetchHooks Function()
        > {
  $$ProductsTableTableManager(_$AppDatabase db, $ProductsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> barcode = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> brand = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<ProductCategory> category = const Value.absent(),
                Value<double?> packSizeG = const Value.absent(),
                Value<double?> energyKcal100g = const Value.absent(),
                Value<double?> sugars100g = const Value.absent(),
                Value<double?> fat100g = const Value.absent(),
                Value<double?> satFat100g = const Value.absent(),
                Value<double?> salt100g = const Value.absent(),
                Value<double?> protein100g = const Value.absent(),
                Value<double?> carbs100g = const Value.absent(),
                Value<double?> fiber100g = const Value.absent(),
                Value<ProductSource> source = const Value.absent(),
                Value<DateTime?> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductsCompanion(
                id: id,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                barcode: barcode,
                name: name,
                brand: brand,
                imageUrl: imageUrl,
                category: category,
                packSizeG: packSizeG,
                energyKcal100g: energyKcal100g,
                sugars100g: sugars100g,
                fat100g: fat100g,
                satFat100g: satFat100g,
                salt100g: salt100g,
                protein100g: protein100g,
                carbs100g: carbs100g,
                fiber100g: fiber100g,
                source: source,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> barcode = const Value.absent(),
                required String name,
                Value<String?> brand = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                required ProductCategory category,
                Value<double?> packSizeG = const Value.absent(),
                Value<double?> energyKcal100g = const Value.absent(),
                Value<double?> sugars100g = const Value.absent(),
                Value<double?> fat100g = const Value.absent(),
                Value<double?> satFat100g = const Value.absent(),
                Value<double?> salt100g = const Value.absent(),
                Value<double?> protein100g = const Value.absent(),
                Value<double?> carbs100g = const Value.absent(),
                Value<double?> fiber100g = const Value.absent(),
                required ProductSource source,
                Value<DateTime?> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductsCompanion.insert(
                id: id,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                barcode: barcode,
                name: name,
                brand: brand,
                imageUrl: imageUrl,
                category: category,
                packSizeG: packSizeG,
                energyKcal100g: energyKcal100g,
                sugars100g: sugars100g,
                fat100g: fat100g,
                satFat100g: satFat100g,
                salt100g: salt100g,
                protein100g: protein100g,
                carbs100g: carbs100g,
                fiber100g: fiber100g,
                source: source,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProductsTable, Product>(table),
                  BaseReferences<_$AppDatabase, $ProductsTable, Product>(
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

typedef $$ProductsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductsTable,
      Product,
      $$ProductsTableFilterComposer,
      $$ProductsTableOrderingComposer,
      $$ProductsTableAnnotationComposer,
      $$ProductsTableCreateCompanionBuilder,
      $$ProductsTableUpdateCompanionBuilder,
      (Product, BaseReferences<_$AppDatabase, $ProductsTable, Product>),
      Product,
      PrefetchHooks Function()
    >;
typedef $$PurchasesTableCreateCompanionBuilder = PurchasesCompanion Function({
  Value<String> id,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String?> productId,
  Value<String?> barcode,
  required String productName,
  required ProductCategory category,
  Value<double?> energyKcal,
  Value<double?> sugars,
  Value<double?> fat,
  Value<double?> satFat,
  Value<double?> salt,
  Value<double?> protein,
  Value<double?> carbs,
  Value<double?> fiber,
  Value<int> quantity,
  Value<double?> priceNpr,
  required DateTime purchasedAt,
  Value<DateTime?> mfgDate,
  Value<DateTime?> expiryDate,
  Value<ExpiryKind> expiryKind,
  Value<ExpirySource?> expirySource,
  Value<DateTime?> consumedAt,
  required int notifId,
  Value<int> rowid,
});
typedef $$PurchasesTableUpdateCompanionBuilder = PurchasesCompanion Function({
  Value<String> id,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String?> productId,
  Value<String?> barcode,
  Value<String> productName,
  Value<ProductCategory> category,
  Value<double?> energyKcal,
  Value<double?> sugars,
  Value<double?> fat,
  Value<double?> satFat,
  Value<double?> salt,
  Value<double?> protein,
  Value<double?> carbs,
  Value<double?> fiber,
  Value<int> quantity,
  Value<double?> priceNpr,
  Value<DateTime> purchasedAt,
  Value<DateTime?> mfgDate,
  Value<DateTime?> expiryDate,
  Value<ExpiryKind> expiryKind,
  Value<ExpirySource?> expirySource,
  Value<DateTime?> consumedAt,
  Value<int> notifId,
  Value<int> rowid,
});

class $$PurchasesTableFilterComposer
    extends Composer<_$AppDatabase, $PurchasesTable> {
  $$PurchasesTableFilterComposer({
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

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ProductCategory, ProductCategory, String>
  get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<double> get energyKcal => $composableBuilder(
    column: $table.energyKcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sugars => $composableBuilder(
    column: $table.sugars,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fat => $composableBuilder(
    column: $table.fat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get satFat => $composableBuilder(
    column: $table.satFat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get salt => $composableBuilder(
    column: $table.salt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get protein => $composableBuilder(
    column: $table.protein,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get carbs => $composableBuilder(
    column: $table.carbs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fiber => $composableBuilder(
    column: $table.fiber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get priceNpr => $composableBuilder(
    column: $table.priceNpr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get purchasedAt => $composableBuilder(
    column: $table.purchasedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get mfgDate => $composableBuilder(
    column: $table.mfgDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ExpiryKind, ExpiryKind, String>
  get expiryKind => $composableBuilder(
    column: $table.expiryKind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<ExpirySource?, ExpirySource, String>
  get expirySource => $composableBuilder(
    column: $table.expirySource,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get consumedAt => $composableBuilder(
    column: $table.consumedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get notifId => $composableBuilder(
    column: $table.notifId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PurchasesTableOrderingComposer
    extends Composer<_$AppDatabase, $PurchasesTable> {
  $$PurchasesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get energyKcal => $composableBuilder(
    column: $table.energyKcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sugars => $composableBuilder(
    column: $table.sugars,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fat => $composableBuilder(
    column: $table.fat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get satFat => $composableBuilder(
    column: $table.satFat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get salt => $composableBuilder(
    column: $table.salt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get protein => $composableBuilder(
    column: $table.protein,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get carbs => $composableBuilder(
    column: $table.carbs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fiber => $composableBuilder(
    column: $table.fiber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get priceNpr => $composableBuilder(
    column: $table.priceNpr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get purchasedAt => $composableBuilder(
    column: $table.purchasedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get mfgDate => $composableBuilder(
    column: $table.mfgDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expiryKind => $composableBuilder(
    column: $table.expiryKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expirySource => $composableBuilder(
    column: $table.expirySource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get consumedAt => $composableBuilder(
    column: $table.consumedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get notifId => $composableBuilder(
    column: $table.notifId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PurchasesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PurchasesTable> {
  $$PurchasesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumn<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<ProductCategory, String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<double> get energyKcal => $composableBuilder(
    column: $table.energyKcal,
    builder: (column) => column,
  );

  GeneratedColumn<double> get sugars =>
      $composableBuilder(column: $table.sugars, builder: (column) => column);

  GeneratedColumn<double> get fat =>
      $composableBuilder(column: $table.fat, builder: (column) => column);

  GeneratedColumn<double> get satFat =>
      $composableBuilder(column: $table.satFat, builder: (column) => column);

  GeneratedColumn<double> get salt =>
      $composableBuilder(column: $table.salt, builder: (column) => column);

  GeneratedColumn<double> get protein =>
      $composableBuilder(column: $table.protein, builder: (column) => column);

  GeneratedColumn<double> get carbs =>
      $composableBuilder(column: $table.carbs, builder: (column) => column);

  GeneratedColumn<double> get fiber =>
      $composableBuilder(column: $table.fiber, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<double> get priceNpr =>
      $composableBuilder(column: $table.priceNpr, builder: (column) => column);

  GeneratedColumn<DateTime> get purchasedAt => $composableBuilder(
    column: $table.purchasedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get mfgDate =>
      $composableBuilder(column: $table.mfgDate, builder: (column) => column);

  GeneratedColumn<DateTime> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<ExpiryKind, String> get expiryKind =>
      $composableBuilder(
        column: $table.expiryKind,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<ExpirySource?, String> get expirySource =>
      $composableBuilder(
        column: $table.expirySource,
        builder: (column) => column,
      );

  GeneratedColumn<DateTime> get consumedAt => $composableBuilder(
    column: $table.consumedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get notifId =>
      $composableBuilder(column: $table.notifId, builder: (column) => column);
}

class $$PurchasesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PurchasesTable,
          Purchase,
          $$PurchasesTableFilterComposer,
          $$PurchasesTableOrderingComposer,
          $$PurchasesTableAnnotationComposer,
          $$PurchasesTableCreateCompanionBuilder,
          $$PurchasesTableUpdateCompanionBuilder,
          (Purchase, BaseReferences<_$AppDatabase, $PurchasesTable, Purchase>),
          Purchase,
          PrefetchHooks Function()
        > {
  $$PurchasesTableTableManager(_$AppDatabase db, $PurchasesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PurchasesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PurchasesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PurchasesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> productId = const Value.absent(),
                Value<String?> barcode = const Value.absent(),
                Value<String> productName = const Value.absent(),
                Value<ProductCategory> category = const Value.absent(),
                Value<double?> energyKcal = const Value.absent(),
                Value<double?> sugars = const Value.absent(),
                Value<double?> fat = const Value.absent(),
                Value<double?> satFat = const Value.absent(),
                Value<double?> salt = const Value.absent(),
                Value<double?> protein = const Value.absent(),
                Value<double?> carbs = const Value.absent(),
                Value<double?> fiber = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<double?> priceNpr = const Value.absent(),
                Value<DateTime> purchasedAt = const Value.absent(),
                Value<DateTime?> mfgDate = const Value.absent(),
                Value<DateTime?> expiryDate = const Value.absent(),
                Value<ExpiryKind> expiryKind = const Value.absent(),
                Value<ExpirySource?> expirySource = const Value.absent(),
                Value<DateTime?> consumedAt = const Value.absent(),
                Value<int> notifId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PurchasesCompanion(
                id: id,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                productId: productId,
                barcode: barcode,
                productName: productName,
                category: category,
                energyKcal: energyKcal,
                sugars: sugars,
                fat: fat,
                satFat: satFat,
                salt: salt,
                protein: protein,
                carbs: carbs,
                fiber: fiber,
                quantity: quantity,
                priceNpr: priceNpr,
                purchasedAt: purchasedAt,
                mfgDate: mfgDate,
                expiryDate: expiryDate,
                expiryKind: expiryKind,
                expirySource: expirySource,
                consumedAt: consumedAt,
                notifId: notifId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> productId = const Value.absent(),
                Value<String?> barcode = const Value.absent(),
                required String productName,
                required ProductCategory category,
                Value<double?> energyKcal = const Value.absent(),
                Value<double?> sugars = const Value.absent(),
                Value<double?> fat = const Value.absent(),
                Value<double?> satFat = const Value.absent(),
                Value<double?> salt = const Value.absent(),
                Value<double?> protein = const Value.absent(),
                Value<double?> carbs = const Value.absent(),
                Value<double?> fiber = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<double?> priceNpr = const Value.absent(),
                required DateTime purchasedAt,
                Value<DateTime?> mfgDate = const Value.absent(),
                Value<DateTime?> expiryDate = const Value.absent(),
                Value<ExpiryKind> expiryKind = const Value.absent(),
                Value<ExpirySource?> expirySource = const Value.absent(),
                Value<DateTime?> consumedAt = const Value.absent(),
                required int notifId,
                Value<int> rowid = const Value.absent(),
              }) => PurchasesCompanion.insert(
                id: id,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                productId: productId,
                barcode: barcode,
                productName: productName,
                category: category,
                energyKcal: energyKcal,
                sugars: sugars,
                fat: fat,
                satFat: satFat,
                salt: salt,
                protein: protein,
                carbs: carbs,
                fiber: fiber,
                quantity: quantity,
                priceNpr: priceNpr,
                purchasedAt: purchasedAt,
                mfgDate: mfgDate,
                expiryDate: expiryDate,
                expiryKind: expiryKind,
                expirySource: expirySource,
                consumedAt: consumedAt,
                notifId: notifId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PurchasesTable, Purchase>(table),
                  BaseReferences<_$AppDatabase, $PurchasesTable, Purchase>(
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

typedef $$PurchasesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PurchasesTable,
      Purchase,
      $$PurchasesTableFilterComposer,
      $$PurchasesTableOrderingComposer,
      $$PurchasesTableAnnotationComposer,
      $$PurchasesTableCreateCompanionBuilder,
      $$PurchasesTableUpdateCompanionBuilder,
      (Purchase, BaseReferences<_$AppDatabase, $PurchasesTable, Purchase>),
      Purchase,
      PrefetchHooks Function()
    >;
typedef $$HealthProfileTableCreateCompanionBuilder =
    HealthProfileCompanion Function({
      Value<String> id,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      required int birthYear,
      required Sex sex,
      required double heightCm,
      required double weightKg,
      required ActivityLevel activityLevel,
      Value<int> householdSize,
      Value<List<HealthCondition>> conditions,
      Value<int> rowid,
    });
typedef $$HealthProfileTableUpdateCompanionBuilder =
    HealthProfileCompanion Function({
      Value<String> id,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> birthYear,
      Value<Sex> sex,
      Value<double> heightCm,
      Value<double> weightKg,
      Value<ActivityLevel> activityLevel,
      Value<int> householdSize,
      Value<List<HealthCondition>> conditions,
      Value<int> rowid,
    });

class $$HealthProfileTableFilterComposer
    extends Composer<_$AppDatabase, $HealthProfileTable> {
  $$HealthProfileTableFilterComposer({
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

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get birthYear => $composableBuilder(
    column: $table.birthYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Sex, Sex, String> get sex =>
      $composableBuilder(
        column: $table.sex,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get heightCm => $composableBuilder(
    column: $table.heightCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ActivityLevel, ActivityLevel, String>
  get activityLevel => $composableBuilder(
    column: $table.activityLevel,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get householdSize => $composableBuilder(
    column: $table.householdSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    List<HealthCondition>,
    List<HealthCondition>,
    String
  >
  get conditions => $composableBuilder(
    column: $table.conditions,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$HealthProfileTableOrderingComposer
    extends Composer<_$AppDatabase, $HealthProfileTable> {
  $$HealthProfileTableOrderingComposer({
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

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get birthYear => $composableBuilder(
    column: $table.birthYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sex => $composableBuilder(
    column: $table.sex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get heightCm => $composableBuilder(
    column: $table.heightCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activityLevel => $composableBuilder(
    column: $table.activityLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get householdSize => $composableBuilder(
    column: $table.householdSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conditions => $composableBuilder(
    column: $table.conditions,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HealthProfileTableAnnotationComposer
    extends Composer<_$AppDatabase, $HealthProfileTable> {
  $$HealthProfileTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get birthYear =>
      $composableBuilder(column: $table.birthYear, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Sex, String> get sex =>
      $composableBuilder(column: $table.sex, builder: (column) => column);

  GeneratedColumn<double> get heightCm =>
      $composableBuilder(column: $table.heightCm, builder: (column) => column);

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ActivityLevel, String> get activityLevel =>
      $composableBuilder(
        column: $table.activityLevel,
        builder: (column) => column,
      );

  GeneratedColumn<int> get householdSize => $composableBuilder(
    column: $table.householdSize,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<List<HealthCondition>, String>
  get conditions => $composableBuilder(
    column: $table.conditions,
    builder: (column) => column,
  );
}

class $$HealthProfileTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HealthProfileTable,
          HealthProfileData,
          $$HealthProfileTableFilterComposer,
          $$HealthProfileTableOrderingComposer,
          $$HealthProfileTableAnnotationComposer,
          $$HealthProfileTableCreateCompanionBuilder,
          $$HealthProfileTableUpdateCompanionBuilder,
          (
            HealthProfileData,
            BaseReferences<
              _$AppDatabase,
              $HealthProfileTable,
              HealthProfileData
            >,
          ),
          HealthProfileData,
          PrefetchHooks Function()
        > {
  $$HealthProfileTableTableManager(_$AppDatabase db, $HealthProfileTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HealthProfileTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HealthProfileTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HealthProfileTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> birthYear = const Value.absent(),
                Value<Sex> sex = const Value.absent(),
                Value<double> heightCm = const Value.absent(),
                Value<double> weightKg = const Value.absent(),
                Value<ActivityLevel> activityLevel = const Value.absent(),
                Value<int> householdSize = const Value.absent(),
                Value<List<HealthCondition>> conditions = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HealthProfileCompanion(
                id: id,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                birthYear: birthYear,
                sex: sex,
                heightCm: heightCm,
                weightKg: weightKg,
                activityLevel: activityLevel,
                householdSize: householdSize,
                conditions: conditions,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required int birthYear,
                required Sex sex,
                required double heightCm,
                required double weightKg,
                required ActivityLevel activityLevel,
                Value<int> householdSize = const Value.absent(),
                Value<List<HealthCondition>> conditions = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HealthProfileCompanion.insert(
                id: id,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                birthYear: birthYear,
                sex: sex,
                heightCm: heightCm,
                weightKg: weightKg,
                activityLevel: activityLevel,
                householdSize: householdSize,
                conditions: conditions,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HealthProfileTable, HealthProfileData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $HealthProfileTable,
                    HealthProfileData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HealthProfileTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HealthProfileTable,
      HealthProfileData,
      $$HealthProfileTableFilterComposer,
      $$HealthProfileTableOrderingComposer,
      $$HealthProfileTableAnnotationComposer,
      $$HealthProfileTableCreateCompanionBuilder,
      $$HealthProfileTableUpdateCompanionBuilder,
      (
        HealthProfileData,
        BaseReferences<_$AppDatabase, $HealthProfileTable, HealthProfileData>,
      ),
      HealthProfileData,
      PrefetchHooks Function()
    >;
typedef $$SyncStateTableCreateCompanionBuilder = SyncStateCompanion Function({
  required String syncedTable,
  Value<DateTime?> lastPushAt,
  Value<DateTime?> lastPullCursor,
  Value<int> rowid,
});
typedef $$SyncStateTableUpdateCompanionBuilder = SyncStateCompanion Function({
  Value<String> syncedTable,
  Value<DateTime?> lastPushAt,
  Value<DateTime?> lastPullCursor,
  Value<int> rowid,
});

class $$SyncStateTableFilterComposer
    extends Composer<_$AppDatabase, $SyncStateTable> {
  $$SyncStateTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get syncedTable => $composableBuilder(
    column: $table.syncedTable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastPushAt => $composableBuilder(
    column: $table.lastPushAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastPullCursor => $composableBuilder(
    column: $table.lastPullCursor,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncStateTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncStateTable> {
  $$SyncStateTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get syncedTable => $composableBuilder(
    column: $table.syncedTable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastPushAt => $composableBuilder(
    column: $table.lastPushAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastPullCursor => $composableBuilder(
    column: $table.lastPullCursor,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncStateTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncStateTable> {
  $$SyncStateTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get syncedTable => $composableBuilder(
    column: $table.syncedTable,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastPushAt => $composableBuilder(
    column: $table.lastPushAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastPullCursor => $composableBuilder(
    column: $table.lastPullCursor,
    builder: (column) => column,
  );
}

class $$SyncStateTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncStateTable,
          SyncStateRow,
          $$SyncStateTableFilterComposer,
          $$SyncStateTableOrderingComposer,
          $$SyncStateTableAnnotationComposer,
          $$SyncStateTableCreateCompanionBuilder,
          $$SyncStateTableUpdateCompanionBuilder,
          (
            SyncStateRow,
            BaseReferences<_$AppDatabase, $SyncStateTable, SyncStateRow>,
          ),
          SyncStateRow,
          PrefetchHooks Function()
        > {
  $$SyncStateTableTableManager(_$AppDatabase db, $SyncStateTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncStateTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncStateTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncStateTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> syncedTable = const Value.absent(),
                Value<DateTime?> lastPushAt = const Value.absent(),
                Value<DateTime?> lastPullCursor = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncStateCompanion(
                syncedTable: syncedTable,
                lastPushAt: lastPushAt,
                lastPullCursor: lastPullCursor,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String syncedTable,
                Value<DateTime?> lastPushAt = const Value.absent(),
                Value<DateTime?> lastPullCursor = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncStateCompanion.insert(
                syncedTable: syncedTable,
                lastPushAt: lastPushAt,
                lastPullCursor: lastPullCursor,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncStateTable, SyncStateRow>(table),
                  BaseReferences<_$AppDatabase, $SyncStateTable, SyncStateRow>(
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

typedef $$SyncStateTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncStateTable,
      SyncStateRow,
      $$SyncStateTableFilterComposer,
      $$SyncStateTableOrderingComposer,
      $$SyncStateTableAnnotationComposer,
      $$SyncStateTableCreateCompanionBuilder,
      $$SyncStateTableUpdateCompanionBuilder,
      (
        SyncStateRow,
        BaseReferences<_$AppDatabase, $SyncStateTable, SyncStateRow>,
      ),
      SyncStateRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ProductsTableTableManager get products =>
      $$ProductsTableTableManager(_db, _db.products);
  $$PurchasesTableTableManager get purchases =>
      $$PurchasesTableTableManager(_db, _db.purchases);
  $$HealthProfileTableTableManager get healthProfile =>
      $$HealthProfileTableTableManager(_db, _db.healthProfile);
  $$SyncStateTableTableManager get syncState =>
      $$SyncStateTableTableManager(_db, _db.syncState);
}
