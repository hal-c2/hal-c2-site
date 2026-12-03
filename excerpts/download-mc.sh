# Make the downloaded binary executable and start the MC
chmod +x hal-c2-mc-<version>-<platform>
./hal-c2-mc-<version>-<platform>

# Keep the MC running as a background service (launchd / systemd)
./hal-c2-mc-<version>-<platform> install

# Print a one-time pairing link for a desktop, TUI, or phone client
./hal-c2-mc-<version>-<platform> pair
