import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:movie_finder/services/seasonal_offer_service.dart';
import 'package:movie_finder/widgets/claim_now_button.dart';

/// API-driven seasonal offer box — same layout as VR Movies.
class SeasonalOfferBanner extends StatelessWidget {
  final SeasonalOffer offer;
  final VoidCallback onClaim;

  const SeasonalOfferBanner({
    super.key,
    required this.offer,
    required this.onClaim,
  });

  @override
  Widget build(BuildContext context) {
    final accent = offer.color;

    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            return Stack(
              alignment: Alignment.center,
              children: [
                // Size from the image itself so art is never stretched or cropped.
                CachedNetworkImage(
                  imageUrl: offer.boxImageUrl,
                  width: w,
                  fit: BoxFit.fitWidth,
                  fadeInDuration: const Duration(milliseconds: 250),
                  fadeOutDuration: Duration.zero,
                  errorListener: (_) {},
                  placeholder: (_, __) => SizedBox(
                    width: w,
                    height: w * 0.45,
                    child: const ColoredBox(
                      color: Color(0xff121B22),
                      child: Center(
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xffFF900E),
                          ),
                        ),
                      ),
                    ),
                  ),
                  errorWidget: (_, __, ___) => SizedBox(
                    width: w,
                    height: w * 0.45,
                    child: const ColoredBox(color: Color(0xff121B22)),
                  ),
                ),
                Positioned(
                  left: w * 0.28,
                  right: w * 0.18,
                  top: 0,
                  bottom: 10,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          offer.title,
                          maxLines: 1,
                          softWrap: false,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            height: 1.0,
                            letterSpacing: 0,
                            color: accent,
                            shadows: const [
                              Shadow(
                                offset: Offset(0, 3),
                                blurRadius: 4,
                                color: Color(0x8C000000),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '${'get_label'.tr} ',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                                height: 1.0,
                                shadows: const [
                                  Shadow(
                                    offset: Offset(0, 2),
                                    blurRadius: 3,
                                    color: Color(0x66000000),
                                  ),
                                ],
                              ),
                            ),
                            TextSpan(
                              text: 'percent_30'.tr,
                              style: GoogleFonts.poppins(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                height: 1.0,
                                shadows: const [
                                  Shadow(
                                    offset: Offset(0, 2),
                                    blurRadius: 3,
                                    color: Color(0x66000000),
                                  ),
                                ],
                              ),
                            ),
                            TextSpan(
                              text: ' ${'off_label'.tr}',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                height: 1.0,
                                shadows: const [
                                  Shadow(
                                    offset: Offset(0, 2),
                                    blurRadius: 3,
                                    color: Color(0x66000000),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      ClaimNowButton(
                        onTap: onClaim,
                        label: 'claim_now'.tr,
                        textColor: Colors.black,
                        glowColor: const Color(0xFFFFCC00),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
