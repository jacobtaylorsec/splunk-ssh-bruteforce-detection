#!/bin/bash
# Splunk SSH Attack Simulation Script
# -----------------------------------

TARGET="192.168.100.10"

# Step 1: Fake User Attempts
echo "[*] Running fakeuser brute force simulation ..."
for i in {1..15}; do
    sshpass -p "wrongpassword" ssh -o PreferredAuthentications=password -o PubkeyAuthentication=no -o StrictHostKeyChecking=no fakeuser@$TARGET "exit" 2>/dev/null
    sleep 1
done
echo "[+] Fakeuser attempts complete."

# Step 2: Real User, Wrong Password
echo "[*] Running wrong password attempts for jacob ..."
for i in {1..25}; do
    sshpass -p "wrongpassword" ssh -o PreferredAuthentications=password -o PubkeyAuthentication=no jacob@$TARGET "exit" 2>/dev/null
    sleep 1
done
echo "[+] Wrong password attempts complete."

# Step 3: Hydra Flood (Optional)
# Uncomment the following lines to run Hydra brute force flood
# echo "[*] Running Hydra brute force flood ..."
# hydra -L jacob -P /usr/share/wordlists/rockyou.txt.gz ssh://$TARGET -t 4 -V
# echo "[+] Hydra simulation complete."

echo "[*] Attack simulation finished. Check Splunk for logs."
