package com.pragma.orders.domain.port;

import com.pragma.orders.domain.exception.OrderEventSerializationException;
import com.pragma.orders.domain.model.OrderEvent;

/**
 * Puerto encargado de convertir eventos de orden en el cuerpo de un mensaje.
 *
 * <p>Separar esta responsabilidad del adaptador SQS permite probar el formato
 * del contrato sin invocar AWS y cambiar la representacion sin modificar los
 * casos de uso. Las implementaciones no deben incluir secretos ni metadatos del
 * proveedor dentro del contenido serializado.</p>
 */
@FunctionalInterface
public interface OrderEventCodec {

    /**
     * Serializa todos los campos del evento respetando sus nombres de contrato.
     *
     * @param event evento de dominio previamente validado
     * @return representacion textual lista para enviarse al broker
     * @throws OrderEventSerializationException si el evento no puede convertirse
     */
    String serialize(OrderEvent event);

    /**
     * Indica el tipo de contenido que produce el codec para que la capa de
     * infraestructura pueda adjuntarlo como atributo del mensaje cuando el
     * broker lo permita.
     */
    default String contentType() {
        return "application/json";
    }
}