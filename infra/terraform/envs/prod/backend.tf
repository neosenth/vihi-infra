terraform {
  # Single-operator mode: keep local state and never commit it.
  backend "local" {
    path = "terraform.tfstate"
  }
}
