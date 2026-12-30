import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:gradient_borders/box_borders/gradient_box_border.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:movie_finder/api/api_handler.dart';
import 'package:movie_finder/constants/colors.dart';
import 'package:movie_finder/constants/constants.dart';
import 'package:movie_finder/models/recomended_results_model.dart';
import 'package:movie_finder/screens/custom_movies_list_screen.dart';
import 'package:movie_finder/widgets/slider-dot.dart';
import 'package:movie_finder/widgets/widgets.dart';
import 'package:provider/provider.dart';
import 'package:unicons/unicons.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:movie_finder/providers/banner_ad_widget.dart';

// ignore: must_be_immutable
class MovieScreen extends StatefulWidget {
  MovieScreen(this.movieId, {super.key});
  String movieId;

  @override
  State<MovieScreen> createState() => _MovieScreenState();
}

class _MovieScreenState extends State<MovieScreen> {
  bool isLoading = true;
  List<Results> recommendedMovies = [];

  Future<void> fetchData() async {
    try {
      recommendedMovies =
          await APIHandler().getRecommendedMovie(widget.movieId);
    } catch (e) {
      recommendedMovies = [];
    }
    if (!mounted) return;
    setState(() {
      isLoading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: background_primary,
      body: isLoading
          ? SafeArea(
              child: SizedBox(
                height: myheight,
                width: mywidth,
                child: const MyLoadingWidget(),
              ),
            )
          : SafeArea(
              child: SizedBox(
                height: myheight,
                width: mywidth,
                child: FutureBuilder(
                  future: APIHandler().getMovieDetail(widget.movieId),
                  builder: (context, AsyncSnapshot snapshot) {
                    if (snapshot.hasData && snapshot.data != null) {
                      var status = snapshot.data!.status.toString();
                      var releaseDate = snapshot.data!.releaseDate.toString();
                      return ListView(
                        scrollDirection: Axis.vertical,
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        children: [
                          Stack(
                            children: [
                              Container(
                                width: size.width,
                                height: size.height * 0.40 > 300
                                    ? size.height * 0.40
                                    : 300,
                                decoration: BoxDecoration(
                                  image: DecorationImage(
                                    image: snapshot.data!.backdropPath == null
                                        ? const AssetImage(
                                                "assets/LoadingImage.png",
                                              )
                                              as ImageProvider
                                        : ResizeImage(
                                            NetworkImage(
                                              "https://image.tmdb.org/t/p/w780${snapshot.data!.backdropPath}",
                                            ),
                                            width: 780,
                                          ),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              Container(
                                width: size.width,
                                height: size.height * 0.40 > 300
                                    ? size.height * 0.40
                                    : 300,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.transparent,
                                      Colors.transparent,
                                      background_primary.withOpacity(0.50),
                                      background_primary.withOpacity(0.75),
                                      background_primary.withOpacity(0.90),
                                      background_primary.withOpacity(1.00),
                                    ],
                                  ),
                                ),
                              ),
                              Container(
                                width: size.width,
                                height: size.height * 0.35 > 300
                                    ? size.height * 0.35
                                    : 300,
                                margin: const EdgeInsets.all(8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Text(
                                      snapshot.data!.voteAverage
                                          .toString()
                                          .substring(0, 3),
                                      style: const TextStyle(
                                        fontSize: 40,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white,
                                      ),
                                    ),
                                    Text(
                                      snapshot.data!.title.toString(),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: const TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white,
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              'copy_url'.tr,
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            SizedBox(width: 8),
                                            CircularButtons(
                                              UniconsLine.copy,
                                              onTap: () async {
                                                HapticFeedback.lightImpact();
                                                try {
                                                  final link =
                                                      await APIHandler()
                                                          .getTrailerLink(
                                                            snapshot.data!.id
                                                                .toString(),
                                                            "movie",
                                                          );
                                                  await Clipboard.setData(
                                                    ClipboardData(text: link),
                                                  );

                                                  // Optional: Show a snackbar to confirm copy
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        'link_copied'.tr,
                                                      ),
                                                      duration: Duration(
                                                        seconds: 2,
                                                      ),
                                                    ),
                                                  );
                                                } catch (e) {
                                                  // Handle any errors
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        'failed_copy_link'.tr,
                                                      ),
                                                      duration: Duration(
                                                        seconds: 2,
                                                      ),
                                                    ),
                                                  );
                                                }
                                              },
                                            ),
                                          ],
                                        ),
                                        // CircularButtons(
                                        //   UniconsLine.plus,
                                        //   onTap: () {
                                        //     HapticFeedback.lightImpact();
                                        //     pshowDialog(context,
                                        //         widget.movieId, "movie");
                                        //   },
                                        // ),
                                        Visibility(
                                          visible: snapshot.data!.adult,
                                          child: CircularButtons(
                                            UniconsLine.eighteen_plus,
                                            onTap: () {},
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          FutureBuilder(
                            future: APIHandler().getMovieGenres(
                              widget.movieId,
                              "movie",
                            ),
                            builder: (context, AsyncSnapshot snapshot) {
                              if (snapshot.hasData) {
                                return Container(
                                  height: 36,
                                  width: size.width,
                                  margin: const EdgeInsets.only(left: 8),
                                  child: ListView.builder(
                                    scrollDirection: Axis.horizontal,
                                    shrinkWrap: true,
                                    physics: const BouncingScrollPhysics(),
                                    itemCount: snapshot.data.length,
                                    itemBuilder: (context, index) {
                                      return TextContainer(
                                        snapshot.data![index].name.toString(),
                                        const EdgeInsets.only(right: 8),
                                        const Color(0xFF14303B),
                                      );
                                    },
                                  ),
                                );
                              } else {
                                return TextContainer(
                                  'loading'.tr,
                                  const EdgeInsets.all(8),
                                  const Color(0xFF14303B),
                                );
                              }
                            },
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TitleText('status'.tr),
                              Row(
                                children: [
                                  TextContainer(
                                    status,
                                    const EdgeInsets.only(
                                      left: 8,
                                      right: 8,
                                      bottom: 8,
                                    ),
                                    const Color(0xFF382E39),
                                  ),
                                  TextContainer(
                                    "release".tr +
                                        DateFormat.yMMMMd().format(
                                          DateTime.parse(releaseDate),
                                        ),
                                    const EdgeInsets.only(
                                      left: 8,
                                      right: 8,
                                      bottom: 8,
                                    ),
                                    const Color(0xFF545551),
                                  ),
                                ],
                              ),
                              TitleText('overview'.tr),
                              TextContainer(
                                snapshot.data!.overview.toString().isEmpty ||
                                        snapshot.data!.overview.toString() ==
                                            "null"
                                    ? 'no_overview'.tr
                                    : snapshot.data!.overview.toString(),
                                const EdgeInsets.all(8),
                                const Color(0xFF0F1D39),
                              ),
                              TitleText('recommendations'.tr),
                              CustomListMovie(recommendedMovies),
                            ],
                          ),
                        ],
                      );
                    } else if (snapshot.connectionState ==
                        ConnectionState.done) {
                      return Center(
                        child: Text('Movie not Found!'.tr),
                      );
                    } else {
                      return const MyLoadingWidget();
                      // return CircularProgressIndicator();
                    }
                  },
                ),
              ),
            ),
      bottomNavigationBar: const bannerwidget(),
    );
  }
}

class MyLoadingWidget extends StatefulWidget {
  const MyLoadingWidget({Key? key}) : super(key: key);

  @override
  _MyLoadingWidgetState createState() => _MyLoadingWidgetState();
}

class _MyLoadingWidgetState extends State<MyLoadingWidget> {
  int index = 0;
  double myheight =
      200; // You may need to replace these values with your actual height and width
  double mywidth = 200;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: myheight,
      width: mywidth,
      decoration: const BoxDecoration(
        image: DecorationImage(
          fit: BoxFit.fill,
          image: AssetImage('assets/images/background.png'),
        ),
      ),
      child: Container(
        height: myheight,
        margin: const EdgeInsets.only(top: 40),
        child: SingleChildScrollView(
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
                    width: mywidth,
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
                          color: Colors.black,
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
                                                    if (mounted)
                                                      setState(() {});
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
      ),
    );
  }
}
