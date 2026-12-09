import 'package:flutter/material.dart';

import '../../models/cat_breed.dart';
import '../../models/cat_fact.dart';
import '../../services/cat_service.dart';
import '../widgets/breed_card.dart';
import '../widgets/cat_palette.dart';
import '../widgets/error_view.dart';
import '../widgets/fact_card.dart';
import '../widgets/load_more_button.dart';
import '../widgets/loading_view.dart';
import '../widgets/paw_background.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const int _pageSize = 5;

  final CatService _service = CatService();

  bool _isLoading = true;
  bool _isFactLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;
  CatFact? _fact;
  List<CatBreed> _breeds = const [];
  int _currentPage = 0;
  int _lastPage = 0;
  int _totalBreeds = 0;

  bool get _hasMore => _currentPage < _lastPage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  String _messageOf(Object error) {
    return error is CatServiceException
        ? error.message
        : 'Terjadi kesalahan tak terduga. Coba lagi.';
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  /// Muat awal: fakta + halaman 1 ras. [silent] dipakai pull-to-refresh.
  Future<void> _loadData({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final fact = await _service.fetchRandomFact();
      final page = await _service.fetchBreeds(page: 1, limit: _pageSize);
      if (!mounted) return;
      setState(() {
        _fact = fact;
        _breeds = page.breeds;
        _currentPage = page.currentPage;
        _lastPage = page.lastPage;
        _totalBreeds = page.total;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = _messageOf(e);
        _isLoading = false;
      });
    }
  }

  /// Hanya mengganti fakta, daftar ras yang sudah dimuat tetap utuh.
  Future<void> _refreshFact() async {
    setState(() => _isFactLoading = true);
    try {
      final fact = await _service.fetchRandomFact();
      if (!mounted) return;
      setState(() {
        _fact = fact;
        _isFactLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isFactLoading = false);
      _showSnack(_messageOf(e));
    }
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore || !_hasMore) return;
    setState(() => _isLoadingMore = true);

    try {
      final page = await _service.fetchBreeds(
        page: _currentPage + 1,
        limit: _pageSize,
      );
      if (!mounted) return;
      setState(() {
        _breeds = [..._breeds, ...page.breeds];
        _currentPage = page.currentPage;
        _lastPage = page.lastPage;
        _totalBreeds = page.total;
        _isLoadingMore = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoadingMore = false);
      _showSnack(_messageOf(e));
    }
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const LoadingView(key: ValueKey('loading'));
    }

    final error = _errorMessage;
    if (error != null) {
      return ErrorView(
        key: const ValueKey('error'),
        message: error,
        onRetry: () => _loadData(),
      );
    }

    final fact = _fact;
    if (fact == null) return const SizedBox.shrink(key: ValueKey('empty'));

    return RefreshIndicator(
      key: const ValueKey('content'),
      color: CatPalette.amber,
      onRefresh: () => _loadData(silent: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          FactCard(fact: fact.fact, length: fact.length),
          const SizedBox(height: 24),
          Row(
            children: [
              const Text(
                '🐈 Ras Kucing',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0x26FFB84D),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${_breeds.length} dari $_totalBreeds',
                  style: const TextStyle(
                    fontSize: 12,
                    color: CatPalette.amber,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < _breeds.length; i++)
            BreedCard(breed: _breeds[i], index: i),
          LoadMoreButton(
            isLoading: _isLoadingMore,
            hasMore: _hasMore,
            total: _totalBreeds,
            onPressed: _loadMore,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PawBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: CatPalette.amber,
                      ),
                      child: const Text('🐱', style: TextStyle(fontSize: 26)),
                    ),
                    const SizedBox(width: 12),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Fakta Meong',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Data dari catfact.ninja',
                          style: TextStyle(
                            fontSize: 12,
                            color: CatPalette.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 350),
                    child: _buildBody(),
                  ),
                ),
                if (_errorMessage == null) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: CatPalette.amber,
                        foregroundColor: const Color(0xFF2A1A00),
                        shape: const StadiumBorder(),
                      ),
                      onPressed: (_isLoading || _isFactLoading)
                          ? null
                          : _refreshFact,
                      icon: _isFactLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.refresh),
                      label: const Text('Ambil Fakta Baru'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}