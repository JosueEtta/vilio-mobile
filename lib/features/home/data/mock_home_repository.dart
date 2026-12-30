import '../../books/data/book.dart';
import 'home_content.dart';
import 'home_repository.dart';

/// Which result to preview.
enum MockHomeScenario { content, empty, failure }

/// Local sample data taken from the prototype.
class MockHomeRepository implements HomeRepository {
  MockHomeRepository({
    this.delay = const Duration(milliseconds: 800),
    this.scenario = MockHomeScenario.content,
  });

  final Duration delay;
  MockHomeScenario scenario;

  static const _featured = Book(
    id: 'learning-python',
    title: 'Learning Python',
    author: 'Nadège Mbarga',
    category: 'Technology',
    edition: 'Third Edition',
    priceFcfa: 3500,
    coverTone: 4,
  );

  static const _popular = [
    Book(
      id: 'startup-basics',
      title: 'Startup Basics for Africa',
      author: 'Paul Essomba',
      category: 'Business',
      priceFcfa: 2500,
    ),
    Book(
      id: 'river-years',
      title: 'The River Years',
      author: 'Carine Fotso',
      category: 'Fiction',
      priceFcfa: 0,
      coverTone: 1,
    ),
    Book(
      id: 'atlas-of-ideas',
      title: 'Atlas of Ideas',
      author: 'Joël Nkeng',
      category: 'Science',
      priceFcfa: 3000,
      coverTone: 2,
    ),
    Book(
      id: 'teaching-digital-age',
      title: 'Teaching in the Digital Age',
      author: 'Aïcha Ndongo',
      category: 'Education',
      priceFcfa: 1500,
      coverTone: 3,
    ),
  ];

  static const _newReleases = [
    Book(
      id: 'data-notes',
      title: 'Data Notes',
      author: 'Rodrigue Tabi',
      category: 'Technology',
      priceFcfa: 2000,
      coverTone: 4,
    ),
    Book(
      id: 'kingdoms-grassfields',
      title: 'Kingdoms of the Grassfields',
      shortTitle: 'Kingdoms',
      author: 'Marie Ngu',
      category: 'History',
      priceFcfa: 0,
    ),
    Book(
      id: 'small-ledger',
      title: 'The Small Ledger',
      shortTitle: 'Small Ledger',
      author: 'Éric Manga',
      category: 'Business',
      priceFcfa: 1800,
      coverTone: 3,
    ),
  ];

  @override
  Future<HomeContent> fetchHome({String? category}) async {
    await Future<void>.delayed(delay);
    if (scenario == MockHomeScenario.failure) {
      throw Exception('Mock Home loading failure');
    }
    if (scenario == MockHomeScenario.empty) return const HomeContent();

    bool matches(Book book) => category == null || book.category == category;
    return HomeContent(
      featured: matches(_featured) ? _featured : null,
      popular: _popular.where(matches).toList(),
      newReleases: _newReleases.where(matches).toList(),
    );
  }
}
