import 'package:flutter/material.dart';
import 'models/meal.dart';
import 'models/meal_category.dart';
import 'services/meal_api.dart';
import 'services/favorites_storage.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MealMateApp());
}

const Color terracotta = Color(0xFFC66B4E);
const Color cream = Color(0xFFFFF9F2);
const Color ink = Color(0xFF302923);

class MealMateApp extends StatelessWidget {
  const MealMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MealMate',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(seedColor: terracotta, surface: cream),
        appBarTheme: const AppBarTheme(
          backgroundColor: cream, foregroundColor: ink, elevation: 0,
          centerTitle: false,
        ),
        fontFamily: 'Roboto',
      ),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;
  final MealApi _api = MealApi();
  final FavoritesStorage _storage = FavoritesStorage();
  List<Meal> _favorites = [];
  bool _favoritesLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    try {
      final saved = await _storage.loadFavorites();
      if (!mounted) return;
      setState(() {
        _favorites = saved;
        _favoritesLoaded = true;
      });
    } catch (_) {
      if (mounted) setState(() => _favoritesLoaded = true);
    }
  }

  bool _isFavorite(Meal meal) => _favorites.any((item) => item.id == meal.id);

  Future<void> _toggleFavorite(Meal meal) async {
    setState(() {
      if (_isFavorite(meal)) {
        _favorites.removeWhere((item) => item.id == meal.id);
      } else {
        _favorites.add(meal);
      }
    });
    await _storage.saveFavorites(_favorites);
  }

  void _openDetails(Meal meal) {
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => MealDetailScreen(
        meal: meal,
        api: _api,
        isFavorite: _isFavorite(meal),
        onFavorite: () => _toggleFavorite(meal),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(api: _api, onMealTap: _openDetails),
      SearchScreen(api: _api, onMealTap: _openDetails),
      FavoritesScreen(
        meals: _favorites,
        loaded: _favoritesLoaded,
        onMealTap: _openDetails,
        isFavorite: _isFavorite,
        onFavorite: _toggleFavorite,
      ),
    ];

    return Scaffold(
      body: SafeArea(child: IndexedStack(index: _tab, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        backgroundColor: Colors.white,
        indicatorColor: terracotta.withOpacity(.14),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
          NavigationDestination(icon: Icon(Icons.favorite_border), selectedIcon: Icon(Icons.favorite), label: 'Favorites'),
        ],
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  final MealApi api;
  final ValueChanged<Meal> onMealTap;
  const HomeScreen({super.key, required this.api, required this.onMealTap});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<MealCategory>> _categories;

  @override
  void initState() {
    super.initState();
    _categories = widget.api.getCategories();
  }

  void _retry() => setState(() => _categories = widget.api.getCategories());

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<MealCategory>>(
      future: _categories,
      builder: (context, snapshot) {
        return CustomScrollView(slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 8),
            sliver: SliverToBoxAdapter(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('MEALMATE', style: TextStyle(letterSpacing: 3, color: terracotta, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                const Text('Discover something\ndelicious.', style: TextStyle(fontSize: 34, height: 1.12, fontWeight: FontWeight.w800, color: ink)),
                const SizedBox(height: 9),
                Text('Find a recipe for every craving.', style: TextStyle(color: ink.withOpacity(.65), fontSize: 15)),
                const SizedBox(height: 22),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(color: const Color(0xFFF3E4D6), borderRadius: BorderRadius.circular(20)),
                  child: const Row(children: [
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('A little inspiration', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: ink)),
                      SizedBox(height: 5),
                      Text('Explore dishes from around the world.', style: TextStyle(color: ink)),
                    ])),
                    Icon(Icons.restaurant_menu, size: 42, color: terracotta),
                  ]),
                ),
                const SizedBox(height: 24),
                const Text('Browse categories', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: ink)),
                const SizedBox(height: 12),
              ],
            )),
          ),
          if (snapshot.connectionState == ConnectionState.waiting)
            const SliverFillRemaining(child: Center(child: CircularProgressIndicator(color: terracotta)))
          else if (snapshot.hasError)
            SliverFillRemaining(child: ErrorPanel(message: 'We could not load categories.', onRetry: _retry))
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
              sliver: SliverLayoutBuilder(builder: (context, constraints) {
                final width = constraints.crossAxisExtent;
                final count = width > 850 ? 4 : width > 560 ? 3 : 2;
                return SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: count, crossAxisSpacing: 13, mainAxisSpacing: 13, childAspectRatio: .88,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final category = snapshot.data![index];
                      return CategoryCard(category: category, onTap: () {
                        Navigator.push(context, MaterialPageRoute(
                          builder: (_) => CategoryMealsScreen(category: category, api: widget.api, onMealTap: widget.onMealTap),
                        ));
                      });
                    },
                    childCount: snapshot.data?.length ?? 0,
                  ),
                );
              }),
            ),
        ]);
      },
    );
  }
}

