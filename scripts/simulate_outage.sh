cat << 'EOF' > scripts/simulate_outage.sh
#!/usr/bin/env bash
set -euo pipefail

# Target settings (uses your Terraform resource names unless overridden)
RESOURCE_GROUP="${RESOURCE_GROUP:-azure-outage-sim-lab-rg}"                               # Name of the Azure Resource Group holding the VM
VM_NAME="${VM_NAME:-azure-outage-sim-lab-vm}"                                             # Name of the Linux Virtual Machine to test

# Helper function to check whether the VM is currently on or off
get_power_state() {
  az vm get-instance-view \
    --resource-group "$RESOURCE_GROUP" \
    --name "$VM_NAME" \
    --query "instanceView.statuses[?starts_with(code, 'PowerState/')].displayStatus" \
    --output tsv
}

echo "=================================================="                                 # Print header line
echo " Azure Outage Simulation: VM Blackout & Recovery"                                   # Print script title
echo " Target: $VM_NAME ($RESOURCE_GROUP)"                                                # Show which VM and Resource Group are being tested
echo "=================================================="                                 # Print header line

# 1. Pre-flight baseline check
echo "[1/5] Checking baseline VM power state..."                                          # Announce Step 1
INITIAL_STATE=$(get_power_state)                                                          # Check and save the VM's starting power state
if [[ "$INITIAL_STATE" != "VM running" ]]; then                                           # Make sure the VM is actually running before we break it
  echo "ERROR: Expected VM to be 'VM running' before simulation, but got: '$INITIAL_STATE'" # Show an error if the VM is already off
  exit 1                                                                                  # Stop the script early
fi
echo "      Baseline confirmed: $INITIAL_STATE"                                           # Confirm the VM is healthy and ready

# 2. Simulate power blackout via deallocation
echo "[2/5] Simulating blackout (deallocating VM)..."                                     # Announce Step 2
OUTAGE_START=$(date +%s)                                                                  # Save the exact start time (in seconds) when the outage begins
az vm deallocate \
  --resource-group "$RESOURCE_GROUP" \
  --name "$VM_NAME"

# 3. Verify outage state
echo "[3/5] Verifying outage state..."                                                    # Announce Step 3
OUTAGE_STATE=$(get_power_state)                                                           # Check the VM's power state again after shutting it down
if [[ "$OUTAGE_STATE" != "VM deallocated" ]]; then                                        # Confirm Azure reports the VM as completely off
  echo "ERROR: Expected 'VM deallocated', but got: '$OUTAGE_STATE'"                       # Show an error if the VM didn't shut down properly
  exit 1                                                                                  # Stop the script early
fi
OUTAGE_CONFIRMED=$(date +%s)                                                              # Save the time when shutdown finished
echo "      Outage confirmed: $OUTAGE_STATE (took $((OUTAGE_CONFIRMED - OUTAGE_START))s to power down)" # Print how many seconds it took to power off

# 4. Initiate recovery
echo "[4/5] Starting automated recovery (booting VM)..."                                  # Announce Step 4
RECOVERY_START=$(date +%s)                                                                # Save the exact time when recovery begins
az vm start \
  --resource-group "$RESOURCE_GROUP" \
  --name "$VM_NAME"

# 5. Verify guest OS health privately via Azure Run Command (Option B)
echo "[5/5] Verifying guest OS responsiveness via Azure Run Command..."                   # Announce Step 5
az vm run-command invoke \
  --resource-group "$RESOURCE_GROUP" \
  --name "$VM_NAME" \
  --command-id RunShellScript \
  --scripts "hostname && uptime" \
  --output none

RECOVERY_END=$(date +%s)                                                                  # Save the time when the OS responded cleanly
MTTR=$((RECOVERY_END - RECOVERY_START))                                                   # Calculate how many seconds recovery took (Mean Time to 
Recovery)
TOTAL_DURATION=$((RECOVERY_END - OUTAGE_START))                                           # Calculate total time from outage start to full recovery

echo "=================================================="                                 # Print summary divider
echo " Simulation Complete"                                                               # Print completion message
echo " Final Power State : $(get_power_state)"                                            # Confirm and display final status ("VM running")
echo " Recovery Time (MTTR): ${MTTR}s"                                                    # Display recovery time in seconds
echo " Total Outage Window : ${TOTAL_DURATION}s"                                          # Display total outage duration in seconds
echo "=================================================="                                 # Print summary divider
EOF

