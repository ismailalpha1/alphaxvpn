import 'package:flutter/material.dart';
import 'package:vpn_app/Constant.dart';

class AlertBox extends StatelessWidget {
  final String text;
  const AlertBox({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: AlignmentGeometry.topCenter,
        children: [
          Container(
              height: 170,
              width: 280,
              child: Padding(
                padding: EdgeInsets.fromLTRB(10, 30, 10, 8),
                child: Column(children: [
                  Expanded(
                    child: Text(
                      'Alert',
                      style: boldStyle.copyWith(color: Colors.black),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      text,
                      style: mediumStyle.copyWith(color: Colors.black),
                    ),
                  ),
                  Expanded(
                    child: MaterialButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      color: Iconbluecolor,
                      child: Text(
                        'okay',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ]),
              )),
          ///Check Icon
          Positioned(
            top: -20,
            child: CircleAvatar(
              backgroundColor: Iconbluecolor,
              radius: 25,
              child: Icon(
                Icons.check,
                color: Colors.white,
                size: 25,
              ),
            ),
          )
        ],
      ),
    );
  }
}
