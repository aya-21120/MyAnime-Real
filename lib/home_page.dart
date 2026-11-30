
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:myanime_1/anime.dart';
import 'package:myanime_1/anime_card.dart';
import 'package:myanime_1/anime_service.dart';
import 'package:myanime_1/api_exception.dart';
import 'package:myanime_1/auth_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();

  final List<Anime> animes = [];

  int offset = 0;
  int totalCount = 0;

  // Refresh favorite icons when returning from Favorites.
  int favoritesRefreshKey = 0;

  bool isInitialLoading = true;
  bool isLoadingMore = false;
  bool hasNextPage = true;
  bool retryOnNextScroll = false;

  double? failedAtPixels;
  String searchText = '';
  String value = 'Loading ...';

  @override
  void initState() {
    super.initState();

    debugPrint("Home: initState");

    _scrollController.addListener(_onScroll);
    _getInitialData();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final pixels = _scrollController.position.pixels;

    if (retryOnNextScroll) {
      if (failedAtPixels != null &&
          (pixels - failedAtPixels!).abs() > 20) {
        retryOnNextScroll = false;
        _loadMore();
      }
      return;
    }

    if (pixels + 200 >=
        _scrollController.position.maxScrollExtent) {
      _loadMore();
    }
  }

  Future<void> _search(String query) async {
    searchText = query.trim();
    await _getInitialData();
  }

  Future<void> _clearSearch() async {
    _searchController.clear();
    searchText = '';
    await _getInitialData();
  }

  Future<void> _getInitialData() async {
    setState(() {
      isInitialLoading = true;
      isLoadingMore = false;
      hasNextPage = true;
      retryOnNextScroll = false;
      failedAtPixels = null;
      offset = 0;
      totalCount = 0;
      animes.clear();
      value = 'Loading ...';
    });

    try {
      final result = await AnimeService.getAllData(
        offset: 0,
        searchText: searchText,
      );

      if (!mounted) return;

      setState(() {
        animes.addAll(result.animes);
        offset = result.animes.length;
        totalCount = result.totalCount;
        hasNextPage = result.hasNextPage;
        isInitialLoading = false;
        value = 'Data Loaded';
      });
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() {
        isInitialLoading = false;
        value = e.message;
      });
    }
  }

  Future<void> _loadMore() async {
    if (isLoadingMore ||
        isInitialLoading ||
        !hasNextPage ||
        retryOnNextScroll) {
      return;
    }

    setState(() {
      isLoadingMore = true;
    });

    try {
      final result = await AnimeService.getAllData(
        offset: offset,
        searchText: searchText,
      );

      if (!mounted) return;

      setState(() {
        animes.addAll(result.animes);
        offset += result.animes.length;
        totalCount = result.totalCount;
        hasNextPage = result.hasNextPage;
        isLoadingMore = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingMore = false;
        retryOnNextScroll = true;
        failedAtPixels = _scrollController.hasClients
            ? _scrollController.position.pixels
            : null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          action: SnackBarAction(
            label: 'Retry',
            onPressed: () {
              retryOnNextScroll = false;
              _loadMore();
            },
          ),
        ),
      );
    }
  }

  Future<void> _refresh() async {
    await _getInitialData();
  }

  Future<void> _logout() async {
    await AuthService.logout();

    if (!mounted) return;

    context.go('/login');
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Anime'),
        actions: [
          IconButton(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.deepPurple,
              ),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  'Anime App',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                  ),
                ),
              ),
            ),

            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              onTap: () {
                Navigator.pop(context);
                context.go('/home');
              },
            ),

            ListTile(
              leading: const Icon(Icons.favorite),
              title: const Text('Favorites'),
              onTap: () async {
                Navigator.pop(context);

                await context.push('/fav');

                if (!mounted) return;

                setState(() {
                  favoritesRefreshKey++;
                });
              },
            ),

            const Divider(),

            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: _logout,
            ),
          ],
        ),
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: _search,
              decoration: InputDecoration(
                hintText: 'Search anime...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  onPressed: _clearSearch,
                  icon: const Icon(Icons.clear),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          Expanded(
            child: Builder(
              builder: (context) {
                if (isInitialLoading) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (animes.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          searchText.isNotEmpty && totalCount == 0
                              ? 'No anime found.'
                              : value,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _getInitialData,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: GridView.builder(
                    controller: _scrollController,
                    physics:
                    const AlwaysScrollableScrollPhysics(),
                    gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      childAspectRatio: 0.55,
                    ),
                    itemCount:
                    animes.length + (hasNextPage ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == animes.length) {
                        return Center(
                          child: isLoadingMore
                              ? const CircularProgressIndicator()
                              : const SizedBox.shrink(),
                        );
                      }

                      return AnimeCard(
                        key: ValueKey(
                          '${animes[index].id}-$favoritesRefreshKey',
                        ),
                        anime: animes[index],
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
