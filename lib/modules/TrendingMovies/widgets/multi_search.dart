import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:movie_finder/constants/colors.dart';
import 'package:movie_finder/modules/TrendingMovies/screens/details_screens.dart';
import 'package:movie_finder/modules/TrendingMovies/screens/details_screens_series.dart';

import '../models/movie.dart';
import '../models/series.dart';

class MultiSearchScreen extends StatefulWidget {
  const MultiSearchScreen({super.key});

  @override
  _MultiSearchScreenState createState() => _MultiSearchScreenState();
}

class _MultiSearchScreenState extends State<MultiSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<dynamic> searchResults = [];
  bool _searching = false;

  Future<void> _performSearch(String query) async {
    if (query.isEmpty || _searching) return;
    _searching = true;

    final String apiUrl =
        'https://api.themoviedb.org/3/search/multi?include_adult=true&language=en-US&page=1&query=${Uri.encodeQueryComponent(query)}';

    try {
      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {
          'Authorization':
              'Bearer eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiI0MDgyOWNlZTljODIyMThjYzJkNGM5NWE0ZWY3ZDk5NCIsInN1YiI6IjY0ZDUzMmMxZjQ5NWVlMDI5NDJlOTNjYyIsInNjb3BlcyI6WyJhcGlfcmVhZCJdLCJ2ZXJzaW9uIjoxfQ.UBSLjlMq4g3Wspt80tI8BhX67R8BbFa2gRCCSc0nD_0',
          'accept': 'application/json',
        },
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final results = data is Map ? data['results'] : null;
        setState(() {
          searchResults = results is List ? List<dynamic>.from(results) : [];
        });
      } else {
        setState(() => searchResults = []);
      }
    } catch (e) {
      debugPrint('multi search error: $e');
      if (mounted) setState(() => searchResults = []);
    } finally {
      _searching = false;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xffFF900E),
        foregroundColor: Colors.black,
        title: Text('search_movies'.tr),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _searchController,
              onSubmitted: (val) {
                _performSearch(_searchController.text);
              },
              decoration: InputDecoration(
                labelText: 'Search'.tr,
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () {
                    _performSearch(_searchController.text);
                  },
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: searchResults.length,
                itemBuilder: (context, index) {
                  final result = searchResults[index];
                  if (result is! Map) return const SizedBox.shrink();
                  final mediaType = result['media_type']?.toString();
                  return ListTile(
                    onTap: () {
                      try {
                        if (mediaType == 'movie') {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DetailScreen(
                                movie: Movie.fromJson(
                                  Map<String, dynamic>.from(result),
                                ),
                              ),
                            ),
                          );
                        } else if (mediaType == 'tv') {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SeriesDetailScreen(
                                series: Series.fromJson(
                                  Map<String, dynamic>.from(result),
                                ),
                              ),
                            ),
                          );
                        }
                      } catch (e) {
                        debugPrint('open search result error: $e');
                      }
                    },
                    leading: result['poster_path'] != null
                        ? SizedBox(
                            width: 56,
                            height: 84,
                            child: CachedNetworkImage(
                              imageUrl:
                                  'https://image.tmdb.org/t/p/w92${result['poster_path']}',
                              fit: BoxFit.cover,
                            ),
                          )
                        : const SizedBox.shrink(),
                    title: Text(
                      result['name']?.toString() ??
                          result['title']?.toString() ??
                          'N/A',
                    ),
                    subtitle: Text(result['overview']?.toString() ?? 'N/A'),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
