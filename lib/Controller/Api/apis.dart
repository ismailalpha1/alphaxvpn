// import 'dart:developer';
// import 'package:csv/csv.dart';
// import 'package:http/http.dart';
// import 'package:vpn_app/Models/vpn.dart';
//
// class Api {
//   static Future<List<Vpn>> getVpnServers() async {
//     final List<Vpn> vpnList = [];
//     try {
//       final response = await get(
//           Uri.parse('https://www.vpngate.net/api/iphone/'));
//       final csvString = response.body.split("#")[1].replaceAll("*", "");
//       List<List<dynamic>> csvlist = const CsvToListConverter().convert(
//           csvString);
//       // log(response.body);
//       final header = csvlist[0];
//       Map<String, dynamic> tempJson = {};
//
//       for (int i = 1; i < header.length; ++i) {
//         for (int j = 0; j < header.length; ++j) {
//           tempJson.addAll({header[j].toString(): csvlist[i][j]});
//         }
//         vpnList.add(Vpn.fromJson(tempJson));
//       }
//       log(vpnList.first.HostName);
//     } catch (e) {
//       print(e.toString());
//     }
//     return vpnList;
//   }
//
//   static Future<List<String>> getCountries() async {
//     List<String> countries = [];
//     try {
//       final response = await get(
//           Uri.parse('https://www.vpngate.net/api/iphone/'));
//
//       if (response.statusCode == 200) {
//         List<String> lines = response.body.split('\n');
//         print(lines);
//
//         Set<String> uniqueCountries = {};
//
//         for (int i = 2; i < lines.length; i++) {
//           List<String> serverInfo = lines[i].split(',');
//           if (serverInfo.length > 7) {
//             uniqueCountries.add(serverInfo[5]);
//           }
//         }
//
//         countries = uniqueCountries.toList();
//         print(countries);
//       } else {
//         print("Error: Unable to fetch data. Status code: ${response}");
//       }
//     } catch (e) {
//       print("Error: $e");
//     }
//     return countries;
//   }
//
//   ///Flag List
//   static Future<List<String>> getCountriesFlags() async {
//     List<String> flags = [];
//     try {
//       final response = await get(
//           Uri.parse('https://www.vpngate.net/api/iphone/'));
//
//       if (response.statusCode == 200) {
//         List<String> lines = response.body.split('\n');
//         print(lines);
//
//         Set<String> uniqueCountries = {};
//
//         for (int i = 2; i < lines.length; i++) {
//           List<String> serverInfo = lines[i].split(',');
//           if (serverInfo.length > 6) {
//             uniqueCountries.add(serverInfo[6]);
//           }
//         }
//
//         flags = uniqueCountries.toList();
//         print(flags);
//       } else {
//         print("Error: Unable to fetch data. Status code: ${response}");
//       }
//     } catch (e) {
//       print("Error: $e");
//     }
//     return flags;
//   }
// }


import 'dart:convert';
import 'dart:developer';

import 'package:csv/csv.dart';
import 'package:http/http.dart' as http;
import 'package:vpn_app/Controller/Helpers/Pref.dart';
import 'package:vpn_app/Models/vpn.dart';
import 'package:vpn_app/Models/NetworkDetails.dart';

class Api {
  // Primary backend server
  static const String _backendUrl = 'http://localhost:5000/api/vpn-servers';

  // Fallback to direct VPNGate API
  static const String _fallbackUrl = 'https://www.vpngate.net/api/iphone/';

  // Retry configuration
  static const int _maxRetries = 2;
  static const Duration _retryDelay = Duration(seconds: 2);

