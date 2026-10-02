class SplashScreenContent {
  String image;
  String title;
  String description;

  SplashScreenContent({
    required this.image,
    required this.title,
    required this.description,
  });
}

List<SplashScreenContent> contents = [
  SplashScreenContent(
    title: '100% Safe and Secured',
    image: 'assets/images/safe.svg',
    description:
        'Surf the web without fear! Our VPN provides robust encryption to guarantee your online privacy.',
  ),
  SplashScreenContent(
    title: 'Upto 3 Times Faster',
    image: 'assets/images/fastloading.svg',
    description:
        'Download, stream, and surf with breakneck speed! Our VPN accelerates your connection, reducing buffering.',
  ),
  SplashScreenContent(
    title: 'High Speed Server',
    image: 'assets/images/speed.svg',
    description:
        'Unleash the power of high-speed servers! Access content worldwide with minimal buffering.',
  ),
];