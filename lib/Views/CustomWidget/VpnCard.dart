import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vpn_app/Constant.dart';
import 'package:vpn_app/Controller/Helpers/Pref.dart';
import 'package:vpn_app/Controller/HomeProvider.dart';
import 'package:vpn_app/Controller/services/vpn_engine.dart';
import 'package:vpn_app/Models/vpn.dart';
class VpnCard extends StatelessWidget {
  final Vpn vpn;
  const VpnCard({super.key,required this.vpn});

  @override
  Widget build(BuildContext context) {
    final homeProvider = Provider.of<HomeProvider>(context);
    return InkWell(
      onTap: (){
        // homeProvider.vpn = vpn;
        homeProvider.setVpn(vpn);
        // Pref.vpn = vpn;
        Navigator.pop(context);


        if(homeProvider.vpnState == VpnEngine.vpnConnected){
          VpnEngine.stopVpn();
          Future.delayed(
            const Duration(seconds: 2), ()=>homeProvider.connectToVpn(context)
          );
        }else{
          homeProvider.connectToVpn(context);
        }
      },
      child: Container(
        height: 60,
        padding: EdgeInsets.symmetric(horizontal: 8),
        child: ListTile(
          title: Text(vpn.CountryLong,style: boldStyle.copyWith(
              color: Colors.white,fontSize: 15
          ),),
          subtitle: Row(
            children: [
              Text(_formatBytes(vpn.Speed, 1),style: mediumStyle.copyWith(color: Colors.grey),),
              SizedBox(width: 4,),
              Icon(Icons.speed,color: Colors.blueAccent,size: 20,)
            ],
          ),
          leading: Container(
            height: 30,
            width: 38,
            decoration: BoxDecoration(
                image: DecorationImage(
                    image: AssetImage('assets/flags/${vpn.CountryShort.toLowerCase()}.png'),
                    fit: BoxFit.fill
                )
            ),
          ),
        ),
      ),
    );

  }
  String _formatBytes(int bytes, int decimals){
    if(bytes <= 0) return "0 B";
    const suffixes = ['Bps',"Kbps",'Mbps',"Gbps",'TBps'];
    var i = (log(bytes) / log(1024)).floor();
    return '${(bytes / pow(1024, i)).toStringAsFixed(decimals)} ${suffixes[i]}';
  }
}
