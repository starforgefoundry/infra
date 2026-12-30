# Add or change a short link

A short link sends `something.starforgefoundry.com` to a different page. `waiver`, `classes`, `carbay`, `pass` and `3dprint` are short links.

This guide is not for an app that we host. For that, use [add-app.md](add-app.md).

## Steps

1. In `infra`, open `tofu/config/dns.tf`.
2. Make sure that the name is not in `vps_hosts` or `dns_redirects`, and is not `shop`, `cam`, `hass`, `fuckmesh`, `fluxhook-shop`, `www`, `send` or `rsend`.
3. Open the target page in a private window. It must work without a sign-in, if the link is for customers.
4. Add an entry to `dns_redirects`:

   ```hcl
   hours = {
     host   = "hours.${local.domain}"
     target = "https://www.starforgefoundry.com/hours"
   }
   ```

5. Check it. This needs no passwords:

   ```bash
   cd tofu/config
   mise exec -- tofu init -backend=false
   mise exec -- tofu validate
   ```

   The warning about a relative DNS record name is normal.

6. [Ship the change](https://github.com/starforgefoundry/staff/blob/main/docs/README.md#ship-a-change). For a new link, the plan says `1 to add, 1 to change, 0 to destroy`. The change is the list of redirect rules.
7. Test the link after 5 minutes:

   ```bash
   curl -sI https://hours.starforgefoundry.com | grep -iE "^HTTP|^location"
   ```

   The output must show `301` and the target.

## Good to know

- Browsers remember a `301`. If you change the target, a person who used the link can get the old page until they clear the cache. Get the target correct before the merge.
- A name that is not in `dns.tf` goes to the shop server through the wildcard record. It shows an error page, not "not found".
- `starforgemakerspace.com` and `starforgemakerspace.org` send all pages to `starforgefoundry.com`. They are in `redirect_domains` in `tofu/config/locals.tf`.
- Square Online hosts `www.starforgefoundry.com`. Edit that site in Square, not here.
- A person made the records for the public website and the Google mail servers by hand in Cloudflare. Ask the IT owner before you touch them.
