import 'package:animate_do/animate_do.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:movie_finder/modules/TrendingMovies/constant.dart';
import 'package:movie_finder/modules/TrendingMovies/screens/details_screens_series.dart';
import 'package:movie_finder/providers/ads_Provider.dart';
import 'package:movie_finder/providers/purchase_controller.dart';
import 'package:provider/provider.dart';

class TrendingSliderSeries extends StatelessWidget {
  final GoogleAdsController ads;
  const TrendingSliderSeries({
    super.key,
    required this.snapshot,
    required this.ads,
  });

  final AsyncSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    Provider.of<PurchaseController>(context, listen: false);
    final ads = Provider.of<GoogleAdsController>(context, listen: false);

    return SizedBox(
      width: double.infinity,
      child: CarouselSlider.builder(
        itemCount: snapshot.data!.length,
        itemBuilder: (context, itemIndex, pageViewIndex) {
          return FadeInDownBig(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  !PurchaseController.isAdFree ? ads.showInfoIntAd() : null;
                  // if (ads.infoStatus == true) {
                  //   ads.showinfointad(isApplovinShown);
                  // }
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SeriesDetailScreen(
                        series: snapshot
                            .data[itemIndex], // Pass the TV series object
                      ),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      height: 300,
                      width: 200,
                      child: CachedNetworkImage(
                        imageUrl:
                            '${Constants.imageUrl}${snapshot.data[itemIndex].posterPath}',
                        filterQuality: FilterQuality.high,
                        fit: BoxFit.cover,
                        memCacheWidth: 600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
        options: CarouselOptions(
          height: 300,
          autoPlay: true,
          viewportFraction: 0.65,
          autoPlayCurve: Curves.fastOutSlowIn,
          autoPlayAnimationDuration: const Duration(seconds: 2),
          enlargeCenterPage: true,
          pageSnapping: true,
        ),
      ),
    );
  }
}
