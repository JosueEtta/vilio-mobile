/// A book as shown in lists. Shared by Home, Explore and Library.
class Book {
  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.priceFcfa,
    this.edition,
    this.shortTitle,
    this.coverUrl,
    this.coverTone = 0,
  });

  final String id;
  final String title;
  final String author;
  final String category;

  /// Price in FCFA. Zero means free.
  final int priceFcfa;
  final String? edition;

  /// Shorter title for small covers.
  final String? shortTitle;

  /// Cover image from the API. Without one, a coloured placeholder is drawn.
  final String? coverUrl;

  /// Which placeholder colour to use.
  final int coverTone;

  String get priceLabel {
    if (priceFcfa == 0) return 'Free';
    final digits = priceFcfa.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
    return '$digits FCFA';
  }
}
