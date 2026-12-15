# MQTT topics and daemon settings

`Relay` below is `mqtt_topic_prefix` from the config file.

## Topics the Relay publishes

| Topic | Payload | Notes |
|---|---|---|
| `Relay/relays/0/state`, `Relay/relays/1/state` | `ON` / `OFF` | Retained. 0 is LOAD 1 (upper) |
| `Relay/sensors/temperature` | float, °C | Retained, raw |
| `Relay/sensors/humidity` | float, % | Retained, raw, on every 0.1% change |
| `Relay/screen/state` | `ON` / `OFF` | Retained. With `send_screen_state=true` |
| `Relay/buttons/<0\|1>/click/<count>` | `ON` | The click count is in the topic. 0 is the upper button |
| `Relay/buttons/<0\|1>/held/<count>` | `ON` | |
| `Relay/buttons/<0\|1>/released/<count>` | `ON` | With flag 8 |
| `Relay/sensors/light`, `Relay/sensors/light_ir` | raw counts | Retained. Patch, `send_light_level=true` |
| `Relay/sensors/proximity`, `Relay/sensors/proximity_c` | raw counts | Retained. Patch, `send_proximity_level=true` |
| `Relay/proximity/state` | `ON` / `OFF` | Retained. Patch, `send_presence=true` |
| `Relay/status` | `online` / `offline` | Patch, `send_availability=true`; retained, with a last will |
| `Relay/proximity/trigger` | int | `send_proximity_trigger=true`; floods, leave it off |

## Topics the Relay listens to

| Topic | Payload | Notes |
|---|---|---|
| `Relay/relays/0`, `Relay/relays/1` | `ON`/`OFF`, `1`/`0`, `true`/`false` | Any case, the whole word. Anything else, an empty payload included, is ignored (patch). Do not send these retained (see below) |
| `Relay/screen` | `ON` / `OFF` | Wakes the screen and restarts its timeout |
| `Relay/screen/brightness` | percent, 1 to 100 | Patch. Send retained; re-applied at every wake. Other values are ignored |
| `Relay/screen/timeout` | seconds, 5 to 3600 | Patch. Send retained. Other values are ignored |
| `Relay/command/reboot`, `Relay/command/exit` | any | A retained message is ignored (patch) |

A retained relay command is delivered again every time the Relay reconnects
to the broker. A retained `ON` therefore switches the load back on after
every reconnect and restarts its time limit, which defeats
`relay_*_max_on`. Home Assistant's MQTT entities do not retain commands
unless you ask them to; leave it that way.

The connection is plain MQTT over TCP. The daemon is built without TLS, so
keep the broker and the Relay on the same trusted network.

## Config file keys

`/sdcard/wink_manager.ini`. Keys marked "patch" need the patched build.

| Key | Default | What |
|---|---|---|
| `mqtt_address` | | `tcp://host:port` |
| `mqtt_username`, `mqtt_password` | | Broker login |
| `mqtt_clientid` | `Relay` | |
| `mqtt_topic_prefix` | `Relay` | |
| `relay_upper_flags`, `relay_lower_flags` | 6 | Button flags, added together: 1 local toggle, 2 clicks, 4 holds, 8 releases, 16 grab touch, 32 toggle the other relay |
| `initial_relay_upper_state`, `initial_relay_lower_state` | keep | Relay state at start |
| `hide_status_bar` | true | |
| `screen_timeout` | 20 | Seconds the screen stays on |
| `screen_brightness` | | Patch. Backlight percent until Home Assistant sends one |
| `send_screen_state` | false | |
| `proximity_threshold` | 5000 | Fixed "near" level; unused while `proximity_rise` is set |
| `proximity_rise` | | Patch. "Near" = this far above the tracked resting level (600 works) |
| `proximity_follow` | 256 | Patch. 8 to 4096. How fast the resting level follows: 1/N of the way per reading (two a second). 64 keeps up with a fan's draught |
| `send_proximity_trigger` | false | Leave off |
| `send_light_level`, `light_report_delta` | false, 32 | Patch. A change is reported once it passes the delta or a tenth of the last reading, whichever is larger |
| `send_proximity_level`, `proximity_report_delta` | false, 500 | Patch |
| `send_presence`, `presence_off_delay` | false, 5 | Patch. Seconds before presence goes off |
| `send_availability` | false | Patch. Status topic and last will |
| `relay_upper_max_on`, `relay_lower_max_on` | 0 | Patch. Seconds a relay may stay on without a fresh "on" command; 0 is no limit |
| `click_window_ms` | 150 | Patch. 100 to 1000. How long after a release to wait for a second press. A single press acts this much later |
| `temperature_threshold`, `humidity_threshold` | 100 | Minimum change to report, in thousandths (100 is 0.1). Values under 100 are ignored |
| `log_file` | | A file to log to instead of Android's log (it starts over at 1 MB) |
| `debug` | false | `true` logs every message and reading |
