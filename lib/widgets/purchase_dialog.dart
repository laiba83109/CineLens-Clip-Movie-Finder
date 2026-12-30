import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:movie_finder/InAppPurchase/iap_checkout.dart';
import 'package:movie_finder/screens/OnBoarding/InAppPurcahsePage.dart';

/// Unlock Premium Feature dialog — matches Figma.
class PurchaseDialog extends StatefulWidget {
  final String lang;
  final VoidCallback? onWatchAd;

  const PurchaseDialog({
    super.key,
    required this.lang,
    this.onWatchAd,
  });

  @override
  State<PurchaseDialog> createState() => _PurchaseDialogState();
}

class _PurchaseDialogState extends State<PurchaseDialog> {
  static const _accent = Color(0xffFF900E);
  static const _trialBg = Color(0xff1C2A35);
  static const _btnText = Color(0xff151515);

  @override
  void initState() {
    super.initState();
    _log('premium_box_show');
  }

  Future<void> _log(String name) {
    return FirebaseAnalytics.instance.logEvent(
      name: name,
      parameters: {
        'date': DateTime.now().toString(),
        'action': name.endsWith('_show') ? 'show' : 'click',
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 28),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 28, 22, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'unlock_premium_feature'.tr.toUpperCase(),
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                height: 1.0,
                color: Colors.black,
                decoration: TextDecoration.underline,
                decorationColor: Colors.black,
              ),
            ),
            const SizedBox(height: 14),
            Text.rich(
              TextSpan(
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: Colors.black,
                  height: 1.35,
                ),
                children: _localizedBodySpans(),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            Image.asset(
              'assets/images/rewarded.png',
              height: 120,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 22),
            _button(
              label: 'claim_30_off'.tr,
              background: _accent,
              foreground: _btnText,
              onTap: () {
                _log('premium_box_claim_offer_click');
                Navigator.of(context).pop();
                final host = Get.context;
                if (host != null) IapCheckout.startYearlyOffer(host);
              },
            ),
            const SizedBox(height: 12),
            _button(
              label: 'three_day_free_trial'.tr,
              background: _trialBg,
              foreground: Colors.white,
              onTap: () {
                _log('premium_box_freetrial_click');
                Navigator.of(context).pop();
                final host = Get.context;
                if (host != null) IapCheckout.startMonthlyFreeTrial(host);
              },
            ),
            const SizedBox(height: 12),
            _button(
              label: 'watch_rewarded_ad'.tr,
              background: Colors.white,
              foreground: _btnText,
              border: Border.all(color: const Color(0xffD0D5DD)),
              onTap: () {
                _log('premium_box_rewardedad_click');
                Navigator.of(context).pop();
                if (widget.onWatchAd != null) {
                  widget.onWatchAd!();
                } else {
                  final host = Get.context;
                  if (host == null) return;
                  Navigator.push(
                    host,
                    MaterialPageRoute(
                      builder: (context) =>
                          InAppPurchasePage(lang: widget.lang),
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Body copy uses `||bold||` markers and `\n` line breaks from translations.
  List<InlineSpan> _localizedBodySpans() {
    final raw = 'premium_dialog_body'.tr;
    final boldStyle = GoogleFonts.inter(fontWeight: FontWeight.w700);
    final spans = <InlineSpan>[];
    final parts = raw.split('||');
    for (var i = 0; i < parts.length; i++) {
      if (parts[i].isEmpty) continue;
      spans.add(
        TextSpan(
          text: parts[i],
          style: i.isOdd ? boldStyle : null,
        ),
      );
    }
    return spans;
  }

  Widget _button({
    required String label,
    required Color background,
    required Color foreground,
    required VoidCallback onTap,
    BoxBorder? border,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          width: double.infinity,
          height: 48,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(12),
            border: border,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.10),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                style: GoogleFonts.inter(
                  color: foreground,
                  fontWeight: FontWeight.w600,
                  fontSize: 20,
                  height: 1.0,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
