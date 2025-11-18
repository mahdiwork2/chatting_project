plugins {
    id("com.android.application")
    id("com.google.gms.google-services")
    id("dev.flutter.flutter-gradle-plugin")
    id("kotlin-android")

}

android {
    namespace = "com.example.chat_app_flutter"
    compileSdk = 34
    ndkVersion = "29.0.13846066"

    defaultConfig {
        applicationId = "com.example.chat_app_flutter"
        minSdk = 25
        targetSdk = 34
        versionCode = 1
        versionName = "1.0"
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
        isCoreLibraryDesugaringEnabled = true

    }

    kotlinOptions {
        jvmTarget = "11"
    }

    

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}
dependencies {
    implementation(platform("com.google.firebase:firebase-bom:34.3.0"))
    implementation("com.google.firebase:firebase-analytics")
    implementation("com.google.firebase:firebase-messaging")
    // ✅ Required for desugaring
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.3")
}