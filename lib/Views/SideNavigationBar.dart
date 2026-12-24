import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rating_dialog/rating_dialog.dart';
import 'package:share_plus/share_plus.dart';
import 'package:store_redirect/store_redirect.dart';
import 'package:vpn_app/Constant.dart';
import 'package:vpn_app/Controller/services/vpn_engine.dart';
import 'package:vpn_app/Views/CustomWidget/SideNavigationItem.dart';
import 'package:vpn_app/Views/IPDetailsScreen.dart';
import 'package:vpn_app/Views/LocationScreen.dart';

class SideNavigationBar extends StatefulWidget {
  const SideNavigationBar({super.key});

  @override
  State<SideNavigationBar> createState() => _SideNavigationBarState();
}

class _SideNavigationBarState extends State<SideNavigationBar> {
  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: primarycolor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      child: ListView(
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 35.0),
            child: Container(
              height: 120,
              width: 240,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SvgPicture.asset('assets/images/logo.svg',
                      width: 70, height: 70),
                  SizedBox(height: 10),
                  Text(
                    'AlphaX'.toUpperCase(),
                    style: logoText.copyWith(fontSize: 20, color: white),
                  )
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 15),
            child: Divider(
              color: Colors.grey,
              thickness: 0.8,
            ),
          ),
          SizedBox(height: 20),
          SideNavigationItem(
              icon: CupertinoIcons.info_circle,
              title: 'IP Detail',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context,
                    MaterialPageRoute(builder: (context) => IPDetailsScreen()));
              }),
          SideNavigationItem(
              icon: CupertinoIcons.globe,
              title: 'Server List',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context,
                    MaterialPageRoute(builder: (context) => LocationScreen()));
              }),
          SideNavigationItem(
              icon: Icons.security,
              title: 'Android VPN settings',
              onTap: () async {
                final openSettings = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Android VPN settings'),
                    content: const Text(
                      'To block traffic without a VPN, enable Always-on VPN and '
                      '"Block connections without VPN" for this app in Android settings. '
                      'Availability depends on your device. Verify protection on your device.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Open settings'),
                      ),
                    ],
                  ),
                );
                if (openSettings != true || !context.mounted) return;
                try {
                  await VpnEngine.openKillSwitch();
                } catch (error) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Could not open Android VPN settings.')),
                    );
                  }
                }
              }),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 15),
            child: Divider(
              color: Colors.grey,
              thickness: 0.8,
            ),
          ),
          Padding(
              padding: EdgeInsets.symmetric(vertical: 5, horizontal: 20),
              child: Text(
                'Communicate',
                style: boldStyle.copyWith(
                  fontSize: 20,
                  color: white,
                ),
              )),
          SideNavigationItem(
              icon: Icons.share, title: 'Share App',
              onTap: () async{
                final String appLink='https://play.google.com/store/apps/details?id=com.example.Vpn';
                final String message = 'Check out Our app: $appLink';
                await Share.share(message, subject: 'Share app');
          }),
          SideNavigationItem(icon: CupertinoIcons.star, title: 'Rate Us',
              onTap: (){
                showDialog(
                  context:context,
                  barrierDismissible: true,
                  builder: (context) =>
                      RatingDialog(title: Text('Rate Us'), submitButtonText: 'Submit',
                        onSubmitted: (response){
                          StoreRedirect.redirect(androidAppId: 'com.example.Vpn',iOSAppId: 'com.example.Vpn');
                      },
                        starColor: Colors.yellow,
                        initialRating: 1.0,
                        starSize: 35,
                        message: Text('Rate your experience with a simple tap on the stars. Add extra details to share',
                        textAlign: TextAlign.center,
                        style: greyStyle,),
                        submitButtonTextStyle: boldStyle.copyWith(color: Colors.blue,fontSize: 20),

                      )
                );
          }),
        ],
      ),
    );
  }
}
