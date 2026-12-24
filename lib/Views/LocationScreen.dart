// // import 'package:flutter/material.dart';
// // import 'package:lottie/lottie.dart';
// // import 'package:vpn_app/Controller/Api/apis.dart';
// // import 'package:vpn_app/Controller/LocationProvider.dart';
// // import 'package:vpn_app/Views/CustomWidget/alertBox.dart';
// // import 'package:provider/provider.dart';
// // import '../Constant.dart';
// //
// // class LocationScreen extends StatefulWidget {
// //   const LocationScreen({super.key});
// //
// //   @override
// //   State<LocationScreen> createState() => LocationScreenState();
// // }
// //
// // class LocationScreenState extends State<LocationScreen> {
// //
// //   List<String> flags = [];
// //   List<String> countries = [];
// //   @override
// //   void initState() {
// //     // Api.getVpnServers();
// //     super.initState();
// //     gettingServers();
// //   }
// //
// //   void gettingServers() async {
// //     final locationprovider = Provider.of<LocationProvider>(context);
// //     await locationprovider.getCountriesData();
// //
// //     if(mounted){
// //       setState(() {
// //         countries = locationprovider.countrylist;
// //         flags = locationprovider.flaglist;
// //       });
// //     }
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     final locationProvider = Provider.of<LocationProvider>(context);
// //     return Scaffold(
// //         appBar: AppBar(
// //           title: Text(
// //             'Vpn Servers',
// //             style: boldStyle,
// //           ),
// //           leading: IconButton(
// //               onPressed: () {
// //                 Navigator.pop(context);
// //               },
// //               icon: Icon(
// //                 Icons.arrow_back,
// //                 color: Colors.white,
// //               )),
// //           elevation: 0,
// //         ),
// //       body: locationProvider.isLoading
// //           ? loadingWidget()
// //           : locationProvider.countrylist.isEmpty
// //           ? VPNNotFound()
// //           : serverData(),
// //     );
// //   }
// //   ///For Showing Server Data
// //   // serverData(){
// //   //   final locationProvider = Provider.of<LocationProvider>(context);
// //   //   return ListView.builder(
// //   //     itemBuilder: (con,index){
// //   //       return Text(
// //   //         locationProvider.countrylist[index]
// //   //       );
// //   //   },
// //   //   itemCount: countries.length,);
// //   // }
// //   Widget serverData() {
// //     final locationProvider = Provider.of<LocationProvider>(context);
// //
// //     return ListView.builder(
// //       itemCount: locationProvider.countrylist.length,
// //       itemBuilder: (context, index) {
// //         return ListTile(
// //           leading: Text(
// //             index < locationProvider.flaglist.length
// //                 ? locationProvider.flaglist[index]
// //                 : '🌐',
// //             style: const TextStyle(fontSize: 24),
// //           ),
// //           title: Text(locationProvider.countrylist[index]),
// //         );
// //       },
// //     );
// //   }
// //
// //   ///Loading Widget
// //   loadingWidget() {
// //     return SizedBox(
// //       width: double.infinity,
// //       height: double.infinity,
// //       child: Column(
// //         mainAxisAlignment: MainAxisAlignment.center,
// //         children: [
// //           LottieBuilder.asset(
// //             'assets/animation/loading.json',
// //             width: 220,
// //
// //           ),
// //           Text('Loading Vpns', style: boldStyle,)
// //         ],
// //       ),
// //     );
// //   }
// //
// //   VPNNotFound(){
// //     return AlertBox(text: 'Sorry, VPNs Not Found!');
// //   }
// // }
//
// import 'package:flutter/material.dart';
// import 'package:lottie/lottie.dart';
// import 'package:provider/provider.dart';
//
// import 'package:vpn_app/Controller/LocationProvider.dart';
// import 'package:vpn_app/Models/vpn.dart';
// import 'package:vpn_app/Views/CustomWidget/LocationCard.dart';
// import 'package:vpn_app/Views/CustomWidget/VpnCard.dart';
// import 'package:vpn_app/Views/CustomWidget/alertBox.dart';
// import '../Constant.dart';
//
// class LocationScreen extends StatefulWidget {
//   const LocationScreen({super.key});
//
//   @override
//   State<LocationScreen> createState() => LocationScreenState();
// }
//
// class LocationScreenState extends State<LocationScreen> {
//   List<String> flags = [];
//   List<String> countries = [];
//   String? selectedCountry;
//   String? expandedCountry;
//   @override
//   void initState() {
//     super.initState();
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (!mounted) return;
//
//       context.read<LocationProvider>().getCountriesData();
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final provider = context.watch<LocationProvider>();
//
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('VPN Servers', style: boldStyle),
//         leading: IconButton(
//           onPressed: () => Navigator.pop(context),
//           icon: const Icon(
//             Icons.arrow_back,
//             color: Colors.white,
//           ),
//         ),
//         elevation: 0,
//       ),
//       body: provider.isLoading
//           ? loadingWidget()
//           : provider.error != null
//               ? Center(child: Text(provider.error!))
//               : provider.countrylist.isEmpty
//                   ? VPNNotFound()
//                   : serverData(provider),
//     );
//   }
//
//   // Widget serverData(LocationProvider provider) {
//   //   return ListView.builder(
//   //     itemCount: provider.countrylist.length,
//   //     itemBuilder: (context, index) {
//   //       return ListTile(
//   //         leading: Text(
//   //           index < provider.flaglist.length ? provider.flaglist[index] : '🌐',
//   //           style: const TextStyle(
//   //             fontSize: 24,
//   //             color: Colors.white,
//   //           ),
//   //         ),
//   //         title: Text(
//   //           provider.countrylist[index],
//   //           style: const TextStyle(
//   //             fontSize: 24,
//   //             color: Colors.white,
//   //           ),
//   //         ),
//   //         trailing: const Icon(
//   //           Icons.chevron_right,
//   //           color: Colors.white,
//   //         ),
//   //         onTap: () {
//   //           // TODO: Select a VPN server for this country.
//   //         },
//   //       );
//   //     },
//   //   );
//   // }
//   void gettingServers() async {
//     final locationprovider = Provider.of<LocationProvider>(context);
//     await locationprovider.getCountriesData();
//     await locationprovider.getVpnData();
//
//     if (mounted) {
//       setState(() {
//         countries = locationprovider.countrylist;
//         flags = locationprovider.flaglist;
//         servers = locationprovider.vpnList;
//       });
//     }
//   }
//
//   serverData(context) {
//     ///!!!!
//     final locationProvider = Provider.of<LocationProvider>(context);
//     return ListView.builder(
//         padding: EdgeInsets.only(top: 4.0),
//         shrinkWrap: true,
//         itemCount: countries.length,
//         itemBuilder: (con, index) {
//           final country = countries[index];
//           final flag = flags[index];
//           return LocationCard(
//               countryName: locationProvider.countrylist[index],
//               flag: locationProvider.flaglist[index],
//               tap: (istap) {
//                 setState(() {
//                   if (expandedCountry == locationProvider.countrylist[index]) {
//                     expandedCountry = null;
//                     istap = false;
//                     servers = locationProvider.vpnList;
//                   } else {
//                     expandedCountry = locationProvider.countrylist[index];
//                     istap = true;
//                     servers = serversForSelectedCountry(
//                         locationProvider.countrylist[index]);
//                   }
//                 });
//               },
//               server: locationProvider.vpnList.isEmpty
//                   ? [CircularProgressIndicator()]
//                   : servers.asMap().entries.map((MapEntry<int, Vpn> entry) {
//                       return VpnCard(
//                         vpn: entry.value,
//                       );
//                     }).toList(),
//               isExpanded:
//                   locationProvider.countrylist[index] == expandedCountry);
//         },
//         itemCount: 1);
//   }
//
//   Widget loadingWidget() {
//     return SizedBox.expand(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           LottieBuilder.asset(
//             'assets/animation/loading.json',
//             width: 220,
//           ),
//           Text('Loading VPNs', style: boldStyle),
//         ],
//       ),
//     );
//   }
//
//   Widget VPNNotFound() {
//     return const AlertBox(
//       text: 'Sorry, VPNs Not Found!',
//     );
//   }
//
//   List<Vpn> serversForSelectedCountry(String country) {
//     final locationProvider = Provider.of<LocationProvider>(context);
//     List<Vpn> data = locationProvider.vpnList;
//     List<Vpn> myservers = data.where(
//         (server) => server.countryLong.toLowerCase() == country.toLowerCase());
//     return myservers;
//   }
// }


