import 'dart:convert';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:vpn_app/Constant.dart';
import 'package:vpn_app/Controller/Helpers/Pref.dart';
import 'package:vpn_app/Controller/services/vpn_engine.dart';
import 'package:vpn_app/Models/vpn.dart';
import 'package:vpn_app/Models/vpn_Configuration.dart';

class HomeProvider extends ChangeNotifier {
  Vpn vpn = Pref.vpn;
  var vpnState = VpnEngine.vpnDisconnected;
  late final StreamSubscription<String> _stageSubscription;
  bool _commandInProgress = false;

  HomeProvider() {
    _stageSubscription = VpnEngine.vpnStageSnapshot().listen(
      changevpnState,
      onError: (Object error) => debugPrint('VPN status error: $error'),
    );
  }

  @override
  void dispose() {
    _stageSubscription.cancel();
    super.dispose();
  }

  bool get canConnect => vpnState == VpnEngine.vpnDisconnected ||
      vpnState == VpnEngine.vpnDenied ||
      vpnState == VpnEngine.vpnNoConnection;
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
    if (_commandInProgress) return;
    if (vpnState != VpnEngine.vpnConnected && !canConnect) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please wait for the connection attempt to finish.')),
      );
      return;
    }

    if (vpnState != VpnEngine.vpnConnected && vpn.OpenVPNConfigDataBase64.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a VPN server first.')),
      );
      return;
    }

    _commandInProgress = true;
    try {
      if (vpnState == VpnEngine.vpnConnected) {
        await VpnEngine.stopVpn();
        return;
      }

      final data = Base64Decoder().convert(vpn.OpenVPNConfigDataBase64);
      final config = Utf8Decoder().convert(data);

      final vpnConfig = VpnConfig(
        country: vpn.CountryLong,
        username: 'vpn',
        password: 'vpn',
        config: config,
      );

      await VpnEngine.startVpn(vpnConfig);
    } catch (e, stackTrace) {
      debugPrint('VPN connection error: $e');
      debugPrint('$stackTrace');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('VPN operation failed. Please try again or choose another server.')),
        );
      }
    } finally {
      _commandInProgress = false;
    }
  }

  void changevpnState(String vpnV) {
    if (vpnState == vpnV) return;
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
      case VpnEngine.vpnDenied:
      case VpnEngine.vpnNoConnection:
        return 'Tap to Connect';
      case VpnEngine.vpnConnected:
        return 'Tap to Disconnect';
      default:
        return 'Connecting...';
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
