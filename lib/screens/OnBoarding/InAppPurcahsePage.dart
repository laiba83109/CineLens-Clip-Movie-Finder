import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:movie_finder/InAppPurchase/iap_checkout.dart';
import 'package:movie_finder/InAppPurchase/iap_products.dart';
import 'package:movie_finder/providers/purchase_controller.dart';
import 'package:movie_finder/screens/home_screen.dart';
import 'package:movie_finder/services/seasonal_offer_service.dart';
import 'package:movie_finder/widgets/seasonal_offer_banner.dart';
import 'package:provider/provider.dart';

class InAppPurchasePage extends StatefulWidget {
  final String lang;
  final String? initialTier;
  final bool preferTrialOffer;
  final bool preferYearlyOffer;

  const InAppPurchasePage({
    super.key,
    required this.lang,
    this.initialTier,
    this.preferTrialOffer = false,
    this.preferYearlyOffer = false,
  });

  @override
  State<InAppPurchasePage> createState() => _InAppPurchasePageState();
}

class _InAppPurchasePageState extends State<InAppPurchasePage> {
  static const _accent = Color(0xffFF900E);
  static const _bg = Color(0xff121B22);
  static const _card = Color(0xff1C2A35);

  late String selectedTier;
  Map<String, ProductDetails> _products = {};
  bool _loadingPrices = true;
  SeasonalOffer? _seasonalOffer;
  PurchaseController? _purchaseController;

