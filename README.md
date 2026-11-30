# Dryer Vibration Sensor for Home Assistant

**Know when the dryer is done — without touching 240 V.**

Electric dryers run on 240 V, so the usual trick of watching a smart plug's power draw doesn't work, and current clamps mean opening the dryer's power cord. This sensor sits on top of the dryer, measures cabinet vibration, and tells Home Assistant when a cycle starts and ends.

- ~$15 in parts, USB powered, no mains wiring
- ESPHome firmware, auto-discovered by Home Assistant
- Ignores door slams and bumps; rides out tumble pauses
- Threshold adjustable from Home Assistant — no reflashing to calibrate
- Notification blueprint with optional "still needs emptying" reminders

| Dryer state | Typical vibration (two real dryers) |
|---|---|
| Idle | 0.02 – 0.04 m/s² |
| Running | 0.3 – 2.5 m/s² |

Default threshold is **0.15 m/s²**, which separated idle from running cleanly on both test dryers, even though one vibrated about 4× harder than the other.

---

## How it works

The MPU6050 accelerometer is sampled every 50 ms. Gravity is tracked with a slow moving average and subtracted, and the remaining shake is reduced to a single RMS number every 5 seconds — the **Vibration** sensor.

**Running** turns on after vibration stays above the threshold for 60 s, and turns off after it stays below for 3 minutes. A single bump never flips it, and a brief pause mid-cycle doesn't end the cycle.

---

## Parts

| Part | Notes |
|---|---|
| Seeed Studio XIAO ESP32C3 | Comes with an FPC WiFi antenna — use it |
| MPU6050 breakout (GY-521) | The common blue 6-axis board |
| 4 × female–female Dupont jumpers | ~10 cm |
| USB-C cable + 5 V USB power adapter | Any phone charger |
| 3D-printed cases | STLs in [`case/stl`](case/stl) |
| Double-sided mounting tape | Strong foam tape or VHB |

---

## Wiring

| MPU6050 | XIAO ESP32C3 |
|---|---|
| VCC | **5V** |
| GND | GND |
| SDA | D4 (GPIO6) |
| SCL | D5 (GPIO7) |

The GY-521 has its own 3.3 V regulator, and its I²C pull-ups run off that regulated rail, so feeding VCC from the XIAO's 5V pin is safe for the ESP32 (3V3 also works). Leave AD0, INT, XDA and XCL unconnected (address stays 0x68).

---

## Cases

Two small PLA/PLA+ enclosures, printed flat with no supports:

- **XIAO case** — the board sits on two ledges; the FPC antenna tapes to the underside of the lid, keeping it away from the dryer's steel top. USB-C exits one end, jumpers the other.
- **MPU6050 case** — the board screws to two M3 posts so it's rigidly coupled to the dryer (that matters — a loose sensor measures its own rattle).

Print settings used: 0.4 mm nozzle, 0.20 mm layers, walls sized to whole perimeter lines so they print solid. OpenSCAD sources in [`case/openscad`](case/openscad) if you need to tweak dimensions.

---

## Flash the firmware

1. Install ESPHome (`pip install esphome`, or use the ESPHome Device Builder add-on).
2. Copy [`esphome/dryer-vibration.yaml`](esphome/dryer-vibration.yaml) and `secrets.example.yaml` into your ESPHome folder. Rename the second to `secrets.yaml` and fill it in.
3. Edit the `substitutions` at the top — at minimum `name` and `friendly_name`. Use one file per dryer.
4. Plug the XIAO in by USB and run:

   ```
   esphome run dryer-vibration.yaml
   ```

5. In the logs you should see the I²C scan find a device at `0x68`, then **Vibration** values every 5 seconds.

Later updates go over WiFi with the same command.

---

## Add to Home Assistant

Home Assistant discovers the device automatically: **Settings → Devices & Services → ESPHome → Configure** and enter the API key from your `secrets.yaml`.

With `friendly_name: Basement Dryer` you get:

| Entity | What it is |
|---|---|
| `binary_sensor.basement_dryer_running` | On while the dryer runs |
| `sensor.basement_dryer_vibration` | Live RMS vibration (m/s²) |
| `number.basement_dryer_run_threshold` | Calibration threshold |
| `sensor.basement_dryer_wifi_signal` | Diagnostic |

---

## Mount and calibrate

1. Put the MPU6050 case **flat on the dryer's top panel**, near the center if you can. Use firm tape — foam that's too soft damps the signal.
2. Place the XIAO case nearby, or anywhere the USB cable reaches.
3. Watch `sensor.<name>_vibration` with the dryer **off** for a few minutes, then through a **full cycle**. (The example history-graph in [`homeassistant/examples/dashboard_card.yaml`](homeassistant/examples/dashboard_card.yaml) plots vibration against the threshold.)
4. Set **Run Threshold** to roughly 3–5× your idle reading and well below your running reading. If 0.15 already sits cleanly between them, leave it.

---

## Notifications

Import the blueprint:

[`homeassistant/blueprints/dryer_done_notify.yaml`](homeassistant/blueprints/dryer_done_notify.yaml)

(**Settings → Automations & Scenes → Blueprints → Import Blueprint**, paste the raw GitHub URL.)

Pick the running sensor and your phone. For repeat reminders:

1. Create a toggle helper, e.g. `input_boolean.dryer_emptied`.
2. Select it as the **Emptied toggle** in the blueprint and set a reminder interval.
3. Flip the toggle on (from a dashboard button, NFC tag, etc.) when you empty the dryer — the reminders stop.

The **minimum run time** (default 5 min) keeps a bump or a quick fluff from sending a "done" alert.

---

## Troubleshooting

| Symptom | Fix |
|---|---|
| No `0x68` in the I²C scan | Check SDA/SCL aren't swapped and VCC/GND are connected |
| Vibration stuck at 0 or `unknown` | MPU6050 not found — see above |
| Running flickers on when idle | Raise the threshold; check the sensor isn't loose in its case |
| Never turns on | Lower the threshold; make sure the sensor is taped to the cabinet, not sitting on a towel |
| Weak WiFi | Make sure the FPC antenna is connected and on the lid, not lying against the steel top |
| "Done" alert never arrives | Open the automation's **Traces** — if there's no trace, the trigger entity ID is wrong |

---

## Files

```
esphome/
  dryer-vibration.yaml          firmware config
  secrets.example.yaml          template for your secrets.yaml
homeassistant/
  blueprints/dryer_done_notify.yaml
  examples/dashboard_card.yaml
case/
  stl/                          print-ready
  openscad/                     editable sources
```

---

## License

MIT — see [LICENSE](LICENSE).