class CategoryCard extends StatelessWidget {
  final MealCategory category;
  final VoidCallback onTap;
  const CategoryCard({super.key, required this.category, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(child: Image.network(category.imageUrl, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Icon(Icons.restaurant, size: 42, color: terracotta))),
        Padding(padding: const EdgeInsets.all(12), child: Text(category.name,
          maxLines: 1, overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: ink))),
      ])),
    );
  }
}

class CategoryMealsScreen extends StatefulWidget {
  final MealCategory category;
  final MealApi api;
  final ValueChanged<Meal> onMealTap;
  const CategoryMealsScreen({super.key, required this.category, required this.api, required this.onMealTap});

  @override
  State<CategoryMealsScreen> createState() => _CategoryMealsScreenState();
}

class _CategoryMealsScreenState extends State<CategoryMealsScreen> {
  late Future<List<Meal>> _meals;
  @override
  void initState() {
    super.initState();
    _meals = widget.api.getMealsByCategory(widget.category.name);
  }
  void _retry() => setState(() => _meals = widget.api.getMealsByCategory(widget.category.name));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.category.name)),
      body: FutureBuilder<List<Meal>>(future: _meals, builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: terracotta));
        if (snapshot.hasError) return ErrorPanel(message: 'Could not load these recipes.', onRetry: _retry);
        final meals = snapshot.data ?? [];
        if (meals.isEmpty) return const Center(child: Text('No recipes found.'));
        return MealGrid(meals: meals, onTap: widget.onMealTap);
      }),
    );
  }
}

class MealGrid extends StatelessWidget {
  final List<Meal> meals;
  final ValueChanged<Meal> onTap;
  const MealGrid({super.key, required this.meals, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final count = constraints.maxWidth > 850 ? 4 : constraints.maxWidth > 560 ? 3 : 2;
      return GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: count, crossAxisSpacing: 13, mainAxisSpacing: 13, childAspectRatio: .82,
        ),
        itemCount: meals.length,
        itemBuilder: (_, index) => MealCard(meal: meals[index], onTap: () => onTap(meals[index])),
      );
    });
  }
}

class MealCard extends StatelessWidget {
  final Meal meal;
  final VoidCallback onTap;
  const MealCard({super.key, required this.meal, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white, borderRadius: BorderRadius.circular(18), clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(child: Image.network(meal.imageUrl, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Icon(Icons.dinner_dining, size: 42, color: terracotta))),
        Padding(padding: const EdgeInsets.all(11), child: Text(meal.name, maxLines: 2, overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600, color: ink))),
      ])),
    );
  }
}

class MealDetailScreen extends StatefulWidget {
  final Meal meal;
  final MealApi api;
  final bool isFavorite;
  final VoidCallback onFavorite;
  const MealDetailScreen({super.key, required this.meal, required this.api, required this.isFavorite, required this.onFavorite});

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  late Future<Meal?> _details;
  bool _favorite = false;

  @override
  void initState() {
    super.initState();
    _favorite = widget.isFavorite;
    _details = widget.api.getMealDetails(widget.meal.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recipe details'), actions: [
        IconButton(
          tooltip: _favorite ? 'Remove from favorites' : 'Add to favorites',
          onPressed: () {
            setState(() => _favorite = !_favorite);
            widget.onFavorite();
          },
          icon: Icon(_favorite ? Icons.favorite : Icons.favorite_border, color: terracotta),
        ),
      ]),
      body: FutureBuilder<Meal?>(
        future: _details,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: terracotta));
          if (snapshot.hasError) return ErrorPanel(message: 'Could not load recipe details.', onRetry: () => setState(() => _details = widget.api.getMealDetails(widget.meal.id)));
          final meal = snapshot.data ?? widget.meal;
          return SingleChildScrollView(child: Center(child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 850),
            child: Padding(padding: const EdgeInsets.fromLTRB(20, 4, 20, 30), child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(borderRadius: BorderRadius.circular(22), child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Image.network(meal.imageUrl, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(Icons.restaurant, size: 60)),
                )),
                const SizedBox(height: 18),
                Text(meal.name, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: ink)),
                const SizedBox(height: 7),
                Text([meal.category, meal.area].where((x) => x != null && x.isNotEmpty).join(' • '),
                  style: const TextStyle(color: terracotta, fontWeight: FontWeight.w600)),
                const SizedBox(height: 24),
                const Text('Ingredients', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: ink)),
                const SizedBox(height: 10),
                ...meal.ingredients.map((ingredient) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Icon(Icons.circle, size: 7, color: terracotta),
                    const SizedBox(width: 10),
                    Expanded(child: Text(ingredient, style: const TextStyle(fontSize: 15))),
                  ]),
                )),
                const SizedBox(height: 22),
                const Text('Instructions', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: ink)),
                const SizedBox(height: 10),
                Text(meal.instructions?.trim().isNotEmpty == true ? meal.instructions! : 'Instructions are not available.',
                  style: const TextStyle(fontSize: 15, height: 1.65)),
              ],
            )),
          )));
        },
      ),
    );
  }
}

