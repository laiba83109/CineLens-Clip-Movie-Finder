import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

// ignore: must_be_immutable
class AssetImageContainer extends StatelessWidget {
  String img;
  VoidCallback ontap;
  AssetImageContainer({super.key, required this.img, required this.ontap});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: ontap,
        child: Container(
          decoration: const BoxDecoration(),
          child: CachedNetworkImage(imageUrl: img, fit: BoxFit.fill),
        ),
      ),
    );
  }
}

// ignore: must_be_immutable
class Dots extends StatelessWidget {
  bool isoutlined;
  Dots({super.key, required this.isoutlined});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 10,
      width: 10,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isoutlined ? Colors.white : Colors.black,
        border: Border.all(color: isoutlined ? Colors.white : Colors.white),
      ),
    );
  }
}
