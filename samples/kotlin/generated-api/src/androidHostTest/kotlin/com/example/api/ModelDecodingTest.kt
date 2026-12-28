package com.example.api

import com.example.api.showcase.notes.models.ExtraNote
import com.example.api.showcase.notes.models.NotePair
import com.example.api.showcase.notes.models.NoteText
import com.example.api.showcase.notes.models.SameNote
import com.example.api.tenant.project.models.Project
import com.example.api.tenant.shared.TenantStatus
import kotlinx.serialization.json.Json
import kotlin.test.Test
import kotlin.test.assertEquals

// A newer server may send enum values and object fields this client does not know yet.
class ModelDecodingTest {
    @Test
    fun unknownEnumValueDecodesToGarbage() {
        assertEquals(TenantStatus.Garbage, Json.decodeFromString(TenantStatus.serializer(), "\"archived\""))
        assertEquals(TenantStatus.Active, Json.decodeFromString(TenantStatus.serializer(), "\"active\""))
    }

    @Test
    fun objectWithUnknownFieldAndUnknownEnumValueDecodesWithAStrictJson() {
        val project =
            Json.decodeFromString(
                Project.serializer(),
                """{"name":"Plant 1","status":"archived","owners":[],"labels":{},"archived_by":"someone"}""",
            )

        assertEquals("Plant 1", project.name)
        assertEquals(TenantStatus.Garbage, project.status)
    }

    @Test
    fun aDynamicObjectCanHaveOneNameForItsData() {
        val extra = """{"kind":"text","extra":{"text":"a"}}"""
        val same = """{"kind":"text","data":{"text":"b"},"author":"c"}"""
        val json = """{"extra":$extra,"same":$same}"""
        val notes = NotePair(ExtraNote.Text(NoteText("a")), SameNote.Text(author = "c", payload = NoteText("b")))

        assertEquals(notes, Json.decodeFromString(NotePair.serializer(), json))
        assertEquals(Json.parseToJsonElement(json), Json.encodeToJsonElement(NotePair.serializer(), notes))
    }
}
