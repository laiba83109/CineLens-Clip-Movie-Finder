import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:movie_finder/models/custom_ad_model.dart';
import 'package:url_launcher/url_launcher.dart';

class CustomFallbackAdDialog extends StatelessWidget {
  final CustomAdModel ad;
  final VoidCallback? onDismissed;

  const CustomFallbackAdDialog({super.key, required this.ad, this.onDismissed});

  @override
  Widget build(BuildContext context) {
    final shortestSide = MediaQuery.of(context).size.shortestSide;
    final isTablet = shortestSide >= 600;
    
    // Tablet logic: use tabImage if available and device is tablet
    final displayImage = isTablet && ad.tabImage.isNotEmpty
        ? ad.tabImage
        : ad.adImage;

    return Material(
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: CachedNetworkImage(
              imageUrl: displayImage,
              fit: BoxFit.fill,
              placeholder: (context, url) => Container(
                color: const Color(0xFF1A237E),
                child: const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              ),
              errorWidget: (context, url, error) => Container(
                color: Colors.black87,
                child: const Icon(
                  Icons.broken_image,
                  size: 80,
                  color: Colors.white24,
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: isTablet ? 80 : 50,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                isTablet ? 150 : 20,
                0,
                isTablet ? 150 : 20,
                20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ElevatedButton(
                    onPressed: () async {
                      if (ad.appName != null) {
                        FirebaseAnalytics.instance.logEvent(
                          name: ad.appName!,
                        );
                        debugPrint("Logged Interstitial Ad Click: ${ad.appName}");
                      } else {
                        FirebaseAnalytics.instance.logEvent(
                          name: 'apiInt_ad_click',
                        );
                      }
                      final uri = Uri.parse(ad.link);
                      if (await canLaunchUrl(uri)) {
                        await launchUrl(
                          uri,
                          mode: LaunchMode.externalApplication,
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1976D2),
                      foregroundColor: Colors.white,
                      minimumSize: Size(double.infinity, isTablet ? 65 : 45),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(isTablet ? 40 : 28),
                      ),
                      elevation: 8,
                      shadowColor: Colors.black45,
                    ),
                    child: Text(
                      "Download Now!",
                      style: TextStyle(
                        fontSize: isTablet ? 28 : 20,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
          Positioned(
            top: 15,
            right: 5,
            child: GestureDetector(
              onTap: () {
                Navigator.pop(context);
                onDismissed?.call();
              },
              child: Container(
                width: 50,
                height: 50,
                padding: const EdgeInsets.all(5),
                decoration: const BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, color: Colors.white, size: 30),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CustomBannerAdWidget extends StatelessWidget {
  final CustomAdModel ad;

  const CustomBannerAdWidget({super.key, required this.ad});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        if (ad.appName != null) {
          FirebaseAnalytics.instance.logEvent(
            name: ad.appName!,
          );
          debugPrint("Logged Banner Ad Click: ${ad.appName}");
        } else {
          FirebaseAnalytics.instance.logEvent(name: 'apibanner_ad_click');
        }
        final uri = Uri.parse(ad.link);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      },
      child: CachedNetworkImage(
        imageUrl: ad.adImage,
        fit: BoxFit.fill,
        width: double.infinity,
        placeholder: (context, url) =>
            const Center(child: CircularProgressIndicator()),
        errorWidget: (context, url, error) => const SizedBox.shrink(),
      ),
    );
  }
}
