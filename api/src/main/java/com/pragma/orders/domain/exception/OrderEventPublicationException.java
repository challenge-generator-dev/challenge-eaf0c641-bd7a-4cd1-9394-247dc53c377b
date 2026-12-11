package com.pragma.orders.domain.exception;

/**
 * Falla de dominio asociada a la publicacion de un evento de orden.
 *
 * <p>Agrupa entradas invalidas, problemas de serializacion y errores del broker
 * para que los adaptadores de entrada puedan responder de forma uniforme sin
 * conocer excepciones del SDK de AWS.</p>
 */
public class OrderEventPublicationException extends RuntimeException {

    private final String orderId;
    private final String eventType;

    public OrderEventPublicationException(String message) {
        super(requireMessage(message));
        this.orderId = null;
        this.eventType = null;
    }

    public OrderEventPublicationException(String message, Throwable cause) {
        super(requireMessage(message), cause);
        this.orderId = null;
        this.eventType = null;
    }

    public OrderEventPublicationException(
            String message,
            String orderId,
            String eventType,
            Throwable cause) {
        super(requireMessage(message), cause);
        this.orderId = orderId;
        this.eventType = eventType;
    }

    public String orderId() {
        return orderId;
    }

    public String eventType() {
        return eventType;
    }

    public boolean hasOrderContext() {
        return orderId != null && !orderId.isBlank()
                && eventType != null && !eventType.isBlank();
    }

    private static String requireMessage(String message) {
        if (message == null || message.isBlank()) {
            return "No fue posible publicar el evento de la orden";
        }
        return message;
    }
}