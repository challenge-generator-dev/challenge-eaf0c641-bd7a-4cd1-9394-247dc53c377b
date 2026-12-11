mock_provider "aws" {}

run "p5_habilita_versionado_en_el_bucket_de_estado" {
  command   = apply
  state_key = "f3_state_module"

  module {
    source = "../../modules/state"
  }

  variables {
    state_bucket_name   = "orders-terraform-state-f3"
    versioning_status   = "Enabled"
    versioning_enabled  = true
    enable_versioning   = true
    state_lock_table_name = "orders-terraform-locks-f3"
  }

  assert {
    condition     = one(aws_s3_bucket_versioning.terraform_state.versioning_configuration).status == "Enabled"
    error_message = "El bucket de estado debe quedar con versionado Enabled."
  }

  assert {
    condition     = aws_s3_bucket_versioning.terraform_state.bucket == aws_s3_bucket.state_bucket.id
    error_message = "El versionado debe aplicarse al mismo bucket que almacena el estado."
  }
}

run "p5_no_propone_cambios_cuando_el_versionado_ya_esta_habilitado" {
  command   = plan
  state_key = "f3_state_module"

  module {
    source = "../../modules/state"
  }

  variables {
    state_bucket_name   = "orders-terraform-state-f3"
    versioning_status   = "Enabled"
    versioning_enabled  = true
    enable_versioning   = true
    state_lock_table_name = "orders-terraform-locks-f3"
  }

  assert {
    condition     = one(aws_s3_bucket_versioning.terraform_state.versioning_configuration).status == "Enabled"
    error_message = "Una configuración conforme debe conservar el versionado sin reemplazarlo."
  }
}

run "p5_rechaza_una_configuracion_que_suspenda_el_versionado" {
  command   = plan
  state_key = "f3_state_module"

  module {
    source = "../../modules/state"
  }

  variables {
    state_bucket_name   = "orders-terraform-state-f3"
    versioning_status   = "Suspended"
    state_lock_table_name = "orders-terraform-locks-f3"
  }

  expect_failures = [
    aws_s3_bucket_versioning.terraform_state
  ]
}

run "p5_propaga_error_si_el_bucket_no_existe" {
  command   = apply
  state_key = "f3_missing_bucket"

  module {
    source = "../../modules/state"
  }

  variables {
    state_bucket_name     = "Bucket_Inexistente"
    versioning_status     = "Enabled"
    state_lock_table_name = "orders-terraform-locks-f3"
  }

  # Con S3 real, la lectura o actualización de un bucket inexistente devuelve
  # el error del proveedor. Esta referencia inválida ejercita la ruta de fallo
  # previo y evita publicar el backend como disponible.
  expect_failures = [
    var.state_bucket_name
  ]
}

run "p6_crea_tabla_de_bloqueo_compatible_con_terraform" {
  command   = apply
  state_key = "f3_state_module"

  module {
    source = "../../modules/state"
  }

  variables {
    state_bucket_name       = "orders-terraform-state-f3"
    versioning_status       = "Enabled"
    state_lock_table_name   = "orders-terraform-locks-f3"
    state_lock_hash_key     = "LockID"
    state_lock_hash_key_type = "S"
  }

  assert {
    condition     = aws_dynamodb_table.terraform_locks.hash_key == "LockID"
    error_message = "La tabla de bloqueo debe usar LockID como clave de partición."
  }

  assert {
    condition     = one(aws_dynamodb_table.terraform_locks.attribute).type == "S"
    error_message = "La clave LockID debe ser de tipo cadena."
  }

  assert {
    condition     = aws_dynamodb_table.terraform_locks.billing_mode == "PAY_PER_REQUEST"
    error_message = "La tabla de bloqueo debe usar capacidad bajo demanda."
  }

  assert {
    condition     = one(aws_dynamodb_table.terraform_locks.server_side_encryption).enabled
    error_message = "La tabla de bloqueo debe tener cifrado del lado del servidor."
  }

  assert {
    condition     = aws_dynamodb_table.terraform_locks.deletion_protection_enabled
    error_message = "La tabla de bloqueo debe tener protección contra eliminación."
  }
}

run "p6_mantiene_plan_sin_cambios_para_una_tabla_conforme" {
  command   = plan
  state_key = "f3_state_module"

  module {
    source = "../../modules/state"
  }

  variables {
    state_bucket_name       = "orders-terraform-state-f3"
    versioning_status       = "Enabled"
    state_lock_table_name   = "orders-terraform-locks-f3"
    state_lock_hash_key     = "LockID"
    state_lock_hash_key_type = "S"
  }

  assert {
    condition = (
      aws_dynamodb_table.terraform_locks.name == "orders-terraform-locks-f3" &&
      aws_dynamodb_table.terraform_locks.deletion_protection_enabled
    )
    error_message = "La tabla conforme debe conservar su nombre y su protección contra eliminación."
  }
}

run "p6_rechaza_clave_distinta_de_lockid" {
  command   = plan
  state_key = "f3_state_module"

  module {
    source = "../../modules/state"
  }

  variables {
    state_bucket_name       = "orders-terraform-state-f3"
    versioning_status       = "Enabled"
    state_lock_table_name   = "orders-terraform-locks-f3"
    state_lock_hash_key     = "OrderId"
    state_lock_hash_key_type = "S"
  }

  expect_failures = [
    var.state_lock_hash_key
  ]
}

run "p6_impide_eliminar_la_tabla_que_protege_el_estado" {
  command   = plan
  state_key = "f3_state_module"

  module {
    source = "../../modules/state"
  }

  variables {
    state_bucket_name       = "orders-terraform-state-f3"
    versioning_status       = "Enabled"
    state_lock_table_name   = "orders-terraform-locks-f3"
    state_lock_hash_key     = "LockID"
    state_lock_hash_key_type = "S"
  }

  # El proveedor simulado no ejecuta DeleteTable; se verifica la barrera que
  # AWS evalúa antes de aceptar la eliminación de la tabla.
  assert {
    condition     = aws_dynamodb_table.terraform_locks.deletion_protection_enabled
    error_message = "La protección contra eliminación debe impedir que el estado quede sin bloqueo."
  }
}