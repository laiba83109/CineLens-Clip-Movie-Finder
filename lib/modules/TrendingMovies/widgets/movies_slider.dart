import 'package:animate_do/animate_do.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:movie_finder/modules/TrendingMovies/screens/details_screens.dart';
import 'package:movie_finder/providers/ads_Provider.dart';
import 'package:movie_finder/providers/purchase_controller.dart';
import 'package:provider/provider.dart';
import '../constant.dart';

class MoviesSlider extends StatelessWidget {
  final GoogleAdsController ads;
  const MoviesSlider({super.key, required this.snapshot, required this.ads});
  final AsyncSnapshot snapshot;
  @override
  Widget build(BuildContext context) {
    Provider.of<PurchaseController>(context, listen: false);
    final ads = Provider.of<GoogleAdsController>(context, listen: false);
    return SizedBox(
      height: 200,
      width: double.infinity,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: snapshot.data!.length,
        itemBuilder: (context, index) {
          return FadeInDownBig(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  // if (ads.infoStatus == true) {
                  // ads.showinfointad(isApplovinShown);
                  // }
                  !PurchaseController.isAdFree ? ads.showInfoIntAd() : null;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DetailScreen(
                        movie:
                            snapshot.data[index], // Removed 'const' from here
                      ),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      height: 200,
                      width: 150,
                      child: CachedNetworkImage(
                        filterQuality: FilterQuality.high,
                        fit: BoxFit.cover,
                        memCacheWidth: 450,
                        imageUrl:
                            '${Constants.imageUrl}${snapshot.data![index].posterPath}',
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
