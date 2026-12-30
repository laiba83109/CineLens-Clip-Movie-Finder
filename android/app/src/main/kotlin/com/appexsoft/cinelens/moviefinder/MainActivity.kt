package com.appexsoft.cinelens.moviefinder

import android.graphics.Color
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.util.Log
import androidx.activity.SystemBarStyle
import androidx.activity.enableEdgeToEdge
import com.android.billingclient.api.BillingClient
import com.android.billingclient.api.BillingClientStateListener
import com.android.billingclient.api.BillingResult
import com.android.billingclient.api.PendingPurchasesParams
import com.android.billingclient.api.ProductDetails
import com.android.billingclient.api.QueryProductDetailsParams
import com.tiktok.TikTokBusinessSdk
import com.tiktok.appevents.base.EventName
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Exposes one-time product offer tokens (Play Console discounted offer
 * `offerpurchase`) that Flutter's in_app_purchase_android plugin strips
 * from [ProductDetails.OneTimePurchaseOfferDetails].
 */
class MainActivity : FlutterFragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        // Opt in on Android 14 and below. Android 15+ already enforces this
        // when the app targets SDK 35.
        enableEdgeToEdge(
            statusBarStyle = SystemBarStyle.dark(Color.TRANSPARENT),
            navigationBarStyle = SystemBarStyle.dark(Color.TRANSPARENT),
        )
        super.onCreate(savedInstanceState)
    }

    private val widgetChannel = "com.appexsoft.cinelens.moviefinder/widget"
    private val tiktokChannel = "com.appexsoft.cinelens.moviefinder/tiktok"
    private val iapOffersChannel = "moviefinder/iap_offers"
    private var methodChannel: MethodChannel? = null
    private var billingClient: BillingClient? = null
    private val mainHandler = Handler(Looper.getMainLooper())

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, widgetChannel).apply {
            setMethodCallHandler { call, result ->
                if (call.method == "checkWidgetLaunch") {
                    val launchedFromWidget = intent.getBooleanExtra("launched_from_widget", false)
                    intent.removeExtra("launched_from_widget")
                    result.success(launchedFromWidget)
                } else {
                    result.notImplemented()
                }
            }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, tiktokChannel).setMethodCallHandler { call, result ->
            when (call.method) {
                "identify" -> {
                    val externalId = call.argument<String>("externalId").orEmpty()
                    val externalUserName = call.argument<String>("externalUserName").orEmpty()
                    val phoneNumber = call.argument<String>("phoneNumber").orEmpty()
                    val email = call.argument<String>("email").orEmpty()
                    try {
                        TikTokBusinessSdk.identify(externalId, externalUserName, phoneNumber, email)
                    } catch (e: Exception) {
                        Log.w(TAG, "TikTok identify skipped: ${e.message}")
                    }
                    result.success(null)
                }
                "logout" -> {
                    try {
                        TikTokBusinessSdk.logout()
                    } catch (e: Exception) {
                        Log.w(TAG, "TikTok logout skipped: ${e.message}")
                    }
                    result.success(null)
                }
                "trackLaunchApp" -> {
                    try {
                        TikTokBusinessSdk.trackTTEvent(EventName.LAUNCH_APP)
                    } catch (e: Exception) {
                        Log.w(TAG, "TikTok trackLaunchApp skipped: ${e.message}")
                    }
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, iapOffersChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getOneTimeOffers" -> {
                        val productId = call.argument<String>("productId")
                        if (productId.isNullOrBlank()) {
                            result.error("bad_args", "productId required", null)
                            return@setMethodCallHandler
                        }
                        queryOneTimeOffers(productId, result)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun replyOnMain(block: () -> Unit) {
        if (Looper.myLooper() == Looper.getMainLooper()) {
            block()
        } else {
            mainHandler.post(block)
        }
    }

    private fun queryOneTimeOffers(productId: String, result: MethodChannel.Result) {
        ensureBillingClient { client, ok ->
            if (!ok || client == null) {
                replyOnMain {
                    result.error("billing_unavailable", "BillingClient not ready", null)
                }
                return@ensureBillingClient
            }

            val product = QueryProductDetailsParams.Product.newBuilder()
                .setProductId(productId)
                .setProductType(BillingClient.ProductType.INAPP)
                .build()

            val params = QueryProductDetailsParams.newBuilder()
                .setProductList(listOf(product))
                .build()

            client.queryProductDetailsAsync(params) { billingResult, productDetailsResult ->
                if (billingResult.responseCode != BillingClient.BillingResponseCode.OK) {
                    replyOnMain {
                        result.error(
                            "query_failed",
                            "Billing response ${billingResult.responseCode}: ${billingResult.debugMessage}",
                            null,
                        )
                    }
                    return@queryProductDetailsAsync
                }

                val detailsList = productDetailsResult.productDetailsList
                if (detailsList.isNullOrEmpty()) {
                    Log.w(TAG, "No product details for $productId")
                    replyOnMain { result.success(emptyList<Map<String, Any?>>()) }
                    return@queryProductDetailsAsync
                }

                val offers = mutableListOf<Map<String, Any?>>()
                for (details in detailsList) {
                    val list = details.oneTimePurchaseOfferDetailsList
                    if (!list.isNullOrEmpty()) {
                        for (offer in list) {
                            offers.add(offerToMap(details.productId, offer))
                        }
                    } else {
                        details.oneTimePurchaseOfferDetails?.let { offer ->
                            offers.add(offerToMap(details.productId, offer))
                        }
                    }
                }
                Log.i(
                    TAG,
                    "one-time offers for $productId: " +
                        offers.joinToString { "${it["offerId"]}/${it["formattedPrice"]}" },
                )
                replyOnMain { result.success(offers) }
            }
        }
    }

    private fun offerToMap(
        productId: String,
        offer: ProductDetails.OneTimePurchaseOfferDetails,
    ): Map<String, Any?> {
        val discount = offer.discountDisplayInfo
        return mapOf(
            "productId" to productId,
            "offerId" to offer.offerId,
            "offerToken" to offer.offerToken,
            "purchaseOptionId" to offer.purchaseOptionId,
            "formattedPrice" to offer.formattedPrice,
            "priceAmountMicros" to offer.priceAmountMicros,
            "priceCurrencyCode" to offer.priceCurrencyCode,
            "fullPriceMicros" to offer.fullPriceMicros,
            "percentageDiscount" to discount?.percentageDiscount,
        )
    }

    private fun ensureBillingClient(onReady: (BillingClient?, Boolean) -> Unit) {
        val existing = billingClient
        if (existing != null && existing.isReady) {
            onReady(existing, true)
            return
        }

        val client = BillingClient.newBuilder(this)
            .setListener { _, _ -> }
            .enablePendingPurchases(
                PendingPurchasesParams.newBuilder().enableOneTimeProducts().build(),
            )
            .build()
        billingClient = client

        client.startConnection(
            object : BillingClientStateListener {
                override fun onBillingSetupFinished(billingResult: BillingResult) {
                    replyOnMain {
                        onReady(
                            client,
                            billingResult.responseCode == BillingClient.BillingResponseCode.OK,
                        )
                    }
                }

                override fun onBillingServiceDisconnected() {
                    // Next call will reconnect.
                }
            },
        )
    }

    override fun onNewIntent(intent: android.content.Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val launchedFromWidget = intent.getBooleanExtra("launched_from_widget", false)
        if (launchedFromWidget) {
            methodChannel?.invokeMethod("onWidgetClicked", null)
        }
    }

    override fun onDestroy() {
        billingClient?.endConnection()
        billingClient = null
        super.onDestroy()
    }

    companion object {
        private const val TAG = "MovieFinderIapOffers"
    }
}
