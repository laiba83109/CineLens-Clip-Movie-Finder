import 'package:animate_do/animate_do.dart';
// import 'package:carousel_slider/carousel_options.dart';
// import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
// import 'package:gradient_borders/box_borders/gradient_box_border.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';

import 'package:movie_finder/api/api_handler.dart';
import 'package:movie_finder/constants/colors.dart';
import 'package:movie_finder/constants/constants.dart';

import 'package:movie_finder/screens/loading_v3.dart';
// import 'package:movie_finder/widgets/slider-dot.dart';
import 'package:provider/provider.dart';
// import 'package:url_launcher/url_launcher.dart';

class FindMovieByUrl extends StatefulWidget {
  const FindMovieByUrl({super.key});

  @override
  _FindMovieByUrlState createState() => _FindMovieByUrlState();
}

class _FindMovieByUrlState extends State<FindMovieByUrl> {
  final TextEditingController _searchController = TextEditingController();
  int index = 0;

  void _submitUrl(BuildContext context) {
    final url = _searchController.text.trim();
    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('enter_valid_url'.tr)),
      );
      return;
    }

    final apiHandler = Provider.of<APIHandler>(context, listen: false);
    apiHandler.isLoading = true;
    apiHandler.detailsModel3 = null;

    apiHandler.processVideo(url, context, VideoInputType.url);

    Navigator.of(context).push(MaterialPageRoute(
      builder: (context) => const LoadingScreenV3(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xffFF900E),
        foregroundColor: Colors.black,
        title: Text('search_movie_by_url'.tr),
      ),
      body: SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                height: 100,
              ),

              Container(
                width: 500,
                height: 200,
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/images/enter_url.png'),
                    fit: BoxFit.contain,
                  ),
                ),
                child: Center(
                  child: Padding(
                    padding:
                        const EdgeInsets.only(top: 22), // Adjust positioning
                    child: SizedBox(
                      width: 250, // Adjust width to fit inside the container
                      child: TextField(
                        style: const TextStyle(color: Colors.black),
                        cursorColor: Colors.black,
                        controller: _searchController,
                        onSubmitted: (val) => _submitUrl(context),
                        decoration: InputDecoration(
                          focusColor: Colors.black,
                          // labelText: 'enter_movie_url'.tr,
                          // filled: true,
                          hintText: 'enter_movie_url'.tr,
                          hintStyle: TextStyle(color: Colors.black),
                          // fillColor: Colors.white,

                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          suffixIcon: IconButton(
                            icon: const Icon(
                              Icons.search,
                              color: Colors.black,
                            ),
                            onPressed: () => _submitUrl(context),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(
                height: 80,
              ),

              FadeInUpBig(
                child: SizedBox(
                  height: myheight * .28,
                  child: Image.asset(
                    'assets/images/home_bottom_icon.png',
                  ),
                ),
              ),
              // Expanded(
              //   child: Container(
              //     margin: const EdgeInsets.only(bottom: 20),
              //     child: Column(
              //       mainAxisAlignment: MainAxisAlignment.end,
              //       children: [
              //         Container(
              //           alignment: Alignment.center,
              //           margin: const EdgeInsets.only(left: 10),
              //           child: Text(
              //             'try_more_apps'.tr,
              //             style: const TextStyle(
              //                 color: Color(0xffFF900E),
              //                 fontSize: 17,
              //                 fontWeight: FontWeight.bold),
              //           ),
              //         ),
              //         Consumer<APIHandler>(
              //           builder: (context, pro, child) => apps.isNotEmpty
              //               ? SizedBox(
              //                   width: double.infinity,
              //                   child: Column(
              //                     children: [
              //                       Center(
              //                         child: Container(
              //                           alignment: Alignment.center,
              //                           width: 120,
              //                           height: 15,
              //                           child: Center(
              //                             child: ListView.builder(
              //                               scrollDirection: Axis.horizontal,
              //                               shrinkWrap: true,
              //                               itemCount: apps.length,
              //                               itemBuilder: (context, i) {
              //                                 return Dots(
              //                                   isoutlined:
              //                                       i == index ? false : true,
              //                                 );
              //                               },
              //                             ),
              //                           ),
              //                         ),
              //                       ),
              //                       const SizedBox(
              //                         height: 10,
              //                       ),
              //                       Padding(
              //                         padding: const EdgeInsets.all(8.0),
              //                         child: Container(
              //                           decoration: BoxDecoration(
              //                               border: const GradientBoxBorder(
              //                                 gradient: LinearGradient(colors: [
              //                                   Color(0xffFF4501),
              //                                   Color(0xffF98B0B)
              //                                 ]),
              //                                 width: 6,
              //                               ),
              //                               borderRadius:
              //                                   BorderRadius.circular(17)),
              //                           child: CarouselSlider.builder(
              //                             itemCount: apps.length,
              //                             itemBuilder: (BuildContext context,
              //                                 int itemIndex, int pageViewIndex) {
              //                               index = itemIndex;
              //                               WidgetsBinding.instance
              //                                   .addPostFrameCallback((_) {
              //                                 setState(() {});
              //                               });
              //                               return AssetImageContainer(
              //                                 ontap: () {
              //                                   final Uri url = Uri.parse(
              //                                       apps[itemIndex].link ?? '');
              //                                   if (apps[itemIndex].link != '') {
              //                                     launchUrl(url,
              //                                         mode: LaunchMode
              //                                             .externalApplication);
              //                                   }
              //                                 },
              //                                 img: apps[itemIndex].ad ?? '',
              //                               );
              //                             },
              //                             options: CarouselOptions(
              //                                 enlargeCenterPage: true,
              //                                 autoPlay: true,
              //                                 aspectRatio: 16 / 9,
              //                                 autoPlayCurve: Curves.fastOutSlowIn,
              //                                 enableInfiniteScroll: true,
              //                                 autoPlayAnimationDuration:
              //                                     const Duration(
              //                                         milliseconds: 800),
              //                                 viewportFraction: 1.0,
              //                                 disableCenter: true),
              //                           ),
              //                         ),
              //                       ),
              //                     ],
              //                   ),
              //                 )
              //               : const SizedBox.shrink(),
              //         ),
              //       ],
              //     ),
              //   ),
              // ),
            ],
          ),
        ),
      ),
    );
  }
}
