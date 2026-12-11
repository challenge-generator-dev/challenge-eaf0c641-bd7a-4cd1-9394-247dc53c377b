# El estado se filtra en la consulta para que el plan nunca confunda zonas no operativas con capacidad disponible.
# TODO(reto): implementa este bloque
# data "aws_availability_zones" "available" {
# }

output "availability_zone_names" {
  description = "Nombres de las zonas de disponibilidad operativas que pueden usar los módulos de red."
  value = null # TODO(reto): data.aws_availability_zones.available.names
}

output "availability_zone_ids" {
  description = "Identificadores estables de las zonas de disponibilidad operativas seleccionadas."
  value = null # TODO(reto): data.aws_availability_zones.available.zone_ids
}