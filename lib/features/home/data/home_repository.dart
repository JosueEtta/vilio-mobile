import 'home_content.dart';

/// Categories offered by the Home filter.
const homeCategories = [
  'Technology',
  'Business',
  'Education',
  'Fiction',
  'Science',
  'History',
];

/// Where the Home screen gets its books.
abstract interface class HomeRepository {
  /// A null [category] means all categories. Throws if loading fails.
  Future<HomeContent> fetchHome({String? category});
}
