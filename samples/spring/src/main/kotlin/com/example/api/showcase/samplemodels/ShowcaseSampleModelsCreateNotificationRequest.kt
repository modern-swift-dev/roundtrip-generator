// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.showcase.samplemodels

import com.example.api.showcase.shared.EmailNotification
import com.example.api.showcase.shared.NotificationEnvelope
import com.example.api.showcase.shared.PushNotification
import com.example.api.showcase.shared.SampleVisibility

data class ShowcaseSampleModelsCreateNotificationRequest(
    val idempotencyKey: String?,
    val apiKey: String,
    val body: NotificationEnvelope,
)
