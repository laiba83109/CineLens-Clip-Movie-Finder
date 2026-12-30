import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:gradient_borders/box_borders/gradient_box_border.dart';
import 'package:movie_finder/constants/constants.dart';
import 'package:movie_finder/main.dart';
import 'package:movie_finder/providers/language_pro.dart';
import 'package:movie_finder/providers/purchase_controller.dart';
import 'package:movie_finder/screens/OnBoarding/InAppPurcahsePage.dart';
import 'package:movie_finder/widgets/language_picker_dialog.dart';
import 'package:provider/provider.dart';
import 'package:movie_finder/widgets/rate_us_dialog.dart';
import 'package:url_launcher/url_launcher.dart';

class DrawerWidget extends StatefulWidget {
  const DrawerWidget({super.key});

  @override
  State<DrawerWidget> createState() => _DrawerWidgetState();
}

class _DrawerWidgetState extends State<DrawerWidget> {
  @override
  Widget build(BuildContext context) {
    double myheight = MediaQuery.of(context).size.height;
    double mywidth = MediaQuery.of(context).size.width;
    var selectedLang = Provider.of<updatelang>(
      context,
      listen: false,
    ).selectedLang;
    return SafeArea(
      child: Align(
        alignment: Alignment.topLeft,
        child: Container(
          width: 270,
          height: 690,
          child: Container(
            width: mywidth * 0.75,
            decoration: BoxDecoration(
              border: GradientBoxBorder(
                gradient: LinearGradient(
                  begin: Alignment.bottomRight,
                  end: Alignment.topRight,
                  colors: [Color(0xffFF900E), Color(0xffFF900E)],
                ),
                width: 3,
              ),
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
            ),
            child: Drawer(
              backgroundColor: const Color(0xffFF900E),
              child: SafeArea(
                child: Stack(
                  children: [
                    ListView(
                      shrinkWrap: true,
                      physics:
                          const NeverScrollableScrollPhysics(), // Disable scrolling effect
                      children: [
                        Stack(
                          children: [
                            Container(
                              alignment: Alignment.center,
                              margin: const EdgeInsets.only(top: 8),
                              child: Text(
                                'Movie Finder'.tr,
                                style: TextStyle(
                                  letterSpacing: 1,
                                  color: Colors.black,
                                  fontWeight: FontWeight.w900,
                                  fontSize:
                                      selectedLang.toLowerCase() == 'es' ||
                                          selectedLang.toLowerCase() == 'fr'
                                      ? 18
                                      : selectedLang.toLowerCase() == 'pt'
                                      ? 25
                                      : 30,
                                ),
                              ),
                            ),
                            Center(
                              child: Container(
                                height: myheight * 0.11,
                                margin: EdgeInsets.only(top: myheight * 0.064),
                                decoration: const BoxDecoration(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(50),
                                  ),
                                ),
                                child: Image.asset(
                                  'assets/images/app-icon.jpg',
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            Container(
                              margin: EdgeInsets.only(
                                top: myheight * 0.19,
                                left: mywidth * 0.03,
                              ),
                              child: Text(
                                '${'Version'.tr} 1.0.9',
                                style: const TextStyle(color: Colors.black),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        // const Divider(),
                        Material(
                          color: Colors.white,
                          child: Container(
                            height: myheight,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (!PurchaseController.hasYearlyPurchase)
                                  ListTile(
                                    leading: const Icon(
                                      Icons.lock_open,
                                      color: Colors.black,
                                    ),
                                    title: Text(
                                      'subscription'.tr,
                                      style:
                                          const TextStyle(color: Colors.black),
                                    ),
                                    onTap: () async {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              InAppPurchasePage(lang: lang!),
                                        ),
                                      );
                                    },
                                  ),
                                ListTile(
                                  leading: const Icon(
                                    Icons.translate,
                                    color: Colors.black,
                                  ),
                                  title: Text(
                                    'languages'.tr,
                                    style: const TextStyle(color: Colors.black),
                                  ),
                                  onTap: () async {
                                    await languagepickerdialog(context, prefs);
                                  },
                                ),
                                ListTile(
                                  leading: const Icon(
                                    Icons.apps,
                                    color: Colors.black,
                                  ),
                                  title: Text(
                                    'More Apps'.tr,
                                    style: const TextStyle(color: Colors.black),
                                  ),
                                  onTap: () async {
                                    if (consentstatus == true) {
                                      isopenadready = true;
                                    }
                                    if (Platform.isAndroid) {
                                      await launchUrl(
                                        Uri.parse(
                                          'https://play.google.com/store/apps/dev?id=4730059111577040107',
                                        ),
                                      );
                                    } else if (Platform.isIOS) {
                                      await launchUrl(
                                        Uri.parse(
                                          'https://sites.google.com/view/cine-lens-clip-movie-finder-/home',
                                        ),
                                      );
                                    }
                                  },
                                ),
                                ListTile(
                                  leading: const Icon(
                                    Icons.thumb_up,
                                    color: Colors.black,
                                  ),
                                  title: Text(
                                    'Rate App'.tr,
                                    style: const TextStyle(color: Colors.black),
                                  ),
                                  onTap: () async {
                                    if (consentstatus == true) {
                                      isopenadready = true;
                                    }
                                    if (Platform.isAndroid) {
                                      await launchUrl(
                                        Uri.parse(
                                          'https://play.google.com/store/apps/details?id=com.appexsoft.cinelens.moviefinder&hl=en',
                                        ),
                                      );
                                    } else if (Platform.isIOS) {
                                      await launchUrl(
                                        Uri.parse(
                                          'https://sites.google.com/view/cine-lens-clip-movie-finder-/home',
                                        ),
                                      );
                                    }
                                  },
                                ),
                                ListTile(
                                  leading: const Icon(
                                    Icons.feedback,
                                    color: Colors.black,
                                  ),
                                  title: Text(
                                    'feedback'.tr,
                                    style: const TextStyle(color: Colors.black),
                                  ),
                                  onTap: () async {
                                    if (consentstatus == true) {
                                      isopenadready = true;
                                    }
                                    if (Platform.isAndroid) {
                                      String email = Uri.encodeComponent(
                                        "appexsoft@gmail.com",
                                      );
                                      String subject = Uri.encodeComponent(
                                        "Cinelens App Feedback",
                                      );
                                      String body = Uri.encodeComponent(
                                        "Hi! I'm Cinelens App User",
                                      );
                                      debugPrint(
                                        subject,
                                      ); //output: Instrument%20App
                                      Uri mail = Uri.parse(
                                        "mailto:$email?subject=$subject&body=$body",
                                      );
                                      if (await launchUrl(mail)) {
                                        //email app opened
                                      } else {
                                        //email app is not opened
                                      }
                                    } else if (Platform.isIOS) {
                                      String email = Uri.encodeComponent(
                                        "appexsoft@gmail.com",
                                      );
                                      String subject = Uri.encodeComponent(
                                        "Cinelens App Feedback",
                                      );
                                      String body = Uri.encodeComponent(
                                        "Hi! I'm Cinelens App User",
                                      );
                                      debugPrint(
                                        subject,
                                      ); //output: Instrument%20App
                                      Uri mail = Uri.parse(
                                        "mailto:$email?subject=$subject&body=$body",
                                      );
                                      if (await launchUrl(mail)) {
                                        //email app opened
                                      } else {
                                        //email app is not opened
                                      }
                                    }
                                  },
                                ),
                                ListTile(
                                  leading: const Icon(
                                    Icons.lock,
                                    color: Colors.black,
                                  ),
                                  title: Text(
                                    'Privacy Policy'.tr,
                                    style: const TextStyle(color: Colors.black),
                                  ),
                                  onTap: () async {
                                    if (consentstatus == true) {
                                      isopenadready = true;
                                    }
                                    if (Platform.isAndroid) {
                                      await launchUrl(
                                        Uri.parse(
                                          'https://sites.google.com/view/cinelensclip-moviefinder/home',
                                        ),
                                      );
                                    } else if (Platform.isIOS) {
                                      await launchUrl(
                                        Uri.parse(
                                          'https://sites.google.com/view/cine-lens-clip-movie-finder-/home',
                                        ),
                                      );
                                    }
                                  },
                                ),
                                ListTile(
                                  leading: const Icon(
                                    Icons.exit_to_app,
                                    color: Colors.black,
                                  ),
                                  title: Text(
                                    'Exit'.tr,
                                    style: const TextStyle(color: Colors.black),
                                  ),
                                  onTap: () async {
                                    final rateResult = await showDialog<bool>(
                                      context: context,
                                      builder: (context) =>
                                          const RateUsDialog(),
                                    );
                                    if (rateResult == false) {
                                      showExitDialog(context);
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  //============ Exit Dialog ======================
  // Exit Dialog=========
}

Future<bool> showExitDialog(BuildContext context) async {
  return await showDialog(
    barrierDismissible: false,
    context: context,
    builder: (context) => Directionality(
      textDirection: TextDirection.ltr,
      child: AlertDialog(
        backgroundColor: const Color(0xffF99521),
        title: Text("Exit app".tr, style: const TextStyle(color: Colors.black)),
        content: Text(
          "Do you want to Exit this app?".tr,
          style: const TextStyle(color: Colors.black),
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.of(context).pop(false);
            },
            icon: const Icon(Icons.cancel, color: Colors.white),
            label: Text('No'.tr, style: const TextStyle(color: Colors.white)),
          ),
          TextButton.icon(
            onPressed: () {
              SystemNavigator.pop();
            },
            icon: const Icon(Icons.logout, color: Colors.white),
            label: Text('Yes'.tr, style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    ),
  );
}
