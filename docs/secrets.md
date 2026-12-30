# Change or add a secret

Passwords and API keys are in the 1Password vault `Starforge Deployment`. The clusters copy them from there. Git has only the names.

You need access to the vault. An agent must not print a secret in the chat, a commit or a log.

## Change a secret

Example: the Resend API key of Orion.

1. Find the item and the field. The file `externalsecret.yaml` of the app shows them:

   ```yaml
   RESEND_API_KEY: '{{ .RESEND_API_KEY }}'   # field in 1Password
   dataFrom:
     - extract:
         key: orion                          # item in 1Password
   ```

2. Make the new key at the provider. Keep the old key active.
3. **Person:** put the new value in the field in 1Password, and save.
4. Wait for the copy. If the file says `refreshInterval: 24h`, it can take one day. If the file does not have that line, it takes one hour. A person with SSH access can do it immediately:

   ```bash
   ssh starforge@vps-server 'KUBECONFIG=/etc/rancher/k3s/k3s.yaml \
     kubectl -n starforge annotate externalsecret orion force-sync=$(date +%s) --overwrite'
   ```

5. The app starts again by itself if its `helmrelease.yaml` has `reloader.stakater.com/auto: 'true'`. If not, [start it again](https://github.com/starforgefoundry/staff/blob/main/docs/troubleshoot.md#start-an-app-again).
6. Test the function that uses the key. For this example, send an email from Orion.
7. Delete the old key at the provider.

Effects to know before you start:

| Secret | Effect |
| --- | --- |
| `orion` / `AUTH_SECRET` | Signs out all staff |
| `orion` / `FILE_SIGNING_SECRET` | Signed links to waivers and print files stop |
| `restic-r2` | **Never change it by hand.** It opens all backups |

## Secrets that OpenTofu makes

OpenTofu makes these items. Do not edit them: `cf-cert-manager`, `cf-shop-ddns`, `cf-pages-deployment`, `fuckmesh-deploy`, `flux-webhooks`, `restic-r2` and `tailscale-operator`. If one does not work, ask the IT owner.

`staff-tofu-credentials` and `infra-tofu-credentials` hold the keys for the deploys. The READMEs of [staff](https://github.com/starforgefoundry/staff#setup) and [infra](https://github.com/starforgefoundry/infra/blob/main/tofu/README.md) show their fields. GitHub Actions also has its own copy of the R2 keys and the 1Password token, in the secrets of each repository.

## Add a new secret

1. **Person:** make an item in `Starforge Deployment` with the name of the app. Add one field for each value, with the name that the app uses.
2. Copy `kubernetes/apps/vps/starforge/autoplate/app/externalsecret.yaml` to the folder of the app. Change the names, the `key` and the list in `data`.
3. Add `externalsecret.yaml` to `kustomization.yaml` in the same folder.
4. Give the values to the container in `helmrelease.yaml`:

   ```yaml
   annotations:
     reloader.stakater.com/auto: 'true'
   containers:
     main:
       envFrom:
         - secretRef:
             name: <app>
   ```

5. Make sure that the 1Password item exists, then [ship the change](https://github.com/starforgefoundry/staff/blob/main/docs/README.md#ship-a-change). Without the item, the app does not start.
