plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin") // ✅ Flutter Gradle Plugin
    id("com.google.gms.google-services") // ✅ Required for Firebase
}

android {
    namespace = "com.example.buyfly_app"
    compileSdk = 36
    // ✅ Explicitly set the NDK version to match plugin requirements
    ndkVersion = "27.0.12077973"

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }


    defaultConfig {
        applicationId = "com.example.buyfly_app"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName

    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // ✅ AndroidX & Core Libraries
    implementation("androidx.core:core-ktx:1.17.0")

    // ✅ Desugaring Library for Java 8+ features
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")

    // ✅ Firebase Dependencies (using Firebase BoM for version management)
    implementation(platform("com.google.firebase:firebase-bom:34.5.0"))
    implementation("com.google.firebase:firebase-auth") // Firebase Authentication
    implementation("com.google.android.gms:play-services-auth:21.4.0") // Google Sign-In

    // ✅ Additional Firebase Services (for future features)
    implementation("com.google.firebase:firebase-firestore") // Firestore (for user data storage)
    implementation("com.google.firebase:firebase-database") // Realtime Database (if needed)
    implementation("com.google.firebase:firebase-storage") // Firebase Storage (for file uploads)
}
