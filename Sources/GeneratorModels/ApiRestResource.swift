import Foundation
import GeneratorBuilder

/// A group of REST resources that can generate a full ``ApiModule`` with
/// conventional operations and data types.
public class ApiRestResourceGroup {
    /// The module name generated for these resources. Empty, the default, generates an unnamed module.
    public let name: String

    /// The resources used to generate module definitions.
    public let resources: [ApiRestResource]

    /// Data types generated at module scope.
    public let references: [ApiTypeSchema]

    /// Parameters inherited by every generated resource operation.
    public let parameters: [ApiParameter]

    /// Initializer
    public init(
        name: String = "",
        references: [ApiTypeSchema] = [],
        parameters: [ApiParameter] = [],
        resources: [ApiRestResource],
    ) {
        self.name = name
        self.resources = resources
        self.parameters = parameters
        self.references = references
    }

    /// Generates an ``ApiModule`` from the resource declarations.
    public func module() -> ApiModule {
        .init(
            name: name,
            definitions: resources.flatMap { $0.generateDefinitions(parentPathParams: parameters) },
            references: references,
        )
    }
}

/// A resource definition
public struct ApiRestResource: Sendable {
    /// Conventional operations that can be generated for a resource.
    public enum Operation: Sendable {
        /// Generates a `POST /resource` operation.
        case create

        /// Generates a `DELETE /resource/{resource_id}` operation.
        case delete

        /// Generates a `PUT /resource/{resource_id}` operation.
        case update

        /// Generates a `PATCH /resource/{resource_id}` operation.
        case patch

        /// Generates a `GET /resource/{resource_id}` operation.
        case retrieve

        /// Generates a `GET /resource` operation, returning either paged results or an array.
        case list([ApiParameter], paged: Bool)
    }

    /// The resource type name.
    public let typeName: String

    /// The request data type used for create and update operations. A reference is not declared again.
    public let dataType: ApiTypeSchema

    /// The property that identifies a resource. Swift models are `Identifiable` by it, whatever its name is.
    public let identifierProperty: ApiModelProperty

    /// The data type used by generated id path parameters.
    public let identifierPathParamType: ApiParameter.DataType

    /// The response data type for operations returning only the identifier.
    public let referenceDataType: ApiTypeSchema

    /// The response data type for persisted resources: the model with the identifier and the metadata properties. A
    /// dynamic object gets them as extra properties, next to its type.
    public let identifiedDataType: ApiTypeSchema

    /// The request data type used for patch operations. It uses the enums and objects ``dataType`` declares inline.
    /// A dynamic object has no patched form and is sent whole.
    public let patchableDatatype: ApiTypeSchema

    /// The sub-resources (if any)
    public let subResources: [ApiRestResource]

    /// The Operation types for this resource
    public let operationTypes: [Operation]

    /// Additional data types generated with this resource definition.
    public let references: [ApiTypeSchema]

    /// Extra operations generated below the resource id path, preserving their own security.
    public let subOperations: [ApiOperation]

    /// The relative resource path, normalized without leading or trailing slashes.
    public let path: String

    /// Security applied to conventional operations.
    public let security: ApiAuthorizationHeaderPolicy

    /// The wire name of the resource identifier path parameter.
    public let identifierPathParameterName: String

