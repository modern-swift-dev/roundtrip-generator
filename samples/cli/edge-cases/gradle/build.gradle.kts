import org.jetbrains.kotlin.gradle.dsl.KotlinJvmProjectExtension
import org.jetbrains.kotlin.gradle.dsl.KotlinMultiplatformExtension

// Compiles the generated Kotlin code of each contract, with one project per contract and target.
//
// Every target is compiled for the JVM, which takes a fraction of the time of the Android and native builds. The samples cover
// what this leaves out: Android packaging, the Apple frameworks and the Spring application.
plugins {
    alias(kotlinLibs.plugins.kotlin.multiplatform) apply false
    alias(kotlinLibs.plugins.kotlin.serialization) apply false
    alias(springLibs.plugins.kotlin.plugin.spring) apply false
}

// Only the root project has the version catalogs.
val clientLibs = kotlinLibs
val nativeLibs = androidLibs
val serverLibs = springLibs

subprojects {
    // Outside the directory of the generated files, which holds nothing else.
    layout.buildDirectory = projectDir.resolve("../../.gradle-build/$name")

    val compileContract = tasks.register("compileContract")
    when (projectDir.parentFile.name) {
        "kotlin" -> {
            apply(plugin = "org.jetbrains.kotlin.multiplatform")
            apply(plugin = "org.jetbrains.kotlin.plugin.serialization")
            configure<KotlinMultiplatformExtension> {
                jvm()
                compilerOptions {
                    optIn.addAll("kotlin.time.ExperimentalTime", "kotlin.experimental.ExperimentalObjCName")
                }
                sourceSets.commonMain.dependencies {
                    implementation(clientLibs.ktor.client.core)
                    implementation(clientLibs.ktor.client.content.negotiation)
                    implementation(clientLibs.ktor.serialization.kotlinx.json)
                    implementation(project.dependencies.platform(clientLibs.koin.bom))
                    implementation(clientLibs.koin.core)
                    implementation(clientLibs.kotlinx.coroutines.core)
                    implementation(clientLibs.kotlinx.datetime)
                    implementation(clientLibs.kotlinx.serialization.json)
                    implementation("com.rickclephas.kmp:kmp-nativecoroutines-annotations:${clientLibs.versions.nativeCoroutines.get()}")
                }
            }
            compileContract { dependsOn("compileKotlinJvm") }
        }
        "android" -> {
            applyJvm()
            dependencies {
                "implementation"(nativeLibs.okhttp)
                "implementation"(nativeLibs.retrofit)
                "implementation"(platform(nativeLibs.koin.bom))
                "implementation"(nativeLibs.koin.core)
                "implementation"(nativeLibs.kotlinx.coroutines.core)
                "implementation"(nativeLibs.kotlinx.datetime)
                "implementation"(nativeLibs.kotlinx.serialization.json)
                // The generated runtime only uses `Uri` and `ContentResolver`, so no Android SDK is needed.
                "compileOnly"("com.google.android:android:4.1.1.4") { isTransitive = false }
            }
            compileContract { dependsOn("compileKotlin") }
        }
        "spring" -> {
            applyJvm()
            apply(plugin = "org.jetbrains.kotlin.plugin.spring")
            dependencies {
                "implementation"(platform("org.springframework.boot:spring-boot-dependencies:${serverLibs.versions.springBoot.get()}"))
                "implementation"(serverLibs.spring.boot.starter.web)
                "implementation"(serverLibs.spring.boot.starter.websocket)
                "implementation"(serverLibs.kotlin.reflect)
                "implementation"(serverLibs.kotlinx.datetime)
                "implementation"(serverLibs.kotlinx.coroutines.reactor)
                "implementation"(serverLibs.kotlinx.serialization.json)
            }
            compileContract { dependsOn("compileKotlin") }
        }
    }
}

fun Project.applyJvm() {
    apply(plugin = "org.jetbrains.kotlin.jvm")
    apply(plugin = "org.jetbrains.kotlin.plugin.serialization")
    configure<KotlinJvmProjectExtension> {
        compilerOptions { optIn.add("kotlin.time.ExperimentalTime") }
    }
}
