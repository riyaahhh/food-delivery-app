import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme/app_theme.dart';
import '../../viewmodels/home_viewmodel.dart';
import '../../viewmodels/cart_viewmodel.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../data/models/restaurant_model.dart';
import '../restaurant/restaurant_detail_screen.dart';
import '../cart/cart_screen.dart';
import '../profile/profile_screen.dart';
import 'category_food_screen.dart';
import '../order/order_history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HomeViewModel>().loadData(city: 'Mumbai');
      context.read<CartViewModel>().loadCart();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final home = context.watch<HomeViewModel>();
    final cart = context.watch<CartViewModel>();
    final auth = context.watch<AuthViewModel>();

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: RefreshIndicator(
        onRefresh: () => home.loadData(city: 'Mumbai'),
        child: CustomScrollView(
          slivers: [
            // ─── App Bar ──────────────────────────────────────────────
            SliverAppBar(
              expandedHeight: 190,
              floating: true,
              pinned: true,
              automaticallyImplyLeading: false,
              backgroundColor: AppTheme.primaryColor,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── Row 1: Location + Cart icon ──────────────
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on,
                                color: Colors.white70,
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              const Text(
                                'Mumbai, Maharashtra',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                              const Spacer(),
                              // Cart icon — right side, top row
                              Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  GestureDetector(
                                    onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) => const CartScreen()),
                                    ),
                                    child: Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color:
                                            Colors.white.withValues(alpha: 0.2),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.shopping_bag_outlined,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                    ),
                                  ),
                                  if (cart.itemCount > 0)
                                    Positioned(
                                      right: -2,
                                      top: -2,
                                      child: Container(
                                        width: 16,
                                        height: 16,
                                        decoration: const BoxDecoration(
                                          color: Colors.white,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Center(
                                          child: Text(
                                            '${cart.itemCount}',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: AppTheme.primaryColor,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          // ── Row 2: Profile Avatar + Greeting ──────────
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              GestureDetector(
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const ProfileScreen(),
                                  ),
                                ),
                                child: CircleAvatar(
                                  radius: 22,
                                  backgroundColor:
                                      Colors.white.withValues(alpha: 0.25),
                                  child: Text(
                                    auth.userName?.isNotEmpty == true
                                        ? auth.userName![0].toUpperCase()
                                        : 'U',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Hey ${auth.userName?.split(' ').first ?? 'there'} 👋',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const Text(
                                    'What would you like to eat?',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // ── Search bar ────────────────────────────────────────────
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(62),
                child: Container(
                  margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: TextField(
                    controller: _searchController,
                    onChanged: home.search,
                    decoration: InputDecoration(
                      hintText: 'Search restaurants or cuisines...',
                      prefixIcon: const Icon(Icons.search),
                      fillColor: Colors.white,
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                _searchController.clear();
                                home.search('');
                              },
                            )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    ),
                  ),
                ),
              ),
            ),

            // ─── Body ─────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: home.isLoading
                  // ── Loading ──
                  ? const Padding(
                      padding: EdgeInsets.all(80),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : home.isError
                      // ── Error state ──
                      ? _ErrorState(
                          message: home.errorMessage ?? 'Something went wrong.',
                          onRetry: () => home.retryLoad(),
                        )
                      // ── Loaded ──
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // ── Offer Banners ─────────────────────────
                            _OfferBanners(banners: home.offerBanners),

                            // ── Cuisine Chips ─────────────────────────
                            _CuisineChips(
                              selectedCuisine: home.selectedCuisine,
                              isLoading: home.isFilterLoading,
                              onCuisineSelected: (cuisine) =>
                                  home.filterByCuisine(cuisine),
                            ),

                            // ── Category Grid ─────────────────────────
                            _CategoryFilter(
                              categories: home.categories,
                              onCategorySelected: home.filterByCategory,
                            ),

                            // ── Top Rated ─────────────────────────────
                            if (home.topRated.isNotEmpty) ...[
                              const Padding(
                                padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                                child: Text(
                                  '⭐ Top Rated',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              SizedBox(
                                height: 200,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12),
                                  itemCount: home.topRated.length,
                                  itemBuilder: (_, i) =>
                                      _HorizontalRestaurantCard(
                                    restaurant: home.topRated[i],
                                  ),
                                ),
                              ),
                            ],

                            // ── All Restaurants header ─────────────────
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      _sectionTitle(home),
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  if (home.isFilterLoading)
                                    const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2),
                                    ),
                                ],
                              ),
                            ),

                            // ── Restaurant list / empty state ──────────
                            if (home.restaurants.isEmpty)
                              _EmptyState(
                                message: home.searchQuery.isNotEmpty
                                    ? 'No results for "${home.searchQuery}"'
                                    : home.selectedCuisine != null
                                        ? 'No ${home.selectedCuisine} restaurants found'
                                        : 'No restaurants available right now',
                              )
                            else
                              ...home.restaurants.map(
                                (r) => _RestaurantCard(restaurant: r),
                              ),

                            const SizedBox(height: 16),
                          ],
                        ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        selectedItemColor: AppTheme.primaryColor,
        unselectedItemColor: AppTheme.textSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 12,
        onTap: (index) {
          if (index == 1) {
            Navigator.push(
                context, MaterialPageRoute(builder: (_) => const CartScreen()));
          }
          if (index == 2) {
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const OrderHistoryScreen()));
          }
          if (index == 3) {
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()));
          }
        },
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Stack(
              children: [
                const Icon(Icons.shopping_bag_outlined),
                if (cart.itemCount > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${cart.itemCount}',
                          style: const TextStyle(
                            fontSize: 9,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            label: 'Cart',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Orders',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person_outlined),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  String _sectionTitle(HomeViewModel home) {
    if (home.searchQuery.isNotEmpty) {
      return 'Results for "${home.searchQuery}"';
    }
    if (home.selectedCuisine != null) {
      return '${home.selectedCuisine} Restaurants (${home.restaurants.length})';
    }
    return 'All Restaurants (${home.restaurants.length})';
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Error State
// ─────────────────────────────────────────────────────────────────────────────
class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 60),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.wifi_off_rounded,
                size: 40,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Oops!',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Empty State
// ─────────────────────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final String message;
  const _EmptyState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Center(
        child: Column(
          children: [
            const Icon(
              Icons.search_off,
              size: 60,
              color: AppTheme.textSecondary,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Cuisine Chips  ★ NEW ★
// ─────────────────────────────────────────────────────────────────────────────

const _kCuisineEmoji = {
  'All': '🍽️',
  'Indian': '🍛',
  'Chinese': '🥡',
  'Italian': '🍝',
  'Fast Food': '🍔',
  'Desserts': '🍰',
  'Pizza': '🍕',
  'Biryani': '🍚',
  'Healthy': '🥗',
  'Sushi': '🍱',
  'Seafood': '🦐',
  'Burgers': '🍔',
};

class _CuisineChips extends StatelessWidget {
  final String? selectedCuisine;
  final bool isLoading;
  final void Function(String? cuisine) onCuisineSelected;

  const _CuisineChips({
    required this.selectedCuisine,
    required this.isLoading,
    required this.onCuisineSelected,
  });

  @override
  Widget build(BuildContext context) {
    final cuisines = HomeViewModel.defaultCuisines;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 10),
          child: Text(
            'What are you craving?',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        SizedBox(
          height: 46,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: cuisines.length,
            itemBuilder: (_, i) {
              final label = cuisines[i];
              final isSelected = label == 'All'
                  ? selectedCuisine == null
                  : selectedCuisine == label;
              final emoji = _kCuisineEmoji[label] ?? '🍽️';

              return GestureDetector(
                onTap: isLoading
                    ? null
                    : () => onCuisineSelected(label == 'All' ? null : label),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(right: 10),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.primaryColor
                        : AppTheme.surfaceColor,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: isSelected
                          ? AppTheme.primaryColor
                          : AppTheme.dividerColor,
                      width: 1.5,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppTheme.primaryColor.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            )
                          ]
                        : [],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(emoji, style: const TextStyle(fontSize: 15)),
                      const SizedBox(width: 6),
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.w500,
                          color:
                              isSelected ? Colors.white : AppTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Offer Banners
// ─────────────────────────────────────────────────────────────────────────────
class _OfferBanners extends StatefulWidget {
  final List<Map<String, String>> banners;
  const _OfferBanners({required this.banners});

  @override
  State<_OfferBanners> createState() => _OfferBannersState();
}

class _OfferBannersState extends State<_OfferBanners> {
  final _pageController = PageController(viewportFraction: 0.9);
  int _current = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.banners.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        SizedBox(
          height: 160,
          child: PageView.builder(
            controller: _pageController,
            itemCount: widget.banners.length,
            onPageChanged: (i) => setState(() => _current = i),
            itemBuilder: (_, i) {
              final banner = widget.banners[i];
              final colorHex = banner['color'] ?? '#FF6B35';
              final Color bannerColor =
                  Color(int.parse('0xFF${colorHex.substring(1)}'));

              return Container(
                margin: const EdgeInsets.fromLTRB(4, 12, 4, 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    colors: [bannerColor, bannerColor.withValues(alpha: 0.7)],
                  ),
                ),
                child: Stack(
                  children: [
                    if (banner['imageUrl'] != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: CachedNetworkImage(
                          imageUrl: banner['imageUrl']!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          color: Colors.black.withValues(alpha: 0.4),
                          colorBlendMode: BlendMode.darken,
                          errorWidget: (_, __, ___) => const SizedBox(),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            banner['title'] ?? '',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            banner['subtitle'] ?? '',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Order Now',
                              style: TextStyle(
                                color: bannerColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            widget.banners.length,
            (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: _current == i ? 20 : 6,
              height: 6,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                color: _current == i
                    ? AppTheme.primaryColor
                    : AppTheme.dividerColor,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Category Filter (circles navigating to CategoryFoodScreen)
// ─────────────────────────────────────────────────────────────────────────────
const _kCategoryMeta = {
  'fast food': {'emoji': '🍔', 'bg': Color(0xFFFF6B35)},
  'pizza': {'emoji': '🍕', 'bg': Color(0xFFE84393)},
  'biryani': {'emoji': '🍚', 'bg': Color(0xFFFF9800)},
  'chinese': {'emoji': '🥡', 'bg': Color(0xFFE53935)},
  'desserts': {'emoji': '🍰', 'bg': Color(0xFFAB47BC)},
  'south indian': {'emoji': '🥘', 'bg': Color(0xFF43A047)},
  'north indian': {'emoji': '🍛', 'bg': Color(0xFFFF7043)},
  'healthy': {'emoji': '🥗', 'bg': Color(0xFF26A69A)},
  'burgers': {'emoji': '🍔', 'bg': Color(0xFFBF360C)},
  'rolls & wraps': {'emoji': '🌯', 'bg': Color(0xFF00897B)},
  'sandwiches': {'emoji': '🥪', 'bg': Color(0xFF6D4C41)},
  'pasta': {'emoji': '🍝', 'bg': Color(0xFFF4511E)},
  'sushi': {'emoji': '🍱', 'bg': Color(0xFF1565C0)},
  'seafood': {'emoji': '🦐', 'bg': Color(0xFF0288D1)},
  'kebabs': {'emoji': '🍢', 'bg': Color(0xFF8D6E63)},
  'street food': {'emoji': '🌮', 'bg': Color(0xFFFDD835)},
  'beverages': {'emoji': '🧃', 'bg': Color(0xFF29B6F6)},
  'ice cream': {'emoji': '🍦', 'bg': Color(0xFFEC407A)},
  'cake': {'emoji': '🎂', 'bg': Color(0xFFCE93D8)},
  'breakfast': {'emoji': '🍳', 'bg': Color(0xFFFFB300)},
  'thali': {'emoji': '🍽️', 'bg': Color(0xFF66BB6A)},
  'momos': {'emoji': '🥟', 'bg': Color(0xFF7E57C2)},
  'noodles': {'emoji': '🍜', 'bg': Color(0xFFEF5350)},
  'vegan': {'emoji': '🌱', 'bg': Color(0xFF388E3C)},
  'continental': {'emoji': '🍽️', 'bg': Color(0xFF5C6BC0)},
};

String _emojiFor(String name) {
  final key = name.toLowerCase();
  if (_kCategoryMeta.containsKey(key)) {
    return _kCategoryMeta[key]!['emoji'] as String;
  }
  for (final k in _kCategoryMeta.keys) {
    if (key.contains(k) || k.contains(key)) {
      return _kCategoryMeta[k]!['emoji'] as String;
    }
  }
  return '🍽️';
}

Color _bgFor(String name) {
  final key = name.toLowerCase();
  if (_kCategoryMeta.containsKey(key)) {
    return _kCategoryMeta[key]!['bg'] as Color;
  }
  for (final k in _kCategoryMeta.keys) {
    if (key.contains(k) || k.contains(key)) {
      return _kCategoryMeta[k]!['bg'] as Color;
    }
  }
  return const Color(0xFFFF6B35);
}

class _CategoryFilter extends StatelessWidget {
  final List<CategoryModel> categories;
  final void Function(int?) onCategorySelected;

  const _CategoryFilter({
    required this.categories,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Text(
            'Browse by Category',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        SizedBox(
          height: 110,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            itemCount: categories.length,
            itemBuilder: (_, i) {
              final cat = categories[i];
              final emoji = _emojiFor(cat.name);
              final bg = _bgFor(cat.name);
              return GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CategoryFoodScreen(
                      categoryId: cat.id,
                      categoryName: cat.name,
                      categoryEmoji: emoji,
                    ),
                  ),
                ),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 7),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 62,
                        height: 62,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: bg.withValues(alpha: 0.15),
                          border:
                              Border.all(color: bg.withValues(alpha: 0.4), width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: bg.withValues(alpha: 0.18),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: cat.imageUrl != null
                            ? ClipOval(
                                child: CachedNetworkImage(
                                  imageUrl: cat.imageUrl!,
                                  fit: BoxFit.cover,
                                  errorWidget: (_, __, ___) => Center(
                                    child: Text(emoji,
                                        style: const TextStyle(fontSize: 26)),
                                  ),
                                ),
                              )
                            : Center(
                                child: Text(emoji,
                                    style: const TextStyle(fontSize: 26)),
                              ),
                      ),
                      const SizedBox(height: 5),
                      SizedBox(
                        width: 68,
                        child: Text(
                          cat.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: bg,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Restaurant Card (vertical list)
// ─────────────────────────────────────────────────────────────────────────────
class _RestaurantCard extends StatelessWidget {
  final RestaurantModel restaurant;
  const _RestaurantCard({required this.restaurant});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RestaurantDetailScreen(restaurantId: restaurant.id),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        decoration: BoxDecoration(
          color: AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(16)),
                  child: CachedNetworkImage(
                    imageUrl: restaurant.imageUrl ??
                        'https://images.unsplash.com/photo-1559339352-11d035aa65de?w=600',
                    height: 160,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(
                      height: 160,
                      color: AppTheme.dividerColor,
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                    errorWidget: (_, __, ___) => Container(
                      height: 160,
                      color: const Color(0xFFFF6B35).withValues(alpha: 0.1),
                      child: const Icon(
                        Icons.restaurant,
                        size: 60,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ),
                ),
                if (restaurant.isVegOnly)
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Pure Veg',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                // Delivery time badge (top right)
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.access_time,
                            size: 11, color: Colors.white),
                        const SizedBox(width: 3),
                        Text(
                          '${restaurant.avgDeliveryTime} min',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    restaurant.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    restaurant.categories.isEmpty
                        ? 'Restaurant'
                        : restaurant.categories.map((c) => c.name).join(' • '),
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.star,
                          color: AppTheme.accentColor, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        restaurant.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        ' (${restaurant.totalRatings})',
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      const Spacer(),
                      const Icon(Icons.delivery_dining,
                          size: 14, color: AppTheme.textSecondary),
                      const SizedBox(width: 4),
                      Text(
                        restaurant.deliveryCharge == 0
                            ? 'Free Delivery'
                            : '₹${restaurant.deliveryCharge.toInt()} delivery',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  if (restaurant.minOrderAmount > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        'Min order: ₹${restaurant.minOrderAmount.toInt()}',
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Horizontal Card (Top Rated section)
// ─────────────────────────────────────────────────────────────────────────────
class _HorizontalRestaurantCard extends StatelessWidget {
  final RestaurantModel restaurant;
  const _HorizontalRestaurantCard({required this.restaurant});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RestaurantDetailScreen(restaurantId: restaurant.id),
        ),
      ),
      child: Container(
        width: 160,
        margin: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(14)),
              child: CachedNetworkImage(
                imageUrl: restaurant.imageUrl ??
                    'https://images.unsplash.com/photo-1559339352-11d035aa65de?w=300',
                height: 110,
                width: 160,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => Container(
                  height: 110,
                  color: AppTheme.primaryColor.withValues(alpha: 0.1),
                  child: const Icon(Icons.restaurant,
                      color: AppTheme.primaryColor),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    restaurant.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star,
                          color: AppTheme.accentColor, size: 13),
                      const SizedBox(width: 2),
                      Text(
                        restaurant.rating.toStringAsFixed(1),
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                      const Spacer(),
                      Text(
                        '${restaurant.avgDeliveryTime}m',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
