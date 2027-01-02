This repository contains all of Starforge Makerspace's infrastructure defined in Kubernetes and OpenTofu declarations. 

There are 2 machines used for hosting services:

- Shop: On-premise server running the services that are required to be local. It is the Tailscale subnet router for the shop LAN and the printer VLAN.
- VPS: Server on Contabo that hosts Orion, OrionFarm, autoplate, and the public Wiki. OrionFarm reaches the printers through the subnet router.

VPS hostnames resolve to the VPS public IP, where the VPS `envoy-ingress` serves them directly. Tofu lists them in `tofu/config/dns.tf`.

All other hostnames resolve to the shop WAN address through `shop.starforgefoundry.com`, which the UniFi gateway keeps current with Dynamic DNS. The gateway forwards ports 80 and 443 to the shop `envoy-ingress`.

For staff onboarding OpenTofu, see https://github.com/starforgefoundry/staff
