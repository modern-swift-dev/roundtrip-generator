// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.showcase.notes

import com.example.api.GeneratedResponse
import com.example.api.showcase.notes.models.NotePair
import org.springframework.context.annotation.Fallback
import org.springframework.http.HttpStatus
import org.springframework.stereotype.Service
import org.springframework.web.server.ResponseStatusException

interface ShowcaseNotesService {
    suspend fun echoNotes(request: ShowcaseNotesEchoNotesRequest): GeneratedResponse<NotePair>
}

@Fallback
@Service
class NotImplementedShowcaseNotesService : ShowcaseNotesService {
    override suspend fun echoNotes(request: ShowcaseNotesEchoNotesRequest): GeneratedResponse<NotePair> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)
}
