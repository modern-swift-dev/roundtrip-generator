// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.showcase.samplemodels

import com.example.api.showcase.shared.NotificationEnvelope

data class ShowcaseSampleModelsCreateNotificationRequest(
    val idempotencyKey: String?,
    val apiKey: String,
    val body: NotificationEnvelope,
)
