terraform {
  backend "s3" {
    bucket         = "final-project-terraform-state"
    key            = "terraform/state.tfstate"
    region         = "us-east-1"
    dynamodb_table = "final-project-terraform-locks"
    encrypt        = true
  }
}
