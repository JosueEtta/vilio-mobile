import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';
import '../../../shared/widgets/vilio_widgets.dart';
import '../../books/data/book.dart';
import '../../home/data/home_content.dart';
import '../../home/data/home_repository.dart';
import '../../home/data/mock_home_repository.dart';

enum _PriceFilter { all, free, paid }

enum _SortOption {
  recommended('Recommended'),
  title('Title: A to Z'),
  author('Author: A to Z'),
  priceLow('Price: low to high'),
  priceHigh('Price: high to low');

  const _SortOption(this.label);
  final String label;
}

class _ExploreFilters {
  const _ExploreFilters({
    this.categories = const {},
    this.price = _PriceFilter.all,
  });

  final Set<String> categories;
  final _PriceFilter price;

  bool get active => categories.isNotEmpty || price != _PriceFilter.all;
}

/// Explore catalogue UI backed by the same mock repository used by Home.
class ExploreScreen extends StatefulWidget {
  ExploreScreen({super.key, HomeRepository? repository})
    : repository = repository ?? MockHomeRepository();

  final HomeRepository repository;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  late Future<HomeContent> _content;
  String _query = '';
  _ExploreFilters _filters = const _ExploreFilters();
  _SortOption _sort = _SortOption.recommended;

  @override
  void initState() {
    super.initState();
    _content = widget.repository.fetchHome();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController
      ..removeListener(_onSearchChanged)
      ..dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (mounted) {
        setState(() => _query = _searchController.text.trim().toLowerCase());
      }
    });
  }

  List<Book> _books(HomeContent data) {
    final all = <Book>[
      if (data.featured != null) data.featured!,
      ...data.popular,
      ...data.newReleases,
    ];
    final seen = <String>{};
    final result = all.where((book) => seen.add(book.id)).where((book) {
      final matchesQuery =
          _query.isEmpty ||
          book.title.toLowerCase().contains(_query) ||
          book.author.toLowerCase().contains(_query) ||
          book.category.toLowerCase().contains(_query);
      final matchesCategory =
          _filters.categories.isEmpty ||
          _filters.categories.contains(book.category);
      final matchesPrice = switch (_filters.price) {
        _PriceFilter.all => true,
        _PriceFilter.free => book.priceFcfa == 0,
        _PriceFilter.paid => book.priceFcfa > 0,
      };
      return matchesQuery && matchesCategory && matchesPrice;
    }).toList();

    switch (_sort) {
      case _SortOption.recommended:
        break;
      case _SortOption.title:
        result.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
      case _SortOption.author:
        result.sort(
          (a, b) => a.author.toLowerCase().compareTo(b.author.toLowerCase()),
        );
      case _SortOption.priceLow:
        result.sort((a, b) => a.priceFcfa.compareTo(b.priceFcfa));
      case _SortOption.priceHigh:
        result.sort((a, b) => b.priceFcfa.compareTo(a.priceFcfa));
    }
    return result;
  }

  Future<void> _showFilters(List<String> categories) async {
    final selected = await showModalBottomSheet<_ExploreFilters>(
      context: context,
      isScrollControlled: true,
      backgroundColor: VilioColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(VilioRadius.sheet),
        ),
      ),
      builder: (_) => _FilterSheet(categories: categories, initial: _filters),
    );
    if (selected != null && mounted) setState(() => _filters = selected);
  }

  Future<void> _showSort() async {
    final selected = await showModalBottomSheet<_SortOption>(
      context: context,
      backgroundColor: VilioColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(VilioRadius.sheet),
        ),
      ),
      builder: (_) => _SortSheet(selected: _sort),
    );
    if (selected != null && mounted) setState(() => _sort = selected);
  }

  void _clearAll() {
    _debounce?.cancel();
    _searchController.clear();
    setState(() {
      _query = '';
      _filters = const _ExploreFilters();
      _sort = _SortOption.recommended;
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Explore')),
    body: SafeArea(
      bottom: false,
      child: FutureBuilder<HomeContent>(
        future: _content,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: VilioLoadingIndicator(message: 'Loading books'),
            );
          }
          if (snapshot.hasError) {
            return VilioErrorState(
              title: 'Could not load books',
              message: 'Please check your connection and try again.',
              onRetry: () =>
                  setState(() => _content = widget.repository.fetchHome()),
            );
          }

          final data = snapshot.data ?? const HomeContent();
          final books = _books(data);
          final categories = _uniqueCategories(data);

          return CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Find books that match your interests.',
                        style: VilioTypography.textTheme.bodyMedium?.copyWith(
                          color: VilioColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        controller: _searchController,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: 'Search books or authors',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _searchController.text.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Clear search',
                                  onPressed: () {
                                    _debounce?.cancel();
                                    _searchController.clear();
                                    setState(() => _query = '');
                                  },
                                  icon: const Icon(Icons.close),
                                ),
                          filled: true,
                          fillColor: VilioColors.surfaceMuted,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              VilioRadius.field,
                            ),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              VilioRadius.field,
                            ),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _showFilters(categories),
                              icon: const Icon(Icons.tune),
                              label: Text(
                                _filters.active ? 'Filters applied' : 'Filter',
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _showSort,
                              icon: const Icon(Icons.swap_vert),
                              label: const Text('Sort'),
                            ),
                          ),
                        ],
                      ),
                      if (categories.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 42,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: categories.length + 1,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              if (index == 0) {
                                return VilioCategoryChip(
                                  label: 'All',
                                  selected: _filters.categories.isEmpty,
                                  onTap: () => setState(() {
                                    _filters = _ExploreFilters(
                                      price: _filters.price,
                                    );
                                  }),
                                );
                              }
                              final category = categories[index - 1];
                              return VilioCategoryChip(
                                label: category,
                                selected: _filters.categories.contains(
                                  category,
                                ),
                                onTap: () => setState(() {
                                  final selected = {..._filters.categories};
                                  if (!selected.add(category)) {
                                    selected.remove(category);
                                  }
                                  _filters = _ExploreFilters(
                                    categories: selected,
                                    price: _filters.price,
                                  );
                                }),
                              );
                            },
                          ),
                        ),
                      ],
                      if (_filters.active ||
                          _sort != _SortOption.recommended) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            if (_filters.price != _PriceFilter.all)
                              Chip(
                                label: Text(
                                  _filters.price == _PriceFilter.free
                                      ? 'Free'
                                      : 'Paid',
                                ),
                              ),
                            if (_sort != _SortOption.recommended)
                              Chip(label: Text(_sort.label)),
                            TextButton(
                              onPressed: _clearAll,
                              child: const Text('Clear all'),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Books',
                              style: VilioTypography.textTheme.titleLarge,
                            ),
                          ),
                          Text(
                            books.length.toString() +
                                (books.length == 1 ? ' book' : ' books'),
                            style: VilioTypography.textTheme.bodySmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                    ],
                  ),
                ),
              ),
              if (books.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: VilioEmptyState(
                    title: 'No books found',
                    message: 'Try changing your search or filters.',
                    actionLabel: 'Clear filters',
                    onAction: _clearAll,
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 18,
                          childAspectRatio: 0.57,
                        ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => _BookTile(book: books[index]),
                      childCount: books.length,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    ),
  );

  List<String> _uniqueCategories(HomeContent data) {
    final books = <Book>[
      if (data.featured != null) data.featured!,
      ...data.popular,
      ...data.newReleases,
    ];
    return books.map((book) => book.category).toSet().toList()..sort();
  }
}

