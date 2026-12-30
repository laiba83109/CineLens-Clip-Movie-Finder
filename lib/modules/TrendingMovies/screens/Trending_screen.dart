import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:movie_finder/constants/colors.dart';
import 'package:movie_finder/modules/TrendingMovies/api/api.dart';
import 'package:movie_finder/modules/TrendingMovies/api/sapi.dart';
import 'package:movie_finder/modules/TrendingMovies/models/movie.dart';
import 'package:movie_finder/modules/TrendingMovies/models/series.dart';
import 'package:movie_finder/modules/TrendingMovies/widgets/multi_search.dart';
import 'package:movie_finder/providers/ads_Provider.dart';
import 'package:movie_finder/widgets/animation/fade_animation.dart';
import 'package:provider/provider.dart';

import '../widgets/movies_slider.dart';
import '../widgets/trending_slider.dart';
import '../widgets/trending_slider_series.dart';

class TendingScreen extends StatefulWidget {
  const TendingScreen({Key? key}) : super(key: key);

  @override
  State<TendingScreen> createState() => _TendingScreenState();
}

class _TendingScreenState extends State<TendingScreen> {
  late Future<List<Movie>> trendingMovies;
  late Future<List<Movie>> topRatedMovies;
  late Future<List<Movie>> upcomingMovies;
  late Future<List<Series>> trendingSeries;
  late Future<List<Series>> topRatedSeries;
  late Future<List<Series>> popularSeries;
  late GoogleAdsController ads;

  @override
  void initState() {
    super.initState();
    ads = Provider.of<GoogleAdsController>(context, listen: false);

    trendingMovies = Api().getTrendingMovies();
    topRatedMovies = Api().getTopRatedMovies();
    // upcomingMovies = Api().getUpcomingMovies();
    trendingSeries = SApi().getTrendingSeries();
    topRatedSeries = SApi().getTopRatedSeries();
    popularSeries = SApi().getPopularSeries();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Scaffold(
        backgroundColor: primaryColor,
        appBar: AppBar(
          foregroundColor: Colors.black,
          backgroundColor: const Color(0xffFF900E),
          title: Text(
            'Movie Finder'.tr,
          ),
          actions: [
            IconButton(
                onPressed: () {
                  Navigator.of(context).push(
                      FadePageRouteBuilder(page: const MultiSearchScreen()));
                },
                icon: const Icon(Icons.search))
          ],
        ),
        body: Container(
          height: double.infinity,
          decoration: const BoxDecoration(
              // image: DecorationImage(
              //   fit: BoxFit.fill,
              //   image: AssetImage('assets/images/background.png'),
              // ),
              ),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionTitle('Trending Movies'.tr),
                  SizedBox(
                    child: FutureBuilder(
                      future: trendingMovies,
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return Center(
                            child: Text(snapshot.error.toString()),
                          );
                        } else if (snapshot.hasData) {
                          return TrendingSlider(
                            snapshot: snapshot,
                            ads: ads,
                          );
                        } else {
                          return const SizedBox(
                            height: 50,
                            child: Center(
                              child: CircularProgressIndicator(
                                color: Colors.black,
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  ),
                  SectionTitle('Top Rated Movies'.tr),
                  SizedBox(
                    child: FutureBuilder(
                      future: topRatedMovies,
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return Center(
                            child: Text(snapshot.error.toString()),
                          );
                        } else if (snapshot.hasData) {
                          return MoviesSlider(
                            snapshot: snapshot,
                            ads: ads,
                          );
                        } else {
                          return const SizedBox(
                            height: 50,
                            child: Center(
                              child: CircularProgressIndicator(
                                color: Colors.black,
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  ),
                  // const SectionTitle('Upcoming Movies'),
                  // SizedBox(
                  //   child: FutureBuilder(
                  //     future: upcomingMovies,
                  //     builder: (context, snapshot) {
                  //       if (snapshot.hasError) {
                  //         return Center(
                  //           child: Text(snapshot.error.toString()),
                  //         );
                  //       } else if (snapshot.hasData) {
                  //         return MoviesSlider(snapshot: snapshot);
                  //       } else {
                  //         return const Center(
                  //           child: CircularProgressIndicator(),
                  //         );
                  //       }
                  //     },
                  //   ),
                  // ),
                  SectionTitle('Trending TV Series'.tr),
                  SizedBox(
                    child: FutureBuilder(
                      future: trendingSeries,
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return Center(
                            child: Text(snapshot.error.toString()),
                          );
                        } else if (snapshot.hasData) {
                          return TrendingSliderSeries(
                            snapshot: snapshot,
                            ads: ads,
                          );
                        } else {
                          return const SizedBox(
                            height: 50,
                            child: Center(
                              child: CircularProgressIndicator(
                                color: Colors.black,
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  ),
                  SectionTitle('Top Rated TV Series'.tr),
                  SizedBox(
                    child: FutureBuilder(
                      future: topRatedSeries,
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return Center(
                            child: Text(snapshot.error.toString()),
                          );
                        } else if (snapshot.hasData) {
                          return TrendingSliderSeries(
                            snapshot: snapshot,
                            ads: ads,
                          );
                        } else {
                          return const SizedBox(
                            height: 50,
                            child: Center(
                              child: CircularProgressIndicator(
                                color: Colors.black,
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  ),
                  SectionTitle('Popular TV Series'.tr),
                  SizedBox(
                    child: FutureBuilder(
                      future: popularSeries,
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return Center(
                            child: Text(snapshot.error.toString()),
                          );
                        } else if (snapshot.hasData) {
                          return TrendingSliderSeries(
                            snapshot: snapshot,
                            ads: ads,
                          );
                        } else {
                          return const SizedBox(
                            height: 50,
                            child: Center(
                              child: CircularProgressIndicator(
                                color: Colors.black,
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;

  const SectionTitle(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(
          height: 10,
        ),
        Text(
          title,
          style: GoogleFonts.aBeeZee(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}
