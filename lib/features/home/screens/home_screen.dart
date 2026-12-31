import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';
import '../../../shared/widgets/vilio_widgets.dart';
import '../../books/data/book.dart';
import '../data/home_content.dart';
import '../data/home_repository.dart';
import '../data/mock_home_repository.dart';

const _titleStyle = TextStyle(
  fontSize: 14,
  height: 1.3,
  fontWeight: FontWeight.w600,
);
const _authorStyle = TextStyle(fontSize: 12, color: VilioColors.textMuted);
const _priceStyle = TextStyle(
  fontSize: 14,
  fontWeight: FontWeight.w600,
  color: VilioColors.primary,
);

/// Reader landing page. It depends on [HomeRepository], not on the data source.
class HomeScreen extends StatefulWidget {
  HomeScreen({super.key, HomeRepository? repository})
    : repository = repository ?? MockHomeRepository();

  final HomeRepository repository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  late Future<HomeContent> _contentFuture;
  String? _category;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadContent();
    _searchController.addListener(_handleSearchChanged);
  }

  @override
  void dispose() {
    _searchController
      ..removeListener(_handleSearchChanged)
      ..dispose();
    super.dispose();
  }

  void _handleSearchChanged() {
    setState(() => _searchQuery = _searchController.text.trim().toLowerCase());
  }

  void _loadContent() {
    _contentFuture = widget.repository.fetchHome(category: _category);
  }

  Future<void> _refresh() async {
    setState(_loadContent);
    await _contentFuture;
  }

  List<Book> _searchBooks(Iterable<Book> books) {
    if (_searchQuery.isEmpty) return books.toList();
    return books
        .where(
          (book) =>
              book.title.toLowerCase().contains(_searchQuery) ||
              book.author.toLowerCase().contains(_searchQuery) ||
              book.category.toLowerCase().contains(_searchQuery),
        )
        .toList();
  }

  void _openBook(Book book) {
    context.push('/explore/book/${book.id}');
  }

  Future<void> _openCategoryFilter() async {
    final height = MediaQuery.sizeOf(context).height;
    final selected = await showDialog<String>(
      context: context,
      barrierColor: VilioColors.text.withValues(alpha: 0.5),
      builder: (context) => Dialog(
        alignment: Alignment.topCenter,
        insetPadding: EdgeInsets.fromLTRB(20, height > 760 ? 120 : 24, 20, 24),
        backgroundColor: VilioColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: _CategoryFilterSheet(selectedCategory: _category),
      ),
    );
    // Null means the dialog was closed. An empty string means all categories.
    if (!mounted || selected == null) return;
    setState(() {
      _category = selected.isEmpty ? null : selected;
      _loadContent();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                color: VilioColors.primary,
                onRefresh: _refresh,
                child: FutureBuilder<HomeContent>(
                  future: _contentFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const _HomeLoadingState();
                    }
                    if (snapshot.hasError) {
                      return _HomeErrorState(
                        onRetry: () {
                          setState(_loadContent);
                        },
                      );
                    }
                    final content = snapshot.data ?? const HomeContent();
                    final featured =
                        content.featured != null &&
                            _matchesSearch(content.featured!)
                        ? content.featured
                        : null;
                    final popular = _searchBooks(content.popular);
                    final newReleases = _searchBooks(content.newReleases);
                    if (featured == null &&
                        popular.isEmpty &&
                        newReleases.isEmpty) {
                      return _HomeEmptyState(
                        hasSearch: _searchQuery.isNotEmpty,
                        onClear: _clearFilters,
                      );
                    }
                    return _buildContent(
                      featured: featured,
                      popular: popular,
                      newReleases: newReleases,
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _matchesSearch(Book book) {
    if (_searchQuery.isEmpty) return true;
    return book.title.toLowerCase().contains(_searchQuery) ||
        book.author.toLowerCase().contains(_searchQuery) ||
        book.category.toLowerCase().contains(_searchQuery);
  }

  Widget _buildContent({
    required Book? featured,
    required List<Book> popular,
    required List<Book> newReleases,
  }) {
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.only(top: 8),
          sliver: SliverList(
            delegate: SliverChildListDelegate(
              <Widget>[
                _HomeTopBar(
                  onNotificationsTap: () => ScaffoldMessenger.of(context)
                      .showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Notifications will be available soon.',
                          ),
                        ),
                      ),
                ),
                const SizedBox(height: 28),
                Text(
                  'Find your next great read.',
                  style: VilioTypography.textTheme.headlineLarge,
                ),
                const SizedBox(height: VilioSpacing.sm),
                Text(
                  'Discover books worth spending time with.',
                  style: VilioTypography.textTheme.bodyLarge?.copyWith(
                    fontSize: 15,
                    color: VilioColors.textMuted,
                  ),
                ),
                const SizedBox(height: 28),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: VilioSizes.touchTarget,
                        child: TextField(
                          controller: _searchController,
                          textInputAction: TextInputAction.search,
                          decoration: InputDecoration(
                            hintText: 'Search books, authors...',
                            prefixIcon: const Icon(Icons.search),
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
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: VilioSpacing.md,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: VilioSpacing.md),
                    SizedBox(
                      width: VilioSizes.touchTarget,
                      height: VilioSizes.touchTarget,
                      child: IconButton(
                        tooltip: 'Filter by category',
                        onPressed: _openCategoryFilter,
                        style: IconButton.styleFrom(
                          padding: EdgeInsets.zero,
                          side: const BorderSide(color: VilioColors.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              VilioRadius.field,
                            ),
                          ),
                        ),
                        icon: Stack(
                          children: [
                            const Center(child: Icon(Icons.tune)),
                            if (_category != null)
                              Positioned(
                                top: 8,
                                right: 8,
                                child: Container(
                                  width: 9,
                                  height: 9,
                                  decoration: const BoxDecoration(
                                    color: VilioColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                if (_category != null) ...[
                  const SizedBox(height: VilioSpacing.lg),
                  Container(
                    constraints: const BoxConstraints(minHeight: 48),
                    padding: const EdgeInsets.only(left: VilioSpacing.xl),
                    decoration: BoxDecoration(
                      color: VilioColors.primarySoft,
                      borderRadius: BorderRadius.circular(VilioRadius.control),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              text: 'Category: ',
                              children: [
                                TextSpan(
                                  text: _category,
                                  style: const TextStyle(
                                    color: VilioColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: _clearFilters,
                          child: const Text('Clear'),
                        ),
                      ],
                    ),
                  ),
                ],
                if (featured != null) ...[
                  SizedBox(height: _category == null ? 28 : 16),
                  _FeaturedBookCard(
                    book: featured,
                    onTap: () => _openBook(featured),
                  ),
                ],
                if (popular.isNotEmpty) ...[
                  const SizedBox(height: 28),
                  _SectionHeading(
                    title: 'Popular books',
                    onSeeAll: () => context.go('/explore'),
                  ),
                  const SizedBox(height: 14),
                  _PopularBookGrid(books: popular, onBookTap: _openBook),
                ],
                if (newReleases.isNotEmpty) ...[
                  const SizedBox(height: 28),
                  _SectionHeading(
                    title: 'New releases',
                    onSeeAll: () => context.go('/explore'),
                  ),
                  const SizedBox(height: 14),
                  _NewReleaseList(books: newReleases, onBookTap: _openBook),
                ],
                const SizedBox(height: 28),
              ].map((child) {
                // The new releases list scrolls to the screen edges.
                if (child is _NewReleaseList) return child;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: child,
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _category = null;
      _loadContent();
    });
  }
}

class _HomeTopBar extends StatelessWidget {
  const _HomeTopBar({required this.onNotificationsTap});

  final VoidCallback onNotificationsTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: VilioSizes.touchTarget,
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: VilioColors.primary,
              borderRadius: BorderRadius.circular(VilioRadius.small),
            ),
            child: const Icon(
              Icons.menu_book_outlined,
              size: VilioIconSize.sm,
              color: VilioColors.onPrimary,
            ),
          ),
          const SizedBox(width: VilioSpacing.sm),
          Text('Vilio', style: VilioTypography.textTheme.titleLarge),
          const Spacer(),
          IconButton(
            onPressed: onNotificationsTap,
            tooltip: 'Notifications',
            style: IconButton.styleFrom(
              side: const BorderSide(color: VilioColors.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(VilioRadius.control),
              ),
            ),
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.notifications_none_outlined),
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: VilioColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturedBookCard extends StatelessWidget {
  const _FeaturedBookCard({required this.book, required this.onTap});

  final Book book;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(VilioSpacing.xxl),
      decoration: BoxDecoration(
        color: VilioColors.primarySoft,
        borderRadius: BorderRadius.circular(VilioRadius.card),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _BookCover(book: book, width: 104, height: 152),
          const SizedBox(width: VilioSpacing.xxl),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: VilioColors.surface,
                    borderRadius: BorderRadius.circular(VilioRadius.pill),
                  ),
                  child: Text(
                    'Featured · ${book.category}',
                    style: VilioTypography.textTheme.labelSmall?.copyWith(
                      color: VilioColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  book.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: VilioTypography.textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(book.author, style: _authorStyle),
                if (book.edition != null) ...[
                  const SizedBox(height: 8),
                  Text(book.edition!, style: _authorStyle),
                ],
                Text(
                  book.priceLabel,
                  style: VilioTypography.textTheme.titleSmall?.copyWith(
                    color: VilioColors.primary,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: onTap,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      textStyle: VilioTypography.textTheme.labelMedium,
                    ),
                    child: const Text('View details'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.onSeeAll});

  final String title;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title, style: VilioTypography.textTheme.titleMedium),
        ),
        TextButton(onPressed: onSeeAll, child: const Text('See all')),
      ],
    );
  }
}

class _PopularBookGrid extends StatelessWidget {
  const _PopularBookGrid({required this.books, required this.onBookTap});

  final List<Book> books;
  final ValueChanged<Book> onBookTap;

  Widget _tile(Book book) =>
      _PopularBookTile(book: book, onTap: () => onBookTap(book));

  @override
  Widget build(BuildContext context) {
    // Rows size themselves to their text, so larger fonts cannot overflow.
    return Column(
      children: [
        for (var i = 0; i < books.length; i += 2)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _tile(books[i])),
                const SizedBox(width: 14),
                Expanded(
                  child: i + 1 < books.length
                      ? _tile(books[i + 1])
                      : const SizedBox(),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _PopularBookTile extends StatelessWidget {
  const _PopularBookTile({required this.book, required this.onTap});

  final Book book;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(VilioRadius.small),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _BookCover(book: book, width: double.infinity, height: 224),
          const SizedBox(height: 10),
          Text(
            book.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: _titleStyle,
          ),
          const SizedBox(height: 2),
          Text(
            book.author,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _authorStyle,
          ),
          const SizedBox(height: 6),
          Text(book.priceLabel, style: _priceStyle),
        ],
      ),
    );
  }
}

class _NewReleaseList extends StatelessWidget {
  const _NewReleaseList({required this.books, required this.onBookTap});

  final List<Book> books;
  final ValueChanged<Book> onBookTap;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, book) in books.indexed)
              Padding(
                padding: EdgeInsets.only(left: index == 0 ? 0 : 12),
                child: _card(book),
              ),
          ],
        ),
      ),
    );
  }

  Widget _card(Book book) => SizedBox(
    width: 280,
    child: InkWell(
      onTap: () => onBookTap(book),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          border: Border.all(color: VilioColors.border),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _BookCover(book: book, width: 64, height: 92),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 2),
                  Text(
                    book.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: _titleStyle,
                  ),
                  Text(
                    book.author,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _authorStyle,
                  ),
                  const SizedBox(height: 4),
                  Text(book.category, style: _authorStyle),
                  const SizedBox(height: 4),
                  Text(book.priceLabel, style: _priceStyle),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _BookCover extends StatelessWidget {
  const _BookCover({
    required this.book,
    required this.width,
    required this.height,
  });

  final Book book;
  final double width;
  final double height;

  static const List<Color> _tones = [
    VilioColors.text,
    VilioColors.primarySoft,
    VilioColors.textMuted,
    VilioColors.border,
    VilioColors.primary,
  ];

  @override
  Widget build(BuildContext context) {
    final tone = _tones[book.coverTone % _tones.length];
    final foreground = book.coverTone == 1 || book.coverTone == 3
        ? VilioColors.text
        : VilioColors.onPrimary;
    return Container(
      width: width,
      height: height,
      padding: const EdgeInsets.all(VilioSpacing.md),
      decoration: BoxDecoration(
        color: tone,
        borderRadius: BorderRadius.circular(VilioRadius.small),
      ),
      clipBehavior: Clip.antiAlias,
      child: book.coverUrl == null
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (width > 64)
                  Text(
                    book.category,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                      color: foreground,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                Flexible(
                  child: Text(
                    book.shortTitle ?? book.title,
                    overflow: TextOverflow.fade,
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                      color: foreground,
                      fontSize: width > 64 ? 13 : 10,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            )
          : Image.network(
              book.coverUrl!,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  Center(child: Icon(Icons.menu_book, color: foreground)),
            ),
    );
  }
}

class _CategoryFilterSheet extends StatefulWidget {
  const _CategoryFilterSheet({required this.selectedCategory});

  final String? selectedCategory;

  @override
  State<_CategoryFilterSheet> createState() => _CategoryFilterSheetState();
}

class _CategoryFilterSheetState extends State<_CategoryFilterSheet> {
  late String? _draft = widget.selectedCategory;
  Timer? _searchDebounce;
  String _searchQuery = '';
  List<String> _matchingCategories = const [];
  bool _isSearching = false;

  void _searchCategories(String query) {
    _searchDebounce?.cancel();
    setState(() {
      _searchQuery = query;
      _matchingCategories = const [];
      _isSearching = query.trim().isNotEmpty;
    });

    if (query.trim().isEmpty) return;

    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      final normalizedQuery = query.trim().toLowerCase();
      setState(() {
        _matchingCategories = homeCategories
            .where(
              (category) => category.toLowerCase().contains(normalizedQuery),
            )
            .toList();
        _isSearching = false;
      });
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Filter by category',
                  style: VilioTypography.textTheme.titleMedium,
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                tooltip: 'Close',
                style: IconButton.styleFrom(
                  backgroundColor: VilioColors.surfaceMuted,
                  fixedSize: const Size.square(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            autofocus: true,
            onChanged: _searchCategories,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search categories...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchQuery.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear category search',
                      onPressed: () => _searchCategories(''),
                      icon: const Icon(Icons.close),
                    ),
              filled: true,
              fillColor: VilioColors.surfaceMuted,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(VilioRadius.field),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (_isSearching)
            const LinearProgressIndicator()
          else if (_searchQuery.trim().isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('Type a category name to see matching categories.'),
            )
          else if (_matchingCategories.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('No matching categories found.'),
            )
          else
            for (final category in _matchingCategories)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: VilioRadioButton(
                  label: category,
                  selected: _draft == category,
                  onTap: () => setState(() => _draft = category),
                ),
              ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => setState(() {
                    _draft = null;
                    _searchQuery = '';
                    _matchingCategories = const [];
                    _searchDebounce?.cancel();
                    _isSearching = false;
                  }),
                  child: const Text('Reset'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context, _draft ?? ''),
                  child: const Text('Show books'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HomeLoadingState extends StatelessWidget {
  const _HomeLoadingState();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(VilioSpacing.page),
      children: [
        const SizedBox(height: VilioSpacing.xxl),
        const _SkeletonBlock(width: 112, height: 36),
        const SizedBox(height: VilioSpacing.block),
        const _SkeletonBlock(width: double.infinity, height: 76),
        const SizedBox(height: VilioSpacing.block),
        const _SkeletonBlock(width: double.infinity, height: 48),
        const SizedBox(height: VilioSpacing.block),
        const _SkeletonBlock(width: double.infinity, height: 180),
        const SizedBox(height: VilioSpacing.block),
        const Row(
          children: [
            Expanded(
              child: _SkeletonBlock(width: double.infinity, height: 220),
            ),
            SizedBox(width: VilioSpacing.lg),
            Expanded(
              child: _SkeletonBlock(width: double.infinity, height: 220),
            ),
          ],
        ),
      ],
    );
  }
}

class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: VilioColors.surfaceMuted,
        borderRadius: BorderRadius.circular(VilioRadius.control),
      ),
    );
  }
}

class _HomeEmptyState extends StatelessWidget {
  const _HomeEmptyState({required this.hasSearch, required this.onClear});

  final bool hasSearch;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(VilioSpacing.page),
      children: [
        const SizedBox(height: 120),
        const Icon(
          Icons.menu_book_outlined,
          size: 44,
          color: VilioColors.textMuted,
        ),
        const SizedBox(height: VilioSpacing.lg),
        Text(
          hasSearch ? 'No books found' : 'No books available yet',
          textAlign: TextAlign.center,
          style: VilioTypography.textTheme.titleLarge,
        ),
        const SizedBox(height: VilioSpacing.sm),
        Text(
          hasSearch
              ? 'Try another title, author or category.'
              : 'New books will appear here when they are available.',
          textAlign: TextAlign.center,
          style: VilioTypography.textTheme.bodyMedium?.copyWith(
            color: VilioColors.textMuted,
          ),
        ),
        if (hasSearch)
          TextButton(onPressed: onClear, child: const Text('Clear search')),
      ],
    );
  }
}

class _HomeErrorState extends StatelessWidget {
  const _HomeErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(VilioSpacing.page),
      children: [
        const SizedBox(height: 120),
        const Icon(
          Icons.cloud_off_outlined,
          size: 44,
          color: VilioColors.textMuted,
        ),
        const SizedBox(height: VilioSpacing.lg),
        Text(
          'Could not load books',
          textAlign: TextAlign.center,
          style: VilioTypography.textTheme.titleLarge,
        ),
        const SizedBox(height: VilioSpacing.sm),
        Text(
          'Please check your connection and try again.',
          textAlign: TextAlign.center,
          style: VilioTypography.textTheme.bodyMedium?.copyWith(
            color: VilioColors.textMuted,
          ),
        ),
        const SizedBox(height: VilioSpacing.lg),
        Center(
          child: FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Try again'),
          ),
        ),
      ],
    );
  }
}
