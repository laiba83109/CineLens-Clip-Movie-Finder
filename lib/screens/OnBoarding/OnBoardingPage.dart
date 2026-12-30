import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:movie_finder/constants/colors.dart';
import 'package:movie_finder/screens/OnBoarding/OnBoardingController.dart';
import 'package:movie_finder/screens/landing_screen.dart';

// ignore: must_be_immutable
class OnBoardingPage extends StatefulWidget {
  OnBoardingPage({super.key, required this.lang});
  String lang;

  @override
  State<OnBoardingPage> createState() => _OnBoardingPageState();
}

class _OnBoardingPageState extends State<OnBoardingPage> {
  OnBoardingController controller = Get.put(OnBoardingController());

  int currentPage = 0;

  void _startAutoPageChange() {}

  @override
  void initState() {
    _startAutoPageChange();
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    var sixe = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Container(
            color: primaryColor,
            height: double.infinity,
            width: double.infinity,

            // child: controller.selectedPage.value == 0
            //     ? Image.asset("assets/images/onboardingBG.png",
            //         fit: BoxFit.fill)
            //     : const SizedBox(),
          ),
          SafeArea(
            child: Container(
              height: double.infinity,
              width: double.infinity,
              child: Obx(() {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Visibility(
                          visible: controller.selectedPage.value != 0,
                          child: InkWell(
                            onTap: () {
                              // Get.offAll(LandingScreen(
                              //   lang: widget.lang,
                              // ));
                              Get.off(() => LandingScreen(lang: widget.lang));
                            },
                            child: Stack(
                              children: [
                                Container(
                                  width: Get.width * 0.3,
                                  height: Get.height * 0.08,
                                  decoration: BoxDecoration(
                                    color: Color(0xffFF900E),
                                    borderRadius: BorderRadius.only(
                                      bottomLeft: Radius.circular(100),
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    'skip'.tr,
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      // decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          const Spacer(),
                          Obx(() {
                            return SizedBox(
                              height: Get.height * .3,
                              child: controller.selectedPage.value == 4
                                  ? null
                                  : Image.asset(
                                      controller.onBoarding[controller
                                          .selectedPage
                                          .value]["image"],
                                    ),
                            );
                          }),
                          const Spacer(),
                          Text(
                            controller.onBoarding[controller
                                .selectedPage
                                .value]["title"],
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                              fontSize: 24,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Center(
                            child: Container(
                              width: sixe.width * .8,
                              child: Text(
                                controller.onBoarding[controller
                                    .selectedPage
                                    .value]["subtitle"],
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: controller.selectedPage.value != 0
                                      ? FontWeight.w400
                                      : FontWeight.normal,
                                  fontSize: controller.selectedPage.value != 0
                                      ? 16
                                      : 20,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 50),
                    Obx(() {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (
                            int i = 0;
                            i < controller.dotsLength.value;
                            i++
                          ) ...{
                            Container(
                              height: 15,
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: 15,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: controller.selectedPage.value == i
                                    ? Color(0xffFF900E)
                                    : Colors.white,
                              ),
                            ),
                          },
                        ],
                      );
                    }),
                    const SizedBox(height: 30),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Obx(() {
                          return Visibility(
                            visible: controller.selectedPage.value != 0,
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: TextButton(
                                onPressed: () {
                                  if (controller.selectedPage.value != 0) {
                                    controller.selectedPage.value -= 1;
                                  }
                                },
                                child: Text(
                                  'prev'.tr,
                                  style: TextStyle(
                                    fontSize: 20,
                                    color: Colors.white,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                        InkWell(
                          onTap: () {
                            // print("prede");
                            // MobileAds.instance.openAdInspector((p0) {});
                            // return;
                            if (controller.selectedPage.value != 3) {
                              controller.selectedPage.value += 1;
                            } else {
                              Get.off(() => LandingScreen(lang: widget.lang));
                              // Get.offAll(LandingScreen(
                              //   lang: widget.lang,
                              // ));
                            }
                          },
                          child: Container(
                            width: Get.width * 0.4,
                            height: Get.height * 0.15,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              image: DecorationImage(
                                image: AssetImage(
                                  "assets/images/nextbutton.png",
                                ),
                              ),
                            ),
                            child: Center(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Obx(() {
                                    return Text(
                                      controller.selectedPage.value == 3
                                          ? "finish".tr
                                          : "next".tr,
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 20,
                                      ),
                                    );
                                  }),
                                  SizedBox(width: 5),
                                  Icon(
                                    Icons.arrow_forward,
                                    color: Colors.black,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
