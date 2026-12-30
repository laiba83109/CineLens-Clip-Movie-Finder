import 'package:flutter/material.dart';
import 'package:get/get.dart';

//========= Alert Dialog =================
Future<dynamic> getAlertDialog(
    BuildContext context, String title, String errormessage) {
  return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (cont) {
        return Directionality(
          textDirection: TextDirection.ltr,
          child: AlertDialog(
            title: Text(title),
            content: Text(errormessage),
            actions: [
              TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text("Ok".tr)),
            ],
          ),
        );
      });
}

Widget CircularButtons(IconData icon, {required Function() onTap}) {
  return InkWell(
    onTap: () {
      onTap();
    },
    child: Container(
      width: 36,
      height: 36,
      margin: const EdgeInsets.only(top: 8, right: 8),
      decoration: BoxDecoration(
          color: const Color(0xFF23232B).withOpacity(0.60),
          border: Border.all(width: 0.75, color: const Color(0xFF373741)),
          borderRadius: BorderRadius.circular(25)),
      child: Center(
        child: Icon(icon, color: const Color(0xFF9D9DA5)),
      ),
    ),
  );
}

Widget TextContainer(String data, EdgeInsets margin, Color color) {
  return Container(
    constraints: const BoxConstraints(minHeight: 36),
    margin: margin,
    decoration: BoxDecoration(
        color: color.withOpacity(0.6),
        border:
            Border.all(width: 0.75, color: Color(0xFFA3A3B0).withOpacity(0.5)),
        borderRadius: BorderRadius.circular(16)),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Text(
        data,
        style: const TextStyle(color: Colors.white),
      ),
    ),
  );
}

Widget TitleText(data) {
  return Container(
    margin: const EdgeInsets.all(8),
    child: Text(
      data,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 20,
      ),
    ),
  );
}

// WatchRewardedDialog(BuildContext context, VoidCallback ondone) async {
//   showDialog(
//     context: context,
//     barrierDismissible: false,
//     builder: (ctx) => AlertDialog(
//       title: const Text("Alert!"),
//       content: const Text("Watch Ad or Go "),
//       actions: <Widget>[
//         TextButton(
//           onPressed: () async {
//             Navigator.pop(context);
//             ondone();
//           },
//           child: Container(
//             padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
//             color: txtBlue,
//             child: const Text(
//               "Watch Ad",
//               style: TextStyle(color: txtWhite),
//             ),
//           ),
//         ),
//         TextButton(
//           onPressed: () {
//             Navigator.pop(context);
//             showCupertinoModalBottomSheet(
//                 expand: false,
//                 context: context,
//                 backgroundColor: Colors.transparent,
//                 builder: (context) => SizedBox(
//                     height: MediaQuery.of(context).size.height * .4,
//                     child: const inApp()));
//           },
//           child: Container(
//             padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
//             color: Colors.red,
//             child: const Text(
//               "Purchase",
//               style: TextStyle(color: txtWhite),
//             ),
//           ),
//         ),
//       ],
//     ),
//   );
// }
