mock_provider "aws" {}

variables {
  aws_region             = "us-east-1"
  min_availability_zones = 2
}

run "p1_descubre_zonas_disponibles_en_la_region_objetivo" {
  command = plan

  module {
    source = "./modules/network"
  }

  variables {
    aws_region             = "us-east-1"
    min_availability_zones = 2
  }

  override_data {
    target = data.aws_availability_zones.available
    values = {
      id       = "us-east-1"
      names    = ["us-east-1a", "us-east-1b", "us-east-1c"]
      zone_ids = ["use1-az1", "use1-az2", "use1-az4"]
    }
  }

  assert {
    condition     = length(data.aws_availability_zones.available.names) == 3
    error_message = "La consulta debe conservar las tres zonas disponibles entregadas por el proveedor."
  }

  assert {
    condition = alltrue([
      for zone_name in data.aws_availability_zones.available.names :
      startswith(zone_name, "us-east-1")
    ])
    error_message = "Todas las zonas expuestas deben pertenecer a la región objetivo."
  }

  assert {
    condition     = length(data.aws_availability_zones.available.names) == length(data.aws_availability_zones.available.zone_ids)
    error_message = "Cada zona expuesta debe conservar su identificador estable de AWS."
  }
}

run "p1_permite_continuar_con_capacidad_multi_az_suficiente" {
  command = plan

  module {
    source = "./modules/network"
  }

  variables {
    aws_region             = "us-east-1"
    min_availability_zones = 2
  }

  override_data {
    target = data.aws_availability_zones.available
    values = {
      id       = "us-east-1"
      names    = ["us-east-1a", "us-east-1b", "us-east-1c"]
      zone_ids = ["use1-az1", "use1-az2", "use1-az4"]
    }
  }

  assert {
    condition     = length(output.availability_zone_names) >= var.min_availability_zones
    error_message = "Con tres zonas disponibles y un mínimo de dos, el módulo debe publicar capacidad Multi-AZ suficiente."
  }

  assert {
    condition     = length(output.availability_zone_ids) == 3
    error_message = "Los módulos de red deben recibir también los identificadores de las tres zonas disponibles."
  }
}

run "p1_detiene_el_plan_si_no_alcanza_el_minimo_de_zonas" {
  command = plan

  module {
    source = "./modules/network"
  }

  variables {
    aws_region             = "us-east-1"
    min_availability_zones = 2
  }

  override_data {
    target = data.aws_availability_zones.available
    values = {
      id       = "us-east-1"
      names    = ["us-east-1a"]
      zone_ids = ["use1-az1"]
    }
  }

  expect_failures = [
    data.aws_availability_zones.available,
  ]
}

run "p1_propaga_credenciales_invalidas_o_region_no_valida" {
  command = plan

  module {
    source = "./modules/network"
  }

  variables {
    aws_region             = "region-invalida"
    min_availability_zones = 2
  }

  # Una región inválida debe detener el flujo en lugar de convertirse en una lista vacía de zonas.
  expect_failures = [
    var.aws_region,
  ]
}

run "p1_no_acepta_una_respuesta_sin_zonas_como_capacidad_valida" {
  command = plan

  module {
    source = "./modules/network"
  }

  variables {
    aws_region             = "us-east-1"
    min_availability_zones = 2
  }

  override_data {
    target = data.aws_availability_zones.available
    values = {
      id       = "us-east-1"
      names    = []
      zone_ids = []
    }
  }

  expect_failures = [
    data.aws_availability_zones.available,
  ]
}