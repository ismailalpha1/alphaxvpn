
class SplashScreenContent {
  final String image;
  final String title;
  final String description;

  const SplashScreenContent({
    required this.image,
    required this.title,
    required this.description,
  });
}

final List<SplashScreenContent> contents = [
  const SplashScreenContent(
    image: 'assets/images/safe.svg',
    title: '100% Safe and Secured',
    description:
    'Protect your online privacy and keep your personal data secure.',
  ),
  const SplashScreenContent(
    image: 'assets/images/safe.svg',
    title: 'Fast and Reliable',
    description:
    'Enjoy a smooth browsing experience wherever you connect.',
  ),
  const SplashScreenContent(
    image: 'assets/images/safe.svg',
    title: 'Your Privacy Matters',
    description:
    'Browse the internet with greater privacy and peace of mind.',
  ),
];