class _BookTile extends StatelessWidget {
  const _BookTile({required this.book});
  final Book book;

  static const _tones = [
    Color(0xFFE5F4EA),
    Color(0xFFF5E9DF),
    Color(0xFFE8ECF8),
    Color(0xFFF4E8F1),
    Color(0xFFE9F0E8),
  ];

  @override
  Widget build(BuildContext context) {
    final tone = _tones[book.coverTone % _tones.length];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: tone,
              borderRadius: BorderRadius.circular(VilioRadius.control),
            ),
            clipBehavior: Clip.antiAlias,
            child: book.coverUrl == null
                ? const Center(
                    child: Icon(
                      Icons.menu_book_outlined,
                      size: 48,
                      color: VilioColors.primary,
                    ),
                  )
                : Image.network(
                    book.coverUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const Center(
                      child: Icon(Icons.menu_book_outlined, size: 42),
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          book.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: VilioTypography.textTheme.titleSmall?.copyWith(fontSize: 14),
        ),
        const SizedBox(height: 2),
        Text(
          book.author,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: VilioTypography.textTheme.bodySmall,
        ),
        const SizedBox(height: 4),
        Text(
          book.priceLabel,
          style: VilioTypography.textTheme.labelMedium?.copyWith(
            color: VilioColors.primary,
          ),
        ),
      ],
    );
  }
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.categories, required this.initial});
  final List<String> categories;
  final _ExploreFilters initial;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late Set<String> _categories = {...widget.initial.categories};
  late _PriceFilter _price = widget.initial.price;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Filters',
                    style: VilioTypography.textTheme.titleLarge,
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    _categories = {};
                    _price = _PriceFilter.all;
                  }),
                  child: const Text('Reset'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text('Price', style: VilioTypography.textTheme.titleMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                for (final option in [
                  (_PriceFilter.all, 'All'),
                  (_PriceFilter.free, 'Free'),
                  (_PriceFilter.paid, 'Paid'),
                ])
                  VilioFilterChip(
                    label: option.$2,
                    selected: _price == option.$1,
                    onTap: () => setState(() => _price = option.$1),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text('Categories', style: VilioTypography.textTheme.titleMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final category in widget.categories)
                  VilioFilterChip(
                    label: category,
                    selected: _categories.contains(category),
                    onTap: () => setState(() {
                      if (!_categories.add(category)) {
                        _categories.remove(category);
                      }
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(
                  context,
                  _ExploreFilters(categories: _categories, price: _price),
                ),
                child: const Text('Apply filters'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _SortSheet extends StatelessWidget {
  const _SortSheet({required this.selected});
  final _SortOption selected;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sort books', style: VilioTypography.textTheme.titleLarge),
            const SizedBox(height: 12),
            RadioGroup<_SortOption>(
              groupValue: selected,
              onChanged: (value) {
                if (value != null) {
                  Navigator.pop(context, value);
                }
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final option in _SortOption.values)
                    RadioListTile<_SortOption>(
                      contentPadding: EdgeInsets.zero,
                      title: Text(option.label),
                      value: option,
                      activeColor: VilioColors.primary,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
