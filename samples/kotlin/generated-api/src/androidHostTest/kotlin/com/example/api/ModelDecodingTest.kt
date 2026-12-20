package com.example.api

import com.example.api.tenant.project.models.Project
import com.example.api.tenant.shared.TenantStatus
import kotlinx.serialization.json.Json
import kotlin.test.Test
import kotlin.test.assertEquals

// A newer server may send enum values and object fields this client does not know yet.
class ModelDecodingTest {
    // The configuration the integration guide recommends for the client's BodyCodec.
    private val json = Json { ignoreUnknownKeys = true }

    @Test
    fun unknownEnumValueDecodesToGarbage() {
        assertEquals(TenantStatus.Garbage, Json.decodeFromString(TenantStatus.serializer(), "\"archived\""))
        assertEquals(TenantStatus.Active, Json.decodeFromString(TenantStatus.serializer(), "\"active\""))
    }

    @Test
    fun objectWithUnknownFieldAndUnknownEnumValueDecodes() {
        val project =
            json.decodeFromString(
                Project.serializer(),
                """{"name":"Plant 1","status":"archived","owners":[],"labels":{},"archived_by":"someone"}""",
            )

        assertEquals("Plant 1", project.name)
        assertEquals(TenantStatus.Garbage, project.status)
    }
}
