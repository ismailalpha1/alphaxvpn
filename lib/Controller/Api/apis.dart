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
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:vpn_app/Controller/Helpers/Pref.dart';
import 'package:vpn_app/Models/vpn.dart';
import 'package:vpn_app/Models/NetworkDetails.dart';

class Api {
  // Primary backend server
  // Set with --dart-define=BACKEND_URL=https://your-host/api/vpn-servers (localhost is unreachable from a device)
  static const String _backendUrl =
      String.fromEnvironment('BACKEND_URL');

  // Fallback to direct VPNGate API
  static const String _fallbackUrl = 'https://www.vpngate.net/api/iphone/';

  // Retry configuration
  static const Duration _requestTimeout = Duration(seconds: 90);

  /// Fetch CSV data with automatic fallback to direct API
  static Future<String> _fetchRawData() async {
    if (_backendUrl.isNotEmpty) {
      try {
        final uri = Uri.parse(_backendUrl);
        if (uri.scheme != 'https' || uri.host.isEmpty) {
          throw const FormatException('Backend URL must use HTTPS');
        }
        final response = await http.get(uri).timeout(_requestTimeout);
        if (response.statusCode == 200 && response.body.isNotEmpty) {
          _parseCsvData(response.body);
          return response.body;
        }
        throw Exception('Backend returned status ${response.statusCode}');
      } catch (error) {
        log('VPN backend unavailable; trying VPN Gate', error: error);
      }
    }
    final response =
        await http.get(Uri.parse(_fallbackUrl)).timeout(_requestTimeout);
    if (response.statusCode != 200 || response.body.isEmpty) {
      throw Exception('VPN Gate returned status ${response.statusCode}');
    }
    return response.body;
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
    final headers = rows.first.map((value) => value.toString().trim()).toSet();
    if (!headers.containsAll({'CountryLong', 'CountryShort', 'OpenVPN_ConfigData_Base64'})) {
      throw const FormatException('Invalid VPN server list');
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
    final rawData = await _fetchRawData();
    final vpnList = parseVpnServers(rawData);
    Pref.vpnList = vpnList;
    return vpnList;
  }

  @visibleForTesting
  static List<Vpn> parseVpnServers(String rawData) {
    final List<Vpn> vpnList = [];

    try {
      final rows = _parseCsvData(rawData);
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

        final vpn = Vpn.fromJson(server);
        if (vpn.CountryLong.isNotEmpty && vpn.OpenVPNConfigDataBase64.isNotEmpty) {
          vpnList.add(vpn);
        }
      }

      if (vpnList.isEmpty) {
        throw Exception('No usable VPN servers found');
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
        Uri.parse('https://ipwho.is/'),
      ).timeout(const Duration(seconds: 20));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);

        if (data['success'] != true) return null;

        return NetworkDetial.fromJson({
          'status': 'success',
          'country': data['country'] ?? '',
          'countryCode': data['country_code'] ?? '',
          'region': data['region_code'] ?? '',
          'regionName': data['region'] ?? '',
          'city': data['city'] ?? '',
          'zip': data['postal'] ?? '',
          'lat': data['latitude'] ?? 0,
          'lon': data['longitude'] ?? 0,
          'timezone': data['timezone']?['id'] ?? '',
          'isp': data['connection']?['isp'] ?? '',
          'query': data['ip'] ?? '',
        });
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