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
  @override
  List<GeneratedColumn> get $columns => [transactionId, fuelAmount, tankFull];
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
  const FuelHistoryData({
    required this.transactionId,
    required this.fuelAmount,
    required this.tankFull,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['transaction_id'] = Variable<int>(transactionId);
    map['fuel_amount'] = Variable<double>(fuelAmount);
    map['tank_full'] = Variable<bool>(tankFull);
    return map;
  }

  FuelHistoryCompanion toCompanion(bool nullToAbsent) {
    return FuelHistoryCompanion(
      transactionId: Value(transactionId),
      fuelAmount: Value(fuelAmount),
      tankFull: Value(tankFull),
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
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'transactionId': serializer.toJson<int>(transactionId),
      'fuelAmount': serializer.toJson<double>(fuelAmount),
      'tankFull': serializer.toJson<bool>(tankFull),
    };
  }

  FuelHistoryData copyWith({
    int? transactionId,
    double? fuelAmount,
    bool? tankFull,
  }) => FuelHistoryData(
    transactionId: transactionId ?? this.transactionId,
    fuelAmount: fuelAmount ?? this.fuelAmount,
    tankFull: tankFull ?? this.tankFull,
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
    );
  }

  @override
  String toString() {
    return (StringBuffer('FuelHistoryData(')
          ..write('transactionId: $transactionId, ')
          ..write('fuelAmount: $fuelAmount, ')
          ..write('tankFull: $tankFull')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(transactionId, fuelAmount, tankFull);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FuelHistoryData &&
          other.transactionId == this.transactionId &&
          other.fuelAmount == this.fuelAmount &&
          other.tankFull == this.tankFull);
}

class FuelHistoryCompanion extends UpdateCompanion<FuelHistoryData> {
  final Value<int> transactionId;
  final Value<double> fuelAmount;
  final Value<bool> tankFull;
  const FuelHistoryCompanion({
    this.transactionId = const Value.absent(),
    this.fuelAmount = const Value.absent(),
    this.tankFull = const Value.absent(),
  });
  FuelHistoryCompanion.insert({
    this.transactionId = const Value.absent(),
    required double fuelAmount,
    required bool tankFull,
  }) : fuelAmount = Value(fuelAmount),
       tankFull = Value(tankFull);
  static Insertable<FuelHistoryData> custom({
    Expression<int>? transactionId,
    Expression<double>? fuelAmount,
    Expression<bool>? tankFull,
  }) {
    return RawValuesInsertable({
      if (transactionId != null) 'transaction_id': transactionId,
      if (fuelAmount != null) 'fuel_amount': fuelAmount,
      if (tankFull != null) 'tank_full': tankFull,
    });
  }

  FuelHistoryCompanion copyWith({
    Value<int>? transactionId,
    Value<double>? fuelAmount,
    Value<bool>? tankFull,
  }) {
    return FuelHistoryCompanion(
      transactionId: transactionId ?? this.transactionId,
      fuelAmount: fuelAmount ?? this.fuelAmount,
      tankFull: tankFull ?? this.tankFull,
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
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FuelHistoryCompanion(')
          ..write('transactionId: $transactionId, ')
          ..write('fuelAmount: $fuelAmount, ')
          ..write('tankFull: $tankFull')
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

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CarsTable cars = $CarsTable(this);
  late final $TransactionsTable transactions = $TransactionsTable(this);
  late final $FuelHistoryTable fuelHistory = $FuelHistoryTable(this);
  late final $MaintenancesTable maintenances = $MaintenancesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    cars,
    transactions,
    fuelHistory,
    maintenances,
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
          PrefetchHooks Function({bool transactionsRefs})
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
          prefetchHooksCallback: ({transactionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (transactionsRefs) db.transactions],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (transactionsRefs)
                    await $_getPrefetchedData<Car, $CarsTable, Transaction>(
                      currentTable: table,
                      referencedTable: $$CarsTableReferences
                          ._transactionsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CarsTableReferences(db, table, p0).transactionsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.carId == item.id),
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
      PrefetchHooks Function({bool transactionsRefs})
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
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (fuelHistoryRefs) db.fuelHistory,
                    if (maintenancesRefs) db.maintenances,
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
      })
    >;
typedef $$FuelHistoryTableCreateCompanionBuilder =
    FuelHistoryCompanion Function({
      Value<int> transactionId,
      required double fuelAmount,
      required bool tankFull,
    });
typedef $$FuelHistoryTableUpdateCompanionBuilder =
    FuelHistoryCompanion Function({
      Value<int> transactionId,
      Value<double> fuelAmount,
      Value<bool> tankFull,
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
              }) => FuelHistoryCompanion(
                transactionId: transactionId,
                fuelAmount: fuelAmount,
                tankFull: tankFull,
              ),
          createCompanionCallback:
              ({
                Value<int> transactionId = const Value.absent(),
                required double fuelAmount,
                required bool tankFull,
              }) => FuelHistoryCompanion.insert(
                transactionId: transactionId,
                fuelAmount: fuelAmount,
                tankFull: tankFull,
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
}
