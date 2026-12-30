import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/features/home/data/mock_home_repository.dart';

void main() {
  final repository = MockHomeRepository(delay: Duration.zero);

  test('returns all sections and formats prices', () async {
    final content = await repository.fetchHome();
    expect(content.popular, hasLength(4));
    expect(content.newReleases, hasLength(3));
    expect(content.featured?.priceLabel, '3,500 FCFA');
  });

  test('filters by category', () async {
    final content = await repository.fetchHome(category: 'Business');
    expect(content.featured, isNull);
    expect(content.popular.single.title, 'Startup Basics for Africa');
    expect(content.newReleases.single.title, 'The Small Ledger');
  });

  test('can simulate a failure', () {
    repository.scenario = MockHomeScenario.failure;
    expect(repository.fetchHome(), throwsException);
  });
}
