//language dialog

import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:movie_finder/constants/image_strings.dart';
import 'package:movie_finder/providers/language_pro.dart';
import 'package:provider/provider.dart';

Future<bool?> languagepickerdialog(BuildContext context, pref) async {
  if (!context.mounted) return null;
  var pro = Provider.of<updatelang>(context, listen: false);
  return showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.white24,
      barrierLabel: '',
      transitionDuration: const Duration(milliseconds: 610),
      transitionBuilder: (BuildContext context, Animation<double> a1,
              Animation<double> a2, Widget child) =>
          SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, -1),
              end: Offset.zero,
            ).animate(a1),
            child: Dialog(
              backgroundColor: const Color(0xffFF8E0A),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: SingleChildScrollView(
                child: Column(
                  children: <Widget>[
                    const SizedBox(height: 20),
                    Center(
                      child: Column(
                        children: [
                          Text(
                            "Select Language".tr,
                            style: const TextStyle(
                              fontSize: 26,
                              fontFamily: "trajanbold",
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(
                            height: 35,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              for (int i = 0; i < list1.length; i++) ...[
                                InkWell(
                                  onTap: () async {
                                    pro.selectedLang = list1[i]["code"];
                                    Get.updateLocale(
                                        Locale(list1[i]["locale"]));
                                    await pref.setString(
                                        'lang', list1[i]["locale"].toString());
                                    Navigator.pop(context, true);
                                    log(list1[i]["name"].toString());
                                    // Restart.restartApp();
                                  },
                                  child: SizedBox(
                                    height: 65,
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        SizedBox(
                                            height: 40,
                                            width: 40,
                                            child:
                                                Image.asset(list1[i]["image"])),
                                        textwidget(list1[i]["name"])
                                      ],
                                    ),
                                  ),
                                ),
                              ]
                            ],
                          ),
                          const SizedBox(
                            height: 25,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              for (int i = 0; i < list2.length; i++) ...[
                                InkWell(
                                  onTap: () async {
                                    pro.selectedLang = list2[i]["code"];
                                    Get.updateLocale(
                                        Locale(list2[i]["locale"]));
                                    await pref.setString(
                                        'lang', list2[i]["locale"].toString());
                                    Navigator.pop(context, true);
                                    log(list2[i]["name"].toString());
                                  },
                                  child: SizedBox(
                                    height: 65,
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        SizedBox(
                                            height: 40,
                                            width: 40,
                                            child:
                                                Image.asset(list2[i]["image"])),
                                        textwidget(list2[i]["name"])
                                      ],
                                    ),
                                  ),
                                ),
                              ]
                            ],
                          ),
                          const SizedBox(
                            height: 25,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              for (int i = 0; i < list3.length; i++) ...[
                                InkWell(
                                  onTap: () async {
                                    pro.selectedLang = list3[i]["code"];
                                    Get.updateLocale(
                                        Locale(list3[i]["locale"]));
                                    await pref.setString(
                                        'lang', list3[i]["locale"].toString());
                                    Navigator.pop(context, true);
                                    log(list3[i]["name"].toString());
                                  },
                                  child: SizedBox(
                                    height: 65,
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        SizedBox(
                                            height: 40,
                                            width: 40,
                                            child:
                                                Image.asset(list3[i]["image"])),
                                        textwidget(list3[i]["name"])
                                      ],
                                    ),
                                  ),
                                ),
                              ]
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(
                      height: 40,
                    )
                  ],
                ),
              ),
            ),
          ),
      pageBuilder: (context, anim1, anim2) {
        return Transform.rotate(
          angle: anim1.value,
        );
      });
}

Widget textwidget(String text) {
  return Text(
    text,
    style: const TextStyle(
        fontFamily: "inter",
        color: Colors.black,
        fontSize: 14,
        fontWeight: FontWeight.w400),
  );
}

List list1 = [
  {"name": "English", "image": englangflag, "locale": 'en', "code": 'en'},
  {"name": "हिंदी", "image": indiaflag, "locale": 'hi', "code": 'hi'},
  {"name": "Français", "image": franceflag, "locale": 'fr', "code": 'fr'},
  {"name": "عربي", "image": saudiarabiaflag, "locale": 'ar', "code": 'ar'},
];

List list2 = [
  {"name": "中文", "image": chinaflag, "locale": 'zh', "code": 'zh'},
  {
    "name": "Nederlands",
    "image": netherlandsflag,
    "locale": 'nl',
    "code": 'nl'
  },
  {"name": "Italiana", "image": italyflag, "locale": 'it', "code": 'it'},
  {"name": "日本語", "image": japanflag, "locale": 'ja', "code": 'ja'},
];

List list3 = [
  {"name": "한국어", "image": southkoreaflag, "locale": 'ko', "code": 'ko'},
  {"name": "Português", "image": portugalflag, "locale": 'pt', "code": 'pt'},
  {"name": "Española", "image": spainflag, "locale": 'es', "code": 'es'},
  {"name": "Türkçe", "image": turkeyflag, "locale": 'tr', "code": 'tr'},
];
