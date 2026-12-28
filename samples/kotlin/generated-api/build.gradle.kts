// Generated code. Do not edit. Generator: KotlinApiGenerator.
plugins {
    alias(libs.plugins.kotlin.multiplatform)
    alias(libs.plugins.kotlin.serialization)
    alias(libs.plugins.android.kotlin.multiplatform.library)
    alias(libs.plugins.native.coroutines)
    alias(libs.plugins.ktlint)
}

group = "com.example"
version = "1.0.0"

kotlin {
    android {
        namespace = "com.example.api"
        compileSdk = 37
        minSdk = 23
        withHostTest {}
    }

    listOf(
        iosArm64(),
        iosSimulatorArm64(),
    ).forEach { target ->
        target.binaries.framework {
            baseName = "Api"
            // Methods of different API interfaces keep their Swift names, such as get(request:), instead of
            // gaining underscores: each interface is implemented by its own service class.
            binaryOption("objcExportIgnoreInterfaceMethodCollisions", "true")
        }
    }

    compilerOptions {
        optIn.add("kotlin.time.ExperimentalTime")
        optIn.add("kotlin.experimental.ExperimentalObjCName")
    }

    jvmToolchain(21)

    sourceSets {
        commonMain.dependencies {
            // Types of these libraries are part of the client's public API.
            api(libs.ktor.client.core)
            api(project.dependencies.platform(libs.koin.bom))
            api(libs.koin.core)
            api(libs.kotlinx.coroutines.core)
            api(libs.kotlinx.datetime)
            api(libs.kotlinx.serialization.json)
            implementation(libs.ktor.client.content.negotiation)
            implementation(libs.ktor.serialization.kotlinx.json)
        }
        androidMain.dependencies {
            implementation(libs.ktor.client.okhttp)
        }
        iosMain.dependencies {
            implementation(libs.ktor.client.darwin)
        }
        getByName("androidHostTest").dependencies {
            implementation(libs.kotlin.test)
            implementation(libs.kotlinx.coroutines.test)
            implementation(libs.ktor.server.cio)
            implementation(libs.ktor.server.websockets)
        }
    }
}

// Ktor runs a streaming response block on the engine's dispatcher on native and JS (and on the JVM from
// Ktor 4), so the host tests do the same to cover that path.
tasks.withType<Test>().configureEach {
    systemProperty("io.ktor.client.statement.useEngineDispatcher", "true")
}

ktlint {
    version.set("1.8.0")
    filter {
        exclude("src/**")
    }
}

val generatedSourceSetKtlintTasks =
    tasks.matching { task ->
        task.name.contains("SourceSet") && task.name.contains("ktlint", ignoreCase = true)
    }
generatedSourceSetKtlintTasks.configureEach {
    enabled = false
}
