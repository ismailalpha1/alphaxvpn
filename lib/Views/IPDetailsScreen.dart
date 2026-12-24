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
  NetworkDetial? data;
  bool loading = true;

  @override
  void initState(){
    getData();
    super.initState();
  }
  Future<void> getData() async {
    var details = await Api.getIPDetails();

    if (!mounted) return;
    setState(() {
      data = details;
      loading = false;
    });
  }
  // getData()async{
  //   var ipData = NetworkDetial.fromJson({});
  //   var detials = await Api.getIPDetails(ipData:ipData);
  //   data=detials;
  // }

  @override
  Widget build(BuildContext context){
    final details = data;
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
          IPDetailCard(title:'IP Address', subtitle: data?.query ?? (loading ? 'Loading...' : 'Unavailable'),icon: Icons.lock_outline,),
          IPDetailCard(title:'Internet Provider', subtitle: data?.isp ?? (loading ? 'Loading...' : 'Unavailable'),icon: CupertinoIcons.hammer,),
          IPDetailCard(title:'Location',
            subtitle: (details != null && details.country.isNotEmpty)
                ? '${details.city}, ${details.regionName}, ${details.country}'
                :(loading ? 'Fetching ...' : 'Unavailable'),
            icon: CupertinoIcons.location_solid,
          ),
          IPDetailCard(title:'Pin-code', subtitle: data?.zip ?? (loading ? 'Loading...' : 'Unavailable'),
            icon: Icons.lock_outline,),

          IPDetailCard(title:'Timezone', subtitle: data?.timezone ?? (loading ? 'Loading...' : 'Unavailable'),
            icon: CupertinoIcons.time,),

        ],
        physics: BouncingScrollPhysics(),
      ),
    );
  }
}