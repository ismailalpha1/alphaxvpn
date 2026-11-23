import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:vpn_app/Constant.dart';
import 'package:vpn_app/Controller/Api/apis.dart';
import 'package:vpn_app/Models/NetworkDetails.dart';
import 'package:vpn_app/Views/CustomWidget/IPDetailCard.dart';
class IPDetailsScreen extends StatefulWidget {
  const IPDetailsScreen({Key? key}) : super(key:key);
  @override
  _IPDetailsScreenState createState() => _IPDetailsScreenState();
}

class _IPDetailsScreenState extends State<IPDetailsScreen> {
  var data;

  @override
  void initState(){
    getData();
    super.initState();
  }
  Future<void> getData() async {
    var details = await Api.getIPDetails();

    if (details != null) {
      data = details;
    }
  }
  // getData()async{
  //   var ipData = NetworkDetial.fromJson({});
  //   var detials = await Api.getIPDetails(ipData:ipData);
  //   data=detials;
  // }

  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        title: Text('IP Address Detail', style: boldStyle,),
        leading: IconButton(onPressed: (){
          Navigator.pop(context);
        },
            icon: Icon(Icons.arrow_back,color: Colors.white,)),
      ),
      body: ListView(
        children: [
          IPDetailCard(title:'IP Address', subtitle: data?.query ?? 'Loading...',icon: Icons.lock_outline,),
          IPDetailCard(title:'Internet Provider', subtitle: data?.isp ?? 'Loading...',icon: CupertinoIcons.hammer,),///??????
          IPDetailCard(title:'Location',
            subtitle: (data!=null && data.country !=null && data.country.isNotEmpty)
                ? '${data.city}, ${data.regionName}, ${data.country}'
                :'Fetching ...',
            icon: CupertinoIcons.location_solid,
          ),
          IPDetailCard(title:'Pin-code', subtitle: data?.zip ?? 'Loading...',
            icon: Icons.lock_outline,),

          IPDetailCard(title:'Timezone', subtitle: data?.timezone ?? 'Loading...',
            icon: CupertinoIcons.time,),

        ],
        physics: BouncingScrollPhysics(),
      ),
    );
  }
}