package com.pragma.orders.domain.model;

/**
 * Resultado de una publicacion confirmada por el broker de eventos.
 *
 * <p>Expone unicamente el identificador asignado al mensaje. Los metadatos,
 * respuestas HTTP y tipos concretos del SDK permanecen en la infraestructura.</p>
 */
public record PublishOrderEventResult(String messageId) {

    public PublishOrderEventResult {
        if (messageId == null || messageId.isBlank()) {
            throw new IllegalArgumentException(
                    "La publicacion confirmada debe incluir un identificador de mensaje");
        }
        messageId = messageId.trim();
    }

    public static PublishOrderEventResult confirmed(String messageId) {
        return new PublishOrderEventResult(messageId);
    }

    /**
     * Permite correlacionar el resultado con la orden sin filtrar informacion
     * adicional del proveedor de mensajeria hacia la capa de aplicacion.
     */
    public boolean confirmsMessage(String candidateMessageId) {
        return candidateMessageId != null && messageId.equals(candidateMessageId.trim());
    }

    @Override
    public String toString() {
        return "PublishOrderEventResult[messageId=" + messageId + "]";
    }
}