import '../../books/data/book.dart';

/// Everything the Home screen displays.
class HomeContent {
  const HomeContent({
    this.featured,
    this.popular = const [],
    this.newReleases = const [],
  });

  final Book? featured;
  final List<Book> popular;
  final List<Book> newReleases;

  bool get isEmpty =>
      featured == null && popular.isEmpty && newReleases.isEmpty;
}
