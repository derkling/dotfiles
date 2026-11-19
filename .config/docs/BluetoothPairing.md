# Bluetooth Pairing & Recovery Guide (Logitech BLE Mice)

This guide documents the steps to pair Logitech BLE mice (`MX Anywhere 3`,
`Logi M650 L B`, etc.) via `bluetoothctl`, along with post-suspend recovery and
the Logitech MAC-rotation caveat.

## Prerequisites

- The device must be in pairing mode (long-press the button on the bottom until
  the LED flashes rapidly) **only when pairing from scratch**.
- The `bluetooth` system service must be active on the host.

## Step-by-Step Pairing Instructions

### 1. Verify Bluetooth Status

Check if the Bluetooth service is running on the system:

```bash
systemctl is-active bluetooth
```

### 2. Enter Bluetooth Control Interface

Run the commands directly or enter the interactive shell by typing
`bluetoothctl`.

### 3. Power On and Scan

Ensure the Bluetooth controller is powered on and start scanning for nearby
devices:

```bash
# Power on the controller
bluetoothctl power on

# Start scanning (lists discovered devices and their MAC addresses)
bluetoothctl scan on
```

### 4. Identify the Device

Look for the device name in the scan output to find its MAC address (for
example, `D0:5C:59:66:C6:10` or `D5:8B:16:C0:34:D2`).

### 5. Pair, Trust, and Connect

Once the MAC address is identified, execute the following sequence:

```bash
# Pair with the device
bluetoothctl pair <MAC_ADDRESS>

# Trust the device (arms kernel LE passive-scan accept list for auto-reconnect)
bluetoothctl trust <MAC_ADDRESS>

# Establish the connection
bluetoothctl connect <MAC_ADDRESS>
```

### 6. Verify Connection

Check the device details to confirm it is paired, trusted, and connected:

```bash
bluetoothctl info <MAC_ADDRESS>
```

## Troubleshooting & Post-Suspend Recovery

### Do Not Long-Press the Bottom Pairing Button to Reconnect

When troubleshooting a mouse that does not reconnect, **never** long-press the
channel/pairing button on the bottom of a Logitech BLE mouse:

- Long-pressing enters pairing mode and **increments the last byte of the BLE
  Static Random MAC address by `+1`** (for example, `:D1` -> `:D2`).
- Once rotated, the existing bond in BlueZ no longer matches the mouse's
  advertised address, forcing a full re-pair.
- Simply move or click the mouse to wake it so it transmits directed
  reconnection advertisements (`ADV_DIRECT_IND`).

### Automatic & Manual Recovery After `s2idle` Suspend

On laptops with Intel AX210 (`8087:0032`) USB Bluetooth controllers, `s2idle`
suspend keeps the USB port on standby power (`persist=1`, `wakeup=disabled`)
without a USB `reset_resume`. On wake, the controller's RAM firmware
(`.sfi`) can remain wedged (`Opcode 0x2042 failed: -112` /
`le-connection-abort-by-local`). Neither `sudo systemctl restart bluetooth` nor
`bluetoothctl power off/on` clears the controller's RAM firmware state; a
hardware `rfkill` cycle is required to disconnect USB and reload `.sfi`.

- **Automatic recovery**: The `bluetooth-resume-fix.service` user unit listens
  for `systemd-logind` `PrepareForSleep(false)` signals and automatically
  performs an `rfkill` hardware reset on resume (unless Bluetooth was already
  intentionally turned off).
- **Manual recovery**: Run `fix-bluetooth` from any terminal to cold-reset the
  controller and verify paired HID devices.
- **Optional host kernel hardening**: Disable `btusb` runtime USB autosuspend
  to prevent `2000ms` selective-suspend races during suspend preparation:

```bash
echo "options btusb enable_autosuspend=0" | sudo tee /etc/modprobe.d/btusb.conf
```
