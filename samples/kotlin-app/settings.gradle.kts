// An app that depends only on the generated client project of samples/kotlin. It compiles when that project passes on
// every library its public API uses.
pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

dependencyResolutionManagement {
    repositories {
        google()
        mavenCentral()
    }
    versionCatalogs {
        create("libs") {
            from(files("../kotlin/gradle/libs.versions.toml"))
        }
    }
}

rootProject.name = "kotlin-app"
includeBuild("../kotlin")
