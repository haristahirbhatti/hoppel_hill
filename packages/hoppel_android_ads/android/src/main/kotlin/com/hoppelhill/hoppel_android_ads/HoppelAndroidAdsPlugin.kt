package com.hoppelhill.hoppel_android_ads

import android.app.Activity
import android.content.Context
import android.os.Bundle
import com.google.ads.mediation.admob.AdMobAdapter
import com.google.android.gms.ads.AdError
import com.google.android.gms.ads.AdRequest
import com.google.android.gms.ads.FullScreenContentCallback
import com.google.android.gms.ads.LoadAdError
import com.google.android.gms.ads.MobileAds
import com.google.android.gms.ads.RequestConfiguration
import com.google.android.gms.ads.interstitial.InterstitialAd
import com.google.android.gms.ads.interstitial.InterstitialAdLoadCallback
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

class HoppelAndroidAdsPlugin : FlutterPlugin, MethodCallHandler, ActivityAware {
    private lateinit var channel: MethodChannel
    private lateinit var appContext: Context
    private var activity: Activity? = null
    private var initialized = false
    private var interstitialAd: InterstitialAd? = null
    private var isLoading = false

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        appContext = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, "com.hoppelhill/android_ads")
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivity() {
        activity = null
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "initialize" -> {
                initializeAds()
                result.success(true)
            }
            "preloadInterstitial" -> {
                val adUnitId = call.argument<String>("adUnitId") ?: ""
                if (adUnitId.isNotEmpty()) {
                    preloadInterstitial(adUnitId)
                }
                result.success(true)
            }
            "showInterstitial" -> {
                val adUnitId = call.argument<String>("adUnitId") ?: ""
                showInterstitial(adUnitId, result)
            }
            else -> result.notImplemented()
        }
    }

    private fun initializeAds() {
        if (initialized) return
        initialized = true
        val config = RequestConfiguration.Builder()
            .setTagForChildDirectedTreatment(
                RequestConfiguration.TAG_FOR_CHILD_DIRECTED_TREATMENT_TRUE
            )
            .setTagForUnderAgeOfConsent(
                RequestConfiguration.TAG_FOR_UNDER_AGE_OF_CONSENT_TRUE
            )
            .setMaxAdContentRating(RequestConfiguration.MAX_AD_CONTENT_RATING_G)
            .build()
        MobileAds.setRequestConfiguration(config)
        MobileAds.initialize(appContext) {}
    }

    private fun buildNonPersonalizedChildRequest(): AdRequest {
        val extras = Bundle().apply {
            putString("npa", "1")
        }
        return AdRequest.Builder()
            .addNetworkExtrasBundle(AdMobAdapter::class.java, extras)
            .build()
    }

    private fun preloadInterstitial(adUnitId: String) {
        initializeAds()
        if (interstitialAd != null || isLoading) return
        isLoading = true
        InterstitialAd.load(
            appContext,
            adUnitId,
            buildNonPersonalizedChildRequest(),
            object : InterstitialAdLoadCallback() {
                override fun onAdLoaded(ad: InterstitialAd) {
                    isLoading = false
                    interstitialAd = ad
                }

                override fun onAdFailedToLoad(error: LoadAdError) {
                    isLoading = false
                    interstitialAd = null
                }
            }
        )
    }

    private fun showInterstitial(adUnitId: String, result: Result) {
        val hostActivity = activity
        val ad = interstitialAd
        if (hostActivity == null || ad == null) {
            if (adUnitId.isNotEmpty()) {
                preloadInterstitial(adUnitId)
            }
            result.success(false)
            return
        }

        interstitialAd = null
        ad.fullScreenContentCallback = object : FullScreenContentCallback() {
            override fun onAdDismissedFullScreenContent() {
                if (adUnitId.isNotEmpty()) {
                    preloadInterstitial(adUnitId)
                }
            }

            override fun onAdFailedToShowFullScreenContent(adError: AdError) {
                if (adUnitId.isNotEmpty()) {
                    preloadInterstitial(adUnitId)
                }
            }
        }
        ad.show(hostActivity)
        result.success(true)
    }
}
