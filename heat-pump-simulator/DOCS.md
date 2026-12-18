# Matter Heat Pump Simulator

A matter.js air-source heat pump that heats a simulated house and publishes a 24-hour Device Energy Management power forecast. Use it to develop and test energy managers, including Home Assistant's own Matter integration.

## Opening the UI

Start the app, then click **Open Web UI**, or use the **Heat Pump** entry in the sidebar if *Show in sidebar* is on. The UI is served through Home Assistant Ingress, so no port needs to be exposed.

## Adding the heat pump to Home Assistant

1. Install and start the **Matter Server** app, and add the **Matter** integration.
2. In the simulator UI, open the **Settings** tab to see the QR code.
3. In Home Assistant, go to **Settings → Devices & services → Add device → Matter** and scan the QR code, or enter the manual pairing code `3497-011-2332`.

| | |
|---|---|
| Manual pairing code | `3497-011-2332` |
| QR payload | `MT:-24J0IRV01KA0648G00` |
| Passcode / discriminator | `20202021` / `3841` |

To pair with another controller as well, use **Open commissioning window** in the Settings tab.

## Options

| Option | Default | Description |
|---|---|---|
| `matter_port` | `5541` | UDP port of the Matter node. It must differ from the Matter Server app's port (5540). |
| `log_level` | `info` | matter.js log level. |

## Networking

The app runs on the host network: Matter discovery relies on mDNS and IPv6 on the local network. The web UI listens on a free host port that the Supervisor picks at each start, so it cannot collide with another service; reach it through Ingress (the **Open Web UI** button or the sidebar), not through a fixed port.

## Data

Fabrics and simulator settings are kept in the app's `/data` folder. They survive restarts and updates, and are included in Home Assistant backups. **Factory reset** in the Settings tab erases them.
