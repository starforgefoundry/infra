This repository contains all of Starforge Makerspace's infrastructure defined in Kubernetes and OpenTofu declarations. 

There are 2 machines used for hosting services:

- Shop: On-premise server running the services that are required to be local. It is the Tailscale subnet router for the shop LAN and the printer VLAN.
- VPS: Server on Contabo that hosts Orion, Bambuddy, and the public Wiki. Bambuddy reaches the printers through the subnet router.

VPS hostnames resolve to the VPS public IP, where the VPS `envoy-ingress` serves them directly. Tofu lists them in `tofu/config/dns.tf`.

All other public traffic arrives on a static opwan address, carried over a WireGuard tunnel into the shop's `envoy-dfp`, which forward-proxies by SNI over Tailscale to whichever cluster owns the hostname.

For staff onboarding OpenTofu, see https://github.com/starforgefoundry/staff
