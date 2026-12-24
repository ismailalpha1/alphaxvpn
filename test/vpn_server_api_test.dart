import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:vpn_app/Controller/Api/apis.dart';
import 'package:vpn_app/Controller/Helpers/Pref.dart';
import 'package:vpn_app/Controller/LocationProvider.dart';
import 'package:vpn_app/Models/vpn.dart';

const sample = '*vpn_servers\r\n'
    '#HostName,IP,Score,Ping,Speed,CountryLong,CountryShort,OpenVPN_ConfigData_Base64\r\n'
    'server,192.0.2.1,100,20,1000,Japan,JP,Y2xpZW50\r\n'
    'unusable,192.0.2.2,90,30,500,Japan,JP,\r\n'
    '*\r\n';

void main() {
  late Directory directory;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('vpn_server_test');
    Hive.init(directory.path);
    Pref.box = await Hive.openBox('data');
  });

  tearDown(() async {
    await Hive.close();
    await directory.delete(recursive: true);
  });

  test('fetches and caches usable servers from one VPN Gate request', () async {
    var requests = 0;
    final servers = await http.runWithClient(
      () => Api.getVpnServers(),
      () => MockClient((request) async {
        requests++;
        expect(request.url.host, 'www.vpngate.net');
        return http.Response(sample, 200);
      }),
    );

    expect(requests, 1);
    expect(servers, hasLength(1));
    expect(servers.single.CountryLong, 'Japan');
    expect(servers.single.OpenVPNConfigDataBase64, 'Y2xpZW50');
    expect(Pref.vpnList.single.IP, '192.0.2.1');
  });

  test('rejects invalid responses rather than caching an empty list', () async {
    expect(
      () => Api.parseVpnServers('*vpn_servers\r\n#unexpected\r\nvalue\r\n'),
      throwsFormatException,
    );
    expect(Pref.vpnList, isEmpty);
  });

  test('maps HTTPS IP lookup response to network details', () async {
    final details = await http.runWithClient(
      () => Api.getIPDetails(),
      () => MockClient((request) async {
        expect(request.url.scheme, 'https');
        return http.Response(
          '{"success":true,"ip":"192.0.2.1","country":"Japan",'
          '"latitude":1,"longitude":2,"connection":{"isp":"Example"},'
          '"timezone":{"id":"Asia/Tokyo"}}',
          200,
        );
      }),
    );
    expect(details?.query, '192.0.2.1');
    expect(details?.isp, 'Example');
    expect(details?.timezone, 'Asia/Tokyo');
  });

  test('failed refresh keeps cached servers and exposes an error', () async {
    Pref.vpnList = [
      Vpn.fromJson({
        'CountryLong': 'Japan',
        'OpenVPNConfigDataBase64': 'Y2xpZW50',
      }),
    ];
    final provider = LocationProvider();
    await http.runWithClient(
      provider.getVpnData,
      () => MockClient((_) async => http.Response('unavailable', 503)),
    );
    expect(provider.vpnList, hasLength(1));
    expect(provider.countrylist, ['Japan']);
    expect(provider.isLoading, isFalse);
    expect(provider.error, contains('cached'));
    provider.dispose();
  });

  test(
    'VPN Gate returns usable servers',
    () async {
      final servers = await Api.getVpnServers();
      expect(servers, isNotEmpty);
      expect(servers.every((server) => server.OpenVPNConfigDataBase64.isNotEmpty), isTrue);
    },
    skip: Platform.environment['VPN_GATE_LIVE_TEST'] != '1',
    timeout: const Timeout(Duration(seconds: 120)),
  );
}
