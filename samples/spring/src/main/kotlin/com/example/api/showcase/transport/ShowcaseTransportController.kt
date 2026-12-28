// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.showcase.transport

import com.example.api.GeneratedFileBody
import com.example.api.GeneratedJson
import com.example.api.GeneratedMultipartPart
import com.example.api.GeneratedResponseEntityEncoder
import com.example.api.GeneratedSecuredOperation
import com.example.api.GeneratedSecurityMiddleware
import com.example.api.authorize
import com.example.api.showcase.transport.models.DeleteReceiptRequest
import com.example.api.showcase.transport.models.UploadReceipt
import jakarta.servlet.http.HttpServletRequest
import jakarta.servlet.http.Part
import kotlinx.serialization.serializer
import org.springframework.http.HttpStatus
import org.springframework.http.MediaType
import org.springframework.http.ResponseEntity
import org.springframework.web.bind.annotation.CookieValue
import org.springframework.web.bind.annotation.DeleteMapping
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PatchMapping
import org.springframework.web.bind.annotation.PathVariable
import org.springframework.web.bind.annotation.PostMapping
import org.springframework.web.bind.annotation.PutMapping
import org.springframework.web.bind.annotation.RequestBody
import org.springframework.web.bind.annotation.RequestHeader
import org.springframework.web.bind.annotation.RequestParam
import org.springframework.web.bind.annotation.RequestPart
import org.springframework.web.bind.annotation.RestController
import org.springframework.web.server.ResponseStatusException

@RestController
class ShowcaseTransportController(
    private val service: ShowcaseTransportService,
    private val security: GeneratedSecurityMiddleware,
) {
    private fun <T> badRequestOnParse(block: () -> T): T =
        try {
            block()
        } catch (exception: Exception) {
            throw ResponseStatusException(HttpStatus.BAD_REQUEST, exception.message, exception)
        }

    @GeneratedSecuredOperation("Showcase.Transport.UploadMultipart")
    @PostMapping("/showcase/uploads/multipart", consumes = [MediaType.MULTIPART_FORM_DATA_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun uploadMultipart(
        servletRequest: HttpServletRequest,
        @RequestParam("compress", required = false) compress: String? = null,
        @RequestHeader("Authorization", required = false) apiKey: String?,
        @RequestPart("file", required = false) `file`: Part?,
        @RequestPart("metadata", required = false) metadata: Part?,
        @RequestPart("attachments", required = false) attachments: List<@JvmSuppressWildcards Part>?,
    ): ResponseEntity<ByteArray> {
        this.security.authorize(servletRequest, "Showcase.Transport.UploadMultipart")
        val serviceRequest =
            ShowcaseTransportUploadMultipartRequest(
                compress = compress?.ifEmpty { null }?.let { this.badRequestOnParse { it.toBooleanStrict() } } ?: false,
                apiKey = apiKey ?: throw ResponseStatusException(HttpStatus.BAD_REQUEST, "Missing Authorization header"),
                body =
                    mapOf(
                        "file" to listOfNotNull(`file`?.let(GeneratedMultipartPart::from)),
                        "metadata" to listOfNotNull(metadata?.let(GeneratedMultipartPart::from)),
                        "attachments" to GeneratedMultipartPart.fromAll("attachments", attachments, maximum = 2),
                    ),
            )
        val serviceResponse = this.service.uploadMultipart(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<UploadReceipt>(), validStatusCodes = setOf(200, 201))
    }

    @GeneratedSecuredOperation("Showcase.Transport.UploadFile")
    @PostMapping("/showcase/uploads/file", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun uploadFile(
        servletRequest: HttpServletRequest,
        @RequestHeader("Authorization", required = false) apiKey: String?,
        @RequestBody(required = false) body: ByteArray = ByteArray(0),
    ): ResponseEntity<ByteArray> {
        this.security.authorize(servletRequest, "Showcase.Transport.UploadFile")
        val serviceRequest =
            ShowcaseTransportUploadFileRequest(
                apiKey = apiKey ?: throw ResponseStatusException(HttpStatus.BAD_REQUEST, "Missing Authorization header"),
                body = GeneratedFileBody.bytes(body, servletRequest),
            )
        val serviceResponse = this.service.uploadFile(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<UploadReceipt>(), validStatusCodes = setOf(200, 201))
    }

    @GeneratedSecuredOperation("Showcase.Transport.UploadBinary")
    @PostMapping("/showcase/uploads/binary", consumes = [MediaType.APPLICATION_OCTET_STREAM_VALUE], produces = ["application/zip"])
    suspend fun uploadBinary(
        servletRequest: HttpServletRequest,
        @RequestHeader("Content-MD5", required = false) contentMd5: String? = null,
        @RequestHeader("Authorization", required = false) apiKey: String?,
        @RequestBody(required = false) body: ByteArray = ByteArray(0),
    ): ResponseEntity<ByteArray> {
        this.security.authorize(servletRequest, "Showcase.Transport.UploadBinary")
        val serviceRequest =
            ShowcaseTransportUploadBinaryRequest(
                contentMd5 = contentMd5,
                apiKey = apiKey ?: throw ResponseStatusException(HttpStatus.BAD_REQUEST, "Missing Authorization header"),
                body = body,
            )
        val serviceResponse = this.service.uploadBinary(serviceRequest)
        return GeneratedResponseEntityEncoder.binary(serviceResponse, MediaType.parseMediaType("application/zip"), validStatusCodes = setOf(200, 202))
    }

    @GeneratedSecuredOperation("Showcase.Transport.UploadImage")
    @PostMapping("/showcase/uploads/image", consumes = ["image/*"], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun uploadImage(
        servletRequest: HttpServletRequest,
        @RequestHeader("Authorization", required = false) apiKey: String?,
        @RequestBody(required = false) body: ByteArray = ByteArray(0),
    ): ResponseEntity<ByteArray> {
        this.security.authorize(servletRequest, "Showcase.Transport.UploadImage")
        val serviceRequest =
            ShowcaseTransportUploadImageRequest(
                apiKey = apiKey ?: throw ResponseStatusException(HttpStatus.BAD_REQUEST, "Missing Authorization header"),
                body = GeneratedFileBody.bytes(body, servletRequest),
            )
        val serviceResponse = this.service.uploadImage(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<UploadReceipt>(), validStatusCodes = setOf(200, 201))
    }

    @GeneratedSecuredOperation("Showcase.Transport.DeleteWithBody")
    @DeleteMapping("/showcase/uploads", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun deleteWithBody(
        servletRequest: HttpServletRequest,
        @RequestHeader("Authorization", required = false) apiKey: String?,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {
        this.security.authorize(servletRequest, "Showcase.Transport.DeleteWithBody")
        val serviceRequest =
            ShowcaseTransportDeleteWithBodyRequest(
                apiKey = apiKey ?: throw ResponseStatusException(HttpStatus.BAD_REQUEST, "Missing Authorization header"),
                body = GeneratedJson.decodeBody(serializer<DeleteReceiptRequest>(), body, servletRequest),
            )
        val serviceResponse = this.service.deleteWithBody(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<UploadReceipt>(), validStatusCodes = setOf(200, 202))
    }
}
