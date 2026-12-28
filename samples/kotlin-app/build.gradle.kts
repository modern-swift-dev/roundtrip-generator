plugins {
    alias(libs.plugins.kotlin.multiplatform)
    alias(libs.plugins.android.kotlin.multiplatform.library)
}

kotlin {
    android {
        namespace = "com.example.app"
        compileSdk = 37
        minSdk = 23
    }
    iosSimulatorArm64()

    jvmToolchain(21)

    sourceSets {
        commonMain.dependencies {
            // Nothing else: the client brings Ktor, coroutines, datetime, serialization and Koin.
            implementation("com.example:generated-api")
        }
    }
}
