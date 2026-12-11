package com.pragma.orders.domain.exception;

/**
 * Error producido al transformar un evento de dominio en el mensaje que sera
 * entregado al adaptador de mensajeria.
 *
 * <p>Conserva la causa tecnica para diagnostico interno, pero su mensaje publico
 * evita filtrar payloads, credenciales o detalles del proveedor.</p>
 */
public class OrderEventSerializationException extends OrderEventPublicationException {

    private final String eventId;

    public OrderEventSerializationException(String eventId, Throwable cause) {
        super("No fue posible serializar el evento de orden", cause);
        this.eventId = eventId;
    }

    public OrderEventSerializationException(String message, String eventId, Throwable cause) {
        super(message, cause);
        this.eventId = eventId;
    }

    public String eventId() {
        return eventId;
    }

    public String publicDetail() {
        return "El evento no pudo convertirse en un mensaje publicable";
    }

    public boolean referencesEvent(String candidateEventId) {
        return eventId != null && eventId.equals(candidateEventId);
    }
}