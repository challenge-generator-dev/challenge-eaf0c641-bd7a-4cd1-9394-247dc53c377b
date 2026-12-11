package com.pragma.orders;

import com.pragma.orders.infrastructure.config.OrdersMessagingProperties;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.context.properties.EnableConfigurationProperties;

/**
 * Punto de entrada del servicio de ordenes.
 *
 * <p>El escaneo de componentes se realiza desde {@code com.pragma.orders}, de modo
 * que los adaptadores HTTP, los casos de uso y la infraestructura de mensajeria
 * queden registrados sin configuracion adicional. Las propiedades enlazadas con
 * {@link OrdersMessagingProperties} se validan durante el arranque, lo que permite
 * detectar configuracion incompleta antes de aceptar solicitudes.</p>
 *
 * <p>La URL de la cola y la region se obtienen del entorno. Las credenciales no se
 * declaran en esta clase: el SDK de AWS las resuelve mediante su cadena de proveedores
 * cuando un adaptador necesita crear un cliente.</p>
 */
@SpringBootApplication
@EnableConfigurationProperties(OrdersMessagingProperties.class)
public final class OrdersApplication {

    private OrdersApplication() {
        // Evita la instanciacion: Spring Boot utiliza esta clase como fuente de configuracion.
    }

    public static void main(String[] args) {
        SpringApplication application = new SpringApplication(OrdersApplication.class);
        application.setRegisterShutdownHook(true);
        application.run(args);
    }
}