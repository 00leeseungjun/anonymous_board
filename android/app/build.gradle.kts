plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services") // 이 줄을 꼭 추가하세요!
}
android {
    namespace = "com.example.anonymous_board"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.example.anonymous_board"
        // 2. 파이어베이스 연동을 위해 minSdk를 23으로 높이는 것이 안전합니다
        minSdk = flutter.minSdkVersion // Firestore 사용을 위해 23 이상 권장
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // 3. Firestore 빌드 에러 방지
        multiDexEnabled = true // 빌드 에러 방지용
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

// 4. Firebase SDK 의존성 추가
dependencies {
    implementation(platform("com.google.firebase:firebase-bom:34.7.0")) // 최신 BoM 적용
    implementation("com.google.firebase:firebase-analytics")
}
