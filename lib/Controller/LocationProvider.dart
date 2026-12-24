// import 'package:flutter/cupertino.dart';
// import 'package:vpn_app/Controller/Api/apis.dart';
// import 'package:vpn_app/Models/vpn.dart';
//
// class LocationProvider extends ChangeNotifier{
//   List<Vpn> _vpnList = [];
//   bool _isLoading = false;
//
//   List<Vpn> get vpnList => _vpnList;
//   bool get isLoading => _isLoading;
//
//   List<String> _countrylist = [];
//   List<String> _flaglist = [];
//
//   List<String> get countrylist => _countrylist;
//   List<String> get flaglist => _flaglist;
//
//   Future<void> getCountriesData() async {
//     _isLoading = true;
//     _countrylist.clear();
//     _flaglist.clear();
//     _countrylist = await Api.getCountries();
//     _flaglist = await Api.getCountriesFlags();
//     _isLoading = false;
//     notifyListeners();
//   }
// }


import 'package:flutter/foundation.dart';
import 'package:vpn_app/Controller/Api/apis.dart';
import 'package:vpn_app/Controller/Helpers/Pref.dart';
import 'package:vpn_app/Models/vpn.dart';

class LocationProvider extends ChangeNotifier {
  List<Vpn> _vpnList = Pref.vpnList;
  bool _isLoading = false;
  String? _error;

  List<Vpn> get vpnList => _vpnList;
  List<String> get countrylist =>
      (_vpnList.map((vpn) => vpn.CountryLong).where((country) => country.isNotEmpty).toSet().toList()
        ..sort());

  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> getVpnData() async {
    if (_isLoading) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _vpnList = await Api.getVpnServers();
    } catch (e) {
      debugPrint('Failed to load VPN servers: $e');
      _error = _vpnList.isEmpty
          ? 'Could not load VPN servers. Check your internet connection and try again.'
          : 'Could not refresh servers. Showing cached servers, which may be offline.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
