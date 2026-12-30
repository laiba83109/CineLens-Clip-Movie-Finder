import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:developer' as developer;

import 'package:url_launcher/url_launcher.dart';

Future<void> showReviewDialog(BuildContext context) async {
  int ratingCount = 4;

  // Load SharedPreferences
  var box = await SharedPreferences.getInstance();
  int val = box.getInt('rating') ?? 0;
  developer.log("Enter");
  developer.log(val.toString());

  // Check if dialog should be shown
  if (val <= 4) {
    developer.log("Dialog should be shown");
    // ignore: use_build_context_synchronously
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Color(0xffffffff),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0),
          ),
          titlePadding: EdgeInsets.zero,
          contentPadding: const EdgeInsets.only(left: 10, right: 10),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: Text(
                  'experience_question'.tr,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFEA7D11),
                  ),
                ),
              ),
              SizedBox(height: 20),
              Text(
                "rate_request".tr,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFFEA7D11),
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 13),
              RatingBar.builder(
                itemSize: 30,
                initialRating: 5,
                minRating: 1,
                direction: Axis.horizontal,
                allowHalfRating: false,
                itemCount: 5,
                itemPadding: EdgeInsets.zero,
                itemBuilder: (context, _) =>
                    Icon(Icons.star, color: Color(0xFFEA7D11)),
                onRatingUpdate: (rating) {
                  ratingCount = rating.toInt();
                },
              ),
              const SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: Container(
                      height: 30,
                      width: 105,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0xff71490A),
                            offset: const Offset(1.0, 0.0),
                            blurRadius: 7.2,
                            spreadRadius: 1.0,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Flexible(
                          child: Text(
                            'maybe_later'.tr,
                            style: TextStyle(
                              fontSize: 15,
                              color: Color(0xFFEA7D11),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      final prefs = await SharedPreferences.getInstance();

                      box.setInt('rating', ratingCount.toInt());

                      if (ratingCount >= 100) {
                        // ✅ Mark user as rated
                        await prefs.setBool('hasRated', true);
                      }

                      Navigator.of(context).pop();

                      // ✅ Launch Play Store link
                      const url =
                          'https://play.google.com/store/apps/details?id=com.appexsoft.cinelens.moviefinder&hl=en';
                      if (await canLaunchUrl(Uri.parse(url))) {
                        await launchUrl(
                          Uri.parse(url),
                          mode: LaunchMode.externalApplication,
                        );
                      } else {
                        throw 'Could not launch $url';
                      }
                    },
                    child: Container(
                      height: 30,
                      width: 105,
                      decoration: BoxDecoration(
                        color: Color(0xFFEA7D11),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0xFFEA7D11),
                            offset: const Offset(1.0, 0.0),
                            blurRadius: 4.2,
                            spreadRadius: 1.0,
                          ),
                        ],
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                      child: Center(
                        child: Flexible(
                          child: Text(
                            'rate_us'.tr,
                            style: TextStyle(fontSize: 15, color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  } else {
    developer.log("Dialog should not be shown. val: $val");
  }
}
