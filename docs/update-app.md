# Update an app, change its settings, or undo an update

Each app has a folder in `infra`: `kubernetes/apps/<vps or shop>/<group>/<app>/app/`. The file `helmrelease.yaml` has its version and its settings. [system-map.md](https://github.com/starforgefoundry/staff/blob/main/docs/system-map.md#apps) has the list.

## Update an app that we write

| App | How to release | What puts it on the server |
| --- | --- | --- |
| Orion | Merge the pull request `chore(main): release …` in `orion` | Automatic. A bot commits the new version to `infra` |
| Bambuddy | Do not release it. It has `replicas: 0`, and it is the way back from orion-farm | none |
| fuckmesh | Merge to `main` in `fuckmesh` | Automatic, to Cloudflare |
| autoplate | Merge the pull request `chore(main): release …` in `autoplate` | **By hand.** Change `tag` in its `helmrelease.yaml` to the new version, with the `v` |
| orion-farm | Merge the pull request `chore(main): release …` in `orion-farm`. Do this when no plate starts, because the restart stops a file transfer | Automatic, by the same bot |

For Orion, wait about 10 minutes after the merge. Then look for the commit `chore(orion): update image to …` in `infra`. If it is not there, read the workflow run in `orion`.

## Update an app from a different project

Renovate does this. It merges small updates itself, and opens a pull request for large ones. A large update can break the app.

1. Read the release notes that the pull request links. Look for "breaking".
2. Compare each breaking change with the settings in our files.
3. Tell the person what changes for us, or that nothing does.
4. Ask the IT owner before you merge an update to `external-secrets`, `miroir`, `envoy-gateway`, `cert-manager`, `cloudnative-pg`, `flux` or `volsync`. All apps depend on these.

The [Renovate dashboard](https://github.com/starforgefoundry/infra/issues/116) shows the updates that wait.

## Change a setting

1. Look in the app first. Prices, email texts, opening hours and similar settings of Orion are in **Staff > Settings**. They need no git change.
2. For a setting in git, edit `env` in `helmrelease.yaml`. If the value is secret, use [secrets.md](secrets.md).
3. Check the files. This needs no passwords:

   ```bash
   mise exec -- kustomize build kubernetes/apps/vps/starforge/orion/app > /dev/null && echo ok
   ```

4. [Ship the change](https://github.com/starforgefoundry/staff/blob/main/docs/README.md#ship-a-change). The app starts again with the new setting.

## Undo an update

1. Find the last good version:

   ```bash
   git log --oneline -5 origin/main -- kubernetes/apps/vps/printing/bambuddy
   ```

2. Read the table below.
3. Run `git revert <commit>` for the bad commit, then [ship the change](https://github.com/starforgefoundry/staff/blob/main/docs/README.md#ship-a-change).

| App | Can you go back? |
| --- | --- |
| Beszel, autoplate, Matter | Usually yes |
| Orion, Bambuddy, wiki, Frigate, Home Assistant | Ask the IT owner first. The new version can change the database when it starts, and the old version then cannot read it |

After you undo an update from Renovate, tell the IT owner. Renovate can install the same version again.