  @override
  void initState() {
    super.initState();
    selectedTier = widget.initialTier ?? IapProducts.yearly;
    _loadStorePrices();
    _loadSeasonalOffer();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (PurchaseController.hasYearlyPurchase) {
        Get.offAll(() => const HomeScreen());
        return;
      }

      _purchaseController = Provider.of<PurchaseController>(
        context,
        listen: false,
      );
      _purchaseController?.addListener(_onPurchaseChanged);

      if (widget.preferYearlyOffer) {
        IapCheckout.startYearlyOffer(context);
      } else if (widget.preferTrialOffer) {
        IapCheckout.startMonthlyFreeTrial(context);
      }
    });
  }

  @override
  void dispose() {
    _purchaseController?.removeListener(_onPurchaseChanged);
    super.dispose();
  }

  void _onPurchaseChanged() {
    if (!mounted) return;
    if (PurchaseController.isTierPurchased(selectedTier) ||
        PurchaseController.hasFullAccess) {
      Get.offAll(() => const HomeScreen());
    }
  }

  Future<void> _loadStorePrices() async {
    final products = await IapProducts.load();
    if (!mounted) return;
    setState(() {
      _products = products;
      _loadingPrices = false;
    });
  }

  Future<void> _loadSeasonalOffer() async {
    final offer = await SeasonalOfferService.fetch();
    if (!mounted) return;
    setState(() => _seasonalOffer = offer);
  }

  String _priceFor(String productId) {
    if (_loadingPrices) return '...';
    return IapProducts.priceFor(_products, productId);
  }

  String? _yearlyCompare() {
    if (_loadingPrices) return null;
    final compare = IapProducts.yearlyComparePrice(_products);
    if (compare == null || compare == '--') return null;
    return compare;
  }

  Future<void> _subscribe() async {
    await IapCheckout.buy(
      context: context,
      productId: selectedTier,
      preferTrial: false,
      preferYearlyOffer: false,
    );
  }

  void _onCancel() {
    // Skip paywall and continue into the app (don't return to landing).
    Get.offAll(() => const HomeScreen());
  }

  @override
  Widget build(BuildContext context) {
    // Rebuild when entitlements change.
    Provider.of<PurchaseController>(context);
    final monthlyPurchased =
        PurchaseController.isTierPurchased(IapProducts.monthly);
    final yearlyPurchased =
        PurchaseController.isTierPurchased(IapProducts.yearly);
    final selectedPurchased =
        PurchaseController.isTierPurchased(selectedTier);

    final showSeasonal =
        _seasonalOffer != null && !PurchaseController.hasFullAccess;

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final tall = constraints.maxHeight >= 700;
            final actionHeight = tall ? 56.0 : 52.0;

            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        children: [
                          SizedBox(height: tall ? 20 : 12),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Text(
                              'unlock_ultimate'.tr,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.inter(
                                color: Colors.white,
                                fontSize: tall ? 26 : 24,
                                fontWeight: FontWeight.w700,
                                height: 1.25,
                              ),
                            ),
                          ),
                          SizedBox(height: tall ? 14 : 10),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 36),
                            child: Text(
                              'search_explore_ai'.tr,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.inter(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: tall ? 15 : 14,
                                fontWeight: FontWeight.w400,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          _featureRow(
                            icon: Icons.block,
                            label: 'advertisement_free'.tr,
                            tall: tall,
                          ),
                          _featureRow(
                            icon: Icons.workspace_premium,
                            label: 'unlock_premium_features'.tr,
                            tall: tall,
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        child: Row(
                          children: [
                            Expanded(
                              child: AspectRatio(
                                aspectRatio: 1.05,
                                child: _planCard(
                                  title: 'monthly_plan'.tr,
                                  price: _priceFor(IapProducts.monthly),
                                  comparePrice: null,
                                  selected: selectedTier == IapProducts.monthly,
                                  purchased: monthlyPurchased,
                                  onTap: monthlyPurchased
                                      ? null
                                      : () => setState(
                                            () => selectedTier =
                                                IapProducts.monthly,
                                          ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: AspectRatio(
                                aspectRatio: 1.05,
                                child: _planCard(
                                  title: 'yearly_plan'.tr,
                                  price: _priceFor(IapProducts.yearly),
                                  comparePrice: _yearlyCompare(),
                                  selected: selectedTier == IapProducts.yearly,
                                  purchased: yearlyPurchased,
                                  onTap: yearlyPurchased
                                      ? null
                                      : () => setState(
                                            () => selectedTier =
                                                IapProducts.yearly,
                                          ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Row(
                          children: [
                            Expanded(
                              child: _actionButton(
                                label: 'cancel_btn'.tr,
                                height: actionHeight,
                                leading: const Icon(
                                  Icons.close,
                                  color: _accent,
                                  size: 22,
                                ),
                                onTap: _onCancel,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: _actionButton(
                                label: selectedPurchased
                                    ? 'subscribed'.tr
                                    : 'subscribe_btn'.tr,
                                height: actionHeight,
                                leading: Image.asset(
                                  'assets/images/subscribe_tap_icon.png',
                                  width: 22,
                                  height: 22,
                                  color: _accent,
                                  errorBuilder: (_, __, ___) => const Icon(
                                    Icons.touch_app,
                                    color: _accent,
                                    size: 22,
                                  ),
                                ),
                                onTap: selectedPurchased ? null : _subscribe,
                                enabled: !selectedPurchased,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (showSeasonal)
                        SeasonalOfferBanner(
                          offer: _seasonalOffer!,
                          onClaim: () async {
                            await FirebaseAnalytics.instance.logEvent(
                              name: 'seasonal_box_claim_click',
                              parameters: {
                                'date': DateTime.now().toString(),
                                'action': 'click',
                              },
                            );
                            if (!context.mounted) return;
                            IapCheckout.startYearlyOffer(context);
                          },
                        )
                      else
                        SizedBox(height: tall ? 24 : 12),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _featureRow({
    required IconData icon,
    required String label,
    required bool tall,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 36,
        vertical: tall ? 12 : 8,
      ),
      child: Row(
        children: [
          Container(
            width: tall ? 40 : 36,
            height: tall ? 40 : 36,
            decoration: const BoxDecoration(
              color: _accent,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.black, size: tall ? 22 : 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: tall ? 16 : 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Icon(Icons.check, color: _accent, size: tall ? 24 : 22),
        ],
      ),
    );
  }

  Widget _planCard({
    required String title,
    required String price,
    required String? comparePrice,
    required bool selected,
    required bool purchased,
    required VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: purchased ? Colors.green.withValues(alpha: 0.15) : _card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: purchased
                ? Colors.green
                : selected
                    ? _accent
                    : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                color: _accent,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                purchased ? 'Purchased'.tr : price,
                maxLines: 1,
                style: GoogleFonts.inter(
                  color: purchased ? Colors.green : Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (!purchased && comparePrice != null) ...[
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  comparePrice,
                  maxLines: 1,
                  style: GoogleFonts.inter(
                    color: Colors.white38,
                    fontSize: 13,
                    decoration: TextDecoration.lineThrough,
                    decorationColor: Colors.red,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _actionButton({
    required String label,
    required Widget leading,
    required VoidCallback? onTap,
    required double height,
    bool enabled = true,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: enabled ? _card : Colors.grey.shade800,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _accent, width: 1.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            leading,
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
