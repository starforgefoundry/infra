# Host a new app

Use this for an app that has a container image. The result is `https://<host>.starforgefoundry.com`, with a certificate and a nightly backup. `<app>` is the name of the app, and `<host>` is the name in the address. They can be different, as in `bambuddy` and `print`.

## 1. Decide

Ask the person for each answer:

- Is there a Starforge app that does this job already? See [system-map.md](https://github.com/starforgefoundry/staff/blob/main/docs/system-map.md#apps).
- Who can open it? The address is public on the internet. The app must have its own sign-in.
- Does it need the shop network, for cameras or USB devices? Then it goes on `shop`. All other apps go on `vps`.
- Which group does it go in? Use a group that exists, such as `starforge` or `printing`, if one fits.

Ask the IT owner before you put an app on `shop`, or an app that needs a Postgres database.

## 2. Copy a small app

`beszel` is the best example: one container, one volume, one address. Work in `infra`.

1. Copy `kubernetes/apps/vps/monitoring/beszel/` to `kubernetes/apps/vps/<group>/<app>/`.
2. In `ks.yaml`, change these values:
   - `metadata.name` and `APP`: `<app>`
   - `path`: the new `app` folder
   - `sourceRef.name`: `<group>-<app>`. Flux makes this name from the two folder names
   - `VOLSYNC_CLAIM`: `<app>-data`
   - `targetNamespace`: `<group>`
3. In `app/`, replace `beszel` with `<app>` and `namespace: monitoring` with `namespace: <group>`.
4. In `app/helmrelease.yaml`, set the image, a fixed version `tag`, the port in both places, the settings, the volume path, the memory limit and the `hostnames` entry with `<host>`. In `app/pvc.yaml`, set the volume size. Get each value from the documentation of the app.
5. If the container does not run as user 1000, set its user in both `securityContext` blocks. Put the same number in `VOLSYNC_UID` and `VOLSYNC_GID` in `ks.yaml`, or the backup cannot read the files. For a container that must run as root, remove both `securityContext` blocks and use `'0'`, as `bambuddy` does.
6. Add `<app>/ks.yaml` to `kubernetes/apps/vps/<group>/kustomization.yaml`.
7. If the app needs a password or a key, add an `externalsecret.yaml` with [secrets.md](secrets.md#add-a-new-secret).

For a new group, also do these two steps:

1. Add `namespace.yaml` and `kustomization.yaml` in the group folder. Copy them from `monitoring`.
2. Add the namespace to `kubernetes/apps/base/flux-system/github-status/app/alert.yaml`. Without it, GitHub shows no status for the app.

## 3. Add the address

Add `"<host>.${local.domain}",` to `vps_hosts` in `tofu/config/dns.tf`. The list is in alphabetical order. An app on `shop` does not need this.

## 4. Check

```bash
mise exec -- kustomize build kubernetes/apps/vps/<group> > /dev/null && echo group ok
mise exec -- kustomize build kubernetes/apps/vps/<group>/<app>/app > /dev/null && echo app ok
grep -rni "beszel" kubernetes/apps/vps/<group>/<app>
(cd tofu/config && mise exec -- tofu init -backend=false && mise exec -- tofu validate)
```

The two builds must say `ok`, and `grep` must find nothing.

## 5. Ship and test

1. [Ship the change](https://github.com/starforgefoundry/staff/blob/main/docs/README.md#ship-a-change).
2. Wait for `vps/<group>/<app>` to be `success`.
3. Open the address, and make the admin account **immediately**. Many apps give admin rights to the first visitor.
4. The next day, ask a person with SSH access to make sure that the first backup ran. See [troubleshoot.md](https://github.com/starforgefoundry/staff/blob/main/docs/troubleshoot.md#backups).
5. Add the app to [system-map.md](https://github.com/starforgefoundry/staff/blob/main/docs/system-map.md#apps), in a pull request to `staff`.

## Remove an app

Ask the IT owner first. When you remove the folder, Flux deletes the app and its volume claim. The storage keeps the data, but only the IT owner can connect it again.
