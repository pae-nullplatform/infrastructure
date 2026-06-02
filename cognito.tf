###############################################################################
# Cognito User Pool
###############################################################################
resource "aws_cognito_user_pool" "main" {
  name = "pae-test"

  auto_verified_attributes = ["email"]

  password_policy {
    minimum_length    = 8
    require_lowercase = true
    require_uppercase = true
    require_numbers   = true
    require_symbols   = false
  }

  schema {
    name                = "email"
    attribute_data_type = "String"
    required            = true
    mutable             = true
  }

  tags = {
    Name    = "pae-test"
    Project = "istio-native-authz"
  }
}

###############################################################################
# Cognito App Client
# generate_secret = false para poder obtener tokens desde el CLI/curl sin
# tener que firmar el client_secret.
###############################################################################
resource "aws_cognito_user_pool_client" "main" {
  name         = "pae-test-client"
  user_pool_id = aws_cognito_user_pool.main.id

  generate_secret = false

  explicit_auth_flows = [
    "ALLOW_USER_PASSWORD_AUTH",
    "ALLOW_REFRESH_TOKEN_AUTH",
    "ALLOW_USER_SRP_AUTH",
  ]

  allowed_oauth_flows_user_pool_client = true
  allowed_oauth_flows                  = ["implicit", "code"]
  allowed_oauth_scopes                 = ["openid", "email", "profile"]

  callback_urls = ["https://localhost/callback"]
  logout_urls   = ["https://localhost/logout"]

  supported_identity_providers = ["COGNITO"]

  access_token_validity  = 1
  id_token_validity      = 1
  refresh_token_validity = 30

  token_validity_units {
    access_token  = "hours"
    id_token      = "hours"
    refresh_token = "days"
  }
}

###############################################################################
# Cognito Hosted UI Domain
# Necesario para el flujo OAuth2 (login page de Cognito).
# URL: https://pae-test-auth.auth.us-east-1.amazoncognito.com
###############################################################################
resource "aws_cognito_user_pool_domain" "main" {
  domain       = "pae-test-auth"
  user_pool_id = aws_cognito_user_pool.main.id
}

###############################################################################
# Grupos
###############################################################################
resource "aws_cognito_user_group" "admins" {
  name         = "pae-test-admins"
  user_pool_id = aws_cognito_user_pool.main.id
  description  = "PAE test - grupo administradores"
}

resource "aws_cognito_user_group" "users" {
  name         = "pae-test-users"
  user_pool_id = aws_cognito_user_pool.main.id
  description  = "PAE test - grupo usuarios"
}
