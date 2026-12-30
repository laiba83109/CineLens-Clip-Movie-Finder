import 'package:get/get.dart';
import 'package:get/get_rx/get_rx.dart';

class OnBoardingController extends GetxController {
  RxInt selectedPage = 0.obs;
  RxInt dotsLength = 4.obs;
  List onBoarding = [
    {
      "title": "title1".tr,
      "subtitle": "subtitle1".tr,
      "image": "assets/images/1.png"
    },
    {
      "title": "title2".tr,
      "subtitle": "subtitle2".tr,
      "image": "assets/images/2.png"
    },
    {
      "title": "title3".tr,
      "subtitle": "subtitle3".tr,
      "image": "assets/images/3.png"
    },
    {
      "title": "title4".tr,
      "subtitle": "subtitle4".tr,
      "image": "assets/images/4.png"
    },
    // {
    //   "title": "Permissions required",
    //   "subtitle": "",
    //   "image": "assets/images/5.png"
    // },
  ];
}