class SearchScreen extends StatefulWidget {
  final MealApi api;
  final ValueChanged<Meal> onMealTap;
  const SearchScreen({super.key, required this.api, required this.onMealTap});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  List<Meal> _results = [];
  bool _loading = false;
  String? _error;
  bool _searched = false;

  Future<void> _search() async {
    final query = _controller.text.trim();
    if (query.isEmpty) return;
    setState(() { _loading = true; _error = null; _searched = true; });
    try {
      final meals = await widget.api.searchMeals(query);
      if (mounted) setState(() => _results = meals);
    } catch (_) {
      if (mounted) setState(() => _error = 'Search failed. Check your connection and try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(20, 24, 20, 14), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Find your next meal', style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold, color: ink)),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
              decoration: InputDecoration(
                hintText: 'Search recipes by name',
                prefixIcon: const Icon(Icons.search),
                filled: true, fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
              ),
            )),
            const SizedBox(width: 8),
            IconButton.filled(
              style: IconButton.styleFrom(backgroundColor: terracotta, foregroundColor: Colors.white, padding: const EdgeInsets.all(16)),
              onPressed: _loading ? null : _search,
              icon: const Icon(Icons.arrow_forward),
            ),
          ]),
        ],
      )),
      Expanded(child: _loading
        ? const Center(child: CircularProgressIndicator(color: terracotta))
        : _error != null
          ? ErrorPanel(message: _error!, onRetry: _search)
          : !_searched
            ? const Center(child: Text('Type a meal name to get started.'))
            : _results.isEmpty
              ? const Center(child: Text('No recipes found. Try another name.'))
              : MealGrid(meals: _results, onTap: widget.onMealTap)),
    ]);
  }
}

class FavoritesScreen extends StatelessWidget {
  final List<Meal> meals;
  final bool loaded;
  final ValueChanged<Meal> onMealTap;
  final bool Function(Meal) isFavorite;
  final ValueChanged<Meal> onFavorite;
  const FavoritesScreen({super.key, required this.meals, required this.loaded, required this.onMealTap, required this.isFavorite, required this.onFavorite});

  @override
  Widget build(BuildContext context) {
    if (!loaded) return const Center(child: CircularProgressIndicator(color: terracotta));
    return Column(children: [
      const Padding(padding: EdgeInsets.fromLTRB(20, 26, 20, 14), child: Align(
        alignment: Alignment.centerLeft,
        child: Text('Your favorites', style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold, color: ink)),
      )),
      Expanded(child: meals.isEmpty
        ? const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.favorite_border, size: 54, color: terracotta),
            SizedBox(height: 10),
            Text('No favorites yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 5),
            Text('Tap the heart on a recipe to save it.'),
          ]))
        : LayoutBuilder(builder: (context, constraints) {
            final count = constraints.maxWidth > 850 ? 4 : constraints.maxWidth > 560 ? 3 : 2;
            return GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: count, crossAxisSpacing: 13, mainAxisSpacing: 13, childAspectRatio: .82),
              itemCount: meals.length,
              itemBuilder: (_, index) => Stack(children: [
                Positioned.fill(child: MealCard(meal: meals[index], onTap: () => onMealTap(meals[index]))),
                Positioned(right: 5, top: 5, child: CircleAvatar(
                  backgroundColor: Colors.white.withOpacity(.95),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    icon: const Icon(Icons.favorite, color: terracotta),
                    onPressed: () => onFavorite(meals[index]),
                  ),
                )),
              ]),
            );
          })),
    ]);
  }
}

class ErrorPanel extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const ErrorPanel({super.key, required this.message, required this.onRetry});
  @override
  Widget build(BuildContext context) {
    return Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.wifi_off, size: 45, color: terracotta),
        const SizedBox(height: 12),
        Text(message, textAlign: TextAlign.center),
        const SizedBox(height: 14),
        FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: terracotta),
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: const Text('Try again'),
        ),
      ],
    )));
  }
}