    /// Initializer
    public init(
        name: String? = nil,
        dataType: ApiTypeSchema,
        identifierProperty: ApiModelProperty = .int64("id"),
        identifierPathParamType: ApiParameter.DataType = .int64(),
        operationTypes: [Operation] = [
            .create,
            .update,
            .patch,
            .delete,
            .list([], paged: true),
            .retrieve
        ],
        metadataProperties: [ApiModelProperty] = [],
        references: [ApiTypeSchema] = [],
        subResources: [ApiRestResource] = [],
        subOperations: [ApiOperation] = [],
        path: String? = nil,
        security: ApiAuthorizationHeaderPolicy = .unsecured,
        identifierPathParameterName: String? = nil,
    ) {
        typeName = name ?? dataType.typeName ?? ""
        self.path = (path ?? typeName.lowercased()).trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        self.security = security
        self.identifierPathParameterName = identifierPathParameterName ?? "\(typeName.lowercased())_id"
        self.operationTypes = operationTypes
        self.dataType = dataType
        self.identifierProperty = identifierProperty
        self.identifierPathParamType = identifierPathParamType

        referenceDataType = .object(typeName: "Id\(typeName)", properties: [
            identifierProperty
        ])

        var identifier = identifierProperty
        identifier.isIdentifier = true

        switch dataType.referencedDeclaration {
            case let .object(_, properties, protocols, imports, isValueType, _):
                identifiedDataType = .object(
                    typeName: "Identified\(typeName)",
                    properties: [identifier] + properties + metadataProperties,
                    protocols: protocols.filter { $0 != "Identifiable" } + ["Identifiable"],
                    imports: imports,
                    isValueType: isValueType,
                )

                patchableDatatype = .object(
                    typeName: "Patched\(typeName)",
                    properties: properties.map { property in
                        var patched = property
                        patched.dataType = property.dataType.asRef.asPatchable
                        return patched
                    },
                    protocols: protocols,
                    imports: imports,
                    isValueType: isValueType,
                )
            case let .dynamicObject(_, objectType, objectData, alternateObjectData, objectTypes, supportGarbage, imports, _, extraProperties):
                identifiedDataType = .dynamicObject(
                    typeName: "Identified\(typeName)",
                    objectTypePropertyName: objectType,
                    objectDataPropertyName: objectData,
                    alternateObjectDataPropertyName: alternateObjectData,
                    objectTypes: objectTypes,
                    supportGarbage: supportGarbage,
                    imports: imports,
                    extraProperties: [identifier] + extraProperties + metadataProperties,
                )
                patchableDatatype = dataType
            default:
                identifiedDataType = dataType
                patchableDatatype = dataType
        }

        self.subResources = subResources
        self.references = references
        self.subOperations = subOperations
    }

    private var hasPatchOperation: Bool {
        operationTypes.contains { operation in
            if case .patch = operation {
                true
            } else {
                false
            }
        }
    }

    /// The data types of the resource that its service declares, each once.
    private var declaredDataTypes: [ApiTypeSchema] {
        var declared: Set<UUID> = []
        let types = [dataType, identifiedDataType, referenceDataType] + (hasPatchOperation ? [patchableDatatype] : [])
        return types.filter { type in
            guard let uuid = type.uuid else {
                return !type.isReference
            }
            return declared.insert(uuid).inserted
        }
    }

    private func resourcePath(parentPath: String) -> String {
        let parent = parentPath.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        return "/" + [parent, path].filter { !$0.isEmpty }.joined(separator: "/")
    }

    // swiftlint:disable function_body_length
    /// Returns this resource's own operations: one per entry of ``operationTypes``, in order, then
    /// ``subOperations``.
    ///
    /// A sub-operation with a relative path moves under the resource's identifier path and inherits the
    /// identifier parameter. An empty relative path becomes the lowercased operation name. Absolute and
    /// runtime paths are kept and get only the parent parameters that are not path parameters. Everything
    /// else about a sub-operation is kept.
    ///
    /// - Parameters:
    ///   - parentPath: The path the resource is nested under, or an empty string.
    ///   - parentPathParams: Parameters added to every operation, such as the parents' identifiers.
    public func generateOperations(parentPath: String, parentPathParams: [ApiParameter]) -> [ApiOperation] {
        var operations: [ApiOperation] = []
        for type in operationTypes {
            switch type {
                case .create:
                    operations.append(
                        .post(
                            name: "create",
                            path: .relative(resourcePath(parentPath: parentPath)),
                            security: security,
                            parameters: parentPathParams,
                            request: dataType.asRef,
                            response: referenceDataType.asRef,
                            acceptableStatuses: [200, 201],
                        ),
                    )
                case .delete:
                    operations.append(
                        .delete(
                            name: "delete",
                            path: .relative("\(resourcePath(parentPath: parentPath))/{\(identifierPathParameterName)}"),
                            security: security,
                            parameters: parentPathParams + [
                                .path(identifierPathParameterName, identifierPathParamType)
                            ],
                        ),
                    )
                case .update:
                    operations.append(
                        .put(
                            name: "update",
                            path: .relative("\(resourcePath(parentPath: parentPath))/{\(identifierPathParameterName)}"),
                            security: security,
                            parameters: parentPathParams + [
                                .path(identifierPathParameterName, identifierPathParamType)
                            ],
                            request: dataType.asRef,
                            response: referenceDataType.asRef,
                            acceptableStatuses: [200],
                        ),
                    )
                case .patch:
                    operations.append(
                        .patch(
                            name: "patch",
                            path: .relative("\(resourcePath(parentPath: parentPath))/{\(identifierPathParameterName)}"),
                            security: security,
                            parameters: parentPathParams + [
                                .path(identifierPathParameterName, identifierPathParamType)
                            ],
                            request: patchableDatatype.asRef,
                            response: referenceDataType.asRef,
                            acceptableStatuses: [200],
                        ),
                    )
                case .retrieve:
                    operations.append(
                        .get(
                            name: "get",
                            path: .relative("\(resourcePath(parentPath: parentPath))/{\(identifierPathParameterName)}"),
                            security: security,
                            parameters: parentPathParams + [
                                .path(identifierPathParameterName, identifierPathParamType)
                            ],
                            response: identifiedDataType.asRef,
                        ),
                    )
                case let .list(listParameters, paged):
                    if paged {
                        operations.append(
                            .get(
                                name: "list",
                                path: .relative(resourcePath(parentPath: parentPath)),
                                security: security,
                                parameters: parentPathParams + listParameters,
                                response: .genericReference(typeName: "PagedResults", genericTypes: [identifiedDataType.asRef]),
                            ),
                        )
                    } else {
                        operations.append(
                            .get(
                                name: "list",
                                path: .relative(resourcePath(parentPath: parentPath)),
                                security: security,
                                parameters: parentPathParams + listParameters,
                                response: .array(identifiedDataType.asRef),
                            ),
                        )
                    }
            }
        }

        for extraOperation in subOperations {
            let resourceIdParameter = ApiParameter.path(identifierPathParameterName, identifierPathParamType)
            let generatedPath = extraOperation.path.appending(
                toResourcePath: "\(resourcePath(parentPath: parentPath))/{\(identifierPathParameterName)}",
                fallbackSuffix: extraOperation.name.lowercased(),
            )
            let inheritedParameters = switch generatedPath {
                case .relative:
                    parentPathParams + [resourceIdParameter]
                case .absolute,
                     .runtime:
                    parentPathParams.filter { $0.location != .path }
            }
            operations.append(
                extraOperation
                    .with(\.path, generatedPath)
                    .with(\.parameters, inheritedParameters + extraOperation.parameters),
            )
        }

        return operations
    }

