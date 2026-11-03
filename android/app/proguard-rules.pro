# ── Drift generated code ──
-keep class com.example.field_app.data.db.** { *; }
-keep class * extends io.flutter.plugin.common.PluginRegistry$PluginRegistrantCallback { *; }

# ── Flutter engine ──
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.plugins.** { *; }

# ── App's MethodChannel bridge ──
-keep class com.example.field_app.KeyStoreChannel { *; }
-keep class com.example.field_app.MainActivity { *; }

# ── Native plugin classes (mapbox/maplibre/geolocator/speech_to_text/etc.) ──
-keep class com.mapbox.** { *; }
-keep class org.maplibre.** { *; }
-keep class com.fluttercommunity.** { *; }
-keep class com.baseflow.** { *; }
-keep class com.lyokone.location.** { *; }
-keep class com.csdcorp.speech_to_text.** { *; }

# ── sqlite3 / sqlite3mc native bindings ──
-keep class org.sqlite.** { *; }
-keep class com.tekartik.** { *; }

# ── Kotlin coroutines (used by plugins) ──
-keep class kotlinx.coroutines.** { *; }
-keepclassmembers class kotlinx.coroutines.** { *; }

# ── Annotations and signatures (reflection users) ──
-keepattributes Signature
-keepattributes *Annotation*
-keepattributes SourceFile,LineNumberTable
-keep class * implements java.io.Serializable { *; }

# ── LOOP 16: Flutter engine references Play Core for deferred components ──
# We don't use deferred components, so these classes are never called at
# runtime. The Flutter engine still references them, so R8 must not fail.
-dontwarn com.google.android.play.core.**

# Also cover the specific Flutter class that pulls them in.
-dontwarn io.flutter.embedding.engine.deferredcomponents.**
-dontwarn io.flutter.embedding.android.FlutterPlayStoreSplitApplication
