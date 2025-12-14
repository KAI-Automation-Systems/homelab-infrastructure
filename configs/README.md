# Configuration Examples

Template configurations for Ubuntu Server setup.

## Files

| File | Purpose | Location on Server |
|------|---------|-------------------|
| `netplan-example.yaml` | Dual-network setup (ethernet + WiFi fallback) | `/etc/netplan/` |
| `sshd-hardening.conf` | SSH security hardening | `/etc/ssh/sshd_config.d/` |

## Usage

### Netplan (Network Configuration)

```bash
# Find your interface names
ip a

# Edit the example file with your interface names and WiFi credentials
# Then copy to server
sudo cp netplan-example.yaml /etc/netplan/01-network-config.yaml
sudo netplan apply
```

### SSH Hardening

⚠️ **WARNING**: Ensure SSH key authentication works BEFORE disabling password auth!

```bash
# Test key login first
ssh -i ~/.ssh/your_key user@server

# If it works, apply hardening
sudo cp sshd-hardening.conf /etc/ssh/sshd_config.d/
sudo sshd -t  # Test config syntax
sudo systemctl restart sshd
```
