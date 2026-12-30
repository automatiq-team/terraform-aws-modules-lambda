mock_provider "aws" {
  mock_data "aws_region" {
    defaults = { region = "us-west-2" }
  }
  mock_data "aws_caller_identity" {
    defaults = { account_id = "123456789012" }
  }
}

variables {
  create_package      = false
  create_role         = false
  function_name       = "region-test"
  lambda_role         = "arn:aws:iam::123456789012:role/test"
  runtime             = "python3.12"
  handler             = "index.handler"
  s3_existing_package = { bucket = "test-package", key = "lambda.zip" }
}

run "static_arn_uses_provider_region" {
  command = plan
  assert {
    condition     = output.lambda_function_arn_static == "arn:aws:lambda:us-west-2:123456789012:function:region-test"
    error_message = "Static ARN must use the provider region and account."
  }
}

run "disabled_function_has_no_arn" {
  command = plan
  variables { create_function = false }
  assert {
    condition     = output.lambda_function_arn_static == ""
    error_message = "Disabled functions must not export an ARN."
  }
}
