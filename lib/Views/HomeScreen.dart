import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vpn_app/Constant.dart';
import 'package:vpn_app/Controller/HomeProvider.dart';
import 'package:vpn_app/Controller/services/vpn_engine.dart';
import 'package:vpn_app/Models/vpn_status.dart';
import 'package:vpn_app/Views/CustomWidget/CountDownTimer.dart';
import 'package:vpn_app/Views/CustomWidget/homeCard.dart';
import 'package:vpn_app/Views/IPDetailsScreen.dart';
import 'package:vpn_app/Views/LocationScreen.dart';
import 'package:vpn_app/Views/SideNavigationBar.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  TextStyle? get logoText => null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      extendBodyBehindAppBar: true,
      backgroundColor: primarycolor,
      drawer: Container(
        width: 240,
        color: Colors.transparent,
        child: SideNavigationBar(),
      ),
      appBar: AppBar(
        elevation: 0,
        title: Text(
          ' AlphaX Vpn'.toUpperCase(),
          style: logoText?.copyWith(
            fontSize: 22,
            color: Theme.of(context).appBarTheme.foregroundColor,
          ),
        ),
        leading: Builder(
            builder: (context) => IconButton(
                  icon: Icon(
                    Icons.menu,
                    color: Colors.white,
                    size: 26,
                  ),
                  onPressed: () {
                    Scaffold.of(context).openDrawer();
                  },
                )),
        actions: [
          IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (BuildContext context) => LocationScreen(),
                  ),
                );
              },
              icon: Icon(CupertinoIcons.globe, color: Colors.white, size: 28))
        ],
      ),
      body: Container(
          width: MediaQuery.of(context).size.width,
          child: Column(
            children: [
              SizedBox(
                height: 10,
              ),

              ///Connect Btn
              Expanded(flex: 5, child: VpnConnectButton(context)),

              ///StatusLabel
              Expanded(flex: 1, child: ConnectionStatusLabel()),

              ///Timer
              Expanded(
                flex: 1,
                child: CountDownTimer(
                  startTimer: context.watch<HomeProvider>().vpnState ==
                      VpnEngine.vpnConnected,
                ),
              ),

              ///VPN Details
              Expanded(flex: 5, child: ConnectedVpnDetails(context)),
            ],
          )),
    );
  }

  //Vpn Connect button
  Widget VpnConnectButton(BuildContext context) {
    final homeProvider = Provider.of<HomeProvider>(context);
    return Semantics(
        button: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(100),
          onTap: () async {
            await homeProvider.connectToVpn(context);
          },
          child: Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                    begin: FractionalOffset.topRight,
                    end: FractionalOffset.bottomLeft,
                    colors: homeProvider.getGradientDarkColor),
                boxShadow: [
                  BoxShadow(
                    color: homeProvider.getBoxShadowColor.withOpacity(0.08),
                    spreadRadius: 5,
                    blurRadius: 7,
                    offset: Offset(0, 3),
                  ),
                ]),
            child: Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                      begin: FractionalOffset.topRight,
                      end: FractionalOffset.bottomLeft,
                      colors: homeProvider.getButtonColor),
                  boxShadow: [
                    BoxShadow(
                      color: homeProvider.getBoxShadowColor.withOpacity(0.1),
                      spreadRadius: 5,
                      blurRadius: 7,
                      offset: Offset(0, 3),
                    ),
                  ]),
              child: Container(
                decoration: BoxDecoration(shape: BoxShape.circle, color: white),
                height: 120,
                width: 120,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.power_settings_new,
                      size: 28,
                      color: homeProvider.vpnState == VpnEngine.vpnConnected
                          ? green
                          : homeProvider.vpnState == VpnEngine.vpnDisconnected
                              ? blue
                              : yellow,
                    ),
                    SizedBox(
                      height: 4,
                    ),
                    Text(
                      homeProvider.getButtonText,
                      style: greyStyle,
                      textAlign: TextAlign.center,
                    )
                  ],
                ),
              ),
            ),
          ),
        ));
  }

  ///Connection Status Label
  Widget ConnectionStatusLabel() {
    return Consumer<HomeProvider>(
      builder: (context, homeProvider, child) {
        String statusText;
        Color statusColor;

        switch (homeProvider.vpnState) {
          case VpnEngine.vpnConnected:
            statusText = 'Connected';
            statusColor = green;
            break;
          case VpnEngine.vpnDisconnected:
            statusText = 'Disconnected';
            statusColor = Iconbluecolor;
            break;
          case VpnEngine.vpnDenied:
            statusText = 'Permission denied';
            statusColor = Iconbluecolor;
            break;
          case VpnEngine.vpnNoConnection:
            statusText = 'No network';
            statusColor = Iconbluecolor;
            break;
          default:
            statusText = 'Connecting...';
            statusColor = yellow;
        }

        return Container(
          height: 50,
          decoration: BoxDecoration(
            color: statusColor,
            borderRadius: BorderRadius.circular(25),
          ),
          margin: EdgeInsets.symmetric(horizontal: 70, vertical: 5),
          child: Center(
            child: Text(
              statusText,
              style: boldStyle,
            ),
          ),
        );
      },
    );
  }

  // Widget ConnectedVpnDetails(context) {
  //   final homeProvider = Provider.of<HomeProvider>(context);
  //   return Column(
  //     children: [
  //       Expanded(
  //         child: Row(
  //           mainAxisAlignment: MainAxisAlignment.spaceAround,
  //           children: [
  //             ///Country flag
  //             Expanded(
  //               child: HomeCard(
  //                 title: homeProvider.vpn.CountryLong.isEmpty
  //                 ? 'Country'
  //                 : homeProvider.vpn.CountryLong,
  //                 subtitle: 'Free',
  //                 icon: Icons.vpn_lock_rounded,
  //                 image: homeProvider.vpn.CountryLong.isEmpty
  //                     ? null
  //                     : 'assets/flags/${homeProvider.vpn.CountryShort.toLowerCase()}.png',
  //               ),
  //             ),
  //             Expanded(
  //                 child: HomeCard(
  //                     title: homeProvider.vpn.CountryLong.isEmpty
  //                     ? '100 ms'
  //                     : '${homeProvider.vpn.Ping} ms',
  //                     subtitle: 'Ping',
  //                     icon: CupertinoIcons.chart_bar_alt_fill))
  //           ],
  //         ),
  //       ),
  //       Expanded(
  //         child:
  //           StreamBuilder<VpnStatus?>(
  //             initialData: VpnStatus(),
  //             stream: VpnEngine.vpnStatusSnapshot(),
  //             builder: (context,snapshot){
  //               final byteIn = (snapshot.data?.byteIn)??0;
  //               final byteOut = (snapshot.data?.byteOut)??0;
  //               return Row(
  //                 mainAxisAlignment: MainAxisAlignment.spaceAround,
  //                 children: [
  //                   ///Country flag
  //                   Expanded(
  //                     child: HomeCard(
  //                       title: byteIn==0?'0 kbps':'$byteIn kbps',
  //                       subtitle: 'Download',
  //                       icon: Icons.arrow_downward_rounded,
  //                     ),
  //                   ),
  //                   Expanded(
  //                       child: HomeCard(
  //                           title: byteOut==0?'0 kbps':'$byteOut kbps',
  //                           subtitle: 'Upload',
  //                           icon: Icons.arrow_upward_rounded))
  //                 ],
  //               );
  //   })
  //
  //       )
  //     ],
  //   );
  // }
  Widget ConnectedVpnDetails(BuildContext context) {
    final homeProvider = Provider.of<HomeProvider>(context);

    final vpn = homeProvider.vpn;

    final countryLong = vpn?.CountryLong ?? '';
    final countryShort = vpn?.CountryShort ?? '';
    final ping = vpn?.Ping ?? 100;

    return Column(
      children: [
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Expanded(
                  child: GestureDetector(
                onTap: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: ((context) => IPDetailsScreen())));
                },
                child: HomeCard(
                  title: countryLong.isEmpty ? 'Country' : countryLong,
                  subtitle: 'Free',
                  icon: Icons.vpn_lock_rounded,
                  image: countryShort.isEmpty
                      ? null
                      : 'assets/flags/${countryShort.toLowerCase()}.png',
                ),
              )),
              Expanded(
                child: HomeCard(
                  title: countryLong.isEmpty ? '100 ms' : '$ping ms',
                  subtitle: 'Ping',
                  icon: CupertinoIcons.chart_bar_alt_fill,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<VpnStatus?>(
            initialData: VpnStatus(),
            stream: VpnEngine.vpnStatusSnapshot(),
            builder: (context, snapshot) {
              final byteIn = snapshot.data?.byteIn ?? 0;
              final byteOut = snapshot.data?.byteOut ?? 0;

              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Expanded(
                    child: HomeCard(
                      title: '$byteIn kbps',
                      subtitle: 'Download',
                      icon: Icons.arrow_downward_rounded,
                    ),
                  ),
                  Expanded(
                    child: HomeCard(
                      title: '$byteOut kbps',
                      subtitle: 'Upload',
                      icon: Icons.arrow_upward_rounded,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
