# Cameras

Frigate records the cameras on `shop-server`. Each Starforge Google account can view them at <https://cam.starforgefoundry.com>.

All settings are in one file in `infra`: `kubernetes/apps/shop/nvr/frigate/app/config.yml`.

Frigate copies this file each time it starts. A setting that you change on the Frigate web page is lost at the next start.

## Add a camera

1. **Person:** connect the Tapo camera to the camera network with the Tapo app.
2. **Person:** in the Tapo app, open the settings of the camera and find **Camera Account**. The menu is different in some versions. Use the username `starforge` and the value `FRIGATE_TAPO_PASSWORD` from the 1Password item `frigate`.
3. **Person:** in UniFi, give the camera a fixed IP address. The cameras use `10.0.50.x`. If the address changes, the recording stops.
4. Select a name for the camera, such as `paint_room_cam`. Make sure that the name and the address are not in the file.
5. Add two streams under `go2rtc.streams`. Keep the text in braces as it is, because Frigate puts the passwords there:

   ```yaml
       paint_room_cam:
         - rtsp://starforge:{FRIGATE_TAPO_PASSWORD}@10.0.50.20:554/stream1
         - tapo://{FRIGATE_TAPO_CLOUD_PASSWORD}@10.0.50.20
       paint_room_cam_sub:
         - rtsp://starforge:{FRIGATE_TAPO_PASSWORD}@10.0.50.20:554/stream2
   ```

6. Copy the block of a camera of the same model under `cameras`, such as `woodworking_area_cam`. Replace the name in all places. If the block has `onvif`, also replace its address, or remove `onvif` if the camera cannot turn. The motion mask covers the clock in the picture, so keep it.
7. Set `detect.width` and `detect.height` to the resolution of `stream2`. Our cameras use 640 x 360 or 1280 x 720.
8. To show the camera on the lobby TV, add its name to `camera_groups.TV.cameras`.
9. Check the file. The first line must print the number of cameras, and the second must print `[]`:

   ```bash
   CONFIG=kubernetes/apps/shop/nvr/frigate/app/config.yml
   mise exec yq@latest -- yq '.cameras | length' $CONFIG
   mise exec yq@latest -- yq -o json -I 0 '.camera_groups.TV.cameras - (.cameras | keys)' $CONFIG
   ```

   This finds YAML errors and wrong names in the TV group. It does not find a wrong Frigate setting.

10. [Ship the change](https://github.com/starforgefoundry/staff/blob/main/docs/README.md#ship-a-change). Frigate starts again, and all cameras stop for some minutes. Do this outside opening hours.
11. Open the page. The new camera must show a picture, and each other camera must still work.

If Frigate does not start, revert the commit. No camera records until it starts, so ask for the approval immediately.

## Remove a camera

Remove the name from all four places: the two streams, the block under `cameras`, and `camera_groups`. Save the clips that you need before the merge.

## Make a person an admin

Add their email to `proxy.header_map.role_map.admin`. An admin can delete recordings and change settings.

## How long recordings stay

`record` sets this: 30 days for all video, and 90 days for motion and events. The disk is 15 TB. Before you increase a number, ask a person with SSH access for the free space:

```bash
ssh starforge@shop-server df -h /mnt/nvr-storage
```
