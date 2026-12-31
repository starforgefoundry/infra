locals {
  public_ingress_enabled = true

  // The shop UniFi gateway owns this record through its Dynamic DNS client.
  shop_ddns_host = "shop.${local.domain}"

  // Every HTTPRoute hostname under kubernetes/apps/vps, plus the vps Flux hook.
  vps_hosts = toset([
    "autoplate.${local.domain}",
    "beszel.${local.domain}",
    "farm.${local.domain}",
    "fluxhook-vps.${local.domain}",
    "orion.${local.domain}",
    "print.${local.domain}",
    "wiki.${local.domain}",
  ])

  dns_redirects = {
    waiver = {
      host   = "waiver.${local.domain}"
      target = "https://orion.starforgefoundry.com/waiver"
    }

    classes = {
      host   = "classes.${local.domain}"
      target = "https://orion.starforgefoundry.com/classes"
    }

    carbay = {
      host   = "carbay.${local.domain}"
      target = "https://orion.starforgefoundry.com/car_bay"
    }

    pass = {
      host   = "pass.${local.domain}"
      target = "https://orion.starforgefoundry.com/pass"
    }

    print_request = {
      host   = "3dprint.${local.domain}"
      target = "https://orion.starforgefoundry.com/print_request"
    }
  }
}
