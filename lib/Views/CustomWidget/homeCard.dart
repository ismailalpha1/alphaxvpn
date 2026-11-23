import "package:flutter/material.dart";
import "package:vpn_app/Constant.dart";

class HomeCard extends StatelessWidget {
  final String title, subtitle;
  final IconData icon;
  final image;

  const HomeCard(
      {super.key,
      required this.title,
      required this.subtitle,
      required this.icon,
      this.image = null});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Container(
              height: 50,
              width: 50,
              decoration: image != null
                  ? BoxDecoration(
                      gradient: LinearGradient(
                          begin: FractionalOffset.topRight,
                          end: FractionalOffset.bottomLeft,
                          colors: [blue, gradientblue]),
                      shape: BoxShape.circle,
                      image: DecorationImage(image: AssetImage(image)))
                  : BoxDecoration(
                      gradient: LinearGradient(
                          begin: FractionalOffset.topRight,
                          end: FractionalOffset.bottomLeft,
                          colors: [blue, gradientblue]),
                      shape: BoxShape.circle,
                    ),
              child: Icon(icon, size: 26, color: Colors.white),
            ),
          ),

          ///Title
          Text(
            title,
            style: btnStyle.copyWith(fontSize: 13.5, color: Colors.white),
          ),
          SizedBox(
            height: 2,
          ),

          ///subtitle
          Text(
            subtitle,
            style: greyStyle.copyWith(color: greytext),
          )
        ],
      ),
    );
  }
}
