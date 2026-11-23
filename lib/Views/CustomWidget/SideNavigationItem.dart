import 'package:flutter/material.dart';
import 'package:vpn_app/Constant.dart';

class SideNavigationItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  const SideNavigationItem(
      {Key? key, required this.icon, required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      child: InkWell(
        onTap: onTap,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(vertical: 5, horizontal: 12),
              child: Icon(
                icon,
                size: 26,
                color: Colors.blue,
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 5, horizontal: 1.0),
              child: Text(title,style: boldStyle.copyWith(fontSize: 14,color:white),),
            )
          ],
        ),
      ),
    );
  }
}
