import Foundation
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
            try KotlinAndroidApiPackageGenerator(package: .wireAndroid, options: .existingProject(basePackage: "com.example.wire", runtimePackage: "com.example.api")).write()
            print("Success!")
            return
        }
        if CommandLine.arguments.contains("--backend-only") {
            try TypeScriptBackendApiPackageGenerator(
                package: .globalBackend,
                options: .standaloneProject(packageName: "backend-example"),
            ).write()
            try OpenApiYamlPackageGenerator(package: .globalOpenApiBackend).write()
            print("Success!")
            return
        }
        try ApiPackageGenerator(package: .globalV2).write()
        try ApiPackageGenerator(package: .catalogV1).write()
        try ApiPackageGenerator(package: .uploads).write()
        try KotlinApiPackageGenerator(package: .globalKotlin, options: .init(generateMocks: true)).write()
        try KotlinApiPackageGenerator(
            package: .catalogV1Kotlin,
            options: .existingProject(basePackage: "com.example.apiv1", runtimePackage: "com.example.api", objCNamePrefix: "V1"),
        ).write()
        try KotlinApiPackageGenerator(
            package: .wireKotlin,
            options: .existingProject(basePackage: "com.example.wire", runtimePackage: "com.example.api", objCNamePrefix: "Wire"),
        ).write()
        try KotlinAndroidApiPackageGenerator(
            package: .globalAndroid,
            options: KotlinAndroidGeneratorOptions(generateKoinModule: true, generateMocks: true),
        ).write()
        try KotlinAndroidApiPackageGenerator(package: .catalogV1Android, options: .existingProject(basePackage: "com.example.apiv1", runtimePackage: "com.example.api")).write()
        try KotlinAndroidApiPackageGenerator(package: .wireAndroid, options: .existingProject(basePackage: "com.example.wire", runtimePackage: "com.example.api")).write()
        try KotlinSpringBootApiPackageGenerator(package: .globalSpring).write()
        try KotlinSpringBootApiPackageGenerator(package: .wireSpring, options: .existingProject(basePackage: "com.example.wire")).write()
        try TypeScriptApiPackageGenerator(
            package: .globalTypeScript,
            options: TypeScriptGeneratorOptions(flavor: .tanStackQuery),
        ).write()
        try TypeScriptApiPackageGenerator(
            package: .catalogV1TypeScript,
            options: .existingProject(sourceDirectory: "src/generated/v1", flavor: .tanStackQuery, runtimeModule: "../runtime.js"),
        ).write()
        try TypeScriptBackendApiPackageGenerator(
            package: .globalBackend,
            options: .standaloneProject(packageName: "backend-example"),
        ).write()
        try OpenApiYamlPackageGenerator(package: .globalOpenApiV1).write()
        try OpenApiYamlPackageGenerator(package: .globalOpenApiV2).write()
        try OpenApiYamlPackageGenerator(package: .globalOpenApiBackend).write()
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
