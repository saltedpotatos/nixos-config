# Sleep/Wake Troubleshooting

## Symptoms
- System fails to wake from sleep, requires hard power off (hold power button)
- Fans run loud while stuck in sleep
- Firefox extension cache corrupts after hard power off

## Known Good State
- Sleep state is S3 (confirmed): `cat /sys/power/mem_sleep` shows `s2idle [deep]`
- S2idle / s0ix is NOT the issue

## Likely Causes (in order of suspicion)

1. **Spurious wakeup** — system wakes from S3 but GPU/display fails to reinitialize, leaving it
   half-awake (full CPU/fan activity, no display)
2. **USB/xhci wakeup** — mouse wiggle or USB hub triggers wake
3. **Thunderbolt** — notorious for spurious wakeups
4. **amdgpu driver** — fails to reinitialize after wake
5. **Wake-on-LAN** — network packet wakes the system

---

## Diagnostics

### Check sleep state
```bash
cat /sys/power/mem_sleep
# [deep] = S3, good. [s2idle] = S0ix, bad (see fix below).
```

### Check logs from the previous (crashed) boot
```bash
journalctl -b -1 | grep -iE "suspend|sleep|resume|wake|amdgpu|fail|error" | less
journalctl -b -1 -u systemd-suspend.service
journalctl -b -1 -u systemd-sleep.service
```

### Check which devices can trigger a wakeup
```bash
grep enabled /proc/acpi/wakeup
# Thunderbolt shows as THBR or similar
```

### Check wakeup counter (run before sleep, compare after failure)
```bash
cat /sys/power/pm_wakeup_count
```

### Check wake-on-LAN
```bash
ethtool <interface> | grep Wake-on
# Disable if "g" or "p": sudo ethtool -s <interface> wol d
```

### dmesg for driver errors
```bash
dmesg | grep -iE "suspend|resume|amdgpu|thunderbolt|xhci|failed"
```

---

## Fixes

### Force S3 sleep (if s2idle is selected)
Add to `boot.kernelParams` in `modules/system/boot.nix`:
```nix
boot.kernelParams = [ "amd_iommu=on" "mem_sleep_default=deep" ];
```

### Disable spurious USB wakeups
```bash
# Find offending device
grep enabled /proc/acpi/wakeup

# Disable temporarily (does not persist across reboot)
echo XHC | sudo tee /proc/acpi/wakeup   # toggles it off if currently enabled
```

To persist, add a systemd service or udev rule.

### Disable Thunderbolt wakeup
```bash
echo THBR | sudo tee /proc/acpi/wakeup  # adjust device name to match your system
```

---

## Firefox Cache Corruption
Caused by hard power off while Firefox has open files. After a forced reboot:
```bash
# Clear extension storage to fix corruption
rm -rf ~/.mozilla/firefox/*/storage/default/moz-extension*
# Then restart Firefox — extensions will re-initialize
```
