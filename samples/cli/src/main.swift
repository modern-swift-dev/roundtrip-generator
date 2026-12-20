import Foundation
import GeneratorModels
import KotlinAndroidApiGenerator
import KotlinApiGenerator
import KotlinSpringBootGenerator
import OpenApiYamlGenerator
import SwiftApiGenerator
import SwiftVaporGenerator
import TypeScriptApiGenerator
import TypeScriptBackendGenerator

func main() {
    do {
        if CommandLine.arguments.contains("--android-only") {
            try KotlinAndroidApiPackageGenerator(
                package: .globalAndroid,
                options: KotlinAndroidGeneratorOptions(generateKoinModule: true, generateMocks: true),
            ).write()
            try KotlinAndroidApiPackageGenerator(package: .catalogV1Android, options: .existingProject(basePackage: "com.example.apiv1", runtimePackage: "com.example.api")).write()
            print("Success!")
            return
        }
        if CommandLine.arguments.contains("--backend-only") {
            try TypeScriptBackendApiPackageGenerator(
                package: .globalBackend,
                options: .standaloneProject(packageName: "backend-example"),
            ).write()
            print("Success!")
            return
        }
        // Every target skips the WebSocket showcase until it supports it; validate it here meanwhile.
        try ApiPackage.global.validateMessageChannels()
        try ApiPackageGenerator(package: .globalV2.withoutMessageChannels).write()
        try ApiPackageGenerator(package: .catalogV1).write()
        try KotlinApiPackageGenerator(package: .globalKotlin).write()
        try KotlinApiPackageGenerator(
            package: .catalogV1Kotlin,
            options: .existingProject(basePackage: "com.example.apiv1", runtimePackage: "com.example.api", objCNamePrefix: "V1"),
        ).write()
        try KotlinAndroidApiPackageGenerator(
            package: .globalAndroid,
            options: KotlinAndroidGeneratorOptions(generateKoinModule: true, generateMocks: true),
        ).write()
        try KotlinAndroidApiPackageGenerator(package: .catalogV1Android, options: .existingProject(basePackage: "com.example.apiv1", runtimePackage: "com.example.api")).write()
        try KotlinSpringBootApiPackageGenerator(package: .globalSpring).write()
        try TypeScriptApiPackageGenerator(
            package: .globalTypeScript,
            options: TypeScriptGeneratorOptions(flavor: .tanStackQuery),
        ).write()
        try TypeScriptApiPackageGenerator(
            package: .catalogV1TypeScript,
            options: .existingProject(sourceDirectory: "src/generated/v1", runtimeModule: "../runtime.js"),
        ).write()
        try TypeScriptBackendApiPackageGenerator(
            package: .globalBackend,
            options: .standaloneProject(packageName: "backend-example"),
        ).write()
        try OpenApiYamlPackageGenerator(package: .globalOpenApiV1).write()
        try OpenApiYamlPackageGenerator(package: .globalOpenApiV2).write()
        try SwiftVaporApiPackageGenerator(
            package: .globalVapor,
            options: SwiftVaporGeneratorOptions(),
        ).write()
        print("Success!")
        exit(0)
    } catch {
        print(error.localizedDescription)
        exit(1)
    }

    // Let the executable live until we call exit()
    // to allow async http calls
    RunLoop.main.run()
}

// Execute main function
main()
