# The validation CNAMEs must stay in DNS permanently because ACM also uses them to renew the certificate.
resource "aws_acm_certificate" "cbioportal" {
  domain_name               = "cbioportal.aws.mskcc.org"
  subject_alternative_names = ["*.cbioportal.aws.mskcc.org", "cbioportal.mskcc.org", "*.cbioportal.mskcc.org"]
  validation_method         = "DNS"
  key_algorithm             = "RSA_2048"

  options {
    export = "DISABLED"
  }

  lifecycle {
    create_before_destroy = true
  }
}
