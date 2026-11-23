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
  List<String> _countrylist = Pref.getStoredCountries();
  List<String> _flaglist = Pref.getStoredCountryFlags();

  bool _isLoading = false;
  String? _error;

  List<Vpn> get vpnList => _vpnList;
  List<String> get countrylist => _countrylist;
  List<String> get flaglist => _flaglist;

  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> getVpnData() async {
    _isLoading = true;
    _vpnList.clear();
    _vpnList = await Api.getVpnServers();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> getCountriesData() async {
    if (_isLoading) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final countries = await Api.getCountries();
      final flags = await Api.getCountriesFlags();

      _countrylist = countries;
      _flaglist = flags;
    } catch (e) {
      _error = 'Failed to load VPN servers: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
