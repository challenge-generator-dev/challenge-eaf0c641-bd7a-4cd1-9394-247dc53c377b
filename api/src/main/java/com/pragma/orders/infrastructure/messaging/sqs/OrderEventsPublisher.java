// TODO(reto): archivo stubbeado; implementa los cuerpos.
package com.pragma.orders.infrastructure.messaging.sqs;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.pragma.orders.domain.exception.OrderEventPublicationException;
import com.pragma.orders.domain.exception.OrderEventSerializationException;
import com.pragma.orders.domain.model.OrderEvent;
import com.pragma.orders.domain.model.PublishOrderEventResult;
import com.pragma.orders.domain.port.OrderEventCodec;
import com.pragma.orders.domain.port.OrderEventPublisher;
import com.pragma.orders.infrastructure.config.OrdersMessagingProperties;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.stereotype.Component;
import software.amazon.awssdk.services.sqs.SqsClient;

import java.util.Map;
import java.util.Objects;

/**
 * Adaptador saliente que entrega los eventos de orden en la cola SQS configurada.
 * El codec que consume se registra en {@link OrderEventCodecConfig}.
 */
@Component
public final class OrderEventsPublisher implements OrderEventPublisher {

    private static final String SERIALIZATION_ERROR =
            "No fue posible serializar el evento de orden";
    private static final String PUBLICATION_ERROR =
            "No fue posible publicar el evento de orden en el servicio de mensajeria";

    private final SqsClient sqsClient;
    private final OrderEventCodec orderEventCodec;
    private final OrdersMessagingProperties messagingProperties;

    public OrderEventsPublisher(
            SqsClient sqsClient,
            OrderEventCodec orderEventCodec,
            OrdersMessagingProperties messagingProperties) {
        this.sqsClient = Objects.requireNonNull(sqsClient, "sqsClient es obligatorio");
        this.orderEventCodec = Objects.requireNonNull(
                orderEventCodec, "orderEventCodec es obligatorio");
        this.messagingProperties = Objects.requireNonNull(
                messagingProperties, "messagingProperties es obligatorio");
    }

    @Override
    public PublishOrderEventResult publish(OrderEvent event) {
      throw new UnsupportedOperationException("TODO(reto): publish");
    }

    private String serialize(OrderEvent event) {
      throw new UnsupportedOperationException("TODO(reto): serialize");
    }

    private PublishOrderEventResult send(OrderEvent event, String messageBody) {
      throw new UnsupportedOperationException("TODO(reto): send");
    }

    private OrderEventPublicationException publicationFailure(
            OrderEvent event,
            RuntimeException cause) {
              throw new UnsupportedOperationException("TODO(reto): publicationFailure");
            }

    private static void validate(OrderEvent event) {
      throw new UnsupportedOperationException("TODO(reto): validate");
    }

    private static void requireText(String value, String fieldName) {
      throw new UnsupportedOperationException("TODO(reto): requireText");
    }

    /**
     * Registra el codec que el publicador recibe por constructor.
     */
    @Configuration
    static class OrderEventCodecConfig {

        @Bean
        OrderEventCodec orderEventCodec() {
            return new JsonOrderEventCodec(new ObjectMapper());
        }
    }

    /**
     * Serializa el evento de orden a JSON con los campos del contrato.
     */
    static final class JsonOrderEventCodec implements OrderEventCodec {

        private final ObjectMapper objectMapper;

        JsonOrderEventCodec(ObjectMapper objectMapper) {
            this.objectMapper = Objects.requireNonNull(
                    objectMapper, "objectMapper es obligatorio");
        }

        @Override
        public String serialize(OrderEvent event) {
            Objects.requireNonNull(event, "event es obligatorio");
            try {
                return objectMapper.writeValueAsString(Map.of(
                        "eventId", event.eventId(),
                        "orderId", event.orderId(),
                        "eventType", event.eventType(),
                        "occurredAt", event.occurredAt()));
            } catch (JsonProcessingException ex) {
                throw new OrderEventSerializationException(event.eventId(), ex);
            }
        }
    }
}