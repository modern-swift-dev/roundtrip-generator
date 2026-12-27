pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
    }
    // The versions the generators write into their projects.
    versionCatalogs {
        for (sample in listOf("kotlin", "android", "spring")) {
            create("${sample}Libs") { from(files("../../../$sample/gradle/libs.versions.toml")) }
        }
    }
}

rootProject.name = "edge-cases"

// The harness passes the contracts to compile, each as <target>/<contract>. Only those are configured.
val output = rootDir.resolve("../../../../build/edge-cases").normalize()
for (check in providers.gradleProperty("checks").get().split(",")) {
    val project = ":" + check.replace("/", "_")
    include(project)
    project(project).projectDir = output.resolve(check)
}
