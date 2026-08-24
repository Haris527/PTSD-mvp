import 'package:flutter/material.dart';

import '../../../shared/widgets/screen_padding.dart';
import '../models/content_item.dart';
import '../models/content_recommendations.dart';
import '../services/content_service.dart';

class ContentRecommendationsScreen extends StatefulWidget {
  const ContentRecommendationsScreen({super.key});

  @override
  State<ContentRecommendationsScreen> createState() =>
      _ContentRecommendationsScreenState();
}

class _ContentRecommendationsScreenState
    extends State<ContentRecommendationsScreen>
    with SingleTickerProviderStateMixin {
  final ContentService _contentService = ContentService();

  late final TabController _tabController;

  ContentRecommendations? _movies;
  ContentRecommendations? _songs;
  String? _loadError;
  final Set<int> _hidingIds = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadAll();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    try {
      final movies = await _contentService.getRecommendations('movie');
      final songs = await _contentService.getRecommendations('song');

      if (!mounted) {
        return;
      }

      setState(() {
        _movies = movies;
        _songs = songs;
        _loadError = null;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _loadError = "Could not load recommendations. Please try again.";
      });
    }
  }

  Future<void> _hideItem(ContentItem item, {required bool isMovie}) async {
    setState(() {
      _hidingIds.add(item.id);
    });

    try {
      await _contentService.dismissContent(item.id);

      if (!mounted) {
        return;
      }

      setState(() {
        if (isMovie) {
          _movies = ContentRecommendations(
            items: _movies!.items.where((i) => i.id != item.id).toList(),
            filteredCount: _movies!.filteredCount,
            dismissedCount: _movies!.dismissedCount + 1,
          );
        } else {
          _songs = ContentRecommendations(
            items: _songs!.items.where((i) => i.id != item.id).toList(),
            filteredCount: _songs!.filteredCount,
            dismissedCount: _songs!.dismissedCount + 1,
          );
        }

        _hidingIds.remove(item.id);
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _hidingIds.remove(item.id);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Could not hide this item. Please try again."),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Movies & Songs"),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: "Movies"),
            Tab(text: "Songs"),
          ],
        ),
      ),
      body: SafeArea(
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_loadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(_loadError!),
        ),
      );
    }

    if (_movies == null || _songs == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return TabBarView(
      controller: _tabController,
      children: [
        _buildList(_movies!, isMovie: true),
        _buildList(_songs!, isMovie: false),
      ],
    );
  }

  Widget _buildList(
    ContentRecommendations recommendations, {
    required bool isMovie,
  }) {
    if (recommendations.items.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Text("Nothing left to show here right now."),
        ),
      );
    }

    return ScreenPadding(
      child: ListView(
        children: [
          const SizedBox(height: 12),

          if (recommendations.filteredCount > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                color: Colors.blueGrey.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    recommendations.filteredCount == 1
                        ? "1 item hidden based on your trigger profile."
                        : "${recommendations.filteredCount} items hidden based on your trigger profile.",
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
            ),

          ...recommendations.items.map(
            (item) => _buildItemCard(item, isMovie: isMovie),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildItemCard(ContentItem item, {required bool isMovie}) {
    String? subtitle;

    if (isMovie) {
      final year = item.extraData != null ? item.extraData!['year'] : null;
      subtitle = year != null ? year.toString() : null;
    } else {
      final artist =
          item.extraData != null ? item.extraData!['artist'] : null;
      subtitle = artist != null ? artist.toString() : null;
    }

    final isHiding = _hidingIds.contains(item.id);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(
          isMovie ? Icons.movie_outlined : Icons.music_note_outlined,
        ),
        title: Text(item.title),
        subtitle: Text(
          subtitle != null
              ? "$subtitle - ${item.instructions}"
              : item.instructions,
        ),
        isThreeLine: true,
        trailing: isHiding
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : IconButton(
                icon: const Icon(Icons.visibility_off_outlined),
                tooltip: "Hide",
                onPressed: () => _hideItem(item, isMovie: isMovie),
              ),
      ),
    );
  }
}