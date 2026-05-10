
import 'package:car_manager/database.dart';
import 'package:drift/drift.dart';

Future<void> gen_db_test(AppDatabase db) async {

  const Map<String, dynamic> testData = {
    "car": {
        "id": 1,
        "licensePlate": "AA-123-AA",
        "brand": "Opel",
        "model": "Corsa D",
        "year": 2011,
        "fuelCapacity": 45.0,
        "fuelType": "diesel"
    },

    "transactions": [
      { "id": 1, "date": "2024-11-03T08:20:00", "price": 58.50, "category": "fuel",        "kilometers": 147200 },
      { "id": 2, "date": "2024-11-18T17:45:00", "price": 320.0, "category": "maintenance", "kilometers": 148020 },
      { "id": 3, "date": "2024-12-01T09:10:00", "price": 56.80, "category": "fuel",        "kilometers": 148950 },
      { "id": 4, "date": "2024-12-19T11:30:00", "price": 57.20, "category": "fuel",        "kilometers": 149780 },
      { "id": 5, "date": "2025-01-07T08:55:00", "price": 59.10, "category": "fuel",        "kilometers": 150600 },
      { "id": 6, "date": "2025-01-24T16:20:00", "price": 57.90, "category": "fuel",        "kilometers": 151450 },
      { "id": 7, "date": "2025-02-08T10:00:00", "price": 58.40, "category": "fuel",        "kilometers": 152280 },
      { "id": 8, "date": "2025-02-14T09:30:00", "price": 85.0,  "category": "maintenance", "kilometers": 152500 },
      { "id": 9, "date": "2025-02-26T14:15:00", "price": 56.60, "category": "fuel",        "kilometers": 153100 },
      { "id": 10, "date": "2025-03-12T08:40:00", "price": 57.80, "category": "fuel",        "kilometers": 153940 },
      { "id": 11, "date": "2025-03-28T17:00:00", "price": 58.20, "category": "fuel",        "kilometers": 154780 },
      { "id": 12, "date": "2025-04-10T09:20:00", "price": 56.90, "category": "fuel",        "kilometers": 155600 },
      { "id": 13, "date": "2025-04-25T11:10:00", "price": 450.0, "category": "maintenance", "kilometers": 156200 },
      { "id": 14, "date": "2025-05-03T08:30:00", "price": 57.50, "category": "fuel",        "kilometers": 156800 },
      { "id": 15, "date": "2025-05-19T16:45:00", "price": 58.00, "category": "fuel",        "kilometers": 157650 },
      { "id": 16, "date": "2025-06-04T09:00:00", "price": 57.30, "category": "fuel",        "kilometers": 158500 },
      { "id": 17, "date": "2025-06-21T10:30:00", "price": 58.70, "category": "fuel",        "kilometers": 159350 },
      { "id": 18, "date": "2025-07-05T08:15:00", "price": 59.20, "category": "fuel",        "kilometers": 160200 },
      { "id": 19, "date": "2025-07-10T14:00:00", "price": 120.0, "category": "maintenance", "kilometers": 160400 },
      { "id": 20, "date": "2025-07-22T17:30:00", "price": 57.80, "category": "fuel",        "kilometers": 161050 },
      { "id": 21, "date": "2025-08-06T09:45:00", "price": 58.10, "category": "fuel",        "kilometers": 161900 },
      { "id": 22, "date": "2025-08-22T11:20:00", "price": 57.60, "category": "fuel",        "kilometers": 162750 },
      { "id": 23, "date": "2025-09-05T08:30:00", "price": 58.30, "category": "fuel",        "kilometers": 163600 },
      { "id": 24, "date": "2025-09-20T16:15:00", "price": 390.0, "category": "maintenance", "kilometers": 164200 },
      { "id": 25, "date": "2025-09-24T09:10:00", "price": 57.40, "category": "fuel",        "kilometers": 164450 },
      { "id": 26, "date": "2025-10-09T08:50:00", "price": 56.80, "category": "fuel",        "kilometers": 165300 },
      { "id": 27, "date": "2025-10-25T17:00:00", "price": 57.90, "category": "fuel",        "kilometers": 166150 },
      { "id": 28, "date": "2025-11-08T09:20:00", "price": 58.50, "category": "fuel",        "kilometers": 167000 },
      { "id": 29, "date": "2025-11-14T10:00:00", "price": 75.0,  "category": "maintenance", "kilometers": 167200 },
      { "id": 30, "date": "2025-11-26T16:40:00", "price": 57.20, "category": "fuel",        "kilometers": 167850 },
      { "id": 31, "date": "2025-12-11T08:30:00", "price": 58.00, "category": "fuel",        "kilometers": 168700 },
      { "id": 32, "date": "2025-12-27T11:15:00", "price": 57.60, "category": "fuel",        "kilometers": 169550 },
      { "id": 33, "date": "2026-01-10T09:00:00", "price": 58.80, "category": "fuel",        "kilometers": 170400 },
      { "id": 34, "date": "2026-01-22T14:30:00", "price": 480.0, "category": "maintenance", "kilometers": 170900 },
      { "id": 35, "date": "2026-01-28T08:45:00", "price": 57.50, "category": "fuel",        "kilometers": 171250 },
      { "id": 36, "date": "2026-02-12T16:20:00", "price": 58.10, "category": "fuel",        "kilometers": 172100 },
      { "id": 37, "date": "2026-02-27T09:30:00", "price": 57.30, "category": "fuel",        "kilometers": 172950 },
      { "id": 38, "date": "2026-03-13T08:10:00", "price": 58.60, "category": "fuel",        "kilometers": 173800 },
      { "id": 39, "date": "2026-03-20T11:00:00", "price": 95.0,  "category": "maintenance", "kilometers": 174100 },
      { "id": 40, "date": "2026-03-29T17:15:00", "price": 57.80, "category": "fuel",        "kilometers": 174650 },
      { "id": 41, "date": "2026-04-14T09:40:00", "price": 58.20, "category": "fuel",        "kilometers": 175500 },
      { "id": 42, "date": "2026-04-29T16:00:00", "price": 57.70, "category": "fuel",        "kilometers": 176350 },
      { "id": 43, "date": "2026-05-08T08:20:00", "price": 58.40, "category": "fuel",        "kilometers": 177050 }
    ],

    "fuelHistory": [
      { "transactionId": 1,  "fuelAmount": 38.2, "tankFull": true  },
      { "transactionId": 3,  "fuelAmount": 37.1, "tankFull": true  },
      { "transactionId": 4,  "fuelAmount": 37.5, "tankFull": true  },
      { "transactionId": 5,  "fuelAmount": 38.6, "tankFull": true  },
      { "transactionId": 6,  "fuelAmount": 37.8, "tankFull": true  },
      { "transactionId": 7,  "fuelAmount": 38.1, "tankFull": true  },
      { "transactionId": 9,  "fuelAmount": 36.9, "tankFull": true  },
      { "transactionId": 10, "fuelAmount": 37.7, "tankFull": true  },
      { "transactionId": 11, "fuelAmount": 38.0, "tankFull": true  },
      { "transactionId": 12, "fuelAmount": 37.2, "tankFull": false },
      { "transactionId": 14, "fuelAmount": 37.6, "tankFull": true  },
      { "transactionId": 15, "fuelAmount": 37.9, "tankFull": true  },
      { "transactionId": 16, "fuelAmount": 37.4, "tankFull": true  },
      { "transactionId": 17, "fuelAmount": 38.3, "tankFull": true  },
      { "transactionId": 18, "fuelAmount": 38.7, "tankFull": true  },
      { "transactionId": 20, "fuelAmount": 37.5, "tankFull": true  },
      { "transactionId": 21, "fuelAmount": 37.9, "tankFull": true  },
      { "transactionId": 22, "fuelAmount": 37.6, "tankFull": true  },
      { "transactionId": 23, "fuelAmount": 38.0, "tankFull": true  },
      { "transactionId": 25, "fuelAmount": 37.3, "tankFull": false },
      { "transactionId": 26, "fuelAmount": 37.1, "tankFull": true  },
      { "transactionId": 27, "fuelAmount": 37.8, "tankFull": true  },
      { "transactionId": 28, "fuelAmount": 38.2, "tankFull": true  },
      { "transactionId": 30, "fuelAmount": 37.4, "tankFull": true  },
      { "transactionId": 31, "fuelAmount": 37.7, "tankFull": true  },
      { "transactionId": 32, "fuelAmount": 37.5, "tankFull": true  },
      { "transactionId": 33, "fuelAmount": 38.4, "tankFull": true  },
      { "transactionId": 35, "fuelAmount": 37.2, "tankFull": true  },
      { "transactionId": 36, "fuelAmount": 37.8, "tankFull": true  },
      { "transactionId": 37, "fuelAmount": 37.3, "tankFull": true  },
      { "transactionId": 38, "fuelAmount": 38.1, "tankFull": true  },
      { "transactionId": 40, "fuelAmount": 37.6, "tankFull": true  },
      { "transactionId": 41, "fuelAmount": 37.9, "tankFull": true  },
      { "transactionId": 42, "fuelAmount": 37.5, "tankFull": true  },
      { "transactionId": 43, "fuelAmount": 38.0, "tankFull": true  }
    ],
    "maintenances": [
      { "transactionId": 2,  "type": "vidange",           "nextReminderDate": "2025-11-18", "nextReminderMileage": 158000 },
      { "transactionId": 8,  "type": "courroie_accessoire","nextReminderDate": null,         "nextReminderMileage": null   },
      { "transactionId": 13, "type": "embrayage",          "nextReminderDate": null,         "nextReminderMileage": null   },
      { "transactionId": 19, "type": "climatisation",      "nextReminderDate": "2027-07-10", "nextReminderMileage": null   },
      { "transactionId": 24, "type": "vidange",            "nextReminderDate": "2026-09-20", "nextReminderMileage": 174000 },
      { "transactionId": 29, "type": "freins",             "nextReminderDate": null,         "nextReminderMileage": 177000 },
      { "transactionId": 34, "type": "courroie_distribution","nextReminderDate": null,       "nextReminderMileage": 180000 },
      { "transactionId": 39, "type": "filtres",            "nextReminderDate": "2027-03-20", "nextReminderMileage": 184000 }
    ]
  };

  final carId = await db.into(db.cars).insert(CarsCompanion(
    licensePlate: Value(testData['car']['licensePlate'] as String),
    brand: Value(testData['car']['brand'] as String),
    model: Value(testData['car']['model'] as String),
    year: Value(testData['car']['year'] as int?),
    fuelCapacity: Value(testData['car']['fuelCapacity'] as double),
    fuelType: Value(testData['car']['fuelType'] as String)
  ));

  for (var tx in testData['transactions'] as List) {
    final transactionId = await db.into(db.transactions).insert(TransactionsCompanion(
      carId: Value(carId),
      date: Value(DateTime.parse(tx['date'] as String)),
      price: Value(tx['price'] as double),
      category: Value(tx['category'] as String),
      kilometers: Value(tx['kilometers'] as int?)
    ));

    if (tx['category'] == 'fuel') {
      final fuelData = (testData['fuelHistory'] as List).firstWhere((f) => f['transactionId'] == tx['id']);
      await db.into(db.fuelHistory).insert(FuelHistoryCompanion(
        transactionId: Value(transactionId),
        fuelAmount: Value(fuelData['fuelAmount'] as double),
        tankFull: Value(fuelData['tankFull'] as bool)
      ));
    } else if (tx['category'] == 'maintenance') {
      final maintenanceData = (testData['maintenances'] as List).firstWhere((m) => m['transactionId'] == tx['id']);
      await db.into(db.maintenances).insert(MaintenancesCompanion(
        transactionId: Value(transactionId),
        type: Value(maintenanceData['type'] as String),
        nextReminderDate: Value(maintenanceData['nextReminderDate'] != null ? DateTime.parse(maintenanceData['nextReminderDate'] as String) : null),
        nextReminderMileage: Value(maintenanceData['nextReminderMileage'] as int?)
      ));
    }
  }
}
