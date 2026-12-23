mock_provider "aws" {
  alias = "aws_acm"
  override_resource {
    target = aws_acm_certificate.this
    values = {
      arn = "arn:aws:acm:us-east-1:111122223333:certificate/00000000-0000-0000-0000-000000000000"
      domain_validation_options = [
        { domain_name = "a.example.com", resource_record_name = "_x.a.example.com.", resource_record_type = "CNAME", resource_record_value = "_y.acm-validations.aws." },
        { domain_name = "b.example.com", resource_record_name = "_x.b.example.com.", resource_record_type = "CNAME", resource_record_value = "_z.acm-validations.aws." },
      ]
    }
  }
}
mock_provider "aws" {
  alias = "shared_infra"
  mock_data "aws_route53_zone" {
    defaults = { zone_id = "ZLOOKEDUP" }
  }
}

variables {
  domain_name               = "a.example.com"
  subject_alternative_names = ["b.example.com"]
}

run "zone_id_given" {
  command = apply
  variables { zone_id = "ZGIVEN" }
  assert {
    condition     = length(data.aws_route53_zone.selected) == 0
    error_message = "zone lookup must be skipped when zone_id is set"
  }
  assert {
    condition     = alltrue([for r in aws_route53_record.validation : r.zone_id == "ZGIVEN"])
    error_message = "records must go to zone_id"
  }
  assert {
    condition     = length(aws_route53_record.validation) == 2
    error_message = "one record per distinct domain"
  }
}

run "zone_id_empty_keeps_lookup" {
  command = apply
  assert {
    condition     = length(data.aws_route53_zone.selected) == 2
    error_message = "lookup must stay when zone_id is empty"
  }
  assert {
    condition     = alltrue([for r in aws_route53_record.validation : r.zone_id == "ZLOOKEDUP"])
    error_message = "records must use the looked-up zone"
  }
}

run "no_records" {
  command = apply
  variables {
    create_route53_records = false
    wait_for_validation    = false
  }
  assert {
    condition     = length(aws_route53_record.validation) == 0 && length(aws_acm_certificate_validation.this) == 0
    error_message = "no records and no validation wait"
  }
}
