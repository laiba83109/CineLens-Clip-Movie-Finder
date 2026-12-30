import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:movie_finder/constants/colors.dart';
import 'package:movie_finder/constants/constants.dart';

// ignore: must_be_immutable
class SearchCard extends StatelessWidget {
  SearchCard(
    this.title,
    this.image,
    this.popularRating,
    this.mediatype, {
    super.key,
  });
  String title;
  ImageProvider image;
  String popularRating;
  String mediatype;
  double? width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: mywidth * .8,
      margin: const EdgeInsets.all(5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 150,
            width: 100,
            margin: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              image: DecorationImage(fit: BoxFit.cover, image: image),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.fromLTRB(8, 8, 8, 4),
                width: mywidth * 0.35,
                child: Text(
                  title,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.left,
                ),
              ),
              Container(
                margin: const EdgeInsets.fromLTRB(8, 4, 8, 4),
                width: mywidth * 0.35,
                child: Row(
                  children: [
                    Text(
                      'media_type'.tr,
                      style: TextStyle(color: Colors.white, fontSize: 14),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.left,
                    ),
                    Text(
                      mediatype.toString().toUpperCase(),
                      style: TextStyle(color: accent_secondary, fontSize: 14),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.left,
                    ),
                  ],
                ),
              ),
              Container(
                margin: const EdgeInsets.fromLTRB(8, 4, 8, 4),
                width: mywidth * .35,
                child: Row(
                  children: [
                    Text(
                      mediatype == 'person' ? 'popularity'.tr : 'rating'.tr,
                      style: TextStyle(color: accent_secondary, fontSize: 14),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.left,
                    ),
                    Text(
                      popularRating.toString(),
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.left,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
