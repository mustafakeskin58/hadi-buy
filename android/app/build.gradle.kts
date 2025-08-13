plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

android {
    namespace = "com.example.projem"
    compileSdk = flutter.compileSdkVersion.toInt()
    ndkVersion = "27.0.12077973"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.example.projem"
        minSdk = 23 // Firebase için en az 21 olmalı
        targetSdk = 35
        versionCode = 1
        versionName = "1.0"
        multiDexEnabled = true // Firebase için gerekli olabilir
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
            // Firebase için proguard kuralları
            proguardFiles(getDefaultProguardFile("proguard-android.txt"), "proguard-rules.pro")
        }
    }
}

dependencies {
    implementation(platform("com.google.firebase:firebase-bom:33.15.0"))
    implementation("com.google.firebase:firebase-analytics")
    implementation("com.google.firebase:firebase-auth")
    implementation("com.google.firebase:firebase-firestore")
    implementation("com.google.android.gms:play-services-auth:21.0.0") // Google Sign-In için
    implementation("androidx.multidex:multidex:2.0.1") // MultiDex desteği
}

flutter {
    source = "../.."
}
