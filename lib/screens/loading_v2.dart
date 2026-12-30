import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_options.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:gradient_borders/box_borders/gradient_box_border.dart';
import 'package:movie_finder/constants/constants.dart';
import 'package:movie_finder/models/search_result_model.dart';
import 'package:movie_finder/providers/ads_Provider.dart';
import 'package:movie_finder/providers/purchase_controller.dart';
import 'package:movie_finder/screens/search_results_screen.dart';
import 'package:movie_finder/screens/view_movie_screen.dart';
import 'package:movie_finder/widgets/slider-dot.dart';
import 'package:provider/provider.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:movie_finder/api/api_handler.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:movie_finder/widgets/native_ad_widgets.dart';

class LoadingScreenV2 extends StatefulWidget {
  const LoadingScreenV2({super.key});

  @override
  State<LoadingScreenV2> createState() => _LoadingScreenV2State();
}

class _LoadingScreenV2State extends State<LoadingScreenV2> {
  Duration estimatedDuration = const Duration(seconds: 30);
  List<SearchResult> searchResults = [];
  int index = 0;
  int findno = 0;
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    final api = Provider.of<APIHandler>(context, listen: false);
    api.getapps();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _openSearchResults(APIHandler pro) {
    if (pro.relatedMovies.isEmpty) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => SearchResultsScreen(
          keywords: List<String>.from(pro.relatedMovies),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pro = Provider.of<APIHandler>(context);

    return WillPopScope(
      onWillPop: () async {
        if (pro.isLoading && pro.detailsModel2 == null) {
          return false;
        }
        return true;
      },
      child: Scaffold(
        backgroundColor: const Color(0xff1A242F),
        appBar: AppBar(
          foregroundColor: Colors.black,
          backgroundColor: const Color(0xffFF900E),
          title: Text(
            !pro.isLoading && pro.detailsModel2 != null
                ? 'This might be the movie'
                : 'Movie Finder'.tr,
          ),
        ),
        body: SafeArea(
          bottom: pro.isLoading,
          child: pro.isLoading
              ? _buildLoadingWidget()
              : pro.detailsModel2 != null
              ? _buildDetailsWidget(pro)
              : _buildEmptyState(),
        ),
        bottomNavigationBar: pro.isLoading
            ? null
            : const MediumNativeAdWidget(),
      ),
    );
  }

  Widget _buildLoadingWidget() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        image: DecorationImage(
          fit: BoxFit.fill,
          image: AssetImage('assets/images/background.png'),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(top: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Column(
              children: [
                Text(
                  'Finding Movie'.tr,
                  style: const TextStyle(color: Colors.white, fontSize: 20),
                ),
                const SizedBox(height: 20),
                Text(
                  'estimated_duration'.tr,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
                const SizedBox(height: 5),
                Container(
                  alignment: Alignment.center,
                  height: 250,
                  width: double.infinity,
                  child: Lottie.asset(
                    'assets/lottie/loading .json',
                    fit: BoxFit.cover,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            //== Slider==
            Container(
              margin: const EdgeInsets.only(bottom: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    alignment: Alignment.center,
                    child: Text(
                      'Try More Apps'.tr,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Consumer<APIHandler>(
                    builder: (context, pro, child) => apps.isNotEmpty
                        ? SizedBox(
                            width: double.infinity,
                            child: Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      border: const GradientBoxBorder(
                                        gradient: LinearGradient(
                                          colors: [
                                            Color(0xffFF4501),
                                            Color(0xffF98B0B),
                                          ],
                                        ),
                                        width: 6,
                                      ),
                                      borderRadius: BorderRadius.circular(17),
                                    ),
                                    child: CarouselSlider.builder(
                                      itemCount: apps.length,
                                      itemBuilder:
                                          (
                                            BuildContext context,
                                            int itemIndex,
                                            int pageViewIndex,
                                          ) {
                                            index = itemIndex;
                                            WidgetsBinding.instance
                                                .addPostFrameCallback((_) {
                                                  if (mounted) setState(() {});
                                                });
                                            return AssetImageContainer(
                                              ontap: () {
                                                final Uri url = Uri.parse(
                                                  apps[itemIndex].link ?? '',
                                                );
                                                if (apps[itemIndex].link !=
                                                    '') {
                                                  launchUrl(
                                                    url,
                                                    mode: LaunchMode
                                                        .externalApplication,
                                                  );
                                                }
                                              },
                                              img: apps[itemIndex].ad ?? '',
                                            );
                                          },
                                      options: CarouselOptions(
                                        enlargeCenterPage: true,
                                        autoPlay: true,
                                        aspectRatio: 16 / 9,
                                        autoPlayCurve: Curves.fastOutSlowIn,
                                        enableInfiniteScroll: true,
                                        autoPlayAnimationDuration:
                                            const Duration(milliseconds: 800),
                                        viewportFraction: 1.0,
                                        disableCenter: true,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Center(
                                  child: Container(
                                    alignment: Alignment.center,
                                    width: 120,
                                    height: 15,
                                    child: Center(
                                      child: ListView.builder(
                                        scrollDirection: Axis.horizontal,
                                        shrinkWrap: true,
                                        itemCount: apps.length,
                                        itemBuilder: (context, i) {
                                          return Dots(
                                            isoutlined: i == index
                                                ? false
                                                : true,
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Text(
        'No movie data found.'.tr,
        style: const TextStyle(fontSize: 18),
      ),
    );
  }

  Widget _buildDetailsWidget(APIHandler pro) {
    final model = pro.detailsModel2!;
    Provider.of<PurchaseController>(context, listen: false);
    final ads = Provider.of<GoogleAdsController>(context, listen: false);

    // Manage showAll outside builder so it persists properly
    bool showAll = false;

    // Find the best word (highest frequency logic replaced by taking the first prediction)
    String bestWord = model.predictions.isNotEmpty
        ? model.predictions.first
        : "";

    return StatefulBuilder(
      builder: (context, setState) {
        List<String> words = model.predictions.toSet().toList();

        // If we have search results, promote its title (or matching keywords) to the top
        if (searchResults.isNotEmpty) {
          final movieTitle =
              (searchResults[0].title ?? searchResults[0].name ?? "")
                  .toLowerCase();
          List<String> matchingWords = [];
          List<String> otherWords = [];

          for (var word in words) {
            if (movieTitle.contains(word.toLowerCase()) ||
                word.toLowerCase().contains(movieTitle)) {
              matchingWords.add(word);
            } else {
              otherWords.add(word);
            }
          }
          words = [...matchingWords, ...otherWords];
        }

        List<String> displayWords = showAll ? words : words.take(15).toList();

        void handleSearch() {
          findno++;
          if (!PurchaseController.isAdFree) {
            ads.showInfoIntAd(onDismissed: () => _openSearchResults(pro));
          } else {
            _openSearchResults(pro);
          }
        }

        return Container(
          color: const Color(0xff1A242F), // Dark navy background
          child: Stack(
            children: [
              SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 20,
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 8),
                    // Prediction Section
                    Builder(
                      builder: (context) {
                        List<SearchResult> displayPredictions = [];

                        if (searchResults.isNotEmpty) {
                          displayPredictions = searchResults.take(1).toList();
                        } else {
                          displayPredictions = pro.smartPredictions;
                        }

                        if (displayPredictions.length == 2) {
                          return Row(
                            children: [
                              Expanded(
                                child: _buildPredictionCard(
                                  displayPredictions[0],
                                  "",
                                  isCompact: true,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildPredictionCard(
                                  displayPredictions[1],
                                  "",
                                  isCompact: true,
                                ),
                              ),
                            ],
                          );
                        }

                        return _buildPredictionCard(
                          displayPredictions.isNotEmpty
                              ? displayPredictions[0]
                              : null,
                          bestWord,
                        );
                      },
                    ),
                    const SizedBox(height: 40),

                    // Related Words Section
                    Text(
                      'Alternative Movies'.tr,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 24),

                    Wrap(
                      spacing: 8,
                      runSpacing: 10,
                      alignment: WrapAlignment.center,
                      children: [
                        for (var word in displayWords)
                          InkWell(
                            onTap: () {
                              if (pro.relatedMovies.contains(word)) {
                                pro.relatedMovies.remove(word);
                              } else {
                                pro.relatedMovies.add(word);
                              }
                              if (context.mounted) setState(() {});
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: pro.relatedMovies.contains(word)
                                    ? const Color(0xffFF900E)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: const Color(0xffFF900E),
                                  width: 1.5,
                                ),
                              ),
                              child: Text(
                                word,
                                style: TextStyle(
                                  color: pro.relatedMovies.contains(word)
                                      ? Colors.black
                                      : Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),

                    if (words.length > 15) ...[
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: () {
                          if (context.mounted)
                            setState(() => showAll = !showAll);
                        },
                        child: Text(
                          showAll ? 'Show Less'.tr : 'Show More'.tr,
                          style: const TextStyle(color: Color(0xffFF900E)),
                        ),
                      ),
                    ],

                    const SizedBox(height: 88),
                  ],
                ),
              ),

              // Bottom buttons
              Positioned(
                bottom: 16,
                left: 16,
                right: 16,
                child: Row(
                  children: [
                    Expanded(
                      child: _buildActionButton(
                        title: 'search_again'.tr,
                        icon: Icons.refresh,
                        isPrimary: false,
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildActionButton(
                        title: 'find_movie'.tr,
                        icon: Icons.search,
                        isPrimary: true,
                        onPressed: pro.relatedMovies.isEmpty
                            ? null
                            : handleSearch,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActionButton({
    required String title,
    required IconData icon,
    required bool isPrimary,
    required VoidCallback? onPressed,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: isPrimary
            ? const Color(0xffFF900E)
            : const Color(0xff2C3949),
        foregroundColor: isPrimary ? Colors.black : Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: isPrimary
              ? BorderSide.none
              : const BorderSide(color: Color(0xffFF900E), width: 1.5),
        ),
        elevation: 0,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildPredictionCard(
    SearchResult? movie,
    String backupTitle, {
    bool isCompact = false,
  }) {
    final ads = Provider.of<GoogleAdsController>(context, listen: false);
    return InkWell(
      onTap: movie == null
          ? null
          : () {
              if (!PurchaseController.isAdFree) {
                ads.showInfoIntAd(
                  onDismissed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => MovieScreen(movie.id.toString()),
                      ),
                    );
                  },
                );
              } else {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => MovieScreen(movie.id.toString()),
                  ),
                );
              }
            },
      child: Container(
        width: double.infinity,
        height: 280,
        decoration: BoxDecoration(
          color: const Color(0xff2C3949),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xffFF900E), width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
          image: movie?.posterPath != null
              ? DecorationImage(
                  image: ResizeImage(
                    CachedNetworkImageProvider(
                      "https://image.tmdb.org/t/p/w780${movie!.posterPath}",
                    ),
                    width: 780,
                  ),
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  colorFilter: ColorFilter.mode(
                    Colors.black.withOpacity(0.2),
                    BlendMode.darken,
                  ),
                )
              : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            children: [
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    vertical: isCompact ? 10 : 16,
                    horizontal: isCompact ? 10 : 20,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withOpacity(0.9),
                        Colors.black.withOpacity(0.5),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        (movie?.title ?? movie?.name ?? backupTitle)
                            .toUpperCase(),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: const Color(0xffFF900E),
                          fontSize: isCompact ? 16 : 22,
                          fontWeight: FontWeight.bold,
                          letterSpacing: isCompact ? 0.8 : 1.2,
                        ),
                      ),
                      if (movie == null)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            'analyzing_keywords'.tr,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
