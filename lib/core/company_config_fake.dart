import 'company_config.dart';

class CompanyConfigFakeApi {
  static Future<CompanyConfig> fetch(String companyCode) async {
    await Future.delayed(const Duration(milliseconds: 400));

    final code = companyCode.trim().toUpperCase();

    final Map<String, Map<String, dynamic>> fakeDb = {
      // ✅ Your test company code (so Fare Meter shows on Driver Home)
      "CAB001": {
        "companyCode": "CAB001",
        "fareMeterEnabled": true,
        "pickupDropoffRadiusMeters": 120,
        "schoolRunEnabled": true,
        "fareMeterBaseFare": 50.0,
        "fareMeterPerKm": 14.0,
        "fareMeterPerMinute": 3.0,
        "fareMeterMinimum": 60.0,
        "dispatcherPhone": "+923001234567",
      },

      // Existing examples
      "ABC": {
        "companyCode": "ABC",
        "fareMeterEnabled": true,
        "pickupDropoffRadiusMeters": 120,
        "schoolRunEnabled": true,
        "fareMeterBaseFare": 40.0,
        "fareMeterPerKm": 12.0,
        "fareMeterPerMinute": 2.5,
        "fareMeterMinimum": 45.0,
        "dispatcherPhone": "+447000000123",
      },
      "XYZ": {
        "companyCode": "XYZ",
        "fareMeterEnabled": false,
        "pickupDropoffRadiusMeters": 150,
        "schoolRunEnabled": false,
        "fareMeterBaseFare": 0.0,
        "fareMeterPerKm": 0.0,
        "fareMeterPerMinute": 0.0,
        "fareMeterMinimum": 0.0,
        "dispatcherPhone": "+15551234567",
      },
    };

    final json = fakeDb[code] ??
        {
          "companyCode": code,
          "fareMeterEnabled": false,
          "pickupDropoffRadiusMeters": 120,
          "schoolRunEnabled": false,
        };

    return CompanyConfig.fromJson(json);
  }
}
