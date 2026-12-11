package com.pragma.orders.domain.model;

import java.time.Instant;
import java.time.OffsetDateTime;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.UUID;

/**
 * Evento de dominio que representa un hecho relevante ocurrido sobre una orden.
 *
 * <p>Es inmutable y no contiene tipos de AWS ni detalles del transporte. La fecha
 * se conserva como texto ISO-8601 para que el contrato del mensaje permanezca
 * estable entre productores y consumidores.</p>
 */
public record OrderEvent(
        String eventId,
        String orderId,
        String eventType,
        String occurredAt) {

    public OrderEvent {
        eventId = requireText(eventId, "eventId");
        orderId = requireText(orderId, "orderId");
        eventType = requireText(eventType, "eventType");
        occurredAt = requireOccurredAt(occurredAt);
    }

    /**
     * Crea un evento nuevo con identificador unico y fecha UTC de ocurrencia.
     */
    public static OrderEvent create(String orderId, String eventType) {
        return new OrderEvent(
                UUID.randomUUID().toString(),
                orderId,
                eventType,
                Instant.now().toString());
    }

    /**
     * Devuelve la fecha como instante para consumidores que necesiten compararla
     * u ordenarla sin acoplar el contrato del evento a una libreria de mensajeria.
     */
    public Instant occurredAtInstant() {
        try {
            return Instant.parse(occurredAt);
        } catch (DateTimeParseException ignored) {
            return OffsetDateTime.parse(occurredAt, DateTimeFormatter.ISO_DATE_TIME).toInstant();
        }
    }

    public boolean belongsTo(String candidateOrderId) {
        return candidateOrderId != null && orderId.equals(candidateOrderId.trim());
    }

    private static String requireText(String value, String fieldName) {
        if (value == null || value.isBlank()) {
            throw new IllegalArgumentException("El campo " + fieldName + " del evento es obligatorio");
        }
        return value.trim();
    }

    private static String requireOccurredAt(String value) {
        String normalized = requireText(value, "occurredAt");
        try {
            Instant.parse(normalized);
        } catch (DateTimeParseException firstAttempt) {
            try {
                OffsetDateTime.parse(normalized, DateTimeFormatter.ISO_DATE_TIME);
            } catch (DateTimeParseException invalidDate) {
                throw new IllegalArgumentException(
                        "El campo occurredAt debe usar formato ISO-8601", invalidDate);
            }
        }
        return normalized;
    }
}