import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';

import 'package:vpn_app/Controller/LocationProvider.dart';
import 'package:vpn_app/Models/vpn.dart';
import 'package:vpn_app/Views/CustomWidget/LocationCard.dart';
import 'package:vpn_app/Views/CustomWidget/VpnCard.dart';
import 'package:vpn_app/Views/CustomWidget/alertBox.dart';

import '../Constant.dart';

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => LocationScreenState();
}

class LocationScreenState extends State<LocationScreen> {
  String? expandedCountry;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      final provider = context.read<LocationProvider>();

      await provider.getVpnData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LocationProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text('VPN Servers', style: boldStyle),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.white,
          ),
        ),
        elevation: 0,
      ),
      body: provider.isLoading
          ? loadingWidget()
          : Column(
              children: [
                if (provider.error != null)
                  ListTile(
                    title: Text(provider.error!, style: const TextStyle(color: Colors.white)),
                    trailing: TextButton(
                      onPressed: provider.getVpnData,
                      child: const Text('Retry'),
                    ),
                  ),
                Expanded(
                  child: provider.countrylist.isEmpty
                      ? VPNNotFound()
                      : serverData(provider),
                ),
              ],
            ),
    );
  }

  Widget serverData(LocationProvider provider) {
    return ListView.builder(
      padding: const EdgeInsets.only(top: 4),
      itemCount: provider.countrylist.length,
      itemBuilder: (context, index) {
        final country = provider.countrylist[index];
        //
        // final flag = index < provider.flaglist.length
        //     ? provider.flaglist[index]
        //     : '';
        //
        // final isExpanded = expandedCountry == country;
        //
        // final countryServers = provider.vpnList
        //     .where(
        //       (vpn) =>
        //   vpn.CountryLong.trim().toLowerCase() ==
        //       country.trim().toLowerCase(),
        // )
        //     .toList();
        final isExpanded = expandedCountry == country;

        final countryServers = provider.vpnList
            .where(
              (vpn) =>
          vpn.CountryLong.trim().toLowerCase() ==
              country.trim().toLowerCase(),
        )
            .toList();

        final flag = countryServers.isNotEmpty
            ? countryServers.first.CountryShort.trim().toLowerCase()
            : '';

        return LocationCard(
          countryName: country,
          flag: flag,
          isExpanded: isExpanded,
          tap: (expanded) {
            setState(() {
              expandedCountry = expanded ? country : null;
            });
          },
          server: countryServers.isEmpty
              ? [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'No servers available for this country.',
                style: TextStyle(color: Colors.white70),
              ),
            ),
          ]
              : countryServers.map((vpn) {
            return VpnCard(vpn: vpn);
          }).toList(),
        );
      },
    );
  }

  Widget loadingWidget() {
    return SizedBox.expand(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          LottieBuilder.asset(
            'assets/animation/loading.json',
            width: 220,
          ),
          Text('Loading VPNs', style: boldStyle),
        ],
      ),
    );
  }

  Widget VPNNotFound() {
    return const AlertBox(
      text: 'Sorry, VPNs Not Found!',
    );
  }
}
