import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:vpn_app/Constant.dart';
import 'package:vpn_app/Controller/Helpers/Pref.dart';
import 'package:vpn_app/Controller/services/vpn_engine.dart';
import 'package:vpn_app/Models/vpn.dart';
import 'package:vpn_app/Models/vpn_Configuration.dart';

class HomeProvider extends ChangeNotifier {
  Vpn vpn = Pref.vpn;
  var vpnState = VpnEngine.vpnDisconnected;
  // Vpn? _vpn;

  // Vpn? get vpn => _vpn;

  // connectToVpn(context) async {
  //   if (vpn.OpenVPNConfigDataBase64.isEmpty) {
  //     return;
  //   } else if (vpnState == VpnEngine.vpnDisconnected) {
  //     final data = Base64Decoder().convert(vpn.OpenVPNConfigDataBase64);
  //     final config = Utf8Decoder().convert(data);
  //     final vpnConfig = VpnConfig(
  //         country: vpn.CountryLong,
  //         username: 'vpn',
  //         password: 'vpn',
  //         config: config);
  //     await VpnEngine.startVpn(vpnConfig);
  //     notifyListeners();
  //   }
  //   else{
  //     VpnEngine.stopVpn();
  //     notifyListeners();
  //   }
  // }

  Future<void> connectToVpn(BuildContext context) async {
    // Check whether a VPN server has been selected
    // final selectedVpn = vpn;
    //
    // if (selectedVpn == null) {
    //   debugPrint('Please select a VPN server first.');
    //   return;
    // }
    //
    // if (selectedVpn.OpenVPNConfigDataBase64.isEmpty) {
    //   debugPrint('VPN configuration is empty.');
    //   return;
    // }
    //
    // if (vpnState == VpnEngine.vpnDisconnected) {
    //   final data = Base64Decoder()
    //       .convert(selectedVpn.OpenVPNConfigDataBase64);
    //
    //   final config = Utf8Decoder().convert(data);
    //
    //   final vpnConfig = VpnConfig(
    //     country: selectedVpn.CountryLong,
    //     username: 'vpn',
    //     password: 'vpn',
    //     config: config,
    //   );
    //
    //   await VpnEngine.startVpn(vpnConfig);
    //   notifyListeners();
    // } else {
    //   await VpnEngine.stopVpn();
    //   notifyListeners();
    // }
    try {
      debugPrint('Starting VPN connection...');

      final data = Base64Decoder().convert(vpn.OpenVPNConfigDataBase64);
      final config = Utf8Decoder().convert(data);

      debugPrint('Decoded config length: ${config.length}');

      final vpnConfig = VpnConfig(
        country: vpn.CountryLong,
        username: 'vpn',
        password: 'vpn',
        config: config,
      );

      await VpnEngine.startVpn(vpnConfig);

      debugPrint('VPN start command executed.');
    } catch (e, stackTrace) {
      debugPrint('VPN connection error: $e');
      debugPrint('$stackTrace');
    }
  }

  void changevpnState(vpnV) {
    vpnState = vpnV;
    notifyListeners();
  }

  // void setVpn(Vpn selectedVpn) {
  //   _vpn = selectedVpn;
  //   notifyListeners();
  // }
  void setVpn(Vpn selectedVpn) {
    vpn = selectedVpn;

    Pref.vpn = selectedVpn;

    debugPrint('Selected country: ${vpn.CountryLong}');
    debugPrint('Selected IP: ${vpn.IP}');
    debugPrint(
      'Config length: ${vpn.OpenVPNConfigDataBase64.length}',
    );

    notifyListeners();
  }

  String get getButtonText {
    switch (vpnState) {
      case VpnEngine.vpnDisconnected:
        return 'Tap to Connect';
      case VpnEngine.vpnConnected:
        return '  Disconnect  ';
      default:
        return '  Connecting...  ';
    }
  }

  List<Color> get getButtonColor {
    switch (vpnState) {
      case VpnEngine.vpnDisconnected:
        return [blue, gradientblue];

      case VpnEngine.vpnConnected:
        return [green, gradientgreen, gradientgreen];

      default:
        return [yellow, gradientyellow, gradientyellow];
    }
  }

  Color get getBoxShadowColor {
    switch (vpnState) {
      case VpnEngine.vpnDisconnected:
        return blue;

      case VpnEngine.vpnConnected:
        return green;

      default:
        return yellow;
    }
  }

  List<Color> get getGradientDarkColor {
    switch (vpnState) {
      case VpnEngine.vpnDisconnected:
        return [lightblue.withOpacity(.04), lightgradientblue.withOpacity(.03)];
      case VpnEngine.vpnConnected:
        return [
          lightgreen.withOpacity(.04),
          lightGradientgreen.withOpacity(.03)
        ];
      default:
        return [
          lightyellow.withOpacity(.04),
          lightGradientyellow.withOpacity(.03)
        ];
    }
  }

  List<Color> get getGradientWhiteColor {
    switch (vpnState) {
      case VpnEngine.vpnDisconnected:
        return [lightblue.withOpacity(.08), lightgradientblue.withOpacity(.08)];
      case VpnEngine.vpnConnected:
        return [
          lightgreen.withOpacity(.08),
          lightGradientgreen.withOpacity(.08)
        ];
      default:
        return [
          lightyellow.withOpacity(.08),
          lightGradientyellow.withOpacity(.08)
        ];
    }
  }
}
