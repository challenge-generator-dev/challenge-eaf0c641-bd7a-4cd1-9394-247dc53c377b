package com.pragma.orders.infrastructure.config;

import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import software.amazon.awssdk.auth.credentials.DefaultCredentialsProvider;
import software.amazon.awssdk.http.urlconnection.UrlConnectionHttpClient;
import software.amazon.awssdk.regions.Region;
import software.amazon.awssdk.services.sqs.SqsClient;

/**
 * Configuracion del adaptador sincronico de Amazon SQS.
 *
 * <p>El cliente permanece encapsulado en infraestructura y es compartido por
 * los adaptadores de mensajeria. No se declaran access keys ni secretos: el
 * proveedor de credenciales recorre la cadena estandar de AWS, incluyendo
 * variables de entorno, perfil local, contenedor o rol de la instancia.</p>
 */
@Configuration(proxyBeanMethods = false)
@EnableConfigurationProperties(OrdersMessagingProperties.class)
public class SqsConfig {

    @Bean
    public SqsClient sqsClient(OrdersMessagingProperties properties) {
        return SqsClient.builder()
                .region(Region.of(properties.region()))
                .credentialsProvider(DefaultCredentialsProvider.create())
                .httpClient(UrlConnectionHttpClient.builder().build())
                .build();
    }
}