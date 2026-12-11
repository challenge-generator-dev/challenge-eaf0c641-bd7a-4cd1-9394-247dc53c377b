package com.pragma.orders.infrastructure.config;

import jakarta.validation.constraints.NotBlank;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

/**
 * Propiedades de mensajeria enlazadas bajo {@code orders.messaging}.
 *
 * <p>Los valores se resuelven desde el entorno durante el arranque. La cola y
 * la region son obligatorias; las credenciales no forman parte de este contrato
 * y se obtienen posteriormente mediante la cadena estandar del SDK de AWS.</p>
 */
@Validated
@ConfigurationProperties(prefix = "orders.messaging")
public record OrdersMessagingProperties(
        @NotBlank(message = "La URL de la cola de eventos es obligatoria")
        String queueUrl,

        @NotBlank(message = "La region de AWS es obligatoria")
        String region) {

    public OrdersMessagingProperties {
        queueUrl = normalize(queueUrl, "queueUrl");
        region = normalize(region, "region");
    }

    private static String normalize(String value, String fieldName) {
        if (value == null || value.isBlank()) {
            throw new IllegalArgumentException(
                    "La propiedad orders.messaging." + fieldName + " es obligatoria");
        }
        return value.trim();
    }
}