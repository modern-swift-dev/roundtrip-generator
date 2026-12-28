package com.example.api

import com.example.api.admin.user.models.PatchedUser
import com.example.api.showcase.notes.models.ExtraNote
import com.example.api.showcase.notes.models.NotePair
import com.example.api.showcase.notes.models.NoteText
import com.example.api.showcase.notes.models.SameNote
import com.example.api.showcase.samplemodels.models.PrimitiveMatrix
import com.example.api.showcase.samplemodels.models.SampleScore
import com.example.api.showcase.shared.NotificationEnvelope
import com.example.api.showcase.shared.SampleVisibility
import com.example.api.tenant.project.models.Project
import com.example.api.tenant.shared.TenantStatus
import kotlinx.coroutines.runBlocking
import kotlinx.datetime.LocalDate
import kotlinx.datetime.LocalTime
import kotlinx.serialization.decodeFromString
import kotlinx.serialization.encodeToString
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.jsonObject
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import kotlin.time.Instant

class ModelTest {
    private val json = Json { ignoreUnknownKeys = true }

    @Test
    fun enumWireValuesAndUnknownCases() {
        assertEquals("100", json.encodeToString(SampleScore.High))
        assertEquals(SampleScore.High, json.decodeFromString<SampleScore>("100"))
        assertEquals("\"internal\"", json.encodeToString(SampleVisibility.Internal))
        assertEquals(SampleVisibility.Garbage, json.decodeFromString<SampleVisibility>("\"future-value\""))
    }

    @Test
    fun enumsTolerateUnknownValuesByDefault() {
        assertEquals(TenantStatus.Garbage, Json.decodeFromString<TenantStatus>("\"archived\""))
        assertEquals(TenantStatus.Garbage, TenantStatus.fromValue("archived"))
    }

    @Test
    fun runtimeCodecDecodesUnknownFieldsAndUnknownEnumValues() =
        runBlocking {
            val body = """{"name":"Plant 1","status":"archived","owners":[],"labels":{},"archived_by":"someone"}"""
            val project =
                JsonBodyCodec().decode(
                    ApiResponse(statusCode = 200, body = body.encodeToByteArray(), mimeType = "application/json"),
                    ApiResponseType("Project", "application/json", Project.serializer()),
                )
            assertEquals("Plant 1", project.name)
            assertEquals(TenantStatus.Garbage, project.status)
        }

    @Test
    fun aDynamicObjectCanHaveOneNameForItsData() {
        val extra = """{"kind":"text","extra":{"text":"a"}}"""
        val same = """{"kind":"text","data":{"text":"b"},"author":"c"}"""
        val body = """{"extra":$extra,"same":$same}"""
        val notes = NotePair(ExtraNote.Text(NoteText("a")), SameNote.Text(author = "c", payload = NoteText("b")))

        assertEquals(notes, Json.decodeFromString<NotePair>(body))
        assertEquals(Json.parseToJsonElement(body), Json.parseToJsonElement(Json.encodeToString(notes)))
    }

    @Test
    fun polymorphicAlternatePayloadAndUnknownValueRoundTrip() {
        val known = """{"channel":"email","data":{"id":"1","subject":"Hello","body":"World","recipients":[]}}"""
        val decoded = json.decodeFromString<NotificationEnvelope>(known)
        assertTrue(decoded is NotificationEnvelope.Email)
        assertEquals("email_1", decoded.id)
        assertEquals(decoded, json.decodeFromString<NotificationEnvelope>(json.encodeToString(decoded)))
        val unknown = """{"channel":"future","data":{"extra":42}}"""
        val garbage = json.decodeFromString<NotificationEnvelope>(unknown)
        assertTrue(garbage is NotificationEnvelope.Garbage)
        assertEquals(json.parseToJsonElement(unknown), json.parseToJsonElement(json.encodeToString(garbage)))
    }

    @Test
    fun patchFieldsDistinguishOmissionNullAndValue() {
        val patch = PatchedUser()
        assertTrue(patch.isUnmodified())
        assertEquals("{}", json.encodeToString(patch))
        patch.firstName = PatchableValue.Modified("New")
        patch.phone = PatchableValue.Modified(null)
        assertFalse(patch.isUnmodified())
        assertEquals(
            json.parseToJsonElement("""{"first_name":"New","phone":null}"""),
            json.parseToJsonElement(json.encodeToString(patch)),
        )
        assertEquals(patch, json.decodeFromString<PatchedUser>(json.encodeToString(patch)))
        patch.resetPatchableFields()
        assertEquals("{}", json.encodeToString(patch))
    }

    @Test
    fun requiredBooleanDefaultsAreEncodedWhileOptionalFieldsRemainOmitted() {
        val instant = Instant.parse("2026-09-22T12:00:00Z")
        val matrix =
            PrimitiveMatrix(
                uuid = "matrix-1",
                createdAt = instant,
                businessDate = LocalDate.parse("2026-09-22"),
                businessTime = LocalTime.parse("12:00:00"),
                payload = byteArrayOf(),
                metadata = emptyMap(),
                aliases = emptyList(),
                steps = emptyList(),
                audit = AuditStamp(createdBy = "owner-1", createdAt = instant),
                related = emptyList(),
                externalWindow = DateInterval(start = "2026-09-22", end = "2026-09-23"),
            )

        val wire = json.parseToJsonElement(json.encodeToString(matrix)).jsonObject
        assertEquals("true", wire["enabled"]?.toString())
        assertEquals("false", wire["archived"]?.toString())
        assertFalse(wire.containsKey("callback_url"))
    }

    @Test
    fun binaryJsonUsesBase64AndUploadBytesUseContentEquality() {
        val bytes = byteArrayOf(0, 1, -1)
        assertEquals("\"AAH/\"", json.encodeToString(ByteArrayBase64Serializer, bytes))
        assertArrayEquals(bytes, json.decodeFromString(ByteArrayBase64Serializer, "\"AAH/\""))
        assertEquals(ApiUploadSource.Bytes(bytes), ApiUploadSource.Bytes(bytes.copyOf()))
        assertEquals(ApiUploadSource.Bytes(bytes).hashCode(), ApiUploadSource.Bytes(bytes.copyOf()).hashCode())
    }
}
