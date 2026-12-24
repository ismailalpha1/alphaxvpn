import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:provider/provider.dart';
import 'package:vpn_app/Controller/Helpers/Pref.dart';
import 'package:vpn_app/Controller/HomeProvider.dart';
import 'package:vpn_app/Models/vpn.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const stageChannel = MethodChannel('vpnStage');
  const controlChannel = MethodChannel('vpnControl');
  late Directory directory;
  final calls = <String>[];

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('vpn_connection_test');
    Hive.init(directory.path);
    Pref.box = await Hive.openBox('data');
    Pref.vpn = Vpn.fromJson({
      'CountryLong': 'Japan',
      'OpenVPNConfigDataBase64': base64Encode(utf8.encode('client')),
    });
    calls.clear();
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(stageChannel, (_) async => null);
    messenger.setMockMethodCallHandler(controlChannel, (call) async {
      calls.add(call.method);
      return null;
    });
  });

  tearDown(() async {
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(stageChannel, null);
    messenger.setMockMethodCallHandler(controlChannel, null);
    await Hive.close();
    await directory.delete(recursive: true);
  });

  testWidgets('button starts and then stops after native connected event', (tester) async {
    final home = HomeProvider();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: home,
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => home.connectToVpn(context),
                child: Text(context.watch<HomeProvider>().getButtonText),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Tap to Connect'));
    await tester.pump();
    expect(calls, ['start']);

    await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .handlePlatformMessage(
          'vpnStage',
          const StandardMethodCodec().encodeSuccessEnvelope('connected'),
          (_) {},
        );
    await tester.pump();
    await tester.tap(find.text('Tap to Disconnect'));
    await tester.pump();
    expect(calls, ['start', 'stop']);

    await tester.pumpWidget(const SizedBox.shrink());
    home.dispose();
  });
}
