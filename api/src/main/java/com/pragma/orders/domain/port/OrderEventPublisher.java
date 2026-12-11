package com.pragma.orders.domain.port;

import com.pragma.orders.domain.exception.OrderEventPublicationException;
import com.pragma.orders.domain.model.OrderEvent;
import com.pragma.orders.domain.model.PublishOrderEventResult;

/**
 * Puerto saliente para publicar eventos de orden.
 *
 * <p>La capa de aplicacion depende de este contrato y desconoce si el destino es
 * SQS, SNS, Kafka o un adaptador de pruebas. La implementacion debe validar la
 * entrada antes de contactar al broker y devolver el identificador asignado por
 * este solo cuando la publicacion haya sido confirmada.</p>
 */
@FunctionalInterface
public interface OrderEventPublisher {

    /**
     * Publica un evento valido y devuelve su identificador de mensaje.
     *
     * @param event evento completo e inmutable que debe entregarse
     * @return resultado confirmado por el mecanismo de mensajeria
     * @throws IllegalArgumentException si el evento o sus campos son invalidos
     * @throws OrderEventPublicationException si serializar o publicar falla
     */
    PublishOrderEventResult publish(OrderEvent event);
}