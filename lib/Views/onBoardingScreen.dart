import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:vpn_app/Constant.dart';
import 'package:vpn_app/Models/SplashScreenContent.dart';

class OnBoardingScreen extends StatefulWidget {
  const OnBoardingScreen({super.key});

  @override
  State<OnBoardingScreen> createState() => _OnBoardingScreenState();
}

class _OnBoardingScreenState extends State<OnBoardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primarycolor,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: contents.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                itemBuilder: (context, index) {
                  final item = contents[index];

                  return Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Center(
                            child: SvgPicture.asset(
                              item.image,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          item.title,
                          style: boldStyle,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          item.description,
                          style: mediumStyle,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 28),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(contents.length, (index) {
                  final isSelected = index == _currentIndex;

                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: isSelected ? 22 : 10,
                    height: 10,
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.white : Colors.white38,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  );
                }),
              ),
            ),

            ///Dots
            Expanded(
              flex: 0,
              child: Container(
                height: 8,
                width: MediaQuery.of(context).size.width,
                child: Row(
                  children: List.generate(
                    contents.length, 
                      (index) => buildDot(index: index)
                    )
                  ),
                ),
            )
            Expanded(
              flex:1,
              child: Column(
                children: [
                  Expanded(
                    flex:2,
                    child:Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0,horizontal: 4),
                      child: SimpleButton(text: 'Next',tap: ()async{
                          // Navigate to the next screen
                          if (currentIndex == contents.length - 1) {
                            var sharedpreference = await SharedPreferences.getInstance();
                            sharedpreference.setBool('newUser', true);
                            // Navigate to the next screen
                            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => SplashScreen()));
                          } 
                            _pageController?.nextPage(
                              duration: const Duration(milliseconds: 100),
                              curve: Curves.bounceInOut,
                            );
                        },
                      ),
                  )
                ),

                InkWell(
                  onTap: ()async{
                    var sharedpreference = await SharedPreferences.getInstance();
                    sharedpreference.setBool('newUser', true);
                    // Navigate to the next screen
                    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => SplashScreen()));
                  },
                  child: Text(
                    'Skip',
                    style: boldStyle.copyWith(
                      fontSize: 16,
                    ),
                  ),
                )
                ]
              )
            )
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  //dot for showing the current page
  Container buildDot(int index, BuildContext context) {
    return Container(
      height: 8,
      width: 8,
      margin: EdgeInsets.only(right: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: FractionalOffset.topRight,
          end: FractionalOffset.bottomLeft,
          colors: currentIndex == index
              ? [blue, gradientblue]
              : [Colors.white, Colors.white],
        ),
      ),
    );
  }
}