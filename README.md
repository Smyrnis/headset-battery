# headset-battery

A KDE Plasma 6 system tray widget showing the battery of a Corsair Virtuoso XT
headset on its wireless receiver (USB `1b1c:0a64`) as 8 binary dots.
Hover to see the percentage.

Dots read top left (128) to bottom right (1): 39% is `0010 / 0111`.

## Install

Needs Go and Plasma 6 (with `plasma5support`).

Let your user talk to the receiver:

```bash
echo 'SUBSYSTEM=="hidraw", ATTRS{idVendor}=="1b1c", ATTRS{idProduct}=="0a64", TAG+="uaccess"' |
  sudo tee /etc/udev/rules.d/60-corsair-virtuoso.rules
sudo udevadm control --reload && sudo udevadm trigger
```

Then build the reader and install the widget:

```bash
go build -o ~/.local/bin/headset-battery .
kpackagetool6 -t Plasma/Applet -i plasmoid    # -u to update
```

Restart Plasma if the widget does not appear in the system tray:
`systemctl --user restart plasma-plasmashell.service`

## Settings

Right-click the widget, then *Configure*: dot size, gap and shape, colors,
low and critical levels, and how often to check.

## Limits

Only the wireless receiver is supported. The USB cable appears as a different
device and is untested.

## Credit

The headset protocol was documented by the
[HeadsetControl](https://github.com/Sapd/HeadsetControl) project.
