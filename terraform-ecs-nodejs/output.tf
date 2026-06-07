output "alb_url" {
  value = module.alb.alb_dns_name
}

# output "app_url" {
#   value = "http://app.${var.domain}"
# }