  /// Fetch CSV data with automatic fallback to direct API
  static Future<String> _fetchRawData({int retryCount = 0}) async {
    try {
      // Try backend server first
      log('Attempting to fetch from backend server...');
      final response = await http
          .get(Uri.parse(_backendUrl))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200 && response.body.isNotEmpty) {
        log('Successfully fetched from backend server');
        return response.body;
      }

      throw Exception('Backend returned status ${response.statusCode}');
    } catch (backendError) {
      log('Backend error: $backendError');

      // Fallback to direct VPNGate API
      if (retryCount < _maxRetries) {
        log('Retrying with fallback API (attempt ${retryCount + 1}/$_maxRetries)...');
        await Future.delayed(_retryDelay);

        try {
          final fallbackResponse = await http
              .get(Uri.parse(_fallbackUrl))
              .timeout(const Duration(seconds: 20));

          if (fallbackResponse.statusCode == 200) {
            log('Successfully fetched from fallback API');
            return fallbackResponse.body;
          }

          throw Exception('Fallback returned status ${fallbackResponse.statusCode}');
        } catch (fallbackError) {
          log('Fallback error: $fallbackError');

          // Retry if attempts remain
          if (retryCount + 1 < _maxRetries) {
            return _fetchRawData(retryCount: retryCount + 1);
          }
          rethrow;
        }
      }

      rethrow;
    }
  }

  /// Parse CSV data from raw response
  static List<List<dynamic>> _parseCsvData(String rawData) {
    // VPN Gate data starts after the # header marker
    final marker = rawData.indexOf('#');

    if (marker == -1) {
      throw Exception('Invalid VPN Gate CSV response format');
    }

    final csvString = rawData
        .substring(marker + 1)
        .replaceAll('*', '')
        .trim();

    final rows = const CsvToListConverter(
      shouldParseNumbers: false,
    ).convert(csvString);

    if (rows.length < 2) {
      throw Exception('No VPN servers found in response');
    }

    return rows;
  }

  // Fetch and parse the VPN Gate CSV with retry and fallback logic.
  static Future<List<List<dynamic>>> _fetchCsv() async {
    final rawData = await _fetchRawData();
    return _parseCsvData(rawData);
  }

  // Get all VPN servers.
  static Future<List<Vpn>> getVpnServers() async {
    final List<Vpn> vpnList = [];

    try {
      final rows = await _fetchCsv();
      final headers = rows.first
          .map((value) => value.toString().trim())
          .toList();

      for (int i = 1; i < rows.length; i++) {
        final row = rows[i];

        if (row.length < headers.length) continue;

        final Map<String, dynamic> server = {};

        for (int j = 0; j < headers.length; j++) {
          server[headers[j]] = row[j];
        }

        vpnList.add(Vpn.fromJson(server));
      }

      log('Loaded ${vpnList.length} VPN servers');
    } catch (e, stackTrace) {
      log(
        'Failed to load VPN servers',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
    if(vpnList.isNotEmpty) {
      Pref.vpnList = vpnList;
    }
    return vpnList;
  }

  // Get unique country names.
  static Future<List<String>> getCountries() async {
    final rows = await _fetchCsv();

    final headers = rows.first
        .map((value) => value.toString().trim())
        .toList();

    final countryIndex = headers.indexOf('CountryLong');

    if (countryIndex == -1) {
      throw Exception('CountryLong column not found');
    }

    final countries = <String>{};

    for (int i = 1; i < rows.length; i++) {
      final row = rows[i];

      if (row.length <= countryIndex) continue;

      final country = row[countryIndex].toString().trim();

      if (country.isNotEmpty) {
        countries.add(country);
      }
    }

    final result = countries.toList()..sort();
    return result;
  }

  // Get the flag emoji for each unique country.
  static Future<List<String>> getCountriesFlags() async {
    final rows = await _fetchCsv();

    final headers = rows.first
        .map((value) => value.toString().trim())
        .toList();

    final countryIndex = headers.indexOf('CountryLong');
    final codeIndex = headers.indexOf('CountryShort');

    if (countryIndex == -1 || codeIndex == -1) {
      throw Exception('Country columns not found');
    }

    final countries = <String, String>{};

    for (int i = 1; i < rows.length; i++) {
      final row = rows[i];

      if (row.length <= countryIndex ||
          row.length <= codeIndex) {
        continue;
      }

      final country = row[countryIndex].toString().trim();
      final code = row[codeIndex].toString().trim().toUpperCase();

      if (country.isNotEmpty && code.length == 2) {
        countries[country] = _countryFlag(code);
      }
    }

    final sortedCountries = countries.keys.toList()..sort();

    return sortedCountries
        .map((country) => countries[country]!)
        .toList();
  }

  static String _countryFlag(String code) {
    return String.fromCharCodes(
      code.codeUnits.map((c) => c + 127397),
    );
  }
  static Future<NetworkDetial?> getIPDetails() async {
    try {
      final res = await http.get(
        Uri.parse('http://ip-api.com/json/'),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);

        return NetworkDetial.fromJson(data);
      } else {
        print('API Error: ${res.statusCode}');
        return null;
      }
    } catch (e) {
      print('getIPDetails Error: $e');
      return null;
    }
  }
}