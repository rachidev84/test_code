# Flutter specific rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# Keep native methods
-keepclassmembers class * {
    native <methods>;
}

# Keep Parcelable classes
-keep class * implements android.os.Parcelable {
    public static final android.os.Parcelable$Creator *;
}

# Keep Serializable classes
-keepclassmembers class * implements java.io.Serializable {
    static final long serialVersionUID;
    private static final java.io.ObjectStreamField[] serialPersistentFields;
    private void writeObject(java.io.ObjectOutputStream);
    private void readObject(java.io.ObjectInputStream);
    java.lang.Object writeReplace();
    java.lang.Object readResolve();
}

# Keep R classes
-keep class **.R$* {
    public static <fields>;
}

# Keep enum classes
-keepclassmembers enum * {
    public static **[] values();
    public static ** valueOf(java.lang.String);
}

# Keep annotation classes
-keep @interface * {
    *;
}

# Keep classes with annotations
-keep @* class * {
    *;
}

# Keep native libraries
-keep class * {
    native <methods>;
}

# Keep video player related classes
-keep class com.google.android.exoplayer2.** { *; }
-keep class com.google.android.exoplayer2.ext.** { *; }
-keep class com.google.android.exoplayer2.source.** { *; }
-keep class com.google.android.exoplayer2.trackselection.** { *; }
-keep class com.google.android.exoplayer2.upstream.** { *; }
-keep class com.google.android.exoplayer2.util.** { *; }

# Keep network related classes
-keep class okhttp3.** { *; }
-keep class retrofit2.** { *; }
-keep class com.squareup.okhttp.** { *; }

# Keep crypto related classes
-keep class javax.crypto.** { *; }
-keep class java.security.** { *; }

# Keep JSON related classes
-keep class com.google.gson.** { *; }
-keep class * implements com.google.gson.TypeAdapterFactory
-keep class * implements com.google.gson.JsonSerializer
-keep class * implements com.google.gson.JsonDeserializer

# Keep database related classes (Isar)
-keep class * extends com.isar.IsarGenerated { *; }
-keep class * implements com.isar.IsarEmbedded { *; }
-keep class * implements com.isar.IsarType { *; }

# Keep reflection for dependency injection
-keepclassmembers class * {
    @get_it.* *;
}

# Keep BLoC related classes
-keep class * extends flutter_bloc.** { *; }
-keep class * implements flutter_bloc.** { *; }

# Keep UI related classes
-keep class * extends androidx.fragment.app.Fragment { *; }
-keep class * extends androidx.appcompat.app.AppCompatActivity { *; }
-keep class * extends android.view.View { *; }

# Keep permission related classes
-keep class com.baseflow.permissionhandler.** { *; }

# Keep device info related classes
-keep class dev.fluttercommunity.plus.device_info.** { *; }

# Keep package info related classes
-keep class dev.fluttercommunity.plus.package_info.** { *; }

# Keep connectivity related classes
-keep class dev.fluttercommunity.plus.connectivity.** { *; }

# Keep path provider related classes
-keep class io.flutter.plugins.pathprovider.** { *; }

# Keep cached network image related classes
-keep class com.github.brianrobles204.** { *; }

# Keep XML parser related classes
-keep class org.xmlpull.v1.** { *; }

# Keep intl related classes
-keep class com.google.common.** { *; }

# Keep http related classes
-keep class io.flutter.plugins.connectivity.** { *; }

# Keep path related classes
-keep class io.flutter.plugins.pathprovider.** { *; }

# Keep crypto related classes
-keep class io.flutter.plugins.connectivity.** { *; }

# Keep encrypt related classes
-keep class io.flutter.plugins.connectivity.** { *; }

# Keep device info plus related classes
-keep class dev.fluttercommunity.plus.device_info.** { *; }

# Keep package info plus related classes
-keep class dev.fluttercommunity.plus.package_info.** { *; }

# Keep googleapis related classes
-keep class com.google.api.** { *; }
-keep class com.google.api.services.** { *; }

# Keep googleapis auth related classes
-keep class com.google.api.client.** { *; }
-keep class com.google.api.client.auth.** { *; }

# Keep google sign in related classes
-keep class com.google.android.gms.** { *; }
-keep class com.google.android.gms.auth.** { *; }

# Keep dropbox client related classes
-keep class com.dropbox.core.** { *; }
-dontwarn com.dropbox.core.**

# Keep Google Play Core classes
-keep class com.google.android.play.core.** { *; }
-dontwarn com.google.android.play.core.**

# Keep OkHttp classes
-keep class com.squareup.okhttp.** { *; }
-dontwarn com.squareup.okhttp.**

# Keep Google App Engine classes
-keep class com.google.appengine.** { *; }
-dontwarn com.google.appengine.**

# Keep Jakarta Servlet classes
-keep class jakarta.servlet.** { *; }
-dontwarn jakarta.servlet.**

# Keep image related classes
-keep class com.googlecode.pngtastic.** { *; }

# Keep multidex related classes
-keep class androidx.multidex.** { *; }

# General optimization rules
-optimizations !code/simplification/arithmetic,!code/simplification/cast,!field/*,!class/merging/*
-optimizationpasses 5
-allowaccessmodification

# Remove logging in release
-assumenosideeffects class android.util.Log {
    public static *** d(...);
    public static *** v(...);
    public static *** i(...);
}

# Keep essential IPTV player classes
-keep class com.example.iptv_player.** { *; }
-keep class * extends com.example.iptv_player.** { *; }
-keep class * implements com.example.iptv_player.** { *; }

# Keep main activity
-keep class com.example.iptv_player.MainActivity { *; }

# Keep application class if exists
-keep class com.example.iptv_player.**Application { *; } 