// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $CarsTable extends Cars with TableInfo<$CarsTable, Car> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CarsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _licensePlateMeta = const VerificationMeta(
    'licensePlate',
  );
  @override
  late final GeneratedColumn<String> licensePlate = GeneratedColumn<String>(
    'license_plate',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 32),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _brandMeta = const VerificationMeta('brand');
  @override
  late final GeneratedColumn<String> brand = GeneratedColumn<String>(
    'brand',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 32),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modelMeta = const VerificationMeta('model');
  @override
  late final GeneratedColumn<String> model = GeneratedColumn<String>(
    'model',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 32),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
    'year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fuelCapacityMeta = const VerificationMeta(
    'fuelCapacity',
  );
  @override
  late final GeneratedColumn<double> fuelCapacity = GeneratedColumn<double>(
    'fuel_capacity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fuelTypeMeta = const VerificationMeta(
    'fuelType',
  );
  @override
  late final GeneratedColumn<String> fuelType = GeneratedColumn<String>(
    'fuel_type',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 32),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    licensePlate,
    brand,
    model,
    year,
    fuelCapacity,
    fuelType,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cars';
  @override
  VerificationContext validateIntegrity(
    Insertable<Car> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('license_plate')) {
      context.handle(
        _licensePlateMeta,
        licensePlate.isAcceptableOrUnknown(
          data['license_plate']!,
          _licensePlateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_licensePlateMeta);
    }
    if (data.containsKey('brand')) {
      context.handle(
        _brandMeta,
        brand.isAcceptableOrUnknown(data['brand']!, _brandMeta),
      );
    } else if (isInserting) {
      context.missing(_brandMeta);
    }
    if (data.containsKey('model')) {
      context.handle(
        _modelMeta,
        model.isAcceptableOrUnknown(data['model']!, _modelMeta),
      );
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    }
    if (data.containsKey('fuel_capacity')) {
      context.handle(
        _fuelCapacityMeta,
        fuelCapacity.isAcceptableOrUnknown(
          data['fuel_capacity']!,
          _fuelCapacityMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fuelCapacityMeta);
    }
    if (data.containsKey('fuel_type')) {
      context.handle(
        _fuelTypeMeta,
        fuelType.isAcceptableOrUnknown(data['fuel_type']!, _fuelTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_fuelTypeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Car map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Car(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      licensePlate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}license_plate'],
      )!,
      brand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brand'],
      )!,
      model: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model'],
      ),
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      ),
      fuelCapacity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fuel_capacity'],
      )!,
      fuelType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fuel_type'],
      )!,
    );
  }

  @override
  $CarsTable createAlias(String alias) {
    return $CarsTable(attachedDatabase, alias);
  }
}

