package com.bluepixelsolutions.erp

import android.content.Intent
import android.content.ActivityNotFoundException
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
  private val channelName = "estatesuite/profile"

  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)

    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName).setMethodCallHandler { call, result ->
      when (call.method) {
        "openEditProfile" -> {
          val username = call.argument<String>("username") ?: ""
          val email = call.argument<String>("email") ?: ""
          val phone = call.argument<String>("phone") ?: ""
          val profileImagePath = call.argument<String>("profileImagePath") ?: ""

          try {
            val intent = Intent(this, EditProfileActivity::class.java).apply {
              putExtra(EditProfileActivity.EXTRA_USERNAME, username)
              putExtra(EditProfileActivity.EXTRA_EMAIL, email)
              putExtra(EditProfileActivity.EXTRA_PHONE, phone)
              putExtra(EditProfileActivity.EXTRA_PROFILE_IMAGE_PATH, profileImagePath)
            }

            // Defensive: avoid crashes if activity can't be resolved.
            if (intent.resolveActivity(packageManager) == null) {
              result.error("NO_ACTIVITY", "EditProfileActivity not found/registered", null)
              return@setMethodCallHandler
            }

            startActivity(intent)
            result.success(true)
          } catch (e: ActivityNotFoundException) {
            result.error("NO_ACTIVITY", "Unable to open Edit Profile", e.message)
          } catch (e: Exception) {
            result.error("OPEN_FAILED", "Failed to open Edit Profile", e.message)
          }
        }
        else -> result.notImplemented()
      }
    }
  }
}
