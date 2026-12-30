import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:movie_finder/api/api_handler.dart';
import 'package:movie_finder/models/search_result_model.dart';
import 'package:movie_finder/providers/ads_Provider.dart';
import 'package:movie_finder/providers/purchase_controller.dart';
import 'package:movie_finder/screens/view_movie_screen.dart';
import 'package:movie_finder/widgets/card_widget.dart';
import 'package:movie_finder/widgets/native_ad_widgets.dart';
import 'package:provider/provider.dart';

class SearchResultsScreen extends StatefulWidget {
  final List<String> keywords;

  const SearchResultsScreen({super.key, required this.keywords});

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  List<SearchResult> searchResults = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadResults();
  }

  Future<void> _loadResults() async {
    final pro = Provider.of<APIHandler>(context, listen: false);
    final query = widget.keywords.join(' ');
    final results = await pro.getMovieDetailsByName(query);

    if (!mounted) return;
    setState(() {
      searchResults = results ?? [];
      isLoading = false;
    });

    if (searchResults.isEmpty) {
      EasyLoading.showToast('No movies found for the search.'.tr);
    }
  }

  bool get _showListAds =>
      !PurchaseController.isAdFree && searchResults.isNotEmpty;

  int get _adsAfterEveryThree => searchResults.length ~/ 3;

  bool get _hasTrailingAd =>
      searchResults.isNotEmpty && searchResults.length % 3 != 0;

  int get _listItemCount {
    if (!_showListAds) return searchResults.length;
    return searchResults.length +
        _adsAfterEveryThree +
        (_hasTrailingAd ? 1 : 0);
  }

  bool _isAdIndex(int index) {
    if (!_showListAds) return false;
    final groupedAds = _adsAfterEveryThree;
    if (index < groupedAds * 4) {
      return index % 4 == 3;
    }
    return _hasTrailingAd && index == _listItemCount - 1;
  }

  int _movieIndexFor(int index) {
    if (!_showListAds) return index;
    final groupedAds = _adsAfterEveryThree;
    if (index < groupedAds * 4) {
      return (index ~/ 4) * 3 + (index % 4);
    }
    return groupedAds * 3 + (index - groupedAds * 4);
  }

  void _openMovie(SearchResult item) {
    final ads = Provider.of<GoogleAdsController>(context, listen: false);

    void go() {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => MovieScreen(item.id.toString()),
        ),
      );
    }

    if (!PurchaseController.isAdFree) {
      ads.showInfoIntAd(onDismissed: go);
    } else {
      go();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff1A242F),
      appBar: AppBar(
        foregroundColor: Colors.black,
        backgroundColor: const Color(0xffFF900E),
        title: Text('search_results'.tr),
      ),
      body: SafeArea(
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xffFF900E)),
              )
            : searchResults.isEmpty
            ? Center(
                child: Text(
                  'No movies found for the search.'.tr,
                  style: const TextStyle(color: Colors.white70, fontSize: 16),
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                itemCount: _listItemCount,
                itemBuilder: (context, index) {
                  if (_isAdIndex(index)) {
                    return SmallNativeAdWidget(
                      key: ValueKey('search-native-$index'),
                    );
                  }
                  final item = searchResults[_movieIndexFor(index)];
                  final url = item.posterPath;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: InkWell(
                      onTap: () => _openMovie(item),
                      child: SearchCard(
                        item.title ?? item.name ?? 'No Title',
                        url == null
                            ? const AssetImage('assets/LoadingImage.png')
                            : ResizeImage(
                                CachedNetworkImageProvider(
                                  'https://image.tmdb.org/t/p/w342$url',
                                ),
                                width: 342,
                              ),
                        item.voteAverage?.toString() ?? 'N/A',
                        'movie',
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