class Car extends DataClass implements Insertable<Car> {
  final int id;
  final String licensePlate;
  final String brand;
  final String? model;
  final int? year;
  final double fuelCapacity;
  final String fuelType;
  const Car({
    required this.id,
    required this.licensePlate,
    required this.brand,
    this.model,
    this.year,
    required this.fuelCapacity,
    required this.fuelType,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['license_plate'] = Variable<String>(licensePlate);
    map['brand'] = Variable<String>(brand);
    if (!nullToAbsent || model != null) {
      map['model'] = Variable<String>(model);
    }
    if (!nullToAbsent || year != null) {
      map['year'] = Variable<int>(year);
    }
    map['fuel_capacity'] = Variable<double>(fuelCapacity);
    map['fuel_type'] = Variable<String>(fuelType);
    return map;
  }

  CarsCompanion toCompanion(bool nullToAbsent) {
    return CarsCompanion(
      id: Value(id),
      licensePlate: Value(licensePlate),
      brand: Value(brand),
      model: model == null && nullToAbsent
          ? const Value.absent()
          : Value(model),
      year: year == null && nullToAbsent ? const Value.absent() : Value(year),
      fuelCapacity: Value(fuelCapacity),
      fuelType: Value(fuelType),
    );
  }

  factory Car.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Car(
      id: serializer.fromJson<int>(json['id']),
      licensePlate: serializer.fromJson<String>(json['licensePlate']),
      brand: serializer.fromJson<String>(json['brand']),
      model: serializer.fromJson<String?>(json['model']),
      year: serializer.fromJson<int?>(json['year']),
      fuelCapacity: serializer.fromJson<double>(json['fuelCapacity']),
      fuelType: serializer.fromJson<String>(json['fuelType']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'licensePlate': serializer.toJson<String>(licensePlate),
      'brand': serializer.toJson<String>(brand),
      'model': serializer.toJson<String?>(model),
      'year': serializer.toJson<int?>(year),
      'fuelCapacity': serializer.toJson<double>(fuelCapacity),
      'fuelType': serializer.toJson<String>(fuelType),
    };
  }

  Car copyWith({
    int? id,
    String? licensePlate,
    String? brand,
    Value<String?> model = const Value.absent(),
    Value<int?> year = const Value.absent(),
    double? fuelCapacity,
    String? fuelType,
  }) => Car(
    id: id ?? this.id,
    licensePlate: licensePlate ?? this.licensePlate,
    brand: brand ?? this.brand,
    model: model.present ? model.value : this.model,
    year: year.present ? year.value : this.year,
    fuelCapacity: fuelCapacity ?? this.fuelCapacity,
    fuelType: fuelType ?? this.fuelType,
  );
  Car copyWithCompanion(CarsCompanion data) {
    return Car(
      id: data.id.present ? data.id.value : this.id,
      licensePlate: data.licensePlate.present
          ? data.licensePlate.value
          : this.licensePlate,
      brand: data.brand.present ? data.brand.value : this.brand,
      model: data.model.present ? data.model.value : this.model,
      year: data.year.present ? data.year.value : this.year,
      fuelCapacity: data.fuelCapacity.present
          ? data.fuelCapacity.value
          : this.fuelCapacity,
      fuelType: data.fuelType.present ? data.fuelType.value : this.fuelType,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Car(')
          ..write('id: $id, ')
          ..write('licensePlate: $licensePlate, ')
          ..write('brand: $brand, ')
          ..write('model: $model, ')
          ..write('year: $year, ')
          ..write('fuelCapacity: $fuelCapacity, ')
          ..write('fuelType: $fuelType')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, licensePlate, brand, model, year, fuelCapacity, fuelType);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Car &&
          other.id == this.id &&
          other.licensePlate == this.licensePlate &&
          other.brand == this.brand &&
          other.model == this.model &&
          other.year == this.year &&
          other.fuelCapacity == this.fuelCapacity &&
          other.fuelType == this.fuelType);
}

class CarsCompanion extends UpdateCompanion<Car> {
  final Value<int> id;
  final Value<String> licensePlate;
  final Value<String> brand;
  final Value<String?> model;
  final Value<int?> year;
  final Value<double> fuelCapacity;
  final Value<String> fuelType;
  const CarsCompanion({
    this.id = const Value.absent(),
    this.licensePlate = const Value.absent(),
    this.brand = const Value.absent(),
    this.model = const Value.absent(),
    this.year = const Value.absent(),
    this.fuelCapacity = const Value.absent(),
    this.fuelType = const Value.absent(),
  });
  CarsCompanion.insert({
    this.id = const Value.absent(),
    required String licensePlate,
    required String brand,
    this.model = const Value.absent(),
    this.year = const Value.absent(),
    required double fuelCapacity,
    required String fuelType,
  }) : licensePlate = Value(licensePlate),
       brand = Value(brand),
       fuelCapacity = Value(fuelCapacity),
       fuelType = Value(fuelType);
  static Insertable<Car> custom({
    Expression<int>? id,
    Expression<String>? licensePlate,
    Expression<String>? brand,
    Expression<String>? model,
    Expression<int>? year,
    Expression<double>? fuelCapacity,
    Expression<String>? fuelType,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (licensePlate != null) 'license_plate': licensePlate,
      if (brand != null) 'brand': brand,
      if (model != null) 'model': model,
      if (year != null) 'year': year,
      if (fuelCapacity != null) 'fuel_capacity': fuelCapacity,
      if (fuelType != null) 'fuel_type': fuelType,
    });
  }

  CarsCompanion copyWith({
    Value<int>? id,
    Value<String>? licensePlate,
    Value<String>? brand,
    Value<String?>? model,
    Value<int?>? year,
    Value<double>? fuelCapacity,
    Value<String>? fuelType,
  }) {
    return CarsCompanion(
      id: id ?? this.id,
      licensePlate: licensePlate ?? this.licensePlate,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      year: year ?? this.year,
      fuelCapacity: fuelCapacity ?? this.fuelCapacity,
      fuelType: fuelType ?? this.fuelType,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (licensePlate.present) {
      map['license_plate'] = Variable<String>(licensePlate.value);
    }
    if (brand.present) {
      map['brand'] = Variable<String>(brand.value);
    }
    if (model.present) {
      map['model'] = Variable<String>(model.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (fuelCapacity.present) {
      map['fuel_capacity'] = Variable<double>(fuelCapacity.value);
    }
    if (fuelType.present) {
      map['fuel_type'] = Variable<String>(fuelType.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CarsCompanion(')
          ..write('id: $id, ')
          ..write('licensePlate: $licensePlate, ')
          ..write('brand: $brand, ')
          ..write('model: $model, ')
          ..write('year: $year, ')
          ..write('fuelCapacity: $fuelCapacity, ')
          ..write('fuelType: $fuelType')
          ..write(')'))
        .toString();
  }
}

class $TransactionsTable extends Transactions
    with TableInfo<$TransactionsTable, Transaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _carIdMeta = const VerificationMeta('carId');
  @override
  late final GeneratedColumn<int> carId = GeneratedColumn<int>(
    'car_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cars (id) ON UPDATE CASCADE ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<double> price = GeneratedColumn<double>(
    'price',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 32),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kilometersMeta = const VerificationMeta(
    'kilometers',
  );
  @override
  late final GeneratedColumn<int> kilometers = GeneratedColumn<int>(
    'kilometers',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    carId,
    date,
    price,
    category,
    kilometers,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Transaction> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('car_id')) {
      context.handle(
        _carIdMeta,
        carId.isAcceptableOrUnknown(data['car_id']!, _carIdMeta),
      );
    } else if (isInserting) {
      context.missing(_carIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('price')) {
      context.handle(
        _priceMeta,
        price.isAcceptableOrUnknown(data['price']!, _priceMeta),
      );
    } else if (isInserting) {
      context.missing(_priceMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('kilometers')) {
      context.handle(
        _kilometersMeta,
        kilometers.isAcceptableOrUnknown(data['kilometers']!, _kilometersMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Transaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Transaction(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      carId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}car_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      price: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}price'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      kilometers: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}kilometers'],
      ),
    );
  }

  @override
  $TransactionsTable createAlias(String alias) {
    return $TransactionsTable(attachedDatabase, alias);
  }
}

class Transaction extends DataClass implements Insertable<Transaction> {
  final int id;
  final int carId;
  final DateTime date;
  final double price;
  final String category;
  final int? kilometers;
  const Transaction({
    required this.id,
    required this.carId,
    required this.date,
    required this.price,
    required this.category,
    this.kilometers,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['car_id'] = Variable<int>(carId);
    map['date'] = Variable<DateTime>(date);
    map['price'] = Variable<double>(price);
    map['category'] = Variable<String>(category);
    if (!nullToAbsent || kilometers != null) {
      map['kilometers'] = Variable<int>(kilometers);
    }
    return map;
  }

  TransactionsCompanion toCompanion(bool nullToAbsent) {
    return TransactionsCompanion(
      id: Value(id),
      carId: Value(carId),
      date: Value(date),
      price: Value(price),
      category: Value(category),
      kilometers: kilometers == null && nullToAbsent
          ? const Value.absent()
          : Value(kilometers),
    );
  }

  factory Transaction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Transaction(
      id: serializer.fromJson<int>(json['id']),
      carId: serializer.fromJson<int>(json['carId']),
      date: serializer.fromJson<DateTime>(json['date']),
      price: serializer.fromJson<double>(json['price']),
      category: serializer.fromJson<String>(json['category']),
      kilometers: serializer.fromJson<int?>(json['kilometers']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'carId': serializer.toJson<int>(carId),
      'date': serializer.toJson<DateTime>(date),
      'price': serializer.toJson<double>(price),
      'category': serializer.toJson<String>(category),
      'kilometers': serializer.toJson<int?>(kilometers),
    };
  }

  Transaction copyWith({
    int? id,
    int? carId,
    DateTime? date,
    double? price,
    String? category,
    Value<int?> kilometers = const Value.absent(),
  }) => Transaction(
    id: id ?? this.id,
    carId: carId ?? this.carId,
    date: date ?? this.date,
    price: price ?? this.price,
    category: category ?? this.category,
    kilometers: kilometers.present ? kilometers.value : this.kilometers,
  );
  Transaction copyWithCompanion(TransactionsCompanion data) {
    return Transaction(
      id: data.id.present ? data.id.value : this.id,
      carId: data.carId.present ? data.carId.value : this.carId,
      date: data.date.present ? data.date.value : this.date,
      price: data.price.present ? data.price.value : this.price,
      category: data.category.present ? data.category.value : this.category,
      kilometers: data.kilometers.present
          ? data.kilometers.value
          : this.kilometers,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Transaction(')
          ..write('id: $id, ')
          ..write('carId: $carId, ')
          ..write('date: $date, ')
          ..write('price: $price, ')
          ..write('category: $category, ')
          ..write('kilometers: $kilometers')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, carId, date, price, category, kilometers);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Transaction &&
          other.id == this.id &&
          other.carId == this.carId &&
          other.date == this.date &&
          other.price == this.price &&
          other.category == this.category &&
          other.kilometers == this.kilometers);
}

class TransactionsCompanion extends UpdateCompanion<Transaction> {
  final Value<int> id;
  final Value<int> carId;
  final Value<DateTime> date;
  final Value<double> price;
  final Value<String> category;
  final Value<int?> kilometers;
  const TransactionsCompanion({
    this.id = const Value.absent(),
    this.carId = const Value.absent(),
    this.date = const Value.absent(),
    this.price = const Value.absent(),
    this.category = const Value.absent(),
    this.kilometers = const Value.absent(),
  });
  TransactionsCompanion.insert({
    this.id = const Value.absent(),
    required int carId,
    required DateTime date,
    required double price,
    required String category,
    this.kilometers = const Value.absent(),
  }) : carId = Value(carId),
       date = Value(date),
       price = Value(price),
       category = Value(category);
  static Insertable<Transaction> custom({
    Expression<int>? id,
    Expression<int>? carId,
    Expression<DateTime>? date,
    Expression<double>? price,
    Expression<String>? category,
    Expression<int>? kilometers,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (carId != null) 'car_id': carId,
      if (date != null) 'date': date,
      if (price != null) 'price': price,
      if (category != null) 'category': category,
      if (kilometers != null) 'kilometers': kilometers,
    });
  }

  TransactionsCompanion copyWith({
    Value<int>? id,
    Value<int>? carId,
    Value<DateTime>? date,
    Value<double>? price,
    Value<String>? category,
    Value<int?>? kilometers,
  }) {
    return TransactionsCompanion(
      id: id ?? this.id,
      carId: carId ?? this.carId,
      date: date ?? this.date,
      price: price ?? this.price,
      category: category ?? this.category,
      kilometers: kilometers ?? this.kilometers,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (carId.present) {
      map['car_id'] = Variable<int>(carId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (price.present) {
      map['price'] = Variable<double>(price.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (kilometers.present) {
      map['kilometers'] = Variable<int>(kilometers.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsCompanion(')
          ..write('id: $id, ')
          ..write('carId: $carId, ')
          ..write('date: $date, ')
          ..write('price: $price, ')
          ..write('category: $category, ')
          ..write('kilometers: $kilometers')
          ..write(')'))
        .toString();
  }
}

class $FuelHistoryTable extends FuelHistory
    with TableInfo<$FuelHistoryTable, FuelHistoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FuelHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _transactionIdMeta = const VerificationMeta(
    'transactionId',
  );
  @override
  late final GeneratedColumn<int> transactionId = GeneratedColumn<int>(
    'transaction_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES transactions (id) ON UPDATE CASCADE ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _fuelAmountMeta = const VerificationMeta(
    'fuelAmount',
  );
  @override
  late final GeneratedColumn<double> fuelAmount = GeneratedColumn<double>(
    'fuel_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tankFullMeta = const VerificationMeta(
    'tankFull',
  );
  @override
  late final GeneratedColumn<bool> tankFull = GeneratedColumn<bool>(
    'tank_full',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("tank_full" IN (0, 1))',
    ),
  );
  static const VerificationMeta _generatedMeta = const VerificationMeta(
    'generated',
  );
  @override
  late final GeneratedColumn<bool> generated = GeneratedColumn<bool>(
    'generated',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("generated" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    transactionId,
    fuelAmount,
    tankFull,
    generated,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fuel_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<FuelHistoryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('transaction_id')) {
      context.handle(
        _transactionIdMeta,
        transactionId.isAcceptableOrUnknown(
          data['transaction_id']!,
          _transactionIdMeta,
        ),
      );
    }
    if (data.containsKey('fuel_amount')) {
      context.handle(
        _fuelAmountMeta,
        fuelAmount.isAcceptableOrUnknown(data['fuel_amount']!, _fuelAmountMeta),
      );
    } else if (isInserting) {
      context.missing(_fuelAmountMeta);
    }
    if (data.containsKey('tank_full')) {
      context.handle(
        _tankFullMeta,
        tankFull.isAcceptableOrUnknown(data['tank_full']!, _tankFullMeta),
      );
    } else if (isInserting) {
      context.missing(_tankFullMeta);
    }
    if (data.containsKey('generated')) {
      context.handle(
        _generatedMeta,
        generated.isAcceptableOrUnknown(data['generated']!, _generatedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {transactionId};
  @override
  FuelHistoryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FuelHistoryData(
      transactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}transaction_id'],
      )!,
      fuelAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fuel_amount'],
      )!,
      tankFull: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}tank_full'],
      )!,
      generated: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}generated'],
      )!,
    );
  }

  @override
  $FuelHistoryTable createAlias(String alias) {
    return $FuelHistoryTable(attachedDatabase, alias);
  }
}

class FuelHistoryData extends DataClass implements Insertable<FuelHistoryData> {
  final int transactionId;
  final double fuelAmount;
  final bool tankFull;

  /// Plein ajouté par la régularisation (plein oublié, quantité estimée d'après la consommation moyenne d'avant) et non saisi à la main.
  final bool generated;
  const FuelHistoryData({
    required this.transactionId,
    required this.fuelAmount,
    required this.tankFull,
    required this.generated,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['transaction_id'] = Variable<int>(transactionId);
    map['fuel_amount'] = Variable<double>(fuelAmount);
    map['tank_full'] = Variable<bool>(tankFull);
    map['generated'] = Variable<bool>(generated);
    return map;
  }

  FuelHistoryCompanion toCompanion(bool nullToAbsent) {
    return FuelHistoryCompanion(
      transactionId: Value(transactionId),
      fuelAmount: Value(fuelAmount),
      tankFull: Value(tankFull),
      generated: Value(generated),
    );
  }

  factory FuelHistoryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FuelHistoryData(
      transactionId: serializer.fromJson<int>(json['transactionId']),
      fuelAmount: serializer.fromJson<double>(json['fuelAmount']),
      tankFull: serializer.fromJson<bool>(json['tankFull']),
      generated: serializer.fromJson<bool>(json['generated']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'transactionId': serializer.toJson<int>(transactionId),
      'fuelAmount': serializer.toJson<double>(fuelAmount),
      'tankFull': serializer.toJson<bool>(tankFull),
      'generated': serializer.toJson<bool>(generated),
    };
  }

  FuelHistoryData copyWith({
    int? transactionId,
    double? fuelAmount,
    bool? tankFull,
    bool? generated,
  }) => FuelHistoryData(
    transactionId: transactionId ?? this.transactionId,
    fuelAmount: fuelAmount ?? this.fuelAmount,
    tankFull: tankFull ?? this.tankFull,
    generated: generated ?? this.generated,
  );
  FuelHistoryData copyWithCompanion(FuelHistoryCompanion data) {
    return FuelHistoryData(
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      fuelAmount: data.fuelAmount.present
          ? data.fuelAmount.value
          : this.fuelAmount,
      tankFull: data.tankFull.present ? data.tankFull.value : this.tankFull,
      generated: data.generated.present ? data.generated.value : this.generated,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FuelHistoryData(')
          ..write('transactionId: $transactionId, ')
          ..write('fuelAmount: $fuelAmount, ')
          ..write('tankFull: $tankFull, ')
          ..write('generated: $generated')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(transactionId, fuelAmount, tankFull, generated);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FuelHistoryData &&
          other.transactionId == this.transactionId &&
          other.fuelAmount == this.fuelAmount &&
          other.tankFull == this.tankFull &&
          other.generated == this.generated);
}

class FuelHistoryCompanion extends UpdateCompanion<FuelHistoryData> {
  final Value<int> transactionId;
  final Value<double> fuelAmount;
  final Value<bool> tankFull;
  final Value<bool> generated;
  const FuelHistoryCompanion({
    this.transactionId = const Value.absent(),
    this.fuelAmount = const Value.absent(),
    this.tankFull = const Value.absent(),
    this.generated = const Value.absent(),
  });
  FuelHistoryCompanion.insert({
    this.transactionId = const Value.absent(),
    required double fuelAmount,
    required bool tankFull,
    this.generated = const Value.absent(),
  }) : fuelAmount = Value(fuelAmount),
       tankFull = Value(tankFull);
  static Insertable<FuelHistoryData> custom({
    Expression<int>? transactionId,
    Expression<double>? fuelAmount,
    Expression<bool>? tankFull,
    Expression<bool>? generated,
  }) {
    return RawValuesInsertable({
      if (transactionId != null) 'transaction_id': transactionId,
      if (fuelAmount != null) 'fuel_amount': fuelAmount,
      if (tankFull != null) 'tank_full': tankFull,
      if (generated != null) 'generated': generated,
    });
  }

  FuelHistoryCompanion copyWith({
    Value<int>? transactionId,
    Value<double>? fuelAmount,
    Value<bool>? tankFull,
    Value<bool>? generated,
  }) {
    return FuelHistoryCompanion(
      transactionId: transactionId ?? this.transactionId,
      fuelAmount: fuelAmount ?? this.fuelAmount,
      tankFull: tankFull ?? this.tankFull,
      generated: generated ?? this.generated,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (transactionId.present) {
      map['transaction_id'] = Variable<int>(transactionId.value);
    }
    if (fuelAmount.present) {
      map['fuel_amount'] = Variable<double>(fuelAmount.value);
    }
    if (tankFull.present) {
      map['tank_full'] = Variable<bool>(tankFull.value);
    }
    if (generated.present) {
      map['generated'] = Variable<bool>(generated.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FuelHistoryCompanion(')
          ..write('transactionId: $transactionId, ')
          ..write('fuelAmount: $fuelAmount, ')
          ..write('tankFull: $tankFull, ')
          ..write('generated: $generated')
          ..write(')'))
        .toString();
  }
}

class $MaintenancesTable extends Maintenances
    with TableInfo<$MaintenancesTable, Maintenance> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MaintenancesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _transactionIdMeta = const VerificationMeta(
    'transactionId',
  );
  @override
  late final GeneratedColumn<int> transactionId = GeneratedColumn<int>(
    'transaction_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES transactions (id) ON UPDATE CASCADE ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nextReminderDateMeta = const VerificationMeta(
    'nextReminderDate',
  );
  @override
  late final GeneratedColumn<DateTime> nextReminderDate =
      GeneratedColumn<DateTime>(
        'next_reminder_date',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _nextReminderMileageMeta =
      const VerificationMeta('nextReminderMileage');
  @override
  late final GeneratedColumn<int> nextReminderMileage = GeneratedColumn<int>(
    'next_reminder_mileage',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    transactionId,
    type,
    nextReminderDate,
    nextReminderMileage,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'maintenances';
  @override
  VerificationContext validateIntegrity(
    Insertable<Maintenance> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('transaction_id')) {
      context.handle(
        _transactionIdMeta,
        transactionId.isAcceptableOrUnknown(
          data['transaction_id']!,
          _transactionIdMeta,
        ),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('next_reminder_date')) {
      context.handle(
        _nextReminderDateMeta,
        nextReminderDate.isAcceptableOrUnknown(
          data['next_reminder_date']!,
          _nextReminderDateMeta,
        ),
      );
    }
    if (data.containsKey('next_reminder_mileage')) {
      context.handle(
        _nextReminderMileageMeta,
        nextReminderMileage.isAcceptableOrUnknown(
          data['next_reminder_mileage']!,
          _nextReminderMileageMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {transactionId};
  @override
  Maintenance map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Maintenance(
      transactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}transaction_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      nextReminderDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_reminder_date'],
      ),
      nextReminderMileage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}next_reminder_mileage'],
      ),
    );
  }

  @override
  $MaintenancesTable createAlias(String alias) {
    return $MaintenancesTable(attachedDatabase, alias);
  }
}

class Maintenance extends DataClass implements Insertable<Maintenance> {
  final int transactionId;
  final String type;
  final DateTime? nextReminderDate;
  final int? nextReminderMileage;
  const Maintenance({
    required this.transactionId,
    required this.type,
    this.nextReminderDate,
    this.nextReminderMileage,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['transaction_id'] = Variable<int>(transactionId);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || nextReminderDate != null) {
      map['next_reminder_date'] = Variable<DateTime>(nextReminderDate);
    }
    if (!nullToAbsent || nextReminderMileage != null) {
      map['next_reminder_mileage'] = Variable<int>(nextReminderMileage);
    }
    return map;
  }

  MaintenancesCompanion toCompanion(bool nullToAbsent) {
    return MaintenancesCompanion(
      transactionId: Value(transactionId),
      type: Value(type),
      nextReminderDate: nextReminderDate == null && nullToAbsent
          ? const Value.absent()
          : Value(nextReminderDate),
      nextReminderMileage: nextReminderMileage == null && nullToAbsent
          ? const Value.absent()
          : Value(nextReminderMileage),
    );
  }

  factory Maintenance.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Maintenance(
      transactionId: serializer.fromJson<int>(json['transactionId']),
      type: serializer.fromJson<String>(json['type']),
      nextReminderDate: serializer.fromJson<DateTime?>(
        json['nextReminderDate'],
      ),
      nextReminderMileage: serializer.fromJson<int?>(
        json['nextReminderMileage'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'transactionId': serializer.toJson<int>(transactionId),
      'type': serializer.toJson<String>(type),
      'nextReminderDate': serializer.toJson<DateTime?>(nextReminderDate),
      'nextReminderMileage': serializer.toJson<int?>(nextReminderMileage),
    };
  }

  Maintenance copyWith({
    int? transactionId,
    String? type,
    Value<DateTime?> nextReminderDate = const Value.absent(),
    Value<int?> nextReminderMileage = const Value.absent(),
  }) => Maintenance(
    transactionId: transactionId ?? this.transactionId,
    type: type ?? this.type,
    nextReminderDate: nextReminderDate.present
        ? nextReminderDate.value
        : this.nextReminderDate,
    nextReminderMileage: nextReminderMileage.present
        ? nextReminderMileage.value
        : this.nextReminderMileage,
  );
  Maintenance copyWithCompanion(MaintenancesCompanion data) {
    return Maintenance(
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      type: data.type.present ? data.type.value : this.type,
      nextReminderDate: data.nextReminderDate.present
          ? data.nextReminderDate.value
          : this.nextReminderDate,
      nextReminderMileage: data.nextReminderMileage.present
          ? data.nextReminderMileage.value
          : this.nextReminderMileage,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Maintenance(')
          ..write('transactionId: $transactionId, ')
          ..write('type: $type, ')
          ..write('nextReminderDate: $nextReminderDate, ')
          ..write('nextReminderMileage: $nextReminderMileage')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(transactionId, type, nextReminderDate, nextReminderMileage);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Maintenance &&
          other.transactionId == this.transactionId &&
          other.type == this.type &&
          other.nextReminderDate == this.nextReminderDate &&
          other.nextReminderMileage == this.nextReminderMileage);
}

class MaintenancesCompanion extends UpdateCompanion<Maintenance> {
  final Value<int> transactionId;
  final Value<String> type;
  final Value<DateTime?> nextReminderDate;
  final Value<int?> nextReminderMileage;
  const MaintenancesCompanion({
    this.transactionId = const Value.absent(),
    this.type = const Value.absent(),
    this.nextReminderDate = const Value.absent(),
    this.nextReminderMileage = const Value.absent(),
  });
  MaintenancesCompanion.insert({
    this.transactionId = const Value.absent(),
    required String type,
    this.nextReminderDate = const Value.absent(),
    this.nextReminderMileage = const Value.absent(),
  }) : type = Value(type);
  static Insertable<Maintenance> custom({
    Expression<int>? transactionId,
    Expression<String>? type,
    Expression<DateTime>? nextReminderDate,
    Expression<int>? nextReminderMileage,
  }) {
    return RawValuesInsertable({
      if (transactionId != null) 'transaction_id': transactionId,
      if (type != null) 'type': type,
      if (nextReminderDate != null) 'next_reminder_date': nextReminderDate,
      if (nextReminderMileage != null)
        'next_reminder_mileage': nextReminderMileage,
    });
  }

  MaintenancesCompanion copyWith({
    Value<int>? transactionId,
    Value<String>? type,
    Value<DateTime?>? nextReminderDate,
    Value<int?>? nextReminderMileage,
  }) {
    return MaintenancesCompanion(
      transactionId: transactionId ?? this.transactionId,
      type: type ?? this.type,
      nextReminderDate: nextReminderDate ?? this.nextReminderDate,
      nextReminderMileage: nextReminderMileage ?? this.nextReminderMileage,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (transactionId.present) {
      map['transaction_id'] = Variable<int>(transactionId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (nextReminderDate.present) {
      map['next_reminder_date'] = Variable<DateTime>(nextReminderDate.value);
    }
    if (nextReminderMileage.present) {
      map['next_reminder_mileage'] = Variable<int>(nextReminderMileage.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MaintenancesCompanion(')
          ..write('transactionId: $transactionId, ')
          ..write('type: $type, ')
          ..write('nextReminderDate: $nextReminderDate, ')
          ..write('nextReminderMileage: $nextReminderMileage')
          ..write(')'))
        .toString();
  }
}

class $MetadatasTable extends Metadatas
    with TableInfo<$MetadatasTable, Metadata> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MetadatasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stringValue1Meta = const VerificationMeta(
    'stringValue1',
  );
  @override
  late final GeneratedColumn<String> stringValue1 = GeneratedColumn<String>(
    'string_value1',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stringValue2Meta = const VerificationMeta(
    'stringValue2',
  );
  @override
  late final GeneratedColumn<String> stringValue2 = GeneratedColumn<String>(
    'string_value2',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stringValue3Meta = const VerificationMeta(
    'stringValue3',
  );
  @override
  late final GeneratedColumn<String> stringValue3 = GeneratedColumn<String>(
    'string_value3',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateValue1Meta = const VerificationMeta(
    'dateValue1',
  );
  @override
  late final GeneratedColumn<DateTime> dateValue1 = GeneratedColumn<DateTime>(
    'date_value1',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateValue2Meta = const VerificationMeta(
    'dateValue2',
  );
  @override
  late final GeneratedColumn<DateTime> dateValue2 = GeneratedColumn<DateTime>(
    'date_value2',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateValue3Meta = const VerificationMeta(
    'dateValue3',
  );
  @override
  late final GeneratedColumn<DateTime> dateValue3 = GeneratedColumn<DateTime>(
    'date_value3',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _intValue1Meta = const VerificationMeta(
    'intValue1',
  );
  @override
  late final GeneratedColumn<int> intValue1 = GeneratedColumn<int>(
    'int_value1',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _intValue2Meta = const VerificationMeta(
    'intValue2',
  );
  @override
  late final GeneratedColumn<int> intValue2 = GeneratedColumn<int>(
    'int_value2',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _intValue3Meta = const VerificationMeta(
    'intValue3',
  );
  @override
  late final GeneratedColumn<int> intValue3 = GeneratedColumn<int>(
    'int_value3',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _realValue1Meta = const VerificationMeta(
    'realValue1',
  );
  @override
  late final GeneratedColumn<double> realValue1 = GeneratedColumn<double>(
    'real_value1',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _realValue2Meta = const VerificationMeta(
    'realValue2',
  );
  @override
  late final GeneratedColumn<double> realValue2 = GeneratedColumn<double>(
    'real_value2',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _realValue3Meta = const VerificationMeta(
    'realValue3',
  );
  @override
  late final GeneratedColumn<double> realValue3 = GeneratedColumn<double>(
    'real_value3',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    key,
    stringValue1,
    stringValue2,
    stringValue3,
    dateValue1,
    dateValue2,
    dateValue3,
    intValue1,
    intValue2,
    intValue3,
    realValue1,
    realValue2,
    realValue3,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'metadatas';
  @override
  VerificationContext validateIntegrity(
    Insertable<Metadata> instance, {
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
    if (data.containsKey('string_value1')) {
      context.handle(
        _stringValue1Meta,
        stringValue1.isAcceptableOrUnknown(
          data['string_value1']!,
          _stringValue1Meta,
        ),
      );
    }
    if (data.containsKey('string_value2')) {
      context.handle(
        _stringValue2Meta,
        stringValue2.isAcceptableOrUnknown(
          data['string_value2']!,
          _stringValue2Meta,
        ),
      );
    }
    if (data.containsKey('string_value3')) {
      context.handle(
        _stringValue3Meta,
        stringValue3.isAcceptableOrUnknown(
          data['string_value3']!,
          _stringValue3Meta,
        ),
      );
    }
    if (data.containsKey('date_value1')) {
      context.handle(
        _dateValue1Meta,
        dateValue1.isAcceptableOrUnknown(data['date_value1']!, _dateValue1Meta),
      );
    }
    if (data.containsKey('date_value2')) {
      context.handle(
        _dateValue2Meta,
        dateValue2.isAcceptableOrUnknown(data['date_value2']!, _dateValue2Meta),
      );
    }
    if (data.containsKey('date_value3')) {
      context.handle(
        _dateValue3Meta,
        dateValue3.isAcceptableOrUnknown(data['date_value3']!, _dateValue3Meta),
      );
    }
    if (data.containsKey('int_value1')) {
      context.handle(
        _intValue1Meta,
        intValue1.isAcceptableOrUnknown(data['int_value1']!, _intValue1Meta),
      );
    }
    if (data.containsKey('int_value2')) {
      context.handle(
        _intValue2Meta,
        intValue2.isAcceptableOrUnknown(data['int_value2']!, _intValue2Meta),
      );
    }
    if (data.containsKey('int_value3')) {
      context.handle(
        _intValue3Meta,
        intValue3.isAcceptableOrUnknown(data['int_value3']!, _intValue3Meta),
      );
    }
    if (data.containsKey('real_value1')) {
      context.handle(
        _realValue1Meta,
        realValue1.isAcceptableOrUnknown(data['real_value1']!, _realValue1Meta),
      );
    }
    if (data.containsKey('real_value2')) {
      context.handle(
        _realValue2Meta,
        realValue2.isAcceptableOrUnknown(data['real_value2']!, _realValue2Meta),
      );
    }
    if (data.containsKey('real_value3')) {
      context.handle(
        _realValue3Meta,
        realValue3.isAcceptableOrUnknown(data['real_value3']!, _realValue3Meta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Metadata map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Metadata(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      stringValue1: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}string_value1'],
      ),
      stringValue2: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}string_value2'],
      ),
      stringValue3: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}string_value3'],
      ),
      dateValue1: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_value1'],
      ),
      dateValue2: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_value2'],
      ),
      dateValue3: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_value3'],
      ),
      intValue1: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}int_value1'],
      ),
      intValue2: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}int_value2'],
      ),
      intValue3: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}int_value3'],
      ),
      realValue1: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}real_value1'],
      ),
      realValue2: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}real_value2'],
      ),
      realValue3: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}real_value3'],
      ),
    );
  }

  @override
  $MetadatasTable createAlias(String alias) {
    return $MetadatasTable(attachedDatabase, alias);
  }
}

class Metadata extends DataClass implements Insertable<Metadata> {
  final String key;
  final String? stringValue1;
  final String? stringValue2;
  final String? stringValue3;
  final DateTime? dateValue1;
  final DateTime? dateValue2;
  final DateTime? dateValue3;
  final int? intValue1;
  final int? intValue2;
  final int? intValue3;
  final double? realValue1;
  final double? realValue2;
  final double? realValue3;
  const Metadata({
    required this.key,
    this.stringValue1,
    this.stringValue2,
    this.stringValue3,
    this.dateValue1,
    this.dateValue2,
    this.dateValue3,
    this.intValue1,
    this.intValue2,
    this.intValue3,
    this.realValue1,
    this.realValue2,
    this.realValue3,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    if (!nullToAbsent || stringValue1 != null) {
      map['string_value1'] = Variable<String>(stringValue1);
    }
    if (!nullToAbsent || stringValue2 != null) {
      map['string_value2'] = Variable<String>(stringValue2);
    }
    if (!nullToAbsent || stringValue3 != null) {
      map['string_value3'] = Variable<String>(stringValue3);
    }
    if (!nullToAbsent || dateValue1 != null) {
      map['date_value1'] = Variable<DateTime>(dateValue1);
    }
    if (!nullToAbsent || dateValue2 != null) {
      map['date_value2'] = Variable<DateTime>(dateValue2);
    }
    if (!nullToAbsent || dateValue3 != null) {
      map['date_value3'] = Variable<DateTime>(dateValue3);
    }
    if (!nullToAbsent || intValue1 != null) {
      map['int_value1'] = Variable<int>(intValue1);
    }
    if (!nullToAbsent || intValue2 != null) {
      map['int_value2'] = Variable<int>(intValue2);
    }
    if (!nullToAbsent || intValue3 != null) {
      map['int_value3'] = Variable<int>(intValue3);
    }
    if (!nullToAbsent || realValue1 != null) {
      map['real_value1'] = Variable<double>(realValue1);
    }
    if (!nullToAbsent || realValue2 != null) {
      map['real_value2'] = Variable<double>(realValue2);
    }
    if (!nullToAbsent || realValue3 != null) {
      map['real_value3'] = Variable<double>(realValue3);
    }
    return map;
  }

  MetadatasCompanion toCompanion(bool nullToAbsent) {
    return MetadatasCompanion(
      key: Value(key),
      stringValue1: stringValue1 == null && nullToAbsent
          ? const Value.absent()
          : Value(stringValue1),
      stringValue2: stringValue2 == null && nullToAbsent
          ? const Value.absent()
          : Value(stringValue2),
      stringValue3: stringValue3 == null && nullToAbsent
          ? const Value.absent()
          : Value(stringValue3),
      dateValue1: dateValue1 == null && nullToAbsent
          ? const Value.absent()
          : Value(dateValue1),
      dateValue2: dateValue2 == null && nullToAbsent
          ? const Value.absent()
          : Value(dateValue2),
      dateValue3: dateValue3 == null && nullToAbsent
          ? const Value.absent()
          : Value(dateValue3),
      intValue1: intValue1 == null && nullToAbsent
          ? const Value.absent()
          : Value(intValue1),
      intValue2: intValue2 == null && nullToAbsent
          ? const Value.absent()
          : Value(intValue2),
      intValue3: intValue3 == null && nullToAbsent
          ? const Value.absent()
          : Value(intValue3),
      realValue1: realValue1 == null && nullToAbsent
          ? const Value.absent()
          : Value(realValue1),
      realValue2: realValue2 == null && nullToAbsent
          ? const Value.absent()
          : Value(realValue2),
      realValue3: realValue3 == null && nullToAbsent
          ? const Value.absent()
          : Value(realValue3),
    );
  }

  factory Metadata.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Metadata(
      key: serializer.fromJson<String>(json['key']),
      stringValue1: serializer.fromJson<String?>(json['stringValue1']),
      stringValue2: serializer.fromJson<String?>(json['stringValue2']),
      stringValue3: serializer.fromJson<String?>(json['stringValue3']),
      dateValue1: serializer.fromJson<DateTime?>(json['dateValue1']),
      dateValue2: serializer.fromJson<DateTime?>(json['dateValue2']),
      dateValue3: serializer.fromJson<DateTime?>(json['dateValue3']),
      intValue1: serializer.fromJson<int?>(json['intValue1']),
      intValue2: serializer.fromJson<int?>(json['intValue2']),
      intValue3: serializer.fromJson<int?>(json['intValue3']),
      realValue1: serializer.fromJson<double?>(json['realValue1']),
      realValue2: serializer.fromJson<double?>(json['realValue2']),
      realValue3: serializer.fromJson<double?>(json['realValue3']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'stringValue1': serializer.toJson<String?>(stringValue1),
      'stringValue2': serializer.toJson<String?>(stringValue2),
      'stringValue3': serializer.toJson<String?>(stringValue3),
      'dateValue1': serializer.toJson<DateTime?>(dateValue1),
      'dateValue2': serializer.toJson<DateTime?>(dateValue2),
      'dateValue3': serializer.toJson<DateTime?>(dateValue3),
      'intValue1': serializer.toJson<int?>(intValue1),
      'intValue2': serializer.toJson<int?>(intValue2),
      'intValue3': serializer.toJson<int?>(intValue3),
      'realValue1': serializer.toJson<double?>(realValue1),
      'realValue2': serializer.toJson<double?>(realValue2),
      'realValue3': serializer.toJson<double?>(realValue3),
    };
  }

  Metadata copyWith({
    String? key,
    Value<String?> stringValue1 = const Value.absent(),
    Value<String?> stringValue2 = const Value.absent(),
    Value<String?> stringValue3 = const Value.absent(),
    Value<DateTime?> dateValue1 = const Value.absent(),
    Value<DateTime?> dateValue2 = const Value.absent(),
    Value<DateTime?> dateValue3 = const Value.absent(),
    Value<int?> intValue1 = const Value.absent(),
    Value<int?> intValue2 = const Value.absent(),
    Value<int?> intValue3 = const Value.absent(),
    Value<double?> realValue1 = const Value.absent(),
    Value<double?> realValue2 = const Value.absent(),
    Value<double?> realValue3 = const Value.absent(),
  }) => Metadata(
    key: key ?? this.key,
    stringValue1: stringValue1.present ? stringValue1.value : this.stringValue1,
    stringValue2: stringValue2.present ? stringValue2.value : this.stringValue2,
    stringValue3: stringValue3.present ? stringValue3.value : this.stringValue3,
    dateValue1: dateValue1.present ? dateValue1.value : this.dateValue1,
    dateValue2: dateValue2.present ? dateValue2.value : this.dateValue2,
    dateValue3: dateValue3.present ? dateValue3.value : this.dateValue3,
    intValue1: intValue1.present ? intValue1.value : this.intValue1,
    intValue2: intValue2.present ? intValue2.value : this.intValue2,
    intValue3: intValue3.present ? intValue3.value : this.intValue3,
    realValue1: realValue1.present ? realValue1.value : this.realValue1,
    realValue2: realValue2.present ? realValue2.value : this.realValue2,
    realValue3: realValue3.present ? realValue3.value : this.realValue3,
  );
  Metadata copyWithCompanion(MetadatasCompanion data) {
    return Metadata(
      key: data.key.present ? data.key.value : this.key,
      stringValue1: data.stringValue1.present
          ? data.stringValue1.value
          : this.stringValue1,
      stringValue2: data.stringValue2.present
          ? data.stringValue2.value
          : this.stringValue2,
      stringValue3: data.stringValue3.present
          ? data.stringValue3.value
          : this.stringValue3,
      dateValue1: data.dateValue1.present
          ? data.dateValue1.value
          : this.dateValue1,
      dateValue2: data.dateValue2.present
          ? data.dateValue2.value
          : this.dateValue2,
      dateValue3: data.dateValue3.present
          ? data.dateValue3.value
          : this.dateValue3,
      intValue1: data.intValue1.present ? data.intValue1.value : this.intValue1,
      intValue2: data.intValue2.present ? data.intValue2.value : this.intValue2,
      intValue3: data.intValue3.present ? data.intValue3.value : this.intValue3,
      realValue1: data.realValue1.present
          ? data.realValue1.value
          : this.realValue1,
      realValue2: data.realValue2.present
          ? data.realValue2.value
          : this.realValue2,
      realValue3: data.realValue3.present
          ? data.realValue3.value
          : this.realValue3,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Metadata(')
          ..write('key: $key, ')
          ..write('stringValue1: $stringValue1, ')
          ..write('stringValue2: $stringValue2, ')
          ..write('stringValue3: $stringValue3, ')
          ..write('dateValue1: $dateValue1, ')
          ..write('dateValue2: $dateValue2, ')
          ..write('dateValue3: $dateValue3, ')
          ..write('intValue1: $intValue1, ')
          ..write('intValue2: $intValue2, ')
          ..write('intValue3: $intValue3, ')
          ..write('realValue1: $realValue1, ')
          ..write('realValue2: $realValue2, ')
          ..write('realValue3: $realValue3')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    key,
    stringValue1,
    stringValue2,
    stringValue3,
    dateValue1,
    dateValue2,
    dateValue3,
    intValue1,
    intValue2,
    intValue3,
    realValue1,
    realValue2,
    realValue3,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Metadata &&
          other.key == this.key &&
          other.stringValue1 == this.stringValue1 &&
          other.stringValue2 == this.stringValue2 &&
          other.stringValue3 == this.stringValue3 &&
          other.dateValue1 == this.dateValue1 &&
          other.dateValue2 == this.dateValue2 &&
          other.dateValue3 == this.dateValue3 &&
          other.intValue1 == this.intValue1 &&
          other.intValue2 == this.intValue2 &&
          other.intValue3 == this.intValue3 &&
          other.realValue1 == this.realValue1 &&
          other.realValue2 == this.realValue2 &&
          other.realValue3 == this.realValue3);
}

class MetadatasCompanion extends UpdateCompanion<Metadata> {
  final Value<String> key;
  final Value<String?> stringValue1;
  final Value<String?> stringValue2;
  final Value<String?> stringValue3;
  final Value<DateTime?> dateValue1;
  final Value<DateTime?> dateValue2;
  final Value<DateTime?> dateValue3;
  final Value<int?> intValue1;
  final Value<int?> intValue2;
  final Value<int?> intValue3;
  final Value<double?> realValue1;
  final Value<double?> realValue2;
  final Value<double?> realValue3;
  final Value<int> rowid;
  const MetadatasCompanion({
    this.key = const Value.absent(),
    this.stringValue1 = const Value.absent(),
    this.stringValue2 = const Value.absent(),
    this.stringValue3 = const Value.absent(),
    this.dateValue1 = const Value.absent(),
    this.dateValue2 = const Value.absent(),
    this.dateValue3 = const Value.absent(),
    this.intValue1 = const Value.absent(),
    this.intValue2 = const Value.absent(),
    this.intValue3 = const Value.absent(),
    this.realValue1 = const Value.absent(),
    this.realValue2 = const Value.absent(),
    this.realValue3 = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MetadatasCompanion.insert({
    required String key,
    this.stringValue1 = const Value.absent(),
    this.stringValue2 = const Value.absent(),
    this.stringValue3 = const Value.absent(),
    this.dateValue1 = const Value.absent(),
    this.dateValue2 = const Value.absent(),
    this.dateValue3 = const Value.absent(),
    this.intValue1 = const Value.absent(),
    this.intValue2 = const Value.absent(),
    this.intValue3 = const Value.absent(),
    this.realValue1 = const Value.absent(),
    this.realValue2 = const Value.absent(),
    this.realValue3 = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : key = Value(key);
  static Insertable<Metadata> custom({
    Expression<String>? key,
    Expression<String>? stringValue1,
    Expression<String>? stringValue2,
    Expression<String>? stringValue3,
    Expression<DateTime>? dateValue1,
    Expression<DateTime>? dateValue2,
    Expression<DateTime>? dateValue3,
    Expression<int>? intValue1,
    Expression<int>? intValue2,
    Expression<int>? intValue3,
    Expression<double>? realValue1,
    Expression<double>? realValue2,
    Expression<double>? realValue3,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (stringValue1 != null) 'string_value1': stringValue1,
      if (stringValue2 != null) 'string_value2': stringValue2,
      if (stringValue3 != null) 'string_value3': stringValue3,
      if (dateValue1 != null) 'date_value1': dateValue1,
      if (dateValue2 != null) 'date_value2': dateValue2,
      if (dateValue3 != null) 'date_value3': dateValue3,
      if (intValue1 != null) 'int_value1': intValue1,
      if (intValue2 != null) 'int_value2': intValue2,
      if (intValue3 != null) 'int_value3': intValue3,
      if (realValue1 != null) 'real_value1': realValue1,
      if (realValue2 != null) 'real_value2': realValue2,
      if (realValue3 != null) 'real_value3': realValue3,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MetadatasCompanion copyWith({
    Value<String>? key,
    Value<String?>? stringValue1,
    Value<String?>? stringValue2,
    Value<String?>? stringValue3,
    Value<DateTime?>? dateValue1,
    Value<DateTime?>? dateValue2,
    Value<DateTime?>? dateValue3,
    Value<int?>? intValue1,
    Value<int?>? intValue2,
    Value<int?>? intValue3,
    Value<double?>? realValue1,
    Value<double?>? realValue2,
    Value<double?>? realValue3,
    Value<int>? rowid,
  }) {
    return MetadatasCompanion(
      key: key ?? this.key,
      stringValue1: stringValue1 ?? this.stringValue1,
      stringValue2: stringValue2 ?? this.stringValue2,
      stringValue3: stringValue3 ?? this.stringValue3,
      dateValue1: dateValue1 ?? this.dateValue1,
      dateValue2: dateValue2 ?? this.dateValue2,
      dateValue3: dateValue3 ?? this.dateValue3,
      intValue1: intValue1 ?? this.intValue1,
      intValue2: intValue2 ?? this.intValue2,
      intValue3: intValue3 ?? this.intValue3,
      realValue1: realValue1 ?? this.realValue1,
      realValue2: realValue2 ?? this.realValue2,
      realValue3: realValue3 ?? this.realValue3,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (stringValue1.present) {
      map['string_value1'] = Variable<String>(stringValue1.value);
    }
    if (stringValue2.present) {
      map['string_value2'] = Variable<String>(stringValue2.value);
    }
    if (stringValue3.present) {
      map['string_value3'] = Variable<String>(stringValue3.value);
    }
    if (dateValue1.present) {
      map['date_value1'] = Variable<DateTime>(dateValue1.value);
    }
    if (dateValue2.present) {
      map['date_value2'] = Variable<DateTime>(dateValue2.value);
    }
    if (dateValue3.present) {
      map['date_value3'] = Variable<DateTime>(dateValue3.value);
    }
    if (intValue1.present) {
      map['int_value1'] = Variable<int>(intValue1.value);
    }
    if (intValue2.present) {
      map['int_value2'] = Variable<int>(intValue2.value);
    }
    if (intValue3.present) {
      map['int_value3'] = Variable<int>(intValue3.value);
    }
    if (realValue1.present) {
      map['real_value1'] = Variable<double>(realValue1.value);
    }
    if (realValue2.present) {
      map['real_value2'] = Variable<double>(realValue2.value);
    }
    if (realValue3.present) {
      map['real_value3'] = Variable<double>(realValue3.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MetadatasCompanion(')
          ..write('key: $key, ')
          ..write('stringValue1: $stringValue1, ')
          ..write('stringValue2: $stringValue2, ')
          ..write('stringValue3: $stringValue3, ')
          ..write('dateValue1: $dateValue1, ')
          ..write('dateValue2: $dateValue2, ')
          ..write('dateValue3: $dateValue3, ')
          ..write('intValue1: $intValue1, ')
          ..write('intValue2: $intValue2, ')
          ..write('intValue3: $intValue3, ')
          ..write('realValue1: $realValue1, ')
          ..write('realValue2: $realValue2, ')
          ..write('realValue3: $realValue3, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InsuranceTable extends Insurance
    with TableInfo<$InsuranceTable, InsuranceData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InsuranceTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _carIdMeta = const VerificationMeta('carId');
  @override
  late final GeneratedColumn<int> carId = GeneratedColumn<int>(
    'car_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cars (id) ON UPDATE CASCADE ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _firstPaymentMeta = const VerificationMeta(
    'firstPayment',
  );
  @override
  late final GeneratedColumn<DateTime> firstPayment = GeneratedColumn<DateTime>(
    'first_payment',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastPaymentMeta = const VerificationMeta(
    'lastPayment',
  );
  @override
  late final GeneratedColumn<DateTime> lastPayment = GeneratedColumn<DateTime>(
    'last_payment',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
  );
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<double> price = GeneratedColumn<double>(
    'price',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _renewalPriceMeta = const VerificationMeta(
    'renewalPrice',
  );
  @override
  late final GeneratedColumn<double> renewalPrice = GeneratedColumn<double>(
    'renewal_price',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _companyMeta = const VerificationMeta(
    'company',
  );
  @override
  late final GeneratedColumn<String> company = GeneratedColumn<String>(
    'company',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 32),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 32),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _claimUrlMeta = const VerificationMeta(
    'claimUrl',
  );
  @override
  late final GeneratedColumn<String> claimUrl = GeneratedColumn<String>(
    'claim_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _claimNoteMeta = const VerificationMeta(
    'claimNote',
  );
  @override
  late final GeneratedColumn<String> claimNote = GeneratedColumn<String>(
    'claim_note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _claimAppPackageMeta = const VerificationMeta(
    'claimAppPackage',
  );
  @override
  late final GeneratedColumn<String> claimAppPackage = GeneratedColumn<String>(
    'claim_app_package',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _claimAppNameMeta = const VerificationMeta(
    'claimAppName',
  );
  @override
  late final GeneratedColumn<String> claimAppName = GeneratedColumn<String>(
    'claim_app_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    carId,
    firstPayment,
    lastPayment,
    active,
    price,
    renewalPrice,
    company,
    type,
    claimUrl,
    claimNote,
    claimAppPackage,
    claimAppName,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'insurance';
  @override
  VerificationContext validateIntegrity(
    Insertable<InsuranceData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('car_id')) {
      context.handle(
        _carIdMeta,
        carId.isAcceptableOrUnknown(data['car_id']!, _carIdMeta),
      );
    } else if (isInserting) {
      context.missing(_carIdMeta);
    }
    if (data.containsKey('first_payment')) {
      context.handle(
        _firstPaymentMeta,
        firstPayment.isAcceptableOrUnknown(
          data['first_payment']!,
          _firstPaymentMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_firstPaymentMeta);
    }
    if (data.containsKey('last_payment')) {
      context.handle(
        _lastPaymentMeta,
        lastPayment.isAcceptableOrUnknown(
          data['last_payment']!,
          _lastPaymentMeta,
        ),
      );
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    } else if (isInserting) {
      context.missing(_activeMeta);
    }
    if (data.containsKey('price')) {
      context.handle(
        _priceMeta,
        price.isAcceptableOrUnknown(data['price']!, _priceMeta),
      );
    } else if (isInserting) {
      context.missing(_priceMeta);
    }
    if (data.containsKey('renewal_price')) {
      context.handle(
        _renewalPriceMeta,
        renewalPrice.isAcceptableOrUnknown(
          data['renewal_price']!,
          _renewalPriceMeta,
        ),
      );
    }
    if (data.containsKey('company')) {
      context.handle(
        _companyMeta,
        company.isAcceptableOrUnknown(data['company']!, _companyMeta),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    if (data.containsKey('claim_url')) {
      context.handle(
        _claimUrlMeta,
        claimUrl.isAcceptableOrUnknown(data['claim_url']!, _claimUrlMeta),
      );
    }
    if (data.containsKey('claim_note')) {
      context.handle(
        _claimNoteMeta,
        claimNote.isAcceptableOrUnknown(data['claim_note']!, _claimNoteMeta),
      );
    }
    if (data.containsKey('claim_app_package')) {
      context.handle(
        _claimAppPackageMeta,
        claimAppPackage.isAcceptableOrUnknown(
          data['claim_app_package']!,
          _claimAppPackageMeta,
        ),
      );
    }
    if (data.containsKey('claim_app_name')) {
      context.handle(
        _claimAppNameMeta,
        claimAppName.isAcceptableOrUnknown(
          data['claim_app_name']!,
          _claimAppNameMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InsuranceData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InsuranceData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      carId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}car_id'],
      )!,
      firstPayment: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}first_payment'],
      )!,
      lastPayment: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_payment'],
      ),
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
      price: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}price'],
      )!,
      renewalPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}renewal_price'],
      ),
      company: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}company'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      claimUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}claim_url'],
      ),
      claimNote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}claim_note'],
      ),
      claimAppPackage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}claim_app_package'],
      ),
      claimAppName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}claim_app_name'],
      ),
    );
  }

  @override
  $InsuranceTable createAlias(String alias) {
    return $InsuranceTable(attachedDatabase, alias);
  }
}

class InsuranceData extends DataClass implements Insertable<InsuranceData> {
  final int id;
  final int carId;
  final DateTime firstPayment;
  final DateTime? lastPayment;
  final bool active;
  final double price;
  final double? renewalPrice;
  final String company;
  final String type;
  final String? claimUrl;
  final String? claimNote;
  final String? claimAppPackage;
  final String? claimAppName;
  const InsuranceData({
    required this.id,
    required this.carId,
    required this.firstPayment,
    this.lastPayment,
    required this.active,
    required this.price,
    this.renewalPrice,
    required this.company,
    required this.type,
    this.claimUrl,
    this.claimNote,
    this.claimAppPackage,
    this.claimAppName,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['car_id'] = Variable<int>(carId);
    map['first_payment'] = Variable<DateTime>(firstPayment);
    if (!nullToAbsent || lastPayment != null) {
      map['last_payment'] = Variable<DateTime>(lastPayment);
    }
    map['active'] = Variable<bool>(active);
    map['price'] = Variable<double>(price);
    if (!nullToAbsent || renewalPrice != null) {
      map['renewal_price'] = Variable<double>(renewalPrice);
    }
    map['company'] = Variable<String>(company);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || claimUrl != null) {
      map['claim_url'] = Variable<String>(claimUrl);
    }
    if (!nullToAbsent || claimNote != null) {
      map['claim_note'] = Variable<String>(claimNote);
    }
    if (!nullToAbsent || claimAppPackage != null) {
      map['claim_app_package'] = Variable<String>(claimAppPackage);
    }
    if (!nullToAbsent || claimAppName != null) {
      map['claim_app_name'] = Variable<String>(claimAppName);
    }
    return map;
  }

  InsuranceCompanion toCompanion(bool nullToAbsent) {
    return InsuranceCompanion(
      id: Value(id),
      carId: Value(carId),
      firstPayment: Value(firstPayment),
      lastPayment: lastPayment == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPayment),
      active: Value(active),
      price: Value(price),
      renewalPrice: renewalPrice == null && nullToAbsent
          ? const Value.absent()
          : Value(renewalPrice),
      company: Value(company),
      type: Value(type),
      claimUrl: claimUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(claimUrl),
      claimNote: claimNote == null && nullToAbsent
          ? const Value.absent()
          : Value(claimNote),
      claimAppPackage: claimAppPackage == null && nullToAbsent
          ? const Value.absent()
          : Value(claimAppPackage),
      claimAppName: claimAppName == null && nullToAbsent
          ? const Value.absent()
          : Value(claimAppName),
    );
  }

  factory InsuranceData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InsuranceData(
      id: serializer.fromJson<int>(json['id']),
      carId: serializer.fromJson<int>(json['carId']),
      firstPayment: serializer.fromJson<DateTime>(json['firstPayment']),
      lastPayment: serializer.fromJson<DateTime?>(json['lastPayment']),
      active: serializer.fromJson<bool>(json['active']),
      price: serializer.fromJson<double>(json['price']),
      renewalPrice: serializer.fromJson<double?>(json['renewalPrice']),
      company: serializer.fromJson<String>(json['company']),
      type: serializer.fromJson<String>(json['type']),
      claimUrl: serializer.fromJson<String?>(json['claimUrl']),
      claimNote: serializer.fromJson<String?>(json['claimNote']),
      claimAppPackage: serializer.fromJson<String?>(json['claimAppPackage']),
      claimAppName: serializer.fromJson<String?>(json['claimAppName']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'carId': serializer.toJson<int>(carId),
      'firstPayment': serializer.toJson<DateTime>(firstPayment),
      'lastPayment': serializer.toJson<DateTime?>(lastPayment),
      'active': serializer.toJson<bool>(active),
      'price': serializer.toJson<double>(price),
      'renewalPrice': serializer.toJson<double?>(renewalPrice),
      'company': serializer.toJson<String>(company),
      'type': serializer.toJson<String>(type),
      'claimUrl': serializer.toJson<String?>(claimUrl),
      'claimNote': serializer.toJson<String?>(claimNote),
      'claimAppPackage': serializer.toJson<String?>(claimAppPackage),
      'claimAppName': serializer.toJson<String?>(claimAppName),
    };
  }

  InsuranceData copyWith({
    int? id,
    int? carId,
    DateTime? firstPayment,
    Value<DateTime?> lastPayment = const Value.absent(),
    bool? active,
    double? price,
    Value<double?> renewalPrice = const Value.absent(),
    String? company,
    String? type,
    Value<String?> claimUrl = const Value.absent(),
    Value<String?> claimNote = const Value.absent(),
    Value<String?> claimAppPackage = const Value.absent(),
    Value<String?> claimAppName = const Value.absent(),
  }) => InsuranceData(
    id: id ?? this.id,
    carId: carId ?? this.carId,
    firstPayment: firstPayment ?? this.firstPayment,
    lastPayment: lastPayment.present ? lastPayment.value : this.lastPayment,
    active: active ?? this.active,
    price: price ?? this.price,
    renewalPrice: renewalPrice.present ? renewalPrice.value : this.renewalPrice,
    company: company ?? this.company,
    type: type ?? this.type,
    claimUrl: claimUrl.present ? claimUrl.value : this.claimUrl,
    claimNote: claimNote.present ? claimNote.value : this.claimNote,
    claimAppPackage: claimAppPackage.present
        ? claimAppPackage.value
        : this.claimAppPackage,
    claimAppName: claimAppName.present ? claimAppName.value : this.claimAppName,
  );
  InsuranceData copyWithCompanion(InsuranceCompanion data) {
    return InsuranceData(
      id: data.id.present ? data.id.value : this.id,
      carId: data.carId.present ? data.carId.value : this.carId,
      firstPayment: data.firstPayment.present
          ? data.firstPayment.value
          : this.firstPayment,
      lastPayment: data.lastPayment.present
          ? data.lastPayment.value
          : this.lastPayment,
      active: data.active.present ? data.active.value : this.active,
      price: data.price.present ? data.price.value : this.price,
      renewalPrice: data.renewalPrice.present
          ? data.renewalPrice.value
          : this.renewalPrice,
      company: data.company.present ? data.company.value : this.company,
      type: data.type.present ? data.type.value : this.type,
      claimUrl: data.claimUrl.present ? data.claimUrl.value : this.claimUrl,
      claimNote: data.claimNote.present ? data.claimNote.value : this.claimNote,
      claimAppPackage: data.claimAppPackage.present
          ? data.claimAppPackage.value
          : this.claimAppPackage,
      claimAppName: data.claimAppName.present
          ? data.claimAppName.value
          : this.claimAppName,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InsuranceData(')
          ..write('id: $id, ')
          ..write('carId: $carId, ')
          ..write('firstPayment: $firstPayment, ')
          ..write('lastPayment: $lastPayment, ')
          ..write('active: $active, ')
          ..write('price: $price, ')
          ..write('renewalPrice: $renewalPrice, ')
          ..write('company: $company, ')
          ..write('type: $type, ')
          ..write('claimUrl: $claimUrl, ')
          ..write('claimNote: $claimNote, ')
          ..write('claimAppPackage: $claimAppPackage, ')
          ..write('claimAppName: $claimAppName')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    carId,
    firstPayment,
    lastPayment,
    active,
    price,
    renewalPrice,
    company,
    type,
    claimUrl,
    claimNote,
    claimAppPackage,
    claimAppName,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InsuranceData &&
          other.id == this.id &&
          other.carId == this.carId &&
          other.firstPayment == this.firstPayment &&
          other.lastPayment == this.lastPayment &&
          other.active == this.active &&
          other.price == this.price &&
          other.renewalPrice == this.renewalPrice &&
          other.company == this.company &&
          other.type == this.type &&
          other.claimUrl == this.claimUrl &&
          other.claimNote == this.claimNote &&
          other.claimAppPackage == this.claimAppPackage &&
          other.claimAppName == this.claimAppName);
}

class InsuranceCompanion extends UpdateCompanion<InsuranceData> {
  final Value<int> id;
  final Value<int> carId;
  final Value<DateTime> firstPayment;
  final Value<DateTime?> lastPayment;
  final Value<bool> active;
  final Value<double> price;
  final Value<double?> renewalPrice;
  final Value<String> company;
  final Value<String> type;
  final Value<String?> claimUrl;
  final Value<String?> claimNote;
  final Value<String?> claimAppPackage;
  final Value<String?> claimAppName;
  const InsuranceCompanion({
    this.id = const Value.absent(),
    this.carId = const Value.absent(),
    this.firstPayment = const Value.absent(),
    this.lastPayment = const Value.absent(),
    this.active = const Value.absent(),
    this.price = const Value.absent(),
    this.renewalPrice = const Value.absent(),
    this.company = const Value.absent(),
    this.type = const Value.absent(),
    this.claimUrl = const Value.absent(),
    this.claimNote = const Value.absent(),
    this.claimAppPackage = const Value.absent(),
    this.claimAppName = const Value.absent(),
  });
  InsuranceCompanion.insert({
    this.id = const Value.absent(),
    required int carId,
    required DateTime firstPayment,
    this.lastPayment = const Value.absent(),
    required bool active,
    required double price,
    this.renewalPrice = const Value.absent(),
    this.company = const Value.absent(),
    this.type = const Value.absent(),
    this.claimUrl = const Value.absent(),
    this.claimNote = const Value.absent(),
    this.claimAppPackage = const Value.absent(),
    this.claimAppName = const Value.absent(),
  }) : carId = Value(carId),
       firstPayment = Value(firstPayment),
       active = Value(active),
       price = Value(price);
  static Insertable<InsuranceData> custom({
    Expression<int>? id,
    Expression<int>? carId,
    Expression<DateTime>? firstPayment,
    Expression<DateTime>? lastPayment,
    Expression<bool>? active,
    Expression<double>? price,
    Expression<double>? renewalPrice,
    Expression<String>? company,
    Expression<String>? type,
    Expression<String>? claimUrl,
    Expression<String>? claimNote,
    Expression<String>? claimAppPackage,
    Expression<String>? claimAppName,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (carId != null) 'car_id': carId,
      if (firstPayment != null) 'first_payment': firstPayment,
      if (lastPayment != null) 'last_payment': lastPayment,
      if (active != null) 'active': active,
      if (price != null) 'price': price,
      if (renewalPrice != null) 'renewal_price': renewalPrice,
      if (company != null) 'company': company,
      if (type != null) 'type': type,
      if (claimUrl != null) 'claim_url': claimUrl,
      if (claimNote != null) 'claim_note': claimNote,
      if (claimAppPackage != null) 'claim_app_package': claimAppPackage,
      if (claimAppName != null) 'claim_app_name': claimAppName,
    });
  }

  InsuranceCompanion copyWith({
    Value<int>? id,
    Value<int>? carId,
    Value<DateTime>? firstPayment,
    Value<DateTime?>? lastPayment,
    Value<bool>? active,
    Value<double>? price,
    Value<double?>? renewalPrice,
    Value<String>? company,
    Value<String>? type,
    Value<String?>? claimUrl,
    Value<String?>? claimNote,
    Value<String?>? claimAppPackage,
    Value<String?>? claimAppName,
  }) {
    return InsuranceCompanion(
      id: id ?? this.id,
      carId: carId ?? this.carId,
      firstPayment: firstPayment ?? this.firstPayment,
      lastPayment: lastPayment ?? this.lastPayment,
      active: active ?? this.active,
      price: price ?? this.price,
      renewalPrice: renewalPrice ?? this.renewalPrice,
      company: company ?? this.company,
      type: type ?? this.type,
      claimUrl: claimUrl ?? this.claimUrl,
      claimNote: claimNote ?? this.claimNote,
      claimAppPackage: claimAppPackage ?? this.claimAppPackage,
      claimAppName: claimAppName ?? this.claimAppName,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (carId.present) {
      map['car_id'] = Variable<int>(carId.value);
    }
    if (firstPayment.present) {
      map['first_payment'] = Variable<DateTime>(firstPayment.value);
    }
    if (lastPayment.present) {
      map['last_payment'] = Variable<DateTime>(lastPayment.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (price.present) {
      map['price'] = Variable<double>(price.value);
    }
    if (renewalPrice.present) {
      map['renewal_price'] = Variable<double>(renewalPrice.value);
    }
    if (company.present) {
      map['company'] = Variable<String>(company.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (claimUrl.present) {
      map['claim_url'] = Variable<String>(claimUrl.value);
    }
    if (claimNote.present) {
      map['claim_note'] = Variable<String>(claimNote.value);
    }
    if (claimAppPackage.present) {
      map['claim_app_package'] = Variable<String>(claimAppPackage.value);
    }
    if (claimAppName.present) {
      map['claim_app_name'] = Variable<String>(claimAppName.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InsuranceCompanion(')
          ..write('id: $id, ')
          ..write('carId: $carId, ')
          ..write('firstPayment: $firstPayment, ')
          ..write('lastPayment: $lastPayment, ')
          ..write('active: $active, ')
          ..write('price: $price, ')
          ..write('renewalPrice: $renewalPrice, ')
          ..write('company: $company, ')
          ..write('type: $type, ')
          ..write('claimUrl: $claimUrl, ')
          ..write('claimNote: $claimNote, ')
          ..write('claimAppPackage: $claimAppPackage, ')
          ..write('claimAppName: $claimAppName')
          ..write(')'))
        .toString();
  }
}

class $InsuranceHistoryTable extends InsuranceHistory
    with TableInfo<$InsuranceHistoryTable, InsuranceHistoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InsuranceHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _transactionIdMeta = const VerificationMeta(
    'transactionId',
  );
  @override
  late final GeneratedColumn<int> transactionId = GeneratedColumn<int>(
    'transaction_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES transactions (id) ON UPDATE CASCADE ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _insuranceIdMeta = const VerificationMeta(
    'insuranceId',
  );
  @override
  late final GeneratedColumn<int> insuranceId = GeneratedColumn<int>(
    'insurance_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES insurance (id) ON UPDATE CASCADE ON DELETE SET NULL',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [transactionId, insuranceId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'insurance_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<InsuranceHistoryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('transaction_id')) {
      context.handle(
        _transactionIdMeta,
        transactionId.isAcceptableOrUnknown(
          data['transaction_id']!,
          _transactionIdMeta,
        ),
      );
    }
    if (data.containsKey('insurance_id')) {
      context.handle(
        _insuranceIdMeta,
        insuranceId.isAcceptableOrUnknown(
          data['insurance_id']!,
          _insuranceIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {transactionId};
  @override
  InsuranceHistoryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InsuranceHistoryData(
      transactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}transaction_id'],
      )!,
      insuranceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}insurance_id'],
      ),
    );
  }

  @override
  $InsuranceHistoryTable createAlias(String alias) {
    return $InsuranceHistoryTable(attachedDatabase, alias);
  }
}

class InsuranceHistoryData extends DataClass
    implements Insertable<InsuranceHistoryData> {
  final int transactionId;
  final int? insuranceId;
  const InsuranceHistoryData({required this.transactionId, this.insuranceId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['transaction_id'] = Variable<int>(transactionId);
    if (!nullToAbsent || insuranceId != null) {
      map['insurance_id'] = Variable<int>(insuranceId);
    }
    return map;
  }

  InsuranceHistoryCompanion toCompanion(bool nullToAbsent) {
    return InsuranceHistoryCompanion(
      transactionId: Value(transactionId),
      insuranceId: insuranceId == null && nullToAbsent
          ? const Value.absent()
          : Value(insuranceId),
    );
  }

  factory InsuranceHistoryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InsuranceHistoryData(
      transactionId: serializer.fromJson<int>(json['transactionId']),
      insuranceId: serializer.fromJson<int?>(json['insuranceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'transactionId': serializer.toJson<int>(transactionId),
      'insuranceId': serializer.toJson<int?>(insuranceId),
    };
  }

  InsuranceHistoryData copyWith({
    int? transactionId,
    Value<int?> insuranceId = const Value.absent(),
  }) => InsuranceHistoryData(
    transactionId: transactionId ?? this.transactionId,
    insuranceId: insuranceId.present ? insuranceId.value : this.insuranceId,
  );
  InsuranceHistoryData copyWithCompanion(InsuranceHistoryCompanion data) {
    return InsuranceHistoryData(
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      insuranceId: data.insuranceId.present
          ? data.insuranceId.value
          : this.insuranceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InsuranceHistoryData(')
          ..write('transactionId: $transactionId, ')
          ..write('insuranceId: $insuranceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(transactionId, insuranceId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InsuranceHistoryData &&
          other.transactionId == this.transactionId &&
          other.insuranceId == this.insuranceId);
}

class InsuranceHistoryCompanion extends UpdateCompanion<InsuranceHistoryData> {
  final Value<int> transactionId;
  final Value<int?> insuranceId;
  const InsuranceHistoryCompanion({
    this.transactionId = const Value.absent(),
    this.insuranceId = const Value.absent(),
  });
  InsuranceHistoryCompanion.insert({
    this.transactionId = const Value.absent(),
    this.insuranceId = const Value.absent(),
  });
  static Insertable<InsuranceHistoryData> custom({
    Expression<int>? transactionId,
    Expression<int>? insuranceId,
  }) {
    return RawValuesInsertable({
      if (transactionId != null) 'transaction_id': transactionId,
      if (insuranceId != null) 'insurance_id': insuranceId,
    });
  }

  InsuranceHistoryCompanion copyWith({
    Value<int>? transactionId,
    Value<int?>? insuranceId,
  }) {
    return InsuranceHistoryCompanion(
      transactionId: transactionId ?? this.transactionId,
      insuranceId: insuranceId ?? this.insuranceId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (transactionId.present) {
      map['transaction_id'] = Variable<int>(transactionId.value);
    }
    if (insuranceId.present) {
      map['insurance_id'] = Variable<int>(insuranceId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InsuranceHistoryCompanion(')
          ..write('transactionId: $transactionId, ')
          ..write('insuranceId: $insuranceId')
          ..write(')'))
        .toString();
  }
}

class $AttachmentsTable extends Attachments
    with TableInfo<$AttachmentsTable, Attachment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttachmentsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _transactionIdMeta = const VerificationMeta(
    'transactionId',
  );
  @override
  late final GeneratedColumn<int> transactionId = GeneratedColumn<int>(
    'transaction_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES transactions (id) ON UPDATE CASCADE ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _insuranceIdMeta = const VerificationMeta(
    'insuranceId',
  );
  @override
  late final GeneratedColumn<int> insuranceId = GeneratedColumn<int>(
    'insurance_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES insurance (id) ON UPDATE CASCADE ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storedNameMeta = const VerificationMeta(
    'storedName',
  );
  @override
  late final GeneratedColumn<String> storedName = GeneratedColumn<String>(
    'stored_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(AttachmentKind.file),
  );
  static const VerificationMeta _sizeMeta = const VerificationMeta('size');
  @override
  late final GeneratedColumn<int> size = GeneratedColumn<int>(
    'size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    transactionId,
    insuranceId,
    fileName,
    storedName,
    kind,
    size,
    addedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attachments';
  @override
  VerificationContext validateIntegrity(
    Insertable<Attachment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('transaction_id')) {
      context.handle(
        _transactionIdMeta,
        transactionId.isAcceptableOrUnknown(
          data['transaction_id']!,
          _transactionIdMeta,
        ),
      );
    }
    if (data.containsKey('insurance_id')) {
      context.handle(
        _insuranceIdMeta,
        insuranceId.isAcceptableOrUnknown(
          data['insurance_id']!,
          _insuranceIdMeta,
        ),
      );
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('stored_name')) {
      context.handle(
        _storedNameMeta,
        storedName.isAcceptableOrUnknown(data['stored_name']!, _storedNameMeta),
      );
    } else if (isInserting) {
      context.missing(_storedNameMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('size')) {
      context.handle(
        _sizeMeta,
        size.isAcceptableOrUnknown(data['size']!, _sizeMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeMeta);
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Attachment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Attachment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      transactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}transaction_id'],
      ),
      insuranceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}insurance_id'],
      ),
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      storedName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stored_name'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      size: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
    );
  }

  @override
  $AttachmentsTable createAlias(String alias) {
    return $AttachmentsTable(attachedDatabase, alias);
  }
}

class Attachment extends DataClass implements Insertable<Attachment> {
  final int id;
  final int? transactionId;
  final int? insuranceId;
  final String fileName;
  final String storedName;
  final String kind;
  final int size;
  final DateTime addedAt;
  const Attachment({
    required this.id,
    this.transactionId,
    this.insuranceId,
    required this.fileName,
    required this.storedName,
    required this.kind,
    required this.size,
    required this.addedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || transactionId != null) {
      map['transaction_id'] = Variable<int>(transactionId);
    }
    if (!nullToAbsent || insuranceId != null) {
      map['insurance_id'] = Variable<int>(insuranceId);
    }
    map['file_name'] = Variable<String>(fileName);
    map['stored_name'] = Variable<String>(storedName);
    map['kind'] = Variable<String>(kind);
    map['size'] = Variable<int>(size);
    map['added_at'] = Variable<DateTime>(addedAt);
    return map;
  }

  AttachmentsCompanion toCompanion(bool nullToAbsent) {
    return AttachmentsCompanion(
      id: Value(id),
      transactionId: transactionId == null && nullToAbsent
          ? const Value.absent()
          : Value(transactionId),
      insuranceId: insuranceId == null && nullToAbsent
          ? const Value.absent()
          : Value(insuranceId),
      fileName: Value(fileName),
      storedName: Value(storedName),
      kind: Value(kind),
      size: Value(size),
      addedAt: Value(addedAt),
    );
  }

  factory Attachment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Attachment(
      id: serializer.fromJson<int>(json['id']),
      transactionId: serializer.fromJson<int?>(json['transactionId']),
      insuranceId: serializer.fromJson<int?>(json['insuranceId']),
      fileName: serializer.fromJson<String>(json['fileName']),
      storedName: serializer.fromJson<String>(json['storedName']),
      kind: serializer.fromJson<String>(json['kind']),
      size: serializer.fromJson<int>(json['size']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'transactionId': serializer.toJson<int?>(transactionId),
      'insuranceId': serializer.toJson<int?>(insuranceId),
      'fileName': serializer.toJson<String>(fileName),
      'storedName': serializer.toJson<String>(storedName),
      'kind': serializer.toJson<String>(kind),
      'size': serializer.toJson<int>(size),
      'addedAt': serializer.toJson<DateTime>(addedAt),
    };
  }

  Attachment copyWith({
    int? id,
    Value<int?> transactionId = const Value.absent(),
    Value<int?> insuranceId = const Value.absent(),
    String? fileName,
    String? storedName,
    String? kind,
    int? size,
    DateTime? addedAt,
  }) => Attachment(
    id: id ?? this.id,
    transactionId: transactionId.present
        ? transactionId.value
        : this.transactionId,
    insuranceId: insuranceId.present ? insuranceId.value : this.insuranceId,
    fileName: fileName ?? this.fileName,
    storedName: storedName ?? this.storedName,
    kind: kind ?? this.kind,
    size: size ?? this.size,
    addedAt: addedAt ?? this.addedAt,
  );
  Attachment copyWithCompanion(AttachmentsCompanion data) {
    return Attachment(
      id: data.id.present ? data.id.value : this.id,
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      insuranceId: data.insuranceId.present
          ? data.insuranceId.value
          : this.insuranceId,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      storedName: data.storedName.present
          ? data.storedName.value
          : this.storedName,
      kind: data.kind.present ? data.kind.value : this.kind,
      size: data.size.present ? data.size.value : this.size,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Attachment(')
          ..write('id: $id, ')
          ..write('transactionId: $transactionId, ')
          ..write('insuranceId: $insuranceId, ')
          ..write('fileName: $fileName, ')
          ..write('storedName: $storedName, ')
          ..write('kind: $kind, ')
          ..write('size: $size, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    transactionId,
    insuranceId,
    fileName,
    storedName,
    kind,
    size,
    addedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Attachment &&
          other.id == this.id &&
          other.transactionId == this.transactionId &&
          other.insuranceId == this.insuranceId &&
          other.fileName == this.fileName &&
          other.storedName == this.storedName &&
          other.kind == this.kind &&
          other.size == this.size &&
          other.addedAt == this.addedAt);
}

class AttachmentsCompanion extends UpdateCompanion<Attachment> {
  final Value<int> id;
  final Value<int?> transactionId;
  final Value<int?> insuranceId;
  final Value<String> fileName;
  final Value<String> storedName;
  final Value<String> kind;
  final Value<int> size;
  final Value<DateTime> addedAt;
  const AttachmentsCompanion({
    this.id = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.insuranceId = const Value.absent(),
    this.fileName = const Value.absent(),
    this.storedName = const Value.absent(),
    this.kind = const Value.absent(),
    this.size = const Value.absent(),
    this.addedAt = const Value.absent(),
  });
  AttachmentsCompanion.insert({
    this.id = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.insuranceId = const Value.absent(),
    required String fileName,
    required String storedName,
    this.kind = const Value.absent(),
    required int size,
    required DateTime addedAt,
  }) : fileName = Value(fileName),
       storedName = Value(storedName),
       size = Value(size),
       addedAt = Value(addedAt);
  static Insertable<Attachment> custom({
    Expression<int>? id,
    Expression<int>? transactionId,
    Expression<int>? insuranceId,
    Expression<String>? fileName,
    Expression<String>? storedName,
    Expression<String>? kind,
    Expression<int>? size,
    Expression<DateTime>? addedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (transactionId != null) 'transaction_id': transactionId,
      if (insuranceId != null) 'insurance_id': insuranceId,
      if (fileName != null) 'file_name': fileName,
      if (storedName != null) 'stored_name': storedName,
      if (kind != null) 'kind': kind,
      if (size != null) 'size': size,
      if (addedAt != null) 'added_at': addedAt,
    });
  }

  AttachmentsCompanion copyWith({
    Value<int>? id,
    Value<int?>? transactionId,
    Value<int?>? insuranceId,
    Value<String>? fileName,
    Value<String>? storedName,
    Value<String>? kind,
    Value<int>? size,
    Value<DateTime>? addedAt,
  }) {
    return AttachmentsCompanion(
      id: id ?? this.id,
      transactionId: transactionId ?? this.transactionId,
      insuranceId: insuranceId ?? this.insuranceId,
      fileName: fileName ?? this.fileName,
      storedName: storedName ?? this.storedName,
      kind: kind ?? this.kind,
      size: size ?? this.size,
      addedAt: addedAt ?? this.addedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (transactionId.present) {
      map['transaction_id'] = Variable<int>(transactionId.value);
    }
    if (insuranceId.present) {
      map['insurance_id'] = Variable<int>(insuranceId.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (storedName.present) {
      map['stored_name'] = Variable<String>(storedName.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (size.present) {
      map['size'] = Variable<int>(size.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttachmentsCompanion(')
          ..write('id: $id, ')
          ..write('transactionId: $transactionId, ')
          ..write('insuranceId: $insuranceId, ')
          ..write('fileName: $fileName, ')
          ..write('storedName: $storedName, ')
          ..write('kind: $kind, ')
          ..write('size: $size, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }
}

class $RepairsTable extends Repairs with TableInfo<$RepairsTable, Repair> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RepairsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _transactionIdMeta = const VerificationMeta(
    'transactionId',
  );
  @override
  late final GeneratedColumn<int> transactionId = GeneratedColumn<int>(
    'transaction_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES transactions (id) ON UPDATE CASCADE ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 64),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _hasQuoteMeta = const VerificationMeta(
    'hasQuote',
  );
  @override
  late final GeneratedColumn<bool> hasQuote = GeneratedColumn<bool>(
    'has_quote',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_quote" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    transactionId,
    title,
    description,
    hasQuote,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'repairs';
  @override
  VerificationContext validateIntegrity(
    Insertable<Repair> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('transaction_id')) {
      context.handle(
        _transactionIdMeta,
        transactionId.isAcceptableOrUnknown(
          data['transaction_id']!,
          _transactionIdMeta,
        ),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('has_quote')) {
      context.handle(
        _hasQuoteMeta,
        hasQuote.isAcceptableOrUnknown(data['has_quote']!, _hasQuoteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {transactionId};
  @override
  Repair map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Repair(
      transactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}transaction_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      hasQuote: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_quote'],
      )!,
    );
  }

  @override
  $RepairsTable createAlias(String alias) {
    return $RepairsTable(attachedDatabase, alias);
  }
}

class Repair extends DataClass implements Insertable<Repair> {
  final int transactionId;
  final String title;
  final String description;
  final bool hasQuote;
  const Repair({
    required this.transactionId,
    required this.title,
    required this.description,
    required this.hasQuote,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['transaction_id'] = Variable<int>(transactionId);
    map['title'] = Variable<String>(title);
    map['description'] = Variable<String>(description);
    map['has_quote'] = Variable<bool>(hasQuote);
    return map;
  }

  RepairsCompanion toCompanion(bool nullToAbsent) {
    return RepairsCompanion(
      transactionId: Value(transactionId),
      title: Value(title),
      description: Value(description),
      hasQuote: Value(hasQuote),
    );
  }

  factory Repair.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Repair(
      transactionId: serializer.fromJson<int>(json['transactionId']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String>(json['description']),
      hasQuote: serializer.fromJson<bool>(json['hasQuote']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'transactionId': serializer.toJson<int>(transactionId),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String>(description),
      'hasQuote': serializer.toJson<bool>(hasQuote),
    };
  }

  Repair copyWith({
    int? transactionId,
    String? title,
    String? description,
    bool? hasQuote,
  }) => Repair(
    transactionId: transactionId ?? this.transactionId,
    title: title ?? this.title,
    description: description ?? this.description,
    hasQuote: hasQuote ?? this.hasQuote,
  );
  Repair copyWithCompanion(RepairsCompanion data) {
    return Repair(
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      hasQuote: data.hasQuote.present ? data.hasQuote.value : this.hasQuote,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Repair(')
          ..write('transactionId: $transactionId, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('hasQuote: $hasQuote')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(transactionId, title, description, hasQuote);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Repair &&
          other.transactionId == this.transactionId &&
          other.title == this.title &&
          other.description == this.description &&
          other.hasQuote == this.hasQuote);
}

class RepairsCompanion extends UpdateCompanion<Repair> {
  final Value<int> transactionId;
  final Value<String> title;
  final Value<String> description;
  final Value<bool> hasQuote;
  const RepairsCompanion({
    this.transactionId = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.hasQuote = const Value.absent(),
  });
  RepairsCompanion.insert({
    this.transactionId = const Value.absent(),
    required String title,
    this.description = const Value.absent(),
    this.hasQuote = const Value.absent(),
  }) : title = Value(title);
  static Insertable<Repair> custom({
    Expression<int>? transactionId,
    Expression<String>? title,
    Expression<String>? description,
    Expression<bool>? hasQuote,
  }) {
    return RawValuesInsertable({
      if (transactionId != null) 'transaction_id': transactionId,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (hasQuote != null) 'has_quote': hasQuote,
    });
  }

  RepairsCompanion copyWith({
    Value<int>? transactionId,
    Value<String>? title,
    Value<String>? description,
    Value<bool>? hasQuote,
  }) {
    return RepairsCompanion(
      transactionId: transactionId ?? this.transactionId,
      title: title ?? this.title,
      description: description ?? this.description,
      hasQuote: hasQuote ?? this.hasQuote,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (transactionId.present) {
      map['transaction_id'] = Variable<int>(transactionId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (hasQuote.present) {
      map['has_quote'] = Variable<bool>(hasQuote.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RepairsCompanion(')
          ..write('transactionId: $transactionId, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('hasQuote: $hasQuote')
          ..write(')'))
        .toString();
  }
}

class $RepairItemsTable extends RepairItems
    with TableInfo<$RepairItemsTable, RepairItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RepairItemsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _transactionIdMeta = const VerificationMeta(
    'transactionId',
  );
  @override
  late final GeneratedColumn<int> transactionId = GeneratedColumn<int>(
    'transaction_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES transactions (id) ON UPDATE CASCADE ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 128),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<double> price = GeneratedColumn<double>(
    'price',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paidMeta = const VerificationMeta('paid');
  @override
  late final GeneratedColumn<bool> paid = GeneratedColumn<bool>(
    'paid',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("paid" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [id, transactionId, label, price, paid];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'repair_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<RepairItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('transaction_id')) {
      context.handle(
        _transactionIdMeta,
        transactionId.isAcceptableOrUnknown(
          data['transaction_id']!,
          _transactionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transactionIdMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('price')) {
      context.handle(
        _priceMeta,
        price.isAcceptableOrUnknown(data['price']!, _priceMeta),
      );
    } else if (isInserting) {
      context.missing(_priceMeta);
    }
    if (data.containsKey('paid')) {
      context.handle(
        _paidMeta,
        paid.isAcceptableOrUnknown(data['paid']!, _paidMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RepairItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RepairItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      transactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}transaction_id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      price: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}price'],
      )!,
      paid: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}paid'],
      )!,
    );
  }

  @override
  $RepairItemsTable createAlias(String alias) {
    return $RepairItemsTable(attachedDatabase, alias);
  }
}

class RepairItem extends DataClass implements Insertable<RepairItem> {
  final int id;
  final int transactionId;
  final String label;
  final double price;
  final bool paid;
  const RepairItem({
    required this.id,
    required this.transactionId,
    required this.label,
    required this.price,
    required this.paid,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['transaction_id'] = Variable<int>(transactionId);
    map['label'] = Variable<String>(label);
    map['price'] = Variable<double>(price);
    map['paid'] = Variable<bool>(paid);
    return map;
  }

  RepairItemsCompanion toCompanion(bool nullToAbsent) {
    return RepairItemsCompanion(
      id: Value(id),
      transactionId: Value(transactionId),
      label: Value(label),
      price: Value(price),
      paid: Value(paid),
    );
  }

  factory RepairItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RepairItem(
      id: serializer.fromJson<int>(json['id']),
      transactionId: serializer.fromJson<int>(json['transactionId']),
      label: serializer.fromJson<String>(json['label']),
      price: serializer.fromJson<double>(json['price']),
      paid: serializer.fromJson<bool>(json['paid']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'transactionId': serializer.toJson<int>(transactionId),
      'label': serializer.toJson<String>(label),
      'price': serializer.toJson<double>(price),
      'paid': serializer.toJson<bool>(paid),
    };
  }

  RepairItem copyWith({
    int? id,
    int? transactionId,
    String? label,
    double? price,
    bool? paid,
  }) => RepairItem(
    id: id ?? this.id,
    transactionId: transactionId ?? this.transactionId,
    label: label ?? this.label,
    price: price ?? this.price,
    paid: paid ?? this.paid,
  );
  RepairItem copyWithCompanion(RepairItemsCompanion data) {
    return RepairItem(
      id: data.id.present ? data.id.value : this.id,
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      label: data.label.present ? data.label.value : this.label,
      price: data.price.present ? data.price.value : this.price,
      paid: data.paid.present ? data.paid.value : this.paid,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RepairItem(')
          ..write('id: $id, ')
          ..write('transactionId: $transactionId, ')
          ..write('label: $label, ')
          ..write('price: $price, ')
          ..write('paid: $paid')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, transactionId, label, price, paid);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RepairItem &&
          other.id == this.id &&
          other.transactionId == this.transactionId &&
          other.label == this.label &&
          other.price == this.price &&
          other.paid == this.paid);
}

class RepairItemsCompanion extends UpdateCompanion<RepairItem> {
  final Value<int> id;
  final Value<int> transactionId;
  final Value<String> label;
  final Value<double> price;
  final Value<bool> paid;
  const RepairItemsCompanion({
    this.id = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.label = const Value.absent(),
    this.price = const Value.absent(),
    this.paid = const Value.absent(),
  });
  RepairItemsCompanion.insert({
    this.id = const Value.absent(),
    required int transactionId,
    required String label,
    required double price,
    this.paid = const Value.absent(),
  }) : transactionId = Value(transactionId),
       label = Value(label),
       price = Value(price);
  static Insertable<RepairItem> custom({
    Expression<int>? id,
    Expression<int>? transactionId,
    Expression<String>? label,
    Expression<double>? price,
    Expression<bool>? paid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (transactionId != null) 'transaction_id': transactionId,
      if (label != null) 'label': label,
      if (price != null) 'price': price,
      if (paid != null) 'paid': paid,
    });
  }

  RepairItemsCompanion copyWith({
    Value<int>? id,
    Value<int>? transactionId,
    Value<String>? label,
    Value<double>? price,
    Value<bool>? paid,
  }) {
    return RepairItemsCompanion(
      id: id ?? this.id,
      transactionId: transactionId ?? this.transactionId,
      label: label ?? this.label,
      price: price ?? this.price,
      paid: paid ?? this.paid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (transactionId.present) {
      map['transaction_id'] = Variable<int>(transactionId.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (price.present) {
      map['price'] = Variable<double>(price.value);
    }
    if (paid.present) {
      map['paid'] = Variable<bool>(paid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RepairItemsCompanion(')
          ..write('id: $id, ')
          ..write('transactionId: $transactionId, ')
          ..write('label: $label, ')
          ..write('price: $price, ')
          ..write('paid: $paid')
          ..write(')'))
        .toString();
  }
}

class $CarpoolingsTable extends Carpoolings
    with TableInfo<$CarpoolingsTable, Carpooling> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CarpoolingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _transactionIdMeta = const VerificationMeta(
    'transactionId',
  );
  @override
  late final GeneratedColumn<int> transactionId = GeneratedColumn<int>(
    'transaction_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES transactions (id) ON UPDATE CASCADE ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _distanceKmMeta = const VerificationMeta(
    'distanceKm',
  );
  @override
  late final GeneratedColumn<double> distanceKm = GeneratedColumn<double>(
    'distance_km',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _passengersMeta = const VerificationMeta(
    'passengers',
  );
  @override
  late final GeneratedColumn<int> passengers = GeneratedColumn<int>(
    'passengers',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _departureMeta = const VerificationMeta(
    'departure',
  );
  @override
  late final GeneratedColumn<String> departure = GeneratedColumn<String>(
    'departure',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 64),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _arrivalMeta = const VerificationMeta(
    'arrival',
  );
  @override
  late final GeneratedColumn<String> arrival = GeneratedColumn<String>(
    'arrival',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 64),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    transactionId,
    distanceKm,
    passengers,
    departure,
    arrival,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'carpoolings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Carpooling> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('transaction_id')) {
      context.handle(
        _transactionIdMeta,
        transactionId.isAcceptableOrUnknown(
          data['transaction_id']!,
          _transactionIdMeta,
        ),
      );
    }
    if (data.containsKey('distance_km')) {
      context.handle(
        _distanceKmMeta,
        distanceKm.isAcceptableOrUnknown(data['distance_km']!, _distanceKmMeta),
      );
    } else if (isInserting) {
      context.missing(_distanceKmMeta);
    }
    if (data.containsKey('passengers')) {
      context.handle(
        _passengersMeta,
        passengers.isAcceptableOrUnknown(data['passengers']!, _passengersMeta),
      );
    } else if (isInserting) {
      context.missing(_passengersMeta);
    }
    if (data.containsKey('departure')) {
      context.handle(
        _departureMeta,
        departure.isAcceptableOrUnknown(data['departure']!, _departureMeta),
      );
    } else if (isInserting) {
      context.missing(_departureMeta);
    }
    if (data.containsKey('arrival')) {
      context.handle(
        _arrivalMeta,
        arrival.isAcceptableOrUnknown(data['arrival']!, _arrivalMeta),
      );
    } else if (isInserting) {
      context.missing(_arrivalMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {transactionId};
  @override
  Carpooling map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Carpooling(
      transactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}transaction_id'],
      )!,
      distanceKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}distance_km'],
      )!,
      passengers: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}passengers'],
      )!,
      departure: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}departure'],
      )!,
      arrival: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}arrival'],
      )!,
    );
  }

  @override
  $CarpoolingsTable createAlias(String alias) {
    return $CarpoolingsTable(attachedDatabase, alias);
  }
}

class Carpooling extends DataClass implements Insertable<Carpooling> {
  final int transactionId;
  final double distanceKm;
  final int passengers;
  final String departure;
  final String arrival;
  const Carpooling({
    required this.transactionId,
    required this.distanceKm,
    required this.passengers,
    required this.departure,
    required this.arrival,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['transaction_id'] = Variable<int>(transactionId);
    map['distance_km'] = Variable<double>(distanceKm);
    map['passengers'] = Variable<int>(passengers);
    map['departure'] = Variable<String>(departure);
    map['arrival'] = Variable<String>(arrival);
    return map;
  }

  CarpoolingsCompanion toCompanion(bool nullToAbsent) {
    return CarpoolingsCompanion(
      transactionId: Value(transactionId),
      distanceKm: Value(distanceKm),
      passengers: Value(passengers),
      departure: Value(departure),
      arrival: Value(arrival),
    );
  }

  factory Carpooling.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Carpooling(
      transactionId: serializer.fromJson<int>(json['transactionId']),
      distanceKm: serializer.fromJson<double>(json['distanceKm']),
      passengers: serializer.fromJson<int>(json['passengers']),
      departure: serializer.fromJson<String>(json['departure']),
      arrival: serializer.fromJson<String>(json['arrival']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'transactionId': serializer.toJson<int>(transactionId),
      'distanceKm': serializer.toJson<double>(distanceKm),
      'passengers': serializer.toJson<int>(passengers),
      'departure': serializer.toJson<String>(departure),
      'arrival': serializer.toJson<String>(arrival),
    };
  }

  Carpooling copyWith({
    int? transactionId,
    double? distanceKm,
    int? passengers,
    String? departure,
    String? arrival,
  }) => Carpooling(
    transactionId: transactionId ?? this.transactionId,
    distanceKm: distanceKm ?? this.distanceKm,
    passengers: passengers ?? this.passengers,
    departure: departure ?? this.departure,
    arrival: arrival ?? this.arrival,
  );
  Carpooling copyWithCompanion(CarpoolingsCompanion data) {
    return Carpooling(
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      distanceKm: data.distanceKm.present
          ? data.distanceKm.value
          : this.distanceKm,
      passengers: data.passengers.present
          ? data.passengers.value
          : this.passengers,
      departure: data.departure.present ? data.departure.value : this.departure,
      arrival: data.arrival.present ? data.arrival.value : this.arrival,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Carpooling(')
          ..write('transactionId: $transactionId, ')
          ..write('distanceKm: $distanceKm, ')
          ..write('passengers: $passengers, ')
          ..write('departure: $departure, ')
          ..write('arrival: $arrival')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(transactionId, distanceKm, passengers, departure, arrival);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Carpooling &&
          other.transactionId == this.transactionId &&
          other.distanceKm == this.distanceKm &&
          other.passengers == this.passengers &&
          other.departure == this.departure &&
          other.arrival == this.arrival);
}

class CarpoolingsCompanion extends UpdateCompanion<Carpooling> {
  final Value<int> transactionId;
  final Value<double> distanceKm;
  final Value<int> passengers;
  final Value<String> departure;
  final Value<String> arrival;
  const CarpoolingsCompanion({
    this.transactionId = const Value.absent(),
    this.distanceKm = const Value.absent(),
    this.passengers = const Value.absent(),
    this.departure = const Value.absent(),
    this.arrival = const Value.absent(),
  });
  CarpoolingsCompanion.insert({
    this.transactionId = const Value.absent(),
    required double distanceKm,
    required int passengers,
    required String departure,
    required String arrival,
  }) : distanceKm = Value(distanceKm),
       passengers = Value(passengers),
       departure = Value(departure),
       arrival = Value(arrival);
  static Insertable<Carpooling> custom({
    Expression<int>? transactionId,
    Expression<double>? distanceKm,
    Expression<int>? passengers,
    Expression<String>? departure,
    Expression<String>? arrival,
  }) {
    return RawValuesInsertable({
      if (transactionId != null) 'transaction_id': transactionId,
      if (distanceKm != null) 'distance_km': distanceKm,
      if (passengers != null) 'passengers': passengers,
      if (departure != null) 'departure': departure,
      if (arrival != null) 'arrival': arrival,
    });
  }

  CarpoolingsCompanion copyWith({
    Value<int>? transactionId,
    Value<double>? distanceKm,
    Value<int>? passengers,
    Value<String>? departure,
    Value<String>? arrival,
  }) {
    return CarpoolingsCompanion(
      transactionId: transactionId ?? this.transactionId,
      distanceKm: distanceKm ?? this.distanceKm,
      passengers: passengers ?? this.passengers,
      departure: departure ?? this.departure,
      arrival: arrival ?? this.arrival,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (transactionId.present) {
      map['transaction_id'] = Variable<int>(transactionId.value);
    }
    if (distanceKm.present) {
      map['distance_km'] = Variable<double>(distanceKm.value);
    }
    if (passengers.present) {
      map['passengers'] = Variable<int>(passengers.value);
    }
    if (departure.present) {
      map['departure'] = Variable<String>(departure.value);
    }
    if (arrival.present) {
      map['arrival'] = Variable<String>(arrival.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CarpoolingsCompanion(')
          ..write('transactionId: $transactionId, ')
          ..write('distanceKm: $distanceKm, ')
          ..write('passengers: $passengers, ')
          ..write('departure: $departure, ')
          ..write('arrival: $arrival')
          ..write(')'))
        .toString();
  }
}

class $FuelAllowancesTable extends FuelAllowances
    with TableInfo<$FuelAllowancesTable, FuelAllowance> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FuelAllowancesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _carIdMeta = const VerificationMeta('carId');
  @override
  late final GeneratedColumn<int> carId = GeneratedColumn<int>(
    'car_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cars (id) ON UPDATE CASCADE ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 32),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _firstPaymentMeta = const VerificationMeta(
    'firstPayment',
  );
  @override
  late final GeneratedColumn<DateTime> firstPayment = GeneratedColumn<DateTime>(
    'first_payment',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastPaymentMeta = const VerificationMeta(
    'lastPayment',
  );
  @override
  late final GeneratedColumn<DateTime> lastPayment = GeneratedColumn<DateTime>(
    'last_payment',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    carId,
    label,
    amount,
    firstPayment,
    lastPayment,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fuel_allowances';
  @override
  VerificationContext validateIntegrity(
    Insertable<FuelAllowance> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('car_id')) {
      context.handle(
        _carIdMeta,
        carId.isAcceptableOrUnknown(data['car_id']!, _carIdMeta),
      );
    } else if (isInserting) {
      context.missing(_carIdMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('first_payment')) {
      context.handle(
        _firstPaymentMeta,
        firstPayment.isAcceptableOrUnknown(
          data['first_payment']!,
          _firstPaymentMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_firstPaymentMeta);
    }
    if (data.containsKey('last_payment')) {
      context.handle(
        _lastPaymentMeta,
        lastPayment.isAcceptableOrUnknown(
          data['last_payment']!,
          _lastPaymentMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FuelAllowance map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FuelAllowance(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      carId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}car_id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      firstPayment: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}first_payment'],
      )!,
      lastPayment: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_payment'],
      ),
    );
  }

  @override
  $FuelAllowancesTable createAlias(String alias) {
    return $FuelAllowancesTable(attachedDatabase, alias);
  }
}

class FuelAllowance extends DataClass implements Insertable<FuelAllowance> {
  final int id;
  final int carId;
  final String label;
  final double amount;
  final DateTime firstPayment;
  final DateTime? lastPayment;
  const FuelAllowance({
    required this.id,
    required this.carId,
    required this.label,
    required this.amount,
    required this.firstPayment,
    this.lastPayment,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['car_id'] = Variable<int>(carId);
    map['label'] = Variable<String>(label);
    map['amount'] = Variable<double>(amount);
    map['first_payment'] = Variable<DateTime>(firstPayment);
    if (!nullToAbsent || lastPayment != null) {
      map['last_payment'] = Variable<DateTime>(lastPayment);
    }
    return map;
  }

  FuelAllowancesCompanion toCompanion(bool nullToAbsent) {
    return FuelAllowancesCompanion(
      id: Value(id),
      carId: Value(carId),
      label: Value(label),
      amount: Value(amount),
      firstPayment: Value(firstPayment),
      lastPayment: lastPayment == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPayment),
    );
  }

  factory FuelAllowance.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FuelAllowance(
      id: serializer.fromJson<int>(json['id']),
      carId: serializer.fromJson<int>(json['carId']),
      label: serializer.fromJson<String>(json['label']),
      amount: serializer.fromJson<double>(json['amount']),
      firstPayment: serializer.fromJson<DateTime>(json['firstPayment']),
      lastPayment: serializer.fromJson<DateTime?>(json['lastPayment']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'carId': serializer.toJson<int>(carId),
      'label': serializer.toJson<String>(label),
      'amount': serializer.toJson<double>(amount),
      'firstPayment': serializer.toJson<DateTime>(firstPayment),
      'lastPayment': serializer.toJson<DateTime?>(lastPayment),
    };
  }

  FuelAllowance copyWith({
    int? id,
    int? carId,
    String? label,
    double? amount,
    DateTime? firstPayment,
    Value<DateTime?> lastPayment = const Value.absent(),
  }) => FuelAllowance(
    id: id ?? this.id,
    carId: carId ?? this.carId,
    label: label ?? this.label,
    amount: amount ?? this.amount,
    firstPayment: firstPayment ?? this.firstPayment,
    lastPayment: lastPayment.present ? lastPayment.value : this.lastPayment,
  );
  FuelAllowance copyWithCompanion(FuelAllowancesCompanion data) {
    return FuelAllowance(
      id: data.id.present ? data.id.value : this.id,
      carId: data.carId.present ? data.carId.value : this.carId,
      label: data.label.present ? data.label.value : this.label,
      amount: data.amount.present ? data.amount.value : this.amount,
      firstPayment: data.firstPayment.present
          ? data.firstPayment.value
          : this.firstPayment,
      lastPayment: data.lastPayment.present
          ? data.lastPayment.value
          : this.lastPayment,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FuelAllowance(')
          ..write('id: $id, ')
          ..write('carId: $carId, ')
          ..write('label: $label, ')
          ..write('amount: $amount, ')
          ..write('firstPayment: $firstPayment, ')
          ..write('lastPayment: $lastPayment')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, carId, label, amount, firstPayment, lastPayment);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FuelAllowance &&
          other.id == this.id &&
          other.carId == this.carId &&
          other.label == this.label &&
          other.amount == this.amount &&
          other.firstPayment == this.firstPayment &&
          other.lastPayment == this.lastPayment);
}

class FuelAllowancesCompanion extends UpdateCompanion<FuelAllowance> {
  final Value<int> id;
  final Value<int> carId;
  final Value<String> label;
  final Value<double> amount;
  final Value<DateTime> firstPayment;
  final Value<DateTime?> lastPayment;
  const FuelAllowancesCompanion({
    this.id = const Value.absent(),
    this.carId = const Value.absent(),
    this.label = const Value.absent(),
    this.amount = const Value.absent(),
    this.firstPayment = const Value.absent(),
    this.lastPayment = const Value.absent(),
  });
  FuelAllowancesCompanion.insert({
    this.id = const Value.absent(),
    required int carId,
    this.label = const Value.absent(),
    required double amount,
    required DateTime firstPayment,
    this.lastPayment = const Value.absent(),
  }) : carId = Value(carId),
       amount = Value(amount),
       firstPayment = Value(firstPayment);
  static Insertable<FuelAllowance> custom({
    Expression<int>? id,
    Expression<int>? carId,
    Expression<String>? label,
    Expression<double>? amount,
    Expression<DateTime>? firstPayment,
    Expression<DateTime>? lastPayment,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (carId != null) 'car_id': carId,
      if (label != null) 'label': label,
      if (amount != null) 'amount': amount,
      if (firstPayment != null) 'first_payment': firstPayment,
      if (lastPayment != null) 'last_payment': lastPayment,
    });
  }

  FuelAllowancesCompanion copyWith({
    Value<int>? id,
    Value<int>? carId,
    Value<String>? label,
    Value<double>? amount,
    Value<DateTime>? firstPayment,
    Value<DateTime?>? lastPayment,
  }) {
    return FuelAllowancesCompanion(
      id: id ?? this.id,
      carId: carId ?? this.carId,
      label: label ?? this.label,
      amount: amount ?? this.amount,
      firstPayment: firstPayment ?? this.firstPayment,
      lastPayment: lastPayment ?? this.lastPayment,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (carId.present) {
      map['car_id'] = Variable<int>(carId.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (firstPayment.present) {
      map['first_payment'] = Variable<DateTime>(firstPayment.value);
    }
    if (lastPayment.present) {
      map['last_payment'] = Variable<DateTime>(lastPayment.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FuelAllowancesCompanion(')
          ..write('id: $id, ')
          ..write('carId: $carId, ')
          ..write('label: $label, ')
          ..write('amount: $amount, ')
          ..write('firstPayment: $firstPayment, ')
          ..write('lastPayment: $lastPayment')
          ..write(')'))
        .toString();
  }
}

class $FuelAllowanceHistoryTable extends FuelAllowanceHistory
    with TableInfo<$FuelAllowanceHistoryTable, FuelAllowanceHistoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FuelAllowanceHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _transactionIdMeta = const VerificationMeta(
    'transactionId',
  );
  @override
  late final GeneratedColumn<int> transactionId = GeneratedColumn<int>(
    'transaction_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES transactions (id) ON UPDATE CASCADE ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _allowanceIdMeta = const VerificationMeta(
    'allowanceId',
  );
  @override
  late final GeneratedColumn<int> allowanceId = GeneratedColumn<int>(
    'allowance_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES fuel_allowances (id) ON UPDATE CASCADE ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _expectedAmountMeta = const VerificationMeta(
    'expectedAmount',
  );
  @override
  late final GeneratedColumn<double> expectedAmount = GeneratedColumn<double>(
    'expected_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    transactionId,
    allowanceId,
    expectedAmount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fuel_allowance_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<FuelAllowanceHistoryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('transaction_id')) {
      context.handle(
        _transactionIdMeta,
        transactionId.isAcceptableOrUnknown(
          data['transaction_id']!,
          _transactionIdMeta,
        ),
      );
    }
    if (data.containsKey('allowance_id')) {
      context.handle(
        _allowanceIdMeta,
        allowanceId.isAcceptableOrUnknown(
          data['allowance_id']!,
          _allowanceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_allowanceIdMeta);
    }
    if (data.containsKey('expected_amount')) {
      context.handle(
        _expectedAmountMeta,
        expectedAmount.isAcceptableOrUnknown(
          data['expected_amount']!,
          _expectedAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_expectedAmountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {transactionId};
  @override
  FuelAllowanceHistoryData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FuelAllowanceHistoryData(
      transactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}transaction_id'],
      )!,
      allowanceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}allowance_id'],
      )!,
      expectedAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}expected_amount'],
      )!,
    );
  }

  @override
  $FuelAllowanceHistoryTable createAlias(String alias) {
    return $FuelAllowanceHistoryTable(attachedDatabase, alias);
  }
}

class FuelAllowanceHistoryData extends DataClass
    implements Insertable<FuelAllowanceHistoryData> {
  final int transactionId;
  final int allowanceId;
  final double expectedAmount;
  const FuelAllowanceHistoryData({
    required this.transactionId,
    required this.allowanceId,
    required this.expectedAmount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['transaction_id'] = Variable<int>(transactionId);
    map['allowance_id'] = Variable<int>(allowanceId);
    map['expected_amount'] = Variable<double>(expectedAmount);
    return map;
  }

  FuelAllowanceHistoryCompanion toCompanion(bool nullToAbsent) {
    return FuelAllowanceHistoryCompanion(
      transactionId: Value(transactionId),
      allowanceId: Value(allowanceId),
      expectedAmount: Value(expectedAmount),
    );
  }

  factory FuelAllowanceHistoryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FuelAllowanceHistoryData(
      transactionId: serializer.fromJson<int>(json['transactionId']),
      allowanceId: serializer.fromJson<int>(json['allowanceId']),
      expectedAmount: serializer.fromJson<double>(json['expectedAmount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'transactionId': serializer.toJson<int>(transactionId),
      'allowanceId': serializer.toJson<int>(allowanceId),
      'expectedAmount': serializer.toJson<double>(expectedAmount),
    };
  }

  FuelAllowanceHistoryData copyWith({
    int? transactionId,
    int? allowanceId,
    double? expectedAmount,
  }) => FuelAllowanceHistoryData(
    transactionId: transactionId ?? this.transactionId,
    allowanceId: allowanceId ?? this.allowanceId,
    expectedAmount: expectedAmount ?? this.expectedAmount,
  );
  FuelAllowanceHistoryData copyWithCompanion(
    FuelAllowanceHistoryCompanion data,
  ) {
    return FuelAllowanceHistoryData(
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      allowanceId: data.allowanceId.present
          ? data.allowanceId.value
          : this.allowanceId,
      expectedAmount: data.expectedAmount.present
          ? data.expectedAmount.value
          : this.expectedAmount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FuelAllowanceHistoryData(')
          ..write('transactionId: $transactionId, ')
          ..write('allowanceId: $allowanceId, ')
          ..write('expectedAmount: $expectedAmount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(transactionId, allowanceId, expectedAmount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FuelAllowanceHistoryData &&
          other.transactionId == this.transactionId &&
          other.allowanceId == this.allowanceId &&
          other.expectedAmount == this.expectedAmount);
}

class FuelAllowanceHistoryCompanion
    extends UpdateCompanion<FuelAllowanceHistoryData> {
  final Value<int> transactionId;
  final Value<int> allowanceId;
  final Value<double> expectedAmount;
  const FuelAllowanceHistoryCompanion({
    this.transactionId = const Value.absent(),
    this.allowanceId = const Value.absent(),
    this.expectedAmount = const Value.absent(),
  });
  FuelAllowanceHistoryCompanion.insert({
    this.transactionId = const Value.absent(),
    required int allowanceId,
    required double expectedAmount,
  }) : allowanceId = Value(allowanceId),
       expectedAmount = Value(expectedAmount);
  static Insertable<FuelAllowanceHistoryData> custom({
    Expression<int>? transactionId,
    Expression<int>? allowanceId,
    Expression<double>? expectedAmount,
  }) {
    return RawValuesInsertable({
      if (transactionId != null) 'transaction_id': transactionId,
      if (allowanceId != null) 'allowance_id': allowanceId,
      if (expectedAmount != null) 'expected_amount': expectedAmount,
    });
  }

  FuelAllowanceHistoryCompanion copyWith({
    Value<int>? transactionId,
    Value<int>? allowanceId,
    Value<double>? expectedAmount,
  }) {
    return FuelAllowanceHistoryCompanion(
      transactionId: transactionId ?? this.transactionId,
      allowanceId: allowanceId ?? this.allowanceId,
      expectedAmount: expectedAmount ?? this.expectedAmount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (transactionId.present) {
      map['transaction_id'] = Variable<int>(transactionId.value);
    }
    if (allowanceId.present) {
      map['allowance_id'] = Variable<int>(allowanceId.value);
    }
    if (expectedAmount.present) {
      map['expected_amount'] = Variable<double>(expectedAmount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FuelAllowanceHistoryCompanion(')
          ..write('transactionId: $transactionId, ')
          ..write('allowanceId: $allowanceId, ')
          ..write('expectedAmount: $expectedAmount')
          ..write(')'))
        .toString();
  }
}

class $BonusesTable extends Bonuses with TableInfo<$BonusesTable, BonusData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BonusesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _transactionIdMeta = const VerificationMeta(
    'transactionId',
  );
  @override
  late final GeneratedColumn<int> transactionId = GeneratedColumn<int>(
    'transaction_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES transactions (id) ON UPDATE CASCADE ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 64),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [transactionId, title, description];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bonuses';
  @override
  VerificationContext validateIntegrity(
    Insertable<BonusData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('transaction_id')) {
      context.handle(
        _transactionIdMeta,
        transactionId.isAcceptableOrUnknown(
          data['transaction_id']!,
          _transactionIdMeta,
        ),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {transactionId};
  @override
  BonusData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BonusData(
      transactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}transaction_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
    );
  }

  @override
  $BonusesTable createAlias(String alias) {
    return $BonusesTable(attachedDatabase, alias);
  }
}

class BonusData extends DataClass implements Insertable<BonusData> {
  final int transactionId;
  final String title;
  final String description;
  const BonusData({
    required this.transactionId,
    required this.title,
    required this.description,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['transaction_id'] = Variable<int>(transactionId);
    map['title'] = Variable<String>(title);
    map['description'] = Variable<String>(description);
    return map;
  }

  BonusesCompanion toCompanion(bool nullToAbsent) {
    return BonusesCompanion(
      transactionId: Value(transactionId),
      title: Value(title),
      description: Value(description),
    );
  }

  factory BonusData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BonusData(
      transactionId: serializer.fromJson<int>(json['transactionId']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String>(json['description']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'transactionId': serializer.toJson<int>(transactionId),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String>(description),
    };
  }

  BonusData copyWith({
    int? transactionId,
    String? title,
    String? description,
  }) => BonusData(
    transactionId: transactionId ?? this.transactionId,
    title: title ?? this.title,
    description: description ?? this.description,
  );
  BonusData copyWithCompanion(BonusesCompanion data) {
    return BonusData(
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BonusData(')
          ..write('transactionId: $transactionId, ')
          ..write('title: $title, ')
          ..write('description: $description')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(transactionId, title, description);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BonusData &&
          other.transactionId == this.transactionId &&
          other.title == this.title &&
          other.description == this.description);
}

class BonusesCompanion extends UpdateCompanion<BonusData> {
  final Value<int> transactionId;
  final Value<String> title;
  final Value<String> description;
  const BonusesCompanion({
    this.transactionId = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
  });
  BonusesCompanion.insert({
    this.transactionId = const Value.absent(),
    required String title,
    this.description = const Value.absent(),
  }) : title = Value(title);
  static Insertable<BonusData> custom({
    Expression<int>? transactionId,
    Expression<String>? title,
    Expression<String>? description,
  }) {
    return RawValuesInsertable({
      if (transactionId != null) 'transaction_id': transactionId,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
    });
  }

  BonusesCompanion copyWith({
    Value<int>? transactionId,
    Value<String>? title,
    Value<String>? description,
  }) {
    return BonusesCompanion(
      transactionId: transactionId ?? this.transactionId,
      title: title ?? this.title,
      description: description ?? this.description,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (transactionId.present) {
      map['transaction_id'] = Variable<int>(transactionId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BonusesCompanion(')
          ..write('transactionId: $transactionId, ')
          ..write('title: $title, ')
          ..write('description: $description')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CarsTable cars = $CarsTable(this);
  late final $TransactionsTable transactions = $TransactionsTable(this);
  late final $FuelHistoryTable fuelHistory = $FuelHistoryTable(this);
  late final $MaintenancesTable maintenances = $MaintenancesTable(this);
  late final $MetadatasTable metadatas = $MetadatasTable(this);
  late final $InsuranceTable insurance = $InsuranceTable(this);
  late final $InsuranceHistoryTable insuranceHistory = $InsuranceHistoryTable(
    this,
  );
  late final $AttachmentsTable attachments = $AttachmentsTable(this);
  late final $RepairsTable repairs = $RepairsTable(this);
  late final $RepairItemsTable repairItems = $RepairItemsTable(this);
  late final $CarpoolingsTable carpoolings = $CarpoolingsTable(this);
  late final $FuelAllowancesTable fuelAllowances = $FuelAllowancesTable(this);
  late final $FuelAllowanceHistoryTable fuelAllowanceHistory =
      $FuelAllowanceHistoryTable(this);
  late final $BonusesTable bonuses = $BonusesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    cars,
    transactions,
    fuelHistory,
    maintenances,
    metadatas,
    insurance,
    insuranceHistory,
    attachments,
    repairs,
    repairItems,
    carpoolings,
    fuelAllowances,
    fuelAllowanceHistory,
    bonuses,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cars',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('transactions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cars',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('transactions', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('fuel_history', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('fuel_history', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('maintenances', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('maintenances', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cars',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('insurance', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cars',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('insurance', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('insurance_history', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('insurance_history', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'insurance',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('insurance_history', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'insurance',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('insurance_history', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('attachments', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('attachments', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'insurance',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('attachments', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'insurance',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('attachments', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('repairs', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('repairs', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('repair_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('repair_items', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('carpoolings', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('carpoolings', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cars',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('fuel_allowances', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cars',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('fuel_allowances', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('fuel_allowance_history', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('fuel_allowance_history', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'fuel_allowances',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('fuel_allowance_history', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'fuel_allowances',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('fuel_allowance_history', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('bonuses', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('bonuses', kind: UpdateKind.update)],
    ),
  ]);
}

typedef $$CarsTableCreateCompanionBuilder =
    CarsCompanion Function({
      Value<int> id,
      required String licensePlate,
      required String brand,
      Value<String?> model,
      Value<int?> year,
      required double fuelCapacity,
      required String fuelType,
    });
typedef $$CarsTableUpdateCompanionBuilder =
    CarsCompanion Function({
      Value<int> id,
      Value<String> licensePlate,
      Value<String> brand,
      Value<String?> model,
      Value<int?> year,
      Value<double> fuelCapacity,
      Value<String> fuelType,
    });

final class $$CarsTableReferences
    extends BaseReferences<_$AppDatabase, $CarsTable, Car> {
  $$CarsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TransactionsTable, List<Transaction>>
  _transactionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.transactions,
    aliasName: $_aliasNameGenerator(db.cars.id, db.transactions.carId),
  );

  $$TransactionsTableProcessedTableManager get transactionsRefs {
    final manager = $$TransactionsTableTableManager(
      $_db,
      $_db.transactions,
    ).filter((f) => f.carId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_transactionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$InsuranceTable, List<InsuranceData>>
  _insuranceRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.insurance,
    aliasName: $_aliasNameGenerator(db.cars.id, db.insurance.carId),
  );

  $$InsuranceTableProcessedTableManager get insuranceRefs {
    final manager = $$InsuranceTableTableManager(
      $_db,
      $_db.insurance,
    ).filter((f) => f.carId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_insuranceRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FuelAllowancesTable, List<FuelAllowance>>
  _fuelAllowancesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.fuelAllowances,
    aliasName: $_aliasNameGenerator(db.cars.id, db.fuelAllowances.carId),
  );

  $$FuelAllowancesTableProcessedTableManager get fuelAllowancesRefs {
    final manager = $$FuelAllowancesTableTableManager(
      $_db,
      $_db.fuelAllowances,
    ).filter((f) => f.carId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_fuelAllowancesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CarsTableFilterComposer extends Composer<_$AppDatabase, $CarsTable> {
  $$CarsTableFilterComposer({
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

  ColumnFilters<String> get licensePlate => $composableBuilder(
    column: $table.licensePlate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fuelCapacity => $composableBuilder(
    column: $table.fuelCapacity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fuelType => $composableBuilder(
    column: $table.fuelType,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> transactionsRefs(
    Expression<bool> Function($$TransactionsTableFilterComposer f) f,
  ) {
    final $$TransactionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.carId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableFilterComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> insuranceRefs(
    Expression<bool> Function($$InsuranceTableFilterComposer f) f,
  ) {
    final $$InsuranceTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.insurance,
      getReferencedColumn: (t) => t.carId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InsuranceTableFilterComposer(
            $db: $db,
            $table: $db.insurance,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> fuelAllowancesRefs(
    Expression<bool> Function($$FuelAllowancesTableFilterComposer f) f,
  ) {
    final $$FuelAllowancesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fuelAllowances,
      getReferencedColumn: (t) => t.carId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FuelAllowancesTableFilterComposer(
            $db: $db,
            $table: $db.fuelAllowances,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CarsTableOrderingComposer extends Composer<_$AppDatabase, $CarsTable> {
  $$CarsTableOrderingComposer({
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

  ColumnOrderings<String> get licensePlate => $composableBuilder(
    column: $table.licensePlate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fuelCapacity => $composableBuilder(
    column: $table.fuelCapacity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fuelType => $composableBuilder(
    column: $table.fuelType,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CarsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CarsTable> {
  $$CarsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get licensePlate => $composableBuilder(
    column: $table.licensePlate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get brand =>
      $composableBuilder(column: $table.brand, builder: (column) => column);

  GeneratedColumn<String> get model =>
      $composableBuilder(column: $table.model, builder: (column) => column);

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<double> get fuelCapacity => $composableBuilder(
    column: $table.fuelCapacity,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fuelType =>
      $composableBuilder(column: $table.fuelType, builder: (column) => column);

  Expression<T> transactionsRefs<T extends Object>(
    Expression<T> Function($$TransactionsTableAnnotationComposer a) f,
  ) {
    final $$TransactionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.carId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableAnnotationComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> insuranceRefs<T extends Object>(
    Expression<T> Function($$InsuranceTableAnnotationComposer a) f,
  ) {
    final $$InsuranceTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.insurance,
      getReferencedColumn: (t) => t.carId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InsuranceTableAnnotationComposer(
            $db: $db,
            $table: $db.insurance,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> fuelAllowancesRefs<T extends Object>(
    Expression<T> Function($$FuelAllowancesTableAnnotationComposer a) f,
  ) {
    final $$FuelAllowancesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fuelAllowances,
      getReferencedColumn: (t) => t.carId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FuelAllowancesTableAnnotationComposer(
            $db: $db,
            $table: $db.fuelAllowances,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CarsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CarsTable,
          Car,
          $$CarsTableFilterComposer,
          $$CarsTableOrderingComposer,
          $$CarsTableAnnotationComposer,
          $$CarsTableCreateCompanionBuilder,
          $$CarsTableUpdateCompanionBuilder,
          (Car, $$CarsTableReferences),
          Car,
          PrefetchHooks Function({
            bool transactionsRefs,
            bool insuranceRefs,
            bool fuelAllowancesRefs,
          })
        > {
  $$CarsTableTableManager(_$AppDatabase db, $CarsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CarsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CarsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CarsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> licensePlate = const Value.absent(),
                Value<String> brand = const Value.absent(),
                Value<String?> model = const Value.absent(),
                Value<int?> year = const Value.absent(),
                Value<double> fuelCapacity = const Value.absent(),
                Value<String> fuelType = const Value.absent(),
              }) => CarsCompanion(
                id: id,
                licensePlate: licensePlate,
                brand: brand,
                model: model,
                year: year,
                fuelCapacity: fuelCapacity,
                fuelType: fuelType,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String licensePlate,
                required String brand,
                Value<String?> model = const Value.absent(),
                Value<int?> year = const Value.absent(),
                required double fuelCapacity,
                required String fuelType,
              }) => CarsCompanion.insert(
                id: id,
                licensePlate: licensePlate,
                brand: brand,
                model: model,
                year: year,
                fuelCapacity: fuelCapacity,
                fuelType: fuelType,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$CarsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                transactionsRefs = false,
                insuranceRefs = false,
                fuelAllowancesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (transactionsRefs) db.transactions,
                    if (insuranceRefs) db.insurance,
                    if (fuelAllowancesRefs) db.fuelAllowances,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (transactionsRefs)
                        await $_getPrefetchedData<Car, $CarsTable, Transaction>(
                          currentTable: table,
                          referencedTable: $$CarsTableReferences
                              ._transactionsRefsTable(db),
                          managerFromTypedResult: (p0) => $$CarsTableReferences(
                            db,
                            table,
                            p0,
                          ).transactionsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.carId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (insuranceRefs)
                        await $_getPrefetchedData<
                          Car,
                          $CarsTable,
                          InsuranceData
                        >(
                          currentTable: table,
                          referencedTable: $$CarsTableReferences
                              ._insuranceRefsTable(db),
                          managerFromTypedResult: (p0) => $$CarsTableReferences(
                            db,
                            table,
                            p0,
                          ).insuranceRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.carId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (fuelAllowancesRefs)
                        await $_getPrefetchedData<
                          Car,
                          $CarsTable,
                          FuelAllowance
                        >(
                          currentTable: table,
                          referencedTable: $$CarsTableReferences
                              ._fuelAllowancesRefsTable(db),
                          managerFromTypedResult: (p0) => $$CarsTableReferences(
                            db,
                            table,
                            p0,
                          ).fuelAllowancesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.carId == item.id,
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

typedef $$CarsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CarsTable,
      Car,
      $$CarsTableFilterComposer,
      $$CarsTableOrderingComposer,
      $$CarsTableAnnotationComposer,
      $$CarsTableCreateCompanionBuilder,
      $$CarsTableUpdateCompanionBuilder,
      (Car, $$CarsTableReferences),
      Car,
      PrefetchHooks Function({
        bool transactionsRefs,
        bool insuranceRefs,
        bool fuelAllowancesRefs,
      })
    >;
typedef $$TransactionsTableCreateCompanionBuilder =
    TransactionsCompanion Function({
      Value<int> id,
      required int carId,
      required DateTime date,
      required double price,
      required String category,
      Value<int?> kilometers,
    });
typedef $$TransactionsTableUpdateCompanionBuilder =
    TransactionsCompanion Function({
      Value<int> id,
      Value<int> carId,
      Value<DateTime> date,
      Value<double> price,
      Value<String> category,
      Value<int?> kilometers,
    });

final class $$TransactionsTableReferences
    extends BaseReferences<_$AppDatabase, $TransactionsTable, Transaction> {
  $$TransactionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CarsTable _carIdTable(_$AppDatabase db) => db.cars.createAlias(
    $_aliasNameGenerator(db.transactions.carId, db.cars.id),
  );

  $$CarsTableProcessedTableManager get carId {
    final $_column = $_itemColumn<int>('car_id')!;

    final manager = $$CarsTableTableManager(
      $_db,
      $_db.cars,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_carIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$FuelHistoryTable, List<FuelHistoryData>>
  _fuelHistoryRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.fuelHistory,
    aliasName: $_aliasNameGenerator(
      db.transactions.id,
      db.fuelHistory.transactionId,
    ),
  );

  $$FuelHistoryTableProcessedTableManager get fuelHistoryRefs {
    final manager = $$FuelHistoryTableTableManager(
      $_db,
      $_db.fuelHistory,
    ).filter((f) => f.transactionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_fuelHistoryRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MaintenancesTable, List<Maintenance>>
  _maintenancesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.maintenances,
    aliasName: $_aliasNameGenerator(
      db.transactions.id,
      db.maintenances.transactionId,
    ),
  );

  $$MaintenancesTableProcessedTableManager get maintenancesRefs {
    final manager = $$MaintenancesTableTableManager(
      $_db,
      $_db.maintenances,
    ).filter((f) => f.transactionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_maintenancesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$InsuranceHistoryTable, List<InsuranceHistoryData>>
  _insuranceHistoryRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.insuranceHistory,
    aliasName: $_aliasNameGenerator(
      db.transactions.id,
      db.insuranceHistory.transactionId,
    ),
  );

  $$InsuranceHistoryTableProcessedTableManager get insuranceHistoryRefs {
    final manager = $$InsuranceHistoryTableTableManager(
      $_db,
      $_db.insuranceHistory,
    ).filter((f) => f.transactionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _insuranceHistoryRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AttachmentsTable, List<Attachment>>
  _attachmentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.attachments,
    aliasName: $_aliasNameGenerator(
      db.transactions.id,
      db.attachments.transactionId,
    ),
  );

  $$AttachmentsTableProcessedTableManager get attachmentsRefs {
    final manager = $$AttachmentsTableTableManager(
      $_db,
      $_db.attachments,
    ).filter((f) => f.transactionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_attachmentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RepairsTable, List<Repair>> _repairsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.repairs,
    aliasName: $_aliasNameGenerator(
      db.transactions.id,
      db.repairs.transactionId,
    ),
  );

  $$RepairsTableProcessedTableManager get repairsRefs {
    final manager = $$RepairsTableTableManager(
      $_db,
      $_db.repairs,
    ).filter((f) => f.transactionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_repairsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RepairItemsTable, List<RepairItem>>
  _repairItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.repairItems,
    aliasName: $_aliasNameGenerator(
      db.transactions.id,
      db.repairItems.transactionId,
    ),
  );

  $$RepairItemsTableProcessedTableManager get repairItemsRefs {
    final manager = $$RepairItemsTableTableManager(
      $_db,
      $_db.repairItems,
    ).filter((f) => f.transactionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_repairItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CarpoolingsTable, List<Carpooling>>
  _carpoolingsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.carpoolings,
    aliasName: $_aliasNameGenerator(
      db.transactions.id,
      db.carpoolings.transactionId,
    ),
  );

  $$CarpoolingsTableProcessedTableManager get carpoolingsRefs {
    final manager = $$CarpoolingsTableTableManager(
      $_db,
      $_db.carpoolings,
    ).filter((f) => f.transactionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_carpoolingsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $FuelAllowanceHistoryTable,
    List<FuelAllowanceHistoryData>
  >
  _fuelAllowanceHistoryRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.fuelAllowanceHistory,
        aliasName: $_aliasNameGenerator(
          db.transactions.id,
          db.fuelAllowanceHistory.transactionId,
        ),
      );

  $$FuelAllowanceHistoryTableProcessedTableManager
  get fuelAllowanceHistoryRefs {
    final manager = $$FuelAllowanceHistoryTableTableManager(
      $_db,
      $_db.fuelAllowanceHistory,
    ).filter((f) => f.transactionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _fuelAllowanceHistoryRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BonusesTable, List<BonusData>> _bonusesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.bonuses,
    aliasName: $_aliasNameGenerator(
      db.transactions.id,
      db.bonuses.transactionId,
    ),
  );

  $$BonusesTableProcessedTableManager get bonusesRefs {
    final manager = $$BonusesTableTableManager(
      $_db,
      $_db.bonuses,
    ).filter((f) => f.transactionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_bonusesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TransactionsTableFilterComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableFilterComposer({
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

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get kilometers => $composableBuilder(
    column: $table.kilometers,
    builder: (column) => ColumnFilters(column),
  );

  $$CarsTableFilterComposer get carId {
    final $$CarsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.carId,
      referencedTable: $db.cars,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CarsTableFilterComposer(
            $db: $db,
            $table: $db.cars,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> fuelHistoryRefs(
    Expression<bool> Function($$FuelHistoryTableFilterComposer f) f,
  ) {
    final $$FuelHistoryTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fuelHistory,
      getReferencedColumn: (t) => t.transactionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FuelHistoryTableFilterComposer(
            $db: $db,
            $table: $db.fuelHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> maintenancesRefs(
    Expression<bool> Function($$MaintenancesTableFilterComposer f) f,
  ) {
    final $$MaintenancesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.maintenances,
      getReferencedColumn: (t) => t.transactionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MaintenancesTableFilterComposer(
            $db: $db,
            $table: $db.maintenances,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> insuranceHistoryRefs(
    Expression<bool> Function($$InsuranceHistoryTableFilterComposer f) f,
  ) {
    final $$InsuranceHistoryTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.insuranceHistory,
      getReferencedColumn: (t) => t.transactionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InsuranceHistoryTableFilterComposer(
            $db: $db,
            $table: $db.insuranceHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> attachmentsRefs(
    Expression<bool> Function($$AttachmentsTableFilterComposer f) f,
  ) {
    final $$AttachmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.transactionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentsTableFilterComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> repairsRefs(
    Expression<bool> Function($$RepairsTableFilterComposer f) f,
  ) {
    final $$RepairsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.repairs,
      getReferencedColumn: (t) => t.transactionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RepairsTableFilterComposer(
            $db: $db,
            $table: $db.repairs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> repairItemsRefs(
    Expression<bool> Function($$RepairItemsTableFilterComposer f) f,
  ) {
    final $$RepairItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.repairItems,
      getReferencedColumn: (t) => t.transactionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RepairItemsTableFilterComposer(
            $db: $db,
            $table: $db.repairItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> carpoolingsRefs(
    Expression<bool> Function($$CarpoolingsTableFilterComposer f) f,
  ) {
    final $$CarpoolingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.carpoolings,
      getReferencedColumn: (t) => t.transactionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CarpoolingsTableFilterComposer(
            $db: $db,
            $table: $db.carpoolings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> fuelAllowanceHistoryRefs(
    Expression<bool> Function($$FuelAllowanceHistoryTableFilterComposer f) f,
  ) {
    final $$FuelAllowanceHistoryTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fuelAllowanceHistory,
      getReferencedColumn: (t) => t.transactionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FuelAllowanceHistoryTableFilterComposer(
            $db: $db,
            $table: $db.fuelAllowanceHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> bonusesRefs(
    Expression<bool> Function($$BonusesTableFilterComposer f) f,
  ) {
    final $$BonusesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bonuses,
      getReferencedColumn: (t) => t.transactionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BonusesTableFilterComposer(
            $db: $db,
            $table: $db.bonuses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TransactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kilometers => $composableBuilder(
    column: $table.kilometers,
    builder: (column) => ColumnOrderings(column),
  );

  $$CarsTableOrderingComposer get carId {
    final $$CarsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.carId,
      referencedTable: $db.cars,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CarsTableOrderingComposer(
            $db: $db,
            $table: $db.cars,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TransactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<int> get kilometers => $composableBuilder(
    column: $table.kilometers,
    builder: (column) => column,
  );

  $$CarsTableAnnotationComposer get carId {
    final $$CarsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.carId,
      referencedTable: $db.cars,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CarsTableAnnotationComposer(
            $db: $db,
            $table: $db.cars,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> fuelHistoryRefs<T extends Object>(
    Expression<T> Function($$FuelHistoryTableAnnotationComposer a) f,
  ) {
    final $$FuelHistoryTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fuelHistory,
      getReferencedColumn: (t) => t.transactionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FuelHistoryTableAnnotationComposer(
            $db: $db,
            $table: $db.fuelHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> maintenancesRefs<T extends Object>(
    Expression<T> Function($$MaintenancesTableAnnotationComposer a) f,
  ) {
    final $$MaintenancesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.maintenances,
      getReferencedColumn: (t) => t.transactionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MaintenancesTableAnnotationComposer(
            $db: $db,
            $table: $db.maintenances,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> insuranceHistoryRefs<T extends Object>(
    Expression<T> Function($$InsuranceHistoryTableAnnotationComposer a) f,
  ) {
    final $$InsuranceHistoryTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.insuranceHistory,
      getReferencedColumn: (t) => t.transactionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InsuranceHistoryTableAnnotationComposer(
            $db: $db,
            $table: $db.insuranceHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> attachmentsRefs<T extends Object>(
    Expression<T> Function($$AttachmentsTableAnnotationComposer a) f,
  ) {
    final $$AttachmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.transactionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> repairsRefs<T extends Object>(
    Expression<T> Function($$RepairsTableAnnotationComposer a) f,
  ) {
    final $$RepairsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.repairs,
      getReferencedColumn: (t) => t.transactionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RepairsTableAnnotationComposer(
            $db: $db,
            $table: $db.repairs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> repairItemsRefs<T extends Object>(
    Expression<T> Function($$RepairItemsTableAnnotationComposer a) f,
  ) {
    final $$RepairItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.repairItems,
      getReferencedColumn: (t) => t.transactionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RepairItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.repairItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> carpoolingsRefs<T extends Object>(
    Expression<T> Function($$CarpoolingsTableAnnotationComposer a) f,
  ) {
    final $$CarpoolingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.carpoolings,
      getReferencedColumn: (t) => t.transactionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CarpoolingsTableAnnotationComposer(
            $db: $db,
            $table: $db.carpoolings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> fuelAllowanceHistoryRefs<T extends Object>(
    Expression<T> Function($$FuelAllowanceHistoryTableAnnotationComposer a) f,
  ) {
    final $$FuelAllowanceHistoryTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.fuelAllowanceHistory,
          getReferencedColumn: (t) => t.transactionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$FuelAllowanceHistoryTableAnnotationComposer(
                $db: $db,
                $table: $db.fuelAllowanceHistory,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> bonusesRefs<T extends Object>(
    Expression<T> Function($$BonusesTableAnnotationComposer a) f,
  ) {
    final $$BonusesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bonuses,
      getReferencedColumn: (t) => t.transactionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BonusesTableAnnotationComposer(
            $db: $db,
            $table: $db.bonuses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TransactionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TransactionsTable,
          Transaction,
          $$TransactionsTableFilterComposer,
          $$TransactionsTableOrderingComposer,
          $$TransactionsTableAnnotationComposer,
          $$TransactionsTableCreateCompanionBuilder,
          $$TransactionsTableUpdateCompanionBuilder,
          (Transaction, $$TransactionsTableReferences),
          Transaction,
          PrefetchHooks Function({
            bool carId,
            bool fuelHistoryRefs,
            bool maintenancesRefs,
            bool insuranceHistoryRefs,
            bool attachmentsRefs,
            bool repairsRefs,
            bool repairItemsRefs,
            bool carpoolingsRefs,
            bool fuelAllowanceHistoryRefs,
            bool bonusesRefs,
          })
        > {
  $$TransactionsTableTableManager(_$AppDatabase db, $TransactionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> carId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<double> price = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<int?> kilometers = const Value.absent(),
              }) => TransactionsCompanion(
                id: id,
                carId: carId,
                date: date,
                price: price,
                category: category,
                kilometers: kilometers,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int carId,
                required DateTime date,
                required double price,
                required String category,
                Value<int?> kilometers = const Value.absent(),
              }) => TransactionsCompanion.insert(
                id: id,
                carId: carId,
                date: date,
                price: price,
                category: category,
                kilometers: kilometers,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$TransactionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                carId = false,
                fuelHistoryRefs = false,
                maintenancesRefs = false,
                insuranceHistoryRefs = false,
                attachmentsRefs = false,
                repairsRefs = false,
                repairItemsRefs = false,
                carpoolingsRefs = false,
                fuelAllowanceHistoryRefs = false,
                bonusesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (fuelHistoryRefs) db.fuelHistory,
                    if (maintenancesRefs) db.maintenances,
                    if (insuranceHistoryRefs) db.insuranceHistory,
                    if (attachmentsRefs) db.attachments,
                    if (repairsRefs) db.repairs,
                    if (repairItemsRefs) db.repairItems,
                    if (carpoolingsRefs) db.carpoolings,
                    if (fuelAllowanceHistoryRefs) db.fuelAllowanceHistory,
                    if (bonusesRefs) db.bonuses,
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
                        if (carId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.carId,
                                    referencedTable:
                                        $$TransactionsTableReferences
                                            ._carIdTable(db),
                                    referencedColumn:
                                        $$TransactionsTableReferences
                                            ._carIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (fuelHistoryRefs)
                        await $_getPrefetchedData<
                          Transaction,
                          $TransactionsTable,
                          FuelHistoryData
                        >(
                          currentTable: table,
                          referencedTable: $$TransactionsTableReferences
                              ._fuelHistoryRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TransactionsTableReferences(
                                db,
                                table,
                                p0,
                              ).fuelHistoryRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.transactionId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (maintenancesRefs)
                        await $_getPrefetchedData<
                          Transaction,
                          $TransactionsTable,
                          Maintenance
                        >(
                          currentTable: table,
                          referencedTable: $$TransactionsTableReferences
                              ._maintenancesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TransactionsTableReferences(
                                db,
                                table,
                                p0,
                              ).maintenancesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.transactionId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (insuranceHistoryRefs)
                        await $_getPrefetchedData<
                          Transaction,
                          $TransactionsTable,
                          InsuranceHistoryData
                        >(
                          currentTable: table,
                          referencedTable: $$TransactionsTableReferences
                              ._insuranceHistoryRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TransactionsTableReferences(
                                db,
                                table,
                                p0,
                              ).insuranceHistoryRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.transactionId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (attachmentsRefs)
                        await $_getPrefetchedData<
                          Transaction,
                          $TransactionsTable,
                          Attachment
                        >(
                          currentTable: table,
                          referencedTable: $$TransactionsTableReferences
                              ._attachmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TransactionsTableReferences(
                                db,
                                table,
                                p0,
                              ).attachmentsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.transactionId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (repairsRefs)
                        await $_getPrefetchedData<
                          Transaction,
                          $TransactionsTable,
                          Repair
                        >(
                          currentTable: table,
                          referencedTable: $$TransactionsTableReferences
                              ._repairsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TransactionsTableReferences(
                                db,
                                table,
                                p0,
                              ).repairsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.transactionId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (repairItemsRefs)
                        await $_getPrefetchedData<
                          Transaction,
                          $TransactionsTable,
                          RepairItem
                        >(
                          currentTable: table,
                          referencedTable: $$TransactionsTableReferences
                              ._repairItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TransactionsTableReferences(
                                db,
                                table,
                                p0,
                              ).repairItemsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.transactionId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (carpoolingsRefs)
                        await $_getPrefetchedData<
                          Transaction,
                          $TransactionsTable,
                          Carpooling
                        >(
                          currentTable: table,
                          referencedTable: $$TransactionsTableReferences
                              ._carpoolingsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TransactionsTableReferences(
                                db,
                                table,
                                p0,
                              ).carpoolingsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.transactionId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (fuelAllowanceHistoryRefs)
                        await $_getPrefetchedData<
                          Transaction,
                          $TransactionsTable,
                          FuelAllowanceHistoryData
                        >(
                          currentTable: table,
                          referencedTable: $$TransactionsTableReferences
                              ._fuelAllowanceHistoryRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TransactionsTableReferences(
                                db,
                                table,
                                p0,
                              ).fuelAllowanceHistoryRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.transactionId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (bonusesRefs)
                        await $_getPrefetchedData<
                          Transaction,
                          $TransactionsTable,
                          BonusData
                        >(
                          currentTable: table,
                          referencedTable: $$TransactionsTableReferences
                              ._bonusesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TransactionsTableReferences(
                                db,
                                table,
                                p0,
                              ).bonusesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.transactionId == item.id,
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

typedef $$TransactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TransactionsTable,
      Transaction,
      $$TransactionsTableFilterComposer,
      $$TransactionsTableOrderingComposer,
      $$TransactionsTableAnnotationComposer,
      $$TransactionsTableCreateCompanionBuilder,
      $$TransactionsTableUpdateCompanionBuilder,
      (Transaction, $$TransactionsTableReferences),
      Transaction,
      PrefetchHooks Function({
        bool carId,
        bool fuelHistoryRefs,
        bool maintenancesRefs,
        bool insuranceHistoryRefs,
        bool attachmentsRefs,
        bool repairsRefs,
        bool repairItemsRefs,
        bool carpoolingsRefs,
        bool fuelAllowanceHistoryRefs,
        bool bonusesRefs,
      })
    >;
typedef $$FuelHistoryTableCreateCompanionBuilder =
    FuelHistoryCompanion Function({
      Value<int> transactionId,
      required double fuelAmount,
      required bool tankFull,
      Value<bool> generated,
    });
typedef $$FuelHistoryTableUpdateCompanionBuilder =
    FuelHistoryCompanion Function({
      Value<int> transactionId,
      Value<double> fuelAmount,
      Value<bool> tankFull,
      Value<bool> generated,
    });

final class $$FuelHistoryTableReferences
    extends BaseReferences<_$AppDatabase, $FuelHistoryTable, FuelHistoryData> {
  $$FuelHistoryTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TransactionsTable _transactionIdTable(_$AppDatabase db) =>
      db.transactions.createAlias(
        $_aliasNameGenerator(db.fuelHistory.transactionId, db.transactions.id),
      );

  $$TransactionsTableProcessedTableManager get transactionId {
    final $_column = $_itemColumn<int>('transaction_id')!;

    final manager = $$TransactionsTableTableManager(
      $_db,
      $_db.transactions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_transactionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FuelHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $FuelHistoryTable> {
  $$FuelHistoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<double> get fuelAmount => $composableBuilder(
    column: $table.fuelAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get tankFull => $composableBuilder(
    column: $table.tankFull,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get generated => $composableBuilder(
    column: $table.generated,
    builder: (column) => ColumnFilters(column),
  );

  $$TransactionsTableFilterComposer get transactionId {
    final $$TransactionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableFilterComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FuelHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $FuelHistoryTable> {
  $$FuelHistoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<double> get fuelAmount => $composableBuilder(
    column: $table.fuelAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get tankFull => $composableBuilder(
    column: $table.tankFull,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get generated => $composableBuilder(
    column: $table.generated,
    builder: (column) => ColumnOrderings(column),
  );

  $$TransactionsTableOrderingComposer get transactionId {
    final $$TransactionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableOrderingComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FuelHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $FuelHistoryTable> {
  $$FuelHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<double> get fuelAmount => $composableBuilder(
    column: $table.fuelAmount,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get tankFull =>
      $composableBuilder(column: $table.tankFull, builder: (column) => column);

  GeneratedColumn<bool> get generated =>
      $composableBuilder(column: $table.generated, builder: (column) => column);

  $$TransactionsTableAnnotationComposer get transactionId {
    final $$TransactionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableAnnotationComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FuelHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FuelHistoryTable,
          FuelHistoryData,
          $$FuelHistoryTableFilterComposer,
          $$FuelHistoryTableOrderingComposer,
          $$FuelHistoryTableAnnotationComposer,
          $$FuelHistoryTableCreateCompanionBuilder,
          $$FuelHistoryTableUpdateCompanionBuilder,
          (FuelHistoryData, $$FuelHistoryTableReferences),
          FuelHistoryData,
          PrefetchHooks Function({bool transactionId})
        > {
  $$FuelHistoryTableTableManager(_$AppDatabase db, $FuelHistoryTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FuelHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FuelHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FuelHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> transactionId = const Value.absent(),
                Value<double> fuelAmount = const Value.absent(),
                Value<bool> tankFull = const Value.absent(),
                Value<bool> generated = const Value.absent(),
              }) => FuelHistoryCompanion(
                transactionId: transactionId,
                fuelAmount: fuelAmount,
                tankFull: tankFull,
                generated: generated,
              ),
          createCompanionCallback:
              ({
                Value<int> transactionId = const Value.absent(),
                required double fuelAmount,
                required bool tankFull,
                Value<bool> generated = const Value.absent(),
              }) => FuelHistoryCompanion.insert(
                transactionId: transactionId,
                fuelAmount: fuelAmount,
                tankFull: tankFull,
                generated: generated,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$FuelHistoryTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({transactionId = false}) {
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
                    if (transactionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.transactionId,
                                referencedTable: $$FuelHistoryTableReferences
                                    ._transactionIdTable(db),
                                referencedColumn: $$FuelHistoryTableReferences
                                    ._transactionIdTable(db)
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

typedef $$FuelHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FuelHistoryTable,
      FuelHistoryData,
      $$FuelHistoryTableFilterComposer,
      $$FuelHistoryTableOrderingComposer,
      $$FuelHistoryTableAnnotationComposer,
      $$FuelHistoryTableCreateCompanionBuilder,
      $$FuelHistoryTableUpdateCompanionBuilder,
      (FuelHistoryData, $$FuelHistoryTableReferences),
      FuelHistoryData,
      PrefetchHooks Function({bool transactionId})
    >;
typedef $$MaintenancesTableCreateCompanionBuilder =
    MaintenancesCompanion Function({
      Value<int> transactionId,
      required String type,
      Value<DateTime?> nextReminderDate,
      Value<int?> nextReminderMileage,
    });
typedef $$MaintenancesTableUpdateCompanionBuilder =
    MaintenancesCompanion Function({
      Value<int> transactionId,
      Value<String> type,
      Value<DateTime?> nextReminderDate,
      Value<int?> nextReminderMileage,
    });

final class $$MaintenancesTableReferences
    extends BaseReferences<_$AppDatabase, $MaintenancesTable, Maintenance> {
  $$MaintenancesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TransactionsTable _transactionIdTable(_$AppDatabase db) =>
      db.transactions.createAlias(
        $_aliasNameGenerator(db.maintenances.transactionId, db.transactions.id),
      );

  $$TransactionsTableProcessedTableManager get transactionId {
    final $_column = $_itemColumn<int>('transaction_id')!;

    final manager = $$TransactionsTableTableManager(
      $_db,
      $_db.transactions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_transactionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MaintenancesTableFilterComposer
    extends Composer<_$AppDatabase, $MaintenancesTable> {
  $$MaintenancesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextReminderDate => $composableBuilder(
    column: $table.nextReminderDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nextReminderMileage => $composableBuilder(
    column: $table.nextReminderMileage,
    builder: (column) => ColumnFilters(column),
  );

  $$TransactionsTableFilterComposer get transactionId {
    final $$TransactionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableFilterComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MaintenancesTableOrderingComposer
    extends Composer<_$AppDatabase, $MaintenancesTable> {
  $$MaintenancesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextReminderDate => $composableBuilder(
    column: $table.nextReminderDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nextReminderMileage => $composableBuilder(
    column: $table.nextReminderMileage,
    builder: (column) => ColumnOrderings(column),
  );

  $$TransactionsTableOrderingComposer get transactionId {
    final $$TransactionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableOrderingComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MaintenancesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MaintenancesTable> {
  $$MaintenancesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<DateTime> get nextReminderDate => $composableBuilder(
    column: $table.nextReminderDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get nextReminderMileage => $composableBuilder(
    column: $table.nextReminderMileage,
    builder: (column) => column,
  );

  $$TransactionsTableAnnotationComposer get transactionId {
    final $$TransactionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableAnnotationComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MaintenancesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MaintenancesTable,
          Maintenance,
          $$MaintenancesTableFilterComposer,
          $$MaintenancesTableOrderingComposer,
          $$MaintenancesTableAnnotationComposer,
          $$MaintenancesTableCreateCompanionBuilder,
          $$MaintenancesTableUpdateCompanionBuilder,
          (Maintenance, $$MaintenancesTableReferences),
          Maintenance,
          PrefetchHooks Function({bool transactionId})
        > {
  $$MaintenancesTableTableManager(_$AppDatabase db, $MaintenancesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MaintenancesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MaintenancesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MaintenancesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> transactionId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<DateTime?> nextReminderDate = const Value.absent(),
                Value<int?> nextReminderMileage = const Value.absent(),
              }) => MaintenancesCompanion(
                transactionId: transactionId,
                type: type,
                nextReminderDate: nextReminderDate,
                nextReminderMileage: nextReminderMileage,
              ),
          createCompanionCallback:
              ({
                Value<int> transactionId = const Value.absent(),
                required String type,
                Value<DateTime?> nextReminderDate = const Value.absent(),
                Value<int?> nextReminderMileage = const Value.absent(),
              }) => MaintenancesCompanion.insert(
                transactionId: transactionId,
                type: type,
                nextReminderDate: nextReminderDate,
                nextReminderMileage: nextReminderMileage,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$MaintenancesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({transactionId = false}) {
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
                    if (transactionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.transactionId,
                                referencedTable: $$MaintenancesTableReferences
                                    ._transactionIdTable(db),
                                referencedColumn: $$MaintenancesTableReferences
                                    ._transactionIdTable(db)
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

typedef $$MaintenancesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MaintenancesTable,
      Maintenance,
      $$MaintenancesTableFilterComposer,
      $$MaintenancesTableOrderingComposer,
      $$MaintenancesTableAnnotationComposer,
      $$MaintenancesTableCreateCompanionBuilder,
      $$MaintenancesTableUpdateCompanionBuilder,
      (Maintenance, $$MaintenancesTableReferences),
      Maintenance,
      PrefetchHooks Function({bool transactionId})
    >;
typedef $$MetadatasTableCreateCompanionBuilder =
    MetadatasCompanion Function({
      required String key,
      Value<String?> stringValue1,
      Value<String?> stringValue2,
      Value<String?> stringValue3,
      Value<DateTime?> dateValue1,
      Value<DateTime?> dateValue2,
      Value<DateTime?> dateValue3,
      Value<int?> intValue1,
      Value<int?> intValue2,
      Value<int?> intValue3,
      Value<double?> realValue1,
      Value<double?> realValue2,
      Value<double?> realValue3,
      Value<int> rowid,
    });
typedef $$MetadatasTableUpdateCompanionBuilder =
    MetadatasCompanion Function({
      Value<String> key,
      Value<String?> stringValue1,
      Value<String?> stringValue2,
      Value<String?> stringValue3,
      Value<DateTime?> dateValue1,
      Value<DateTime?> dateValue2,
      Value<DateTime?> dateValue3,
      Value<int?> intValue1,
      Value<int?> intValue2,
      Value<int?> intValue3,
      Value<double?> realValue1,
      Value<double?> realValue2,
      Value<double?> realValue3,
      Value<int> rowid,
    });

class $$MetadatasTableFilterComposer
    extends Composer<_$AppDatabase, $MetadatasTable> {
  $$MetadatasTableFilterComposer({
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

  ColumnFilters<String> get stringValue1 => $composableBuilder(
    column: $table.stringValue1,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stringValue2 => $composableBuilder(
    column: $table.stringValue2,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stringValue3 => $composableBuilder(
    column: $table.stringValue3,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dateValue1 => $composableBuilder(
    column: $table.dateValue1,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dateValue2 => $composableBuilder(
    column: $table.dateValue2,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dateValue3 => $composableBuilder(
    column: $table.dateValue3,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intValue1 => $composableBuilder(
    column: $table.intValue1,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intValue2 => $composableBuilder(
    column: $table.intValue2,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intValue3 => $composableBuilder(
    column: $table.intValue3,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get realValue1 => $composableBuilder(
    column: $table.realValue1,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get realValue2 => $composableBuilder(
    column: $table.realValue2,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get realValue3 => $composableBuilder(
    column: $table.realValue3,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MetadatasTableOrderingComposer
    extends Composer<_$AppDatabase, $MetadatasTable> {
  $$MetadatasTableOrderingComposer({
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

  ColumnOrderings<String> get stringValue1 => $composableBuilder(
    column: $table.stringValue1,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stringValue2 => $composableBuilder(
    column: $table.stringValue2,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stringValue3 => $composableBuilder(
    column: $table.stringValue3,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dateValue1 => $composableBuilder(
    column: $table.dateValue1,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dateValue2 => $composableBuilder(
    column: $table.dateValue2,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dateValue3 => $composableBuilder(
    column: $table.dateValue3,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intValue1 => $composableBuilder(
    column: $table.intValue1,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intValue2 => $composableBuilder(
    column: $table.intValue2,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intValue3 => $composableBuilder(
    column: $table.intValue3,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get realValue1 => $composableBuilder(
    column: $table.realValue1,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get realValue2 => $composableBuilder(
    column: $table.realValue2,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get realValue3 => $composableBuilder(
    column: $table.realValue3,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MetadatasTableAnnotationComposer
    extends Composer<_$AppDatabase, $MetadatasTable> {
  $$MetadatasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get stringValue1 => $composableBuilder(
    column: $table.stringValue1,
    builder: (column) => column,
  );

  GeneratedColumn<String> get stringValue2 => $composableBuilder(
    column: $table.stringValue2,
    builder: (column) => column,
  );

  GeneratedColumn<String> get stringValue3 => $composableBuilder(
    column: $table.stringValue3,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dateValue1 => $composableBuilder(
    column: $table.dateValue1,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dateValue2 => $composableBuilder(
    column: $table.dateValue2,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dateValue3 => $composableBuilder(
    column: $table.dateValue3,
    builder: (column) => column,
  );

  GeneratedColumn<int> get intValue1 =>
      $composableBuilder(column: $table.intValue1, builder: (column) => column);

  GeneratedColumn<int> get intValue2 =>
      $composableBuilder(column: $table.intValue2, builder: (column) => column);

  GeneratedColumn<int> get intValue3 =>
      $composableBuilder(column: $table.intValue3, builder: (column) => column);

  GeneratedColumn<double> get realValue1 => $composableBuilder(
    column: $table.realValue1,
    builder: (column) => column,
  );

  GeneratedColumn<double> get realValue2 => $composableBuilder(
    column: $table.realValue2,
    builder: (column) => column,
  );

  GeneratedColumn<double> get realValue3 => $composableBuilder(
    column: $table.realValue3,
    builder: (column) => column,
  );
}

class $$MetadatasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MetadatasTable,
          Metadata,
          $$MetadatasTableFilterComposer,
          $$MetadatasTableOrderingComposer,
          $$MetadatasTableAnnotationComposer,
          $$MetadatasTableCreateCompanionBuilder,
          $$MetadatasTableUpdateCompanionBuilder,
          (Metadata, BaseReferences<_$AppDatabase, $MetadatasTable, Metadata>),
          Metadata,
          PrefetchHooks Function()
        > {
  $$MetadatasTableTableManager(_$AppDatabase db, $MetadatasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MetadatasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MetadatasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MetadatasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String?> stringValue1 = const Value.absent(),
                Value<String?> stringValue2 = const Value.absent(),
                Value<String?> stringValue3 = const Value.absent(),
                Value<DateTime?> dateValue1 = const Value.absent(),
                Value<DateTime?> dateValue2 = const Value.absent(),
                Value<DateTime?> dateValue3 = const Value.absent(),
                Value<int?> intValue1 = const Value.absent(),
                Value<int?> intValue2 = const Value.absent(),
                Value<int?> intValue3 = const Value.absent(),
                Value<double?> realValue1 = const Value.absent(),
                Value<double?> realValue2 = const Value.absent(),
                Value<double?> realValue3 = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MetadatasCompanion(
                key: key,
                stringValue1: stringValue1,
                stringValue2: stringValue2,
                stringValue3: stringValue3,
                dateValue1: dateValue1,
                dateValue2: dateValue2,
                dateValue3: dateValue3,
                intValue1: intValue1,
                intValue2: intValue2,
                intValue3: intValue3,
                realValue1: realValue1,
                realValue2: realValue2,
                realValue3: realValue3,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                Value<String?> stringValue1 = const Value.absent(),
                Value<String?> stringValue2 = const Value.absent(),
                Value<String?> stringValue3 = const Value.absent(),
                Value<DateTime?> dateValue1 = const Value.absent(),
                Value<DateTime?> dateValue2 = const Value.absent(),
                Value<DateTime?> dateValue3 = const Value.absent(),
                Value<int?> intValue1 = const Value.absent(),
                Value<int?> intValue2 = const Value.absent(),
                Value<int?> intValue3 = const Value.absent(),
                Value<double?> realValue1 = const Value.absent(),
                Value<double?> realValue2 = const Value.absent(),
                Value<double?> realValue3 = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MetadatasCompanion.insert(
                key: key,
                stringValue1: stringValue1,
                stringValue2: stringValue2,
                stringValue3: stringValue3,
                dateValue1: dateValue1,
                dateValue2: dateValue2,
                dateValue3: dateValue3,
                intValue1: intValue1,
                intValue2: intValue2,
                intValue3: intValue3,
                realValue1: realValue1,
                realValue2: realValue2,
                realValue3: realValue3,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MetadatasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MetadatasTable,
      Metadata,
      $$MetadatasTableFilterComposer,
      $$MetadatasTableOrderingComposer,
      $$MetadatasTableAnnotationComposer,
      $$MetadatasTableCreateCompanionBuilder,
      $$MetadatasTableUpdateCompanionBuilder,
      (Metadata, BaseReferences<_$AppDatabase, $MetadatasTable, Metadata>),
      Metadata,
      PrefetchHooks Function()
    >;
typedef $$InsuranceTableCreateCompanionBuilder =
    InsuranceCompanion Function({
      Value<int> id,
      required int carId,
      required DateTime firstPayment,
      Value<DateTime?> lastPayment,
      required bool active,
      required double price,
      Value<double?> renewalPrice,
      Value<String> company,
      Value<String> type,
      Value<String?> claimUrl,
      Value<String?> claimNote,
      Value<String?> claimAppPackage,
      Value<String?> claimAppName,
    });
typedef $$InsuranceTableUpdateCompanionBuilder =
    InsuranceCompanion Function({
      Value<int> id,
      Value<int> carId,
      Value<DateTime> firstPayment,
      Value<DateTime?> lastPayment,
      Value<bool> active,
      Value<double> price,
      Value<double?> renewalPrice,
      Value<String> company,
      Value<String> type,
      Value<String?> claimUrl,
      Value<String?> claimNote,
      Value<String?> claimAppPackage,
      Value<String?> claimAppName,
    });

final class $$InsuranceTableReferences
    extends BaseReferences<_$AppDatabase, $InsuranceTable, InsuranceData> {
  $$InsuranceTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CarsTable _carIdTable(_$AppDatabase db) =>
      db.cars.createAlias($_aliasNameGenerator(db.insurance.carId, db.cars.id));

  $$CarsTableProcessedTableManager get carId {
    final $_column = $_itemColumn<int>('car_id')!;

    final manager = $$CarsTableTableManager(
      $_db,
      $_db.cars,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_carIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$InsuranceHistoryTable, List<InsuranceHistoryData>>
  _insuranceHistoryRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.insuranceHistory,
    aliasName: $_aliasNameGenerator(
      db.insurance.id,
      db.insuranceHistory.insuranceId,
    ),
  );

  $$InsuranceHistoryTableProcessedTableManager get insuranceHistoryRefs {
    final manager = $$InsuranceHistoryTableTableManager(
      $_db,
      $_db.insuranceHistory,
    ).filter((f) => f.insuranceId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _insuranceHistoryRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AttachmentsTable, List<Attachment>>
  _attachmentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.attachments,
    aliasName: $_aliasNameGenerator(
      db.insurance.id,
      db.attachments.insuranceId,
    ),
  );

  $$AttachmentsTableProcessedTableManager get attachmentsRefs {
    final manager = $$AttachmentsTableTableManager(
      $_db,
      $_db.attachments,
    ).filter((f) => f.insuranceId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_attachmentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$InsuranceTableFilterComposer
    extends Composer<_$AppDatabase, $InsuranceTable> {
  $$InsuranceTableFilterComposer({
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

  ColumnFilters<DateTime> get firstPayment => $composableBuilder(
    column: $table.firstPayment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastPayment => $composableBuilder(
    column: $table.lastPayment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get renewalPrice => $composableBuilder(
    column: $table.renewalPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get company => $composableBuilder(
    column: $table.company,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get claimUrl => $composableBuilder(
    column: $table.claimUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get claimNote => $composableBuilder(
    column: $table.claimNote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get claimAppPackage => $composableBuilder(
    column: $table.claimAppPackage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get claimAppName => $composableBuilder(
    column: $table.claimAppName,
    builder: (column) => ColumnFilters(column),
  );

  $$CarsTableFilterComposer get carId {
    final $$CarsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.carId,
      referencedTable: $db.cars,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CarsTableFilterComposer(
            $db: $db,
            $table: $db.cars,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> insuranceHistoryRefs(
    Expression<bool> Function($$InsuranceHistoryTableFilterComposer f) f,
  ) {
    final $$InsuranceHistoryTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.insuranceHistory,
      getReferencedColumn: (t) => t.insuranceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InsuranceHistoryTableFilterComposer(
            $db: $db,
            $table: $db.insuranceHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> attachmentsRefs(
    Expression<bool> Function($$AttachmentsTableFilterComposer f) f,
  ) {
    final $$AttachmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.insuranceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentsTableFilterComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$InsuranceTableOrderingComposer
    extends Composer<_$AppDatabase, $InsuranceTable> {
  $$InsuranceTableOrderingComposer({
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

  ColumnOrderings<DateTime> get firstPayment => $composableBuilder(
    column: $table.firstPayment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastPayment => $composableBuilder(
    column: $table.lastPayment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get renewalPrice => $composableBuilder(
    column: $table.renewalPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get company => $composableBuilder(
    column: $table.company,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get claimUrl => $composableBuilder(
    column: $table.claimUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get claimNote => $composableBuilder(
    column: $table.claimNote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get claimAppPackage => $composableBuilder(
    column: $table.claimAppPackage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get claimAppName => $composableBuilder(
    column: $table.claimAppName,
    builder: (column) => ColumnOrderings(column),
  );

  $$CarsTableOrderingComposer get carId {
    final $$CarsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.carId,
      referencedTable: $db.cars,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CarsTableOrderingComposer(
            $db: $db,
            $table: $db.cars,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InsuranceTableAnnotationComposer
    extends Composer<_$AppDatabase, $InsuranceTable> {
  $$InsuranceTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get firstPayment => $composableBuilder(
    column: $table.firstPayment,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastPayment => $composableBuilder(
    column: $table.lastPayment,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  GeneratedColumn<double> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<double> get renewalPrice => $composableBuilder(
    column: $table.renewalPrice,
    builder: (column) => column,
  );

  GeneratedColumn<String> get company =>
      $composableBuilder(column: $table.company, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get claimUrl =>
      $composableBuilder(column: $table.claimUrl, builder: (column) => column);

  GeneratedColumn<String> get claimNote =>
      $composableBuilder(column: $table.claimNote, builder: (column) => column);

  GeneratedColumn<String> get claimAppPackage => $composableBuilder(
    column: $table.claimAppPackage,
    builder: (column) => column,
  );

  GeneratedColumn<String> get claimAppName => $composableBuilder(
    column: $table.claimAppName,
    builder: (column) => column,
  );

  $$CarsTableAnnotationComposer get carId {
    final $$CarsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.carId,
      referencedTable: $db.cars,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CarsTableAnnotationComposer(
            $db: $db,
            $table: $db.cars,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> insuranceHistoryRefs<T extends Object>(
    Expression<T> Function($$InsuranceHistoryTableAnnotationComposer a) f,
  ) {
    final $$InsuranceHistoryTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.insuranceHistory,
      getReferencedColumn: (t) => t.insuranceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InsuranceHistoryTableAnnotationComposer(
            $db: $db,
            $table: $db.insuranceHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> attachmentsRefs<T extends Object>(
    Expression<T> Function($$AttachmentsTableAnnotationComposer a) f,
  ) {
    final $$AttachmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.insuranceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$InsuranceTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InsuranceTable,
          InsuranceData,
          $$InsuranceTableFilterComposer,
          $$InsuranceTableOrderingComposer,
          $$InsuranceTableAnnotationComposer,
          $$InsuranceTableCreateCompanionBuilder,
          $$InsuranceTableUpdateCompanionBuilder,
          (InsuranceData, $$InsuranceTableReferences),
          InsuranceData,
          PrefetchHooks Function({
            bool carId,
            bool insuranceHistoryRefs,
            bool attachmentsRefs,
          })
        > {
  $$InsuranceTableTableManager(_$AppDatabase db, $InsuranceTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InsuranceTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InsuranceTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InsuranceTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> carId = const Value.absent(),
                Value<DateTime> firstPayment = const Value.absent(),
                Value<DateTime?> lastPayment = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<double> price = const Value.absent(),
                Value<double?> renewalPrice = const Value.absent(),
                Value<String> company = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String?> claimUrl = const Value.absent(),
                Value<String?> claimNote = const Value.absent(),
                Value<String?> claimAppPackage = const Value.absent(),
                Value<String?> claimAppName = const Value.absent(),
              }) => InsuranceCompanion(
                id: id,
                carId: carId,
                firstPayment: firstPayment,
                lastPayment: lastPayment,
                active: active,
                price: price,
                renewalPrice: renewalPrice,
                company: company,
                type: type,
                claimUrl: claimUrl,
                claimNote: claimNote,
                claimAppPackage: claimAppPackage,
                claimAppName: claimAppName,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int carId,
                required DateTime firstPayment,
                Value<DateTime?> lastPayment = const Value.absent(),
                required bool active,
                required double price,
                Value<double?> renewalPrice = const Value.absent(),
                Value<String> company = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String?> claimUrl = const Value.absent(),
                Value<String?> claimNote = const Value.absent(),
                Value<String?> claimAppPackage = const Value.absent(),
                Value<String?> claimAppName = const Value.absent(),
              }) => InsuranceCompanion.insert(
                id: id,
                carId: carId,
                firstPayment: firstPayment,
                lastPayment: lastPayment,
                active: active,
                price: price,
                renewalPrice: renewalPrice,
                company: company,
                type: type,
                claimUrl: claimUrl,
                claimNote: claimNote,
                claimAppPackage: claimAppPackage,
                claimAppName: claimAppName,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$InsuranceTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                carId = false,
                insuranceHistoryRefs = false,
                attachmentsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (insuranceHistoryRefs) db.insuranceHistory,
                    if (attachmentsRefs) db.attachments,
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
                        if (carId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.carId,
                                    referencedTable: $$InsuranceTableReferences
                                        ._carIdTable(db),
                                    referencedColumn: $$InsuranceTableReferences
                                        ._carIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (insuranceHistoryRefs)
                        await $_getPrefetchedData<
                          InsuranceData,
                          $InsuranceTable,
                          InsuranceHistoryData
                        >(
                          currentTable: table,
                          referencedTable: $$InsuranceTableReferences
                              ._insuranceHistoryRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$InsuranceTableReferences(
                                db,
                                table,
                                p0,
                              ).insuranceHistoryRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.insuranceId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (attachmentsRefs)
                        await $_getPrefetchedData<
                          InsuranceData,
                          $InsuranceTable,
                          Attachment
                        >(
                          currentTable: table,
                          referencedTable: $$InsuranceTableReferences
                              ._attachmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$InsuranceTableReferences(
                                db,
                                table,
                                p0,
                              ).attachmentsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.insuranceId == item.id,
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

typedef $$InsuranceTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InsuranceTable,
      InsuranceData,
      $$InsuranceTableFilterComposer,
      $$InsuranceTableOrderingComposer,
      $$InsuranceTableAnnotationComposer,
      $$InsuranceTableCreateCompanionBuilder,
      $$InsuranceTableUpdateCompanionBuilder,
      (InsuranceData, $$InsuranceTableReferences),
      InsuranceData,
      PrefetchHooks Function({
        bool carId,
        bool insuranceHistoryRefs,
        bool attachmentsRefs,
      })
    >;
typedef $$InsuranceHistoryTableCreateCompanionBuilder =
    InsuranceHistoryCompanion Function({
      Value<int> transactionId,
      Value<int?> insuranceId,
    });
typedef $$InsuranceHistoryTableUpdateCompanionBuilder =
    InsuranceHistoryCompanion Function({
      Value<int> transactionId,
      Value<int?> insuranceId,
    });

final class $$InsuranceHistoryTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $InsuranceHistoryTable,
          InsuranceHistoryData
        > {
  $$InsuranceHistoryTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TransactionsTable _transactionIdTable(_$AppDatabase db) =>
      db.transactions.createAlias(
        $_aliasNameGenerator(
          db.insuranceHistory.transactionId,
          db.transactions.id,
        ),
      );

  $$TransactionsTableProcessedTableManager get transactionId {
    final $_column = $_itemColumn<int>('transaction_id')!;

    final manager = $$TransactionsTableTableManager(
      $_db,
      $_db.transactions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_transactionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $InsuranceTable _insuranceIdTable(_$AppDatabase db) =>
      db.insurance.createAlias(
        $_aliasNameGenerator(db.insuranceHistory.insuranceId, db.insurance.id),
      );

  $$InsuranceTableProcessedTableManager? get insuranceId {
    final $_column = $_itemColumn<int>('insurance_id');
    if ($_column == null) return null;
    final manager = $$InsuranceTableTableManager(
      $_db,
      $_db.insurance,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_insuranceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$InsuranceHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $InsuranceHistoryTable> {
  $$InsuranceHistoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$TransactionsTableFilterComposer get transactionId {
    final $$TransactionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableFilterComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$InsuranceTableFilterComposer get insuranceId {
    final $$InsuranceTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.insuranceId,
      referencedTable: $db.insurance,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InsuranceTableFilterComposer(
            $db: $db,
            $table: $db.insurance,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InsuranceHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $InsuranceHistoryTable> {
  $$InsuranceHistoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$TransactionsTableOrderingComposer get transactionId {
    final $$TransactionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableOrderingComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$InsuranceTableOrderingComposer get insuranceId {
    final $$InsuranceTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.insuranceId,
      referencedTable: $db.insurance,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InsuranceTableOrderingComposer(
            $db: $db,
            $table: $db.insurance,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InsuranceHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $InsuranceHistoryTable> {
  $$InsuranceHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$TransactionsTableAnnotationComposer get transactionId {
    final $$TransactionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableAnnotationComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$InsuranceTableAnnotationComposer get insuranceId {
    final $$InsuranceTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.insuranceId,
      referencedTable: $db.insurance,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InsuranceTableAnnotationComposer(
            $db: $db,
            $table: $db.insurance,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InsuranceHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InsuranceHistoryTable,
          InsuranceHistoryData,
          $$InsuranceHistoryTableFilterComposer,
          $$InsuranceHistoryTableOrderingComposer,
          $$InsuranceHistoryTableAnnotationComposer,
          $$InsuranceHistoryTableCreateCompanionBuilder,
          $$InsuranceHistoryTableUpdateCompanionBuilder,
          (InsuranceHistoryData, $$InsuranceHistoryTableReferences),
          InsuranceHistoryData,
          PrefetchHooks Function({bool transactionId, bool insuranceId})
        > {
  $$InsuranceHistoryTableTableManager(
    _$AppDatabase db,
    $InsuranceHistoryTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InsuranceHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InsuranceHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InsuranceHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> transactionId = const Value.absent(),
                Value<int?> insuranceId = const Value.absent(),
              }) => InsuranceHistoryCompanion(
                transactionId: transactionId,
                insuranceId: insuranceId,
              ),
          createCompanionCallback:
              ({
                Value<int> transactionId = const Value.absent(),
                Value<int?> insuranceId = const Value.absent(),
              }) => InsuranceHistoryCompanion.insert(
                transactionId: transactionId,
                insuranceId: insuranceId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$InsuranceHistoryTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({transactionId = false, insuranceId = false}) {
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
                        if (transactionId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.transactionId,
                                    referencedTable:
                                        $$InsuranceHistoryTableReferences
                                            ._transactionIdTable(db),
                                    referencedColumn:
                                        $$InsuranceHistoryTableReferences
                                            ._transactionIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (insuranceId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.insuranceId,
                                    referencedTable:
                                        $$InsuranceHistoryTableReferences
                                            ._insuranceIdTable(db),
                                    referencedColumn:
                                        $$InsuranceHistoryTableReferences
                                            ._insuranceIdTable(db)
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

typedef $$InsuranceHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InsuranceHistoryTable,
      InsuranceHistoryData,
      $$InsuranceHistoryTableFilterComposer,
      $$InsuranceHistoryTableOrderingComposer,
      $$InsuranceHistoryTableAnnotationComposer,
      $$InsuranceHistoryTableCreateCompanionBuilder,
      $$InsuranceHistoryTableUpdateCompanionBuilder,
      (InsuranceHistoryData, $$InsuranceHistoryTableReferences),
      InsuranceHistoryData,
      PrefetchHooks Function({bool transactionId, bool insuranceId})
    >;
typedef $$AttachmentsTableCreateCompanionBuilder =
    AttachmentsCompanion Function({
      Value<int> id,
      Value<int?> transactionId,
      Value<int?> insuranceId,
      required String fileName,
      required String storedName,
      Value<String> kind,
      required int size,
      required DateTime addedAt,
    });
typedef $$AttachmentsTableUpdateCompanionBuilder =
    AttachmentsCompanion Function({
      Value<int> id,
      Value<int?> transactionId,
      Value<int?> insuranceId,
      Value<String> fileName,
      Value<String> storedName,
      Value<String> kind,
      Value<int> size,
      Value<DateTime> addedAt,
    });

final class $$AttachmentsTableReferences
    extends BaseReferences<_$AppDatabase, $AttachmentsTable, Attachment> {
  $$AttachmentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TransactionsTable _transactionIdTable(_$AppDatabase db) =>
      db.transactions.createAlias(
        $_aliasNameGenerator(db.attachments.transactionId, db.transactions.id),
      );

  $$TransactionsTableProcessedTableManager? get transactionId {
    final $_column = $_itemColumn<int>('transaction_id');
    if ($_column == null) return null;
    final manager = $$TransactionsTableTableManager(
      $_db,
      $_db.transactions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_transactionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $InsuranceTable _insuranceIdTable(_$AppDatabase db) =>
      db.insurance.createAlias(
        $_aliasNameGenerator(db.attachments.insuranceId, db.insurance.id),
      );

  $$InsuranceTableProcessedTableManager? get insuranceId {
    final $_column = $_itemColumn<int>('insurance_id');
    if ($_column == null) return null;
    final manager = $$InsuranceTableTableManager(
      $_db,
      $_db.insurance,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_insuranceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AttachmentsTableFilterComposer
    extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableFilterComposer({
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

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storedName => $composableBuilder(
    column: $table.storedName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$TransactionsTableFilterComposer get transactionId {
    final $$TransactionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableFilterComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$InsuranceTableFilterComposer get insuranceId {
    final $$InsuranceTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.insuranceId,
      referencedTable: $db.insurance,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InsuranceTableFilterComposer(
            $db: $db,
            $table: $db.insurance,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttachmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableOrderingComposer({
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

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storedName => $composableBuilder(
    column: $table.storedName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$TransactionsTableOrderingComposer get transactionId {
    final $$TransactionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableOrderingComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$InsuranceTableOrderingComposer get insuranceId {
    final $$InsuranceTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.insuranceId,
      referencedTable: $db.insurance,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InsuranceTableOrderingComposer(
            $db: $db,
            $table: $db.insurance,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttachmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<String> get storedName => $composableBuilder(
    column: $table.storedName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get size =>
      $composableBuilder(column: $table.size, builder: (column) => column);

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  $$TransactionsTableAnnotationComposer get transactionId {
    final $$TransactionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableAnnotationComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$InsuranceTableAnnotationComposer get insuranceId {
    final $$InsuranceTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.insuranceId,
      referencedTable: $db.insurance,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InsuranceTableAnnotationComposer(
            $db: $db,
            $table: $db.insurance,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttachmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AttachmentsTable,
          Attachment,
          $$AttachmentsTableFilterComposer,
          $$AttachmentsTableOrderingComposer,
          $$AttachmentsTableAnnotationComposer,
          $$AttachmentsTableCreateCompanionBuilder,
          $$AttachmentsTableUpdateCompanionBuilder,
          (Attachment, $$AttachmentsTableReferences),
          Attachment,
          PrefetchHooks Function({bool transactionId, bool insuranceId})
        > {
  $$AttachmentsTableTableManager(_$AppDatabase db, $AttachmentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttachmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttachmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttachmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> transactionId = const Value.absent(),
                Value<int?> insuranceId = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<String> storedName = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> size = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
              }) => AttachmentsCompanion(
                id: id,
                transactionId: transactionId,
                insuranceId: insuranceId,
                fileName: fileName,
                storedName: storedName,
                kind: kind,
                size: size,
                addedAt: addedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> transactionId = const Value.absent(),
                Value<int?> insuranceId = const Value.absent(),
                required String fileName,
                required String storedName,
                Value<String> kind = const Value.absent(),
                required int size,
                required DateTime addedAt,
              }) => AttachmentsCompanion.insert(
                id: id,
                transactionId: transactionId,
                insuranceId: insuranceId,
                fileName: fileName,
                storedName: storedName,
                kind: kind,
                size: size,
                addedAt: addedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$AttachmentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({transactionId = false, insuranceId = false}) {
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
                        if (transactionId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.transactionId,
                                    referencedTable:
                                        $$AttachmentsTableReferences
                                            ._transactionIdTable(db),
                                    referencedColumn:
                                        $$AttachmentsTableReferences
                                            ._transactionIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (insuranceId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.insuranceId,
                                    referencedTable:
                                        $$AttachmentsTableReferences
                                            ._insuranceIdTable(db),
                                    referencedColumn:
                                        $$AttachmentsTableReferences
                                            ._insuranceIdTable(db)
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

typedef $$AttachmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AttachmentsTable,
      Attachment,
      $$AttachmentsTableFilterComposer,
      $$AttachmentsTableOrderingComposer,
      $$AttachmentsTableAnnotationComposer,
      $$AttachmentsTableCreateCompanionBuilder,
      $$AttachmentsTableUpdateCompanionBuilder,
      (Attachment, $$AttachmentsTableReferences),
      Attachment,
      PrefetchHooks Function({bool transactionId, bool insuranceId})
    >;
typedef $$RepairsTableCreateCompanionBuilder =
    RepairsCompanion Function({
      Value<int> transactionId,
      required String title,
      Value<String> description,
      Value<bool> hasQuote,
    });
typedef $$RepairsTableUpdateCompanionBuilder =
    RepairsCompanion Function({
      Value<int> transactionId,
      Value<String> title,
      Value<String> description,
      Value<bool> hasQuote,
    });

final class $$RepairsTableReferences
    extends BaseReferences<_$AppDatabase, $RepairsTable, Repair> {
  $$RepairsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TransactionsTable _transactionIdTable(_$AppDatabase db) =>
      db.transactions.createAlias(
        $_aliasNameGenerator(db.repairs.transactionId, db.transactions.id),
      );

  $$TransactionsTableProcessedTableManager get transactionId {
    final $_column = $_itemColumn<int>('transaction_id')!;

    final manager = $$TransactionsTableTableManager(
      $_db,
      $_db.transactions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_transactionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RepairsTableFilterComposer
    extends Composer<_$AppDatabase, $RepairsTable> {
  $$RepairsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasQuote => $composableBuilder(
    column: $table.hasQuote,
    builder: (column) => ColumnFilters(column),
  );

  $$TransactionsTableFilterComposer get transactionId {
    final $$TransactionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableFilterComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RepairsTableOrderingComposer
    extends Composer<_$AppDatabase, $RepairsTable> {
  $$RepairsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasQuote => $composableBuilder(
    column: $table.hasQuote,
    builder: (column) => ColumnOrderings(column),
  );

  $$TransactionsTableOrderingComposer get transactionId {
    final $$TransactionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableOrderingComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RepairsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RepairsTable> {
  $$RepairsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hasQuote =>
      $composableBuilder(column: $table.hasQuote, builder: (column) => column);

  $$TransactionsTableAnnotationComposer get transactionId {
    final $$TransactionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableAnnotationComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RepairsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RepairsTable,
          Repair,
          $$RepairsTableFilterComposer,
          $$RepairsTableOrderingComposer,
          $$RepairsTableAnnotationComposer,
          $$RepairsTableCreateCompanionBuilder,
          $$RepairsTableUpdateCompanionBuilder,
          (Repair, $$RepairsTableReferences),
          Repair,
          PrefetchHooks Function({bool transactionId})
        > {
  $$RepairsTableTableManager(_$AppDatabase db, $RepairsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RepairsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RepairsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RepairsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> transactionId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<bool> hasQuote = const Value.absent(),
              }) => RepairsCompanion(
                transactionId: transactionId,
                title: title,
                description: description,
                hasQuote: hasQuote,
              ),
          createCompanionCallback:
              ({
                Value<int> transactionId = const Value.absent(),
                required String title,
                Value<String> description = const Value.absent(),
                Value<bool> hasQuote = const Value.absent(),
              }) => RepairsCompanion.insert(
                transactionId: transactionId,
                title: title,
                description: description,
                hasQuote: hasQuote,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$RepairsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({transactionId = false}) {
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
                    if (transactionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.transactionId,
                                referencedTable: $$RepairsTableReferences
                                    ._transactionIdTable(db),
                                referencedColumn: $$RepairsTableReferences
                                    ._transactionIdTable(db)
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

typedef $$RepairsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RepairsTable,
      Repair,
      $$RepairsTableFilterComposer,
      $$RepairsTableOrderingComposer,
      $$RepairsTableAnnotationComposer,
      $$RepairsTableCreateCompanionBuilder,
      $$RepairsTableUpdateCompanionBuilder,
      (Repair, $$RepairsTableReferences),
      Repair,
      PrefetchHooks Function({bool transactionId})
    >;
typedef $$RepairItemsTableCreateCompanionBuilder =
    RepairItemsCompanion Function({
      Value<int> id,
      required int transactionId,
      required String label,
      required double price,
      Value<bool> paid,
    });
typedef $$RepairItemsTableUpdateCompanionBuilder =
    RepairItemsCompanion Function({
      Value<int> id,
      Value<int> transactionId,
      Value<String> label,
      Value<double> price,
      Value<bool> paid,
    });

final class $$RepairItemsTableReferences
    extends BaseReferences<_$AppDatabase, $RepairItemsTable, RepairItem> {
  $$RepairItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TransactionsTable _transactionIdTable(_$AppDatabase db) =>
      db.transactions.createAlias(
        $_aliasNameGenerator(db.repairItems.transactionId, db.transactions.id),
      );

  $$TransactionsTableProcessedTableManager get transactionId {
    final $_column = $_itemColumn<int>('transaction_id')!;

    final manager = $$TransactionsTableTableManager(
      $_db,
      $_db.transactions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_transactionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RepairItemsTableFilterComposer
    extends Composer<_$AppDatabase, $RepairItemsTable> {
  $$RepairItemsTableFilterComposer({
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

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get paid => $composableBuilder(
    column: $table.paid,
    builder: (column) => ColumnFilters(column),
  );

  $$TransactionsTableFilterComposer get transactionId {
    final $$TransactionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableFilterComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RepairItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $RepairItemsTable> {
  $$RepairItemsTableOrderingComposer({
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

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get paid => $composableBuilder(
    column: $table.paid,
    builder: (column) => ColumnOrderings(column),
  );

  $$TransactionsTableOrderingComposer get transactionId {
    final $$TransactionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableOrderingComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RepairItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RepairItemsTable> {
  $$RepairItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<double> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<bool> get paid =>
      $composableBuilder(column: $table.paid, builder: (column) => column);

  $$TransactionsTableAnnotationComposer get transactionId {
    final $$TransactionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableAnnotationComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RepairItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RepairItemsTable,
          RepairItem,
          $$RepairItemsTableFilterComposer,
          $$RepairItemsTableOrderingComposer,
          $$RepairItemsTableAnnotationComposer,
          $$RepairItemsTableCreateCompanionBuilder,
          $$RepairItemsTableUpdateCompanionBuilder,
          (RepairItem, $$RepairItemsTableReferences),
          RepairItem,
          PrefetchHooks Function({bool transactionId})
        > {
  $$RepairItemsTableTableManager(_$AppDatabase db, $RepairItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RepairItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RepairItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RepairItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> transactionId = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<double> price = const Value.absent(),
                Value<bool> paid = const Value.absent(),
              }) => RepairItemsCompanion(
                id: id,
                transactionId: transactionId,
                label: label,
                price: price,
                paid: paid,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int transactionId,
                required String label,
                required double price,
                Value<bool> paid = const Value.absent(),
              }) => RepairItemsCompanion.insert(
                id: id,
                transactionId: transactionId,
                label: label,
                price: price,
                paid: paid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$RepairItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({transactionId = false}) {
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
                    if (transactionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.transactionId,
                                referencedTable: $$RepairItemsTableReferences
                                    ._transactionIdTable(db),
                                referencedColumn: $$RepairItemsTableReferences
                                    ._transactionIdTable(db)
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

typedef $$RepairItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RepairItemsTable,
      RepairItem,
      $$RepairItemsTableFilterComposer,
      $$RepairItemsTableOrderingComposer,
      $$RepairItemsTableAnnotationComposer,
      $$RepairItemsTableCreateCompanionBuilder,
      $$RepairItemsTableUpdateCompanionBuilder,
      (RepairItem, $$RepairItemsTableReferences),
      RepairItem,
      PrefetchHooks Function({bool transactionId})
    >;
typedef $$CarpoolingsTableCreateCompanionBuilder =
    CarpoolingsCompanion Function({
      Value<int> transactionId,
      required double distanceKm,
      required int passengers,
      required String departure,
      required String arrival,
    });
typedef $$CarpoolingsTableUpdateCompanionBuilder =
    CarpoolingsCompanion Function({
      Value<int> transactionId,
      Value<double> distanceKm,
      Value<int> passengers,
      Value<String> departure,
      Value<String> arrival,
    });

final class $$CarpoolingsTableReferences
    extends BaseReferences<_$AppDatabase, $CarpoolingsTable, Carpooling> {
  $$CarpoolingsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TransactionsTable _transactionIdTable(_$AppDatabase db) =>
      db.transactions.createAlias(
        $_aliasNameGenerator(db.carpoolings.transactionId, db.transactions.id),
      );

  $$TransactionsTableProcessedTableManager get transactionId {
    final $_column = $_itemColumn<int>('transaction_id')!;

    final manager = $$TransactionsTableTableManager(
      $_db,
      $_db.transactions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_transactionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CarpoolingsTableFilterComposer
    extends Composer<_$AppDatabase, $CarpoolingsTable> {
  $$CarpoolingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<double> get distanceKm => $composableBuilder(
    column: $table.distanceKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get passengers => $composableBuilder(
    column: $table.passengers,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get departure => $composableBuilder(
    column: $table.departure,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get arrival => $composableBuilder(
    column: $table.arrival,
    builder: (column) => ColumnFilters(column),
  );

  $$TransactionsTableFilterComposer get transactionId {
    final $$TransactionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableFilterComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CarpoolingsTableOrderingComposer
    extends Composer<_$AppDatabase, $CarpoolingsTable> {
  $$CarpoolingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<double> get distanceKm => $composableBuilder(
    column: $table.distanceKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get passengers => $composableBuilder(
    column: $table.passengers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get departure => $composableBuilder(
    column: $table.departure,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get arrival => $composableBuilder(
    column: $table.arrival,
    builder: (column) => ColumnOrderings(column),
  );

  $$TransactionsTableOrderingComposer get transactionId {
    final $$TransactionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableOrderingComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CarpoolingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CarpoolingsTable> {
  $$CarpoolingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<double> get distanceKm => $composableBuilder(
    column: $table.distanceKm,
    builder: (column) => column,
  );

  GeneratedColumn<int> get passengers => $composableBuilder(
    column: $table.passengers,
    builder: (column) => column,
  );

  GeneratedColumn<String> get departure =>
      $composableBuilder(column: $table.departure, builder: (column) => column);

  GeneratedColumn<String> get arrival =>
      $composableBuilder(column: $table.arrival, builder: (column) => column);

  $$TransactionsTableAnnotationComposer get transactionId {
    final $$TransactionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableAnnotationComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CarpoolingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CarpoolingsTable,
          Carpooling,
          $$CarpoolingsTableFilterComposer,
          $$CarpoolingsTableOrderingComposer,
          $$CarpoolingsTableAnnotationComposer,
          $$CarpoolingsTableCreateCompanionBuilder,
          $$CarpoolingsTableUpdateCompanionBuilder,
          (Carpooling, $$CarpoolingsTableReferences),
          Carpooling,
          PrefetchHooks Function({bool transactionId})
        > {
  $$CarpoolingsTableTableManager(_$AppDatabase db, $CarpoolingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CarpoolingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CarpoolingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CarpoolingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> transactionId = const Value.absent(),
                Value<double> distanceKm = const Value.absent(),
                Value<int> passengers = const Value.absent(),
                Value<String> departure = const Value.absent(),
                Value<String> arrival = const Value.absent(),
              }) => CarpoolingsCompanion(
                transactionId: transactionId,
                distanceKm: distanceKm,
                passengers: passengers,
                departure: departure,
                arrival: arrival,
              ),
          createCompanionCallback:
              ({
                Value<int> transactionId = const Value.absent(),
                required double distanceKm,
                required int passengers,
                required String departure,
                required String arrival,
              }) => CarpoolingsCompanion.insert(
                transactionId: transactionId,
                distanceKm: distanceKm,
                passengers: passengers,
                departure: departure,
                arrival: arrival,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CarpoolingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({transactionId = false}) {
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
                    if (transactionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.transactionId,
                                referencedTable: $$CarpoolingsTableReferences
                                    ._transactionIdTable(db),
                                referencedColumn: $$CarpoolingsTableReferences
                                    ._transactionIdTable(db)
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

typedef $$CarpoolingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CarpoolingsTable,
      Carpooling,
      $$CarpoolingsTableFilterComposer,
      $$CarpoolingsTableOrderingComposer,
      $$CarpoolingsTableAnnotationComposer,
      $$CarpoolingsTableCreateCompanionBuilder,
      $$CarpoolingsTableUpdateCompanionBuilder,
      (Carpooling, $$CarpoolingsTableReferences),
      Carpooling,
      PrefetchHooks Function({bool transactionId})
    >;
typedef $$FuelAllowancesTableCreateCompanionBuilder =
    FuelAllowancesCompanion Function({
      Value<int> id,
      required int carId,
      Value<String> label,
      required double amount,
      required DateTime firstPayment,
      Value<DateTime?> lastPayment,
    });
typedef $$FuelAllowancesTableUpdateCompanionBuilder =
    FuelAllowancesCompanion Function({
      Value<int> id,
      Value<int> carId,
      Value<String> label,
      Value<double> amount,
      Value<DateTime> firstPayment,
      Value<DateTime?> lastPayment,
    });

final class $$FuelAllowancesTableReferences
    extends BaseReferences<_$AppDatabase, $FuelAllowancesTable, FuelAllowance> {
  $$FuelAllowancesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CarsTable _carIdTable(_$AppDatabase db) => db.cars.createAlias(
    $_aliasNameGenerator(db.fuelAllowances.carId, db.cars.id),
  );

  $$CarsTableProcessedTableManager get carId {
    final $_column = $_itemColumn<int>('car_id')!;

    final manager = $$CarsTableTableManager(
      $_db,
      $_db.cars,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_carIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $FuelAllowanceHistoryTable,
    List<FuelAllowanceHistoryData>
  >
  _fuelAllowanceHistoryRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.fuelAllowanceHistory,
        aliasName: $_aliasNameGenerator(
          db.fuelAllowances.id,
          db.fuelAllowanceHistory.allowanceId,
        ),
      );

  $$FuelAllowanceHistoryTableProcessedTableManager
  get fuelAllowanceHistoryRefs {
    final manager = $$FuelAllowanceHistoryTableTableManager(
      $_db,
      $_db.fuelAllowanceHistory,
    ).filter((f) => f.allowanceId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _fuelAllowanceHistoryRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FuelAllowancesTableFilterComposer
    extends Composer<_$AppDatabase, $FuelAllowancesTable> {
  $$FuelAllowancesTableFilterComposer({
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

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get firstPayment => $composableBuilder(
    column: $table.firstPayment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastPayment => $composableBuilder(
    column: $table.lastPayment,
    builder: (column) => ColumnFilters(column),
  );

  $$CarsTableFilterComposer get carId {
    final $$CarsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.carId,
      referencedTable: $db.cars,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CarsTableFilterComposer(
            $db: $db,
            $table: $db.cars,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> fuelAllowanceHistoryRefs(
    Expression<bool> Function($$FuelAllowanceHistoryTableFilterComposer f) f,
  ) {
    final $$FuelAllowanceHistoryTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fuelAllowanceHistory,
      getReferencedColumn: (t) => t.allowanceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FuelAllowanceHistoryTableFilterComposer(
            $db: $db,
            $table: $db.fuelAllowanceHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FuelAllowancesTableOrderingComposer
    extends Composer<_$AppDatabase, $FuelAllowancesTable> {
  $$FuelAllowancesTableOrderingComposer({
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

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get firstPayment => $composableBuilder(
    column: $table.firstPayment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastPayment => $composableBuilder(
    column: $table.lastPayment,
    builder: (column) => ColumnOrderings(column),
  );

  $$CarsTableOrderingComposer get carId {
    final $$CarsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.carId,
      referencedTable: $db.cars,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CarsTableOrderingComposer(
            $db: $db,
            $table: $db.cars,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FuelAllowancesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FuelAllowancesTable> {
  $$FuelAllowancesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<DateTime> get firstPayment => $composableBuilder(
    column: $table.firstPayment,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastPayment => $composableBuilder(
    column: $table.lastPayment,
    builder: (column) => column,
  );

  $$CarsTableAnnotationComposer get carId {
    final $$CarsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.carId,
      referencedTable: $db.cars,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CarsTableAnnotationComposer(
            $db: $db,
            $table: $db.cars,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> fuelAllowanceHistoryRefs<T extends Object>(
    Expression<T> Function($$FuelAllowanceHistoryTableAnnotationComposer a) f,
  ) {
    final $$FuelAllowanceHistoryTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.fuelAllowanceHistory,
          getReferencedColumn: (t) => t.allowanceId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$FuelAllowanceHistoryTableAnnotationComposer(
                $db: $db,
                $table: $db.fuelAllowanceHistory,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$FuelAllowancesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FuelAllowancesTable,
          FuelAllowance,
          $$FuelAllowancesTableFilterComposer,
          $$FuelAllowancesTableOrderingComposer,
          $$FuelAllowancesTableAnnotationComposer,
          $$FuelAllowancesTableCreateCompanionBuilder,
          $$FuelAllowancesTableUpdateCompanionBuilder,
          (FuelAllowance, $$FuelAllowancesTableReferences),
          FuelAllowance,
          PrefetchHooks Function({bool carId, bool fuelAllowanceHistoryRefs})
        > {
  $$FuelAllowancesTableTableManager(
    _$AppDatabase db,
    $FuelAllowancesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FuelAllowancesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FuelAllowancesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FuelAllowancesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> carId = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<DateTime> firstPayment = const Value.absent(),
                Value<DateTime?> lastPayment = const Value.absent(),
              }) => FuelAllowancesCompanion(
                id: id,
                carId: carId,
                label: label,
                amount: amount,
                firstPayment: firstPayment,
                lastPayment: lastPayment,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int carId,
                Value<String> label = const Value.absent(),
                required double amount,
                required DateTime firstPayment,
                Value<DateTime?> lastPayment = const Value.absent(),
              }) => FuelAllowancesCompanion.insert(
                id: id,
                carId: carId,
                label: label,
                amount: amount,
                firstPayment: firstPayment,
                lastPayment: lastPayment,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$FuelAllowancesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({carId = false, fuelAllowanceHistoryRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (fuelAllowanceHistoryRefs) db.fuelAllowanceHistory,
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
                        if (carId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.carId,
                                    referencedTable:
                                        $$FuelAllowancesTableReferences
                                            ._carIdTable(db),
                                    referencedColumn:
                                        $$FuelAllowancesTableReferences
                                            ._carIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (fuelAllowanceHistoryRefs)
                        await $_getPrefetchedData<
                          FuelAllowance,
                          $FuelAllowancesTable,
                          FuelAllowanceHistoryData
                        >(
                          currentTable: table,
                          referencedTable: $$FuelAllowancesTableReferences
                              ._fuelAllowanceHistoryRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FuelAllowancesTableReferences(
                                db,
                                table,
                                p0,
                              ).fuelAllowanceHistoryRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.allowanceId == item.id,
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

typedef $$FuelAllowancesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FuelAllowancesTable,
      FuelAllowance,
      $$FuelAllowancesTableFilterComposer,
      $$FuelAllowancesTableOrderingComposer,
      $$FuelAllowancesTableAnnotationComposer,
      $$FuelAllowancesTableCreateCompanionBuilder,
      $$FuelAllowancesTableUpdateCompanionBuilder,
      (FuelAllowance, $$FuelAllowancesTableReferences),
      FuelAllowance,
      PrefetchHooks Function({bool carId, bool fuelAllowanceHistoryRefs})
    >;
typedef $$FuelAllowanceHistoryTableCreateCompanionBuilder =
    FuelAllowanceHistoryCompanion Function({
      Value<int> transactionId,
      required int allowanceId,
      required double expectedAmount,
    });
typedef $$FuelAllowanceHistoryTableUpdateCompanionBuilder =
    FuelAllowanceHistoryCompanion Function({
      Value<int> transactionId,
      Value<int> allowanceId,
      Value<double> expectedAmount,
    });

final class $$FuelAllowanceHistoryTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $FuelAllowanceHistoryTable,
          FuelAllowanceHistoryData
        > {
  $$FuelAllowanceHistoryTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TransactionsTable _transactionIdTable(_$AppDatabase db) =>
      db.transactions.createAlias(
        $_aliasNameGenerator(
          db.fuelAllowanceHistory.transactionId,
          db.transactions.id,
        ),
      );

  $$TransactionsTableProcessedTableManager get transactionId {
    final $_column = $_itemColumn<int>('transaction_id')!;

    final manager = $$TransactionsTableTableManager(
      $_db,
      $_db.transactions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_transactionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $FuelAllowancesTable _allowanceIdTable(_$AppDatabase db) =>
      db.fuelAllowances.createAlias(
        $_aliasNameGenerator(
          db.fuelAllowanceHistory.allowanceId,
          db.fuelAllowances.id,
        ),
      );

  $$FuelAllowancesTableProcessedTableManager get allowanceId {
    final $_column = $_itemColumn<int>('allowance_id')!;

    final manager = $$FuelAllowancesTableTableManager(
      $_db,
      $_db.fuelAllowances,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_allowanceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FuelAllowanceHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $FuelAllowanceHistoryTable> {
  $$FuelAllowanceHistoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<double> get expectedAmount => $composableBuilder(
    column: $table.expectedAmount,
    builder: (column) => ColumnFilters(column),
  );

  $$TransactionsTableFilterComposer get transactionId {
    final $$TransactionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableFilterComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FuelAllowancesTableFilterComposer get allowanceId {
    final $$FuelAllowancesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.allowanceId,
      referencedTable: $db.fuelAllowances,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FuelAllowancesTableFilterComposer(
            $db: $db,
            $table: $db.fuelAllowances,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FuelAllowanceHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $FuelAllowanceHistoryTable> {
  $$FuelAllowanceHistoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<double> get expectedAmount => $composableBuilder(
    column: $table.expectedAmount,
    builder: (column) => ColumnOrderings(column),
  );

  $$TransactionsTableOrderingComposer get transactionId {
    final $$TransactionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableOrderingComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FuelAllowancesTableOrderingComposer get allowanceId {
    final $$FuelAllowancesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.allowanceId,
      referencedTable: $db.fuelAllowances,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FuelAllowancesTableOrderingComposer(
            $db: $db,
            $table: $db.fuelAllowances,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FuelAllowanceHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $FuelAllowanceHistoryTable> {
  $$FuelAllowanceHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<double> get expectedAmount => $composableBuilder(
    column: $table.expectedAmount,
    builder: (column) => column,
  );

  $$TransactionsTableAnnotationComposer get transactionId {
    final $$TransactionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableAnnotationComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FuelAllowancesTableAnnotationComposer get allowanceId {
    final $$FuelAllowancesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.allowanceId,
      referencedTable: $db.fuelAllowances,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FuelAllowancesTableAnnotationComposer(
            $db: $db,
            $table: $db.fuelAllowances,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FuelAllowanceHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FuelAllowanceHistoryTable,
          FuelAllowanceHistoryData,
          $$FuelAllowanceHistoryTableFilterComposer,
          $$FuelAllowanceHistoryTableOrderingComposer,
          $$FuelAllowanceHistoryTableAnnotationComposer,
          $$FuelAllowanceHistoryTableCreateCompanionBuilder,
          $$FuelAllowanceHistoryTableUpdateCompanionBuilder,
          (FuelAllowanceHistoryData, $$FuelAllowanceHistoryTableReferences),
          FuelAllowanceHistoryData,
          PrefetchHooks Function({bool transactionId, bool allowanceId})
        > {
  $$FuelAllowanceHistoryTableTableManager(
    _$AppDatabase db,
    $FuelAllowanceHistoryTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FuelAllowanceHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FuelAllowanceHistoryTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$FuelAllowanceHistoryTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> transactionId = const Value.absent(),
                Value<int> allowanceId = const Value.absent(),
                Value<double> expectedAmount = const Value.absent(),
              }) => FuelAllowanceHistoryCompanion(
                transactionId: transactionId,
                allowanceId: allowanceId,
                expectedAmount: expectedAmount,
              ),
          createCompanionCallback:
              ({
                Value<int> transactionId = const Value.absent(),
                required int allowanceId,
                required double expectedAmount,
              }) => FuelAllowanceHistoryCompanion.insert(
                transactionId: transactionId,
                allowanceId: allowanceId,
                expectedAmount: expectedAmount,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$FuelAllowanceHistoryTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({transactionId = false, allowanceId = false}) {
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
                        if (transactionId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.transactionId,
                                    referencedTable:
                                        $$FuelAllowanceHistoryTableReferences
                                            ._transactionIdTable(db),
                                    referencedColumn:
                                        $$FuelAllowanceHistoryTableReferences
                                            ._transactionIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (allowanceId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.allowanceId,
                                    referencedTable:
                                        $$FuelAllowanceHistoryTableReferences
                                            ._allowanceIdTable(db),
                                    referencedColumn:
                                        $$FuelAllowanceHistoryTableReferences
                                            ._allowanceIdTable(db)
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

typedef $$FuelAllowanceHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FuelAllowanceHistoryTable,
      FuelAllowanceHistoryData,
      $$FuelAllowanceHistoryTableFilterComposer,
      $$FuelAllowanceHistoryTableOrderingComposer,
      $$FuelAllowanceHistoryTableAnnotationComposer,
      $$FuelAllowanceHistoryTableCreateCompanionBuilder,
      $$FuelAllowanceHistoryTableUpdateCompanionBuilder,
      (FuelAllowanceHistoryData, $$FuelAllowanceHistoryTableReferences),
      FuelAllowanceHistoryData,
      PrefetchHooks Function({bool transactionId, bool allowanceId})
    >;
typedef $$BonusesTableCreateCompanionBuilder =
    BonusesCompanion Function({
      Value<int> transactionId,
      required String title,
      Value<String> description,
    });
typedef $$BonusesTableUpdateCompanionBuilder =
    BonusesCompanion Function({
      Value<int> transactionId,
      Value<String> title,
      Value<String> description,
    });

final class $$BonusesTableReferences
    extends BaseReferences<_$AppDatabase, $BonusesTable, BonusData> {
  $$BonusesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TransactionsTable _transactionIdTable(_$AppDatabase db) =>
      db.transactions.createAlias(
        $_aliasNameGenerator(db.bonuses.transactionId, db.transactions.id),
      );

  $$TransactionsTableProcessedTableManager get transactionId {
    final $_column = $_itemColumn<int>('transaction_id')!;

    final manager = $$TransactionsTableTableManager(
      $_db,
      $_db.transactions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_transactionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BonusesTableFilterComposer
    extends Composer<_$AppDatabase, $BonusesTable> {
  $$BonusesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  $$TransactionsTableFilterComposer get transactionId {
    final $$TransactionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableFilterComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BonusesTableOrderingComposer
    extends Composer<_$AppDatabase, $BonusesTable> {
  $$BonusesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  $$TransactionsTableOrderingComposer get transactionId {
    final $$TransactionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableOrderingComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BonusesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BonusesTable> {
  $$BonusesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  $$TransactionsTableAnnotationComposer get transactionId {
    final $$TransactionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableAnnotationComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BonusesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BonusesTable,
          BonusData,
          $$BonusesTableFilterComposer,
          $$BonusesTableOrderingComposer,
          $$BonusesTableAnnotationComposer,
          $$BonusesTableCreateCompanionBuilder,
          $$BonusesTableUpdateCompanionBuilder,
          (BonusData, $$BonusesTableReferences),
          BonusData,
          PrefetchHooks Function({bool transactionId})
        > {
  $$BonusesTableTableManager(_$AppDatabase db, $BonusesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BonusesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BonusesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BonusesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> transactionId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> description = const Value.absent(),
              }) => BonusesCompanion(
                transactionId: transactionId,
                title: title,
                description: description,
              ),
          createCompanionCallback:
              ({
                Value<int> transactionId = const Value.absent(),
                required String title,
                Value<String> description = const Value.absent(),
              }) => BonusesCompanion.insert(
                transactionId: transactionId,
                title: title,
                description: description,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$BonusesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({transactionId = false}) {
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
                    if (transactionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.transactionId,
                                referencedTable: $$BonusesTableReferences
                                    ._transactionIdTable(db),
                                referencedColumn: $$BonusesTableReferences
                                    ._transactionIdTable(db)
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

typedef $$BonusesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BonusesTable,
      BonusData,
      $$BonusesTableFilterComposer,
      $$BonusesTableOrderingComposer,
      $$BonusesTableAnnotationComposer,
      $$BonusesTableCreateCompanionBuilder,
      $$BonusesTableUpdateCompanionBuilder,
      (BonusData, $$BonusesTableReferences),
      BonusData,
      PrefetchHooks Function({bool transactionId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CarsTableTableManager get cars => $$CarsTableTableManager(_db, _db.cars);
  $$TransactionsTableTableManager get transactions =>
      $$TransactionsTableTableManager(_db, _db.transactions);
  $$FuelHistoryTableTableManager get fuelHistory =>
      $$FuelHistoryTableTableManager(_db, _db.fuelHistory);
  $$MaintenancesTableTableManager get maintenances =>
      $$MaintenancesTableTableManager(_db, _db.maintenances);
  $$MetadatasTableTableManager get metadatas =>
      $$MetadatasTableTableManager(_db, _db.metadatas);
  $$InsuranceTableTableManager get insurance =>
      $$InsuranceTableTableManager(_db, _db.insurance);
  $$InsuranceHistoryTableTableManager get insuranceHistory =>
      $$InsuranceHistoryTableTableManager(_db, _db.insuranceHistory);
  $$AttachmentsTableTableManager get attachments =>
      $$AttachmentsTableTableManager(_db, _db.attachments);
  $$RepairsTableTableManager get repairs =>
      $$RepairsTableTableManager(_db, _db.repairs);
  $$RepairItemsTableTableManager get repairItems =>
      $$RepairItemsTableTableManager(_db, _db.repairItems);
  $$CarpoolingsTableTableManager get carpoolings =>
      $$CarpoolingsTableTableManager(_db, _db.carpoolings);
  $$FuelAllowancesTableTableManager get fuelAllowances =>
      $$FuelAllowancesTableTableManager(_db, _db.fuelAllowances);
  $$FuelAllowanceHistoryTableTableManager get fuelAllowanceHistory =>
      $$FuelAllowanceHistoryTableTableManager(_db, _db.fuelAllowanceHistory);
  $$BonusesTableTableManager get bonuses =>
      $$BonusesTableTableManager(_db, _db.bonuses);
}