    /// Returns a service for this resource, followed by those of its sub-resources, depth first.
    ///
    /// A sub-resource's service is named after its parents and itself, and its paths sit under the parent's
    /// identifier. Each service registers the resource's data types that are not references, its ``references`` and its
    /// parents' references. The patch data type is only registered with a ``Operation/patch`` operation.
    ///
    /// - Parameters:
    ///   - parentTypeName: The prefix of the service name.
    ///   - parentPath: The path the resource is nested under.
    ///   - parentPathParams: Parameters added to every operation.
    ///   - parentReferences: Data types inherited from parent resources.
    public func generateDefinitions(parentTypeName: String = "", parentPath: String = "", parentPathParams: [ApiParameter] = [], parentReferences: [ApiTypeSchema] = []) -> [ApiService] {
        var definitions: [ApiService] = []
        let operations: [ApiOperation] = generateOperations(
            parentPath: parentPath,
            parentPathParams: parentPathParams,
        )
        let definition: ApiService = .init(
            name: "\(parentTypeName)\(typeName)".capitalCased,
            operations: operations,
            references: declaredDataTypes + references + parentReferences,
        )
        definitions.append(definition)

        let childParentPath = "\(resourcePath(parentPath: parentPath))/{\(identifierPathParameterName)}"
        let childParentParams = parentPathParams + [
            .path(identifierPathParameterName, identifierPathParamType)
        ]
        for sub in subResources {
            definitions += sub.generateDefinitions(
                parentTypeName: "\(parentTypeName)\(typeName)",
                parentPath: childParentPath,
                parentPathParams: childParentParams,
                parentReferences: references + parentReferences,
            )
        }
        return definitions
    }
}

private extension ApiOperationPath {
    func appending(toResourcePath resourcePath: String, fallbackSuffix: String) -> ApiOperationPath {
        switch self {
            case let .relative(path):
                let suffix = path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
                let effectiveSuffix = suffix.isEmpty ? fallbackSuffix : suffix
                return .relative("\(resourcePath)/\(effectiveSuffix)")
            case .absolute,
                 .runtime:
                return self
        }
    }
}

private extension ApiTypeSchema {
    /// The declaration behind a reference, or the type itself.
    var referencedDeclaration: ApiTypeSchema {
        guard case let .reference(_, _, _, _, declaration?) = self else {
            return self
        }
        return declaration.referencedDeclaration
    }
}
