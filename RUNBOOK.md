# 3 AM Emergency Incident Runbook

> **Alert Email Landing Page:** If you arrived here from an **Azure Monitor VM Deallocation Alert**, follow the **Blackout Incident Response Procedure** below immediately (target response: **within 5 minutes**).

**Quick Jump:** [Blackout Incident Response Procedure (P1)](#blackout-incident-response-procedure) · [Brownout Incident Response Procedure (P2)](#brownout-incident-response-procedure)

---

## Blackout Incident Response Procedure

**Severity:** Critical (P1)  
**Target Response Time:** Within 5 minutes of alert detection  

### Description
A **blackout** is a complete loss of electrical power in the data centre, causing all equipment to lose power. It can affect servers, cooling systems, networking equipment, and lighting.

### Indicators That a Blackout Has Occurred
- Power monitoring dashboards showing a total loss of voltage.
- Alerts from the UPS or PDU devices indicating a power failure.
- All systems shutting down unexpectedly, including servers, network switches, and CCTV.
- AC units, backup generators, or other emergency systems activating.

### System Behaviour During a Blackout
- All powered equipment will shut down immediately.
- Backup systems (UPS, generators) may kick in to provide temporary power.
- Servers and network devices may require a full restart once power is restored.

### Steps to Take in the Event of a Blackout

#### Step 1: Detect Incident
- [ ] Monitor alerts for complete power loss or system failures.
- [ ] Check for any systems that have shut down unexpectedly (examples include CCTV, dashboards, and laptops).
- [ ] Confirm blackout from monitoring dashboards.
- [ ] Target response time: **as soon as possible / ideally within 5 minutes** of the incident occurring.

#### Step 2: Notify Team
- [ ] Alert on-site NOC engineers and post via the team channel (`#incident-awareness`).
- [ ] Include affected systems and infrastructure details.
- [ ] Document the incident in the handover email (`<dc-handover@example.com>`).

#### Step 3: Follow Recovery Steps
- [ ] Go to the plant room and check backup power systems (UPS, Generator, Electrical Status Board) to confirm they are running and supplying the full load.
- [ ] Walk around the data centre and check AC units to ensure they are operating correctly on backup power.
- [ ] Follow safety protocols (electrical, access, fire/cooling risk, H&S).
- [ ] Verify automated VM/service recovery and confirm the JSON incident log was recorded in Azure Blob Storage (`incident-logs`).
- [ ] Document any unusual findings and system behaviour during the blackout.

#### Step 4: Escalate if Needed
- [ ] Contact the **On-Call Manager** and provide details of the incident.
- [ ] Contact the **Incident Manager** and provide details of the incident.
- [ ] Initiate **Disaster Recovery (DR)** procedures if power is not restored promptly.

---

## Brownout Incident Response Procedure

**Severity:** High (P2)  
**Target Response Time:** Within 10 minutes of alert detection  

### Description
A **brownout** is a partial or temporary reduction in electrical voltage rather than a complete loss of power. Unstable or reduced voltage can cause server power supplies (PSUs) to trip, hardware to reboot unexpectedly, or cooling units to fault.

### Indicators That a Brownout Has Occurred
- UPS units switching to battery or buck-boost regulation mode due to input voltage sag.
- Alerts from UPS or PDU devices showing under-voltage warnings or phase imbalance.
- Non-redundant systems rebooting intermittently while facility lighting dims or flickers.

### System Behaviour During a Brownout
- Dual-corded servers on healthy A+B power feeds continue running; single-corded equipment may reboot.
- Backup UPS systems absorb voltage fluctuations while generators prepare to start if voltage drops further.
- Cooling compressors may trip on low-voltage protection and require manual reset checks.

### Steps to Take in the Event of a Brownout

#### Step 1: Detect Incident
- [ ] Monitor UPS, PDU, and power monitoring dashboards for sustained voltage drops or fluctuations.
- [ ] Identify affected racks, power feeds, and any systems experiencing unexpected reboots.
- [ ] Target response time: **within 10 minutes** of the voltage alert occurring.

#### Step 2: Notify Team
- [ ] Alert on-site NOC engineers and post a P2 voltage advisory in `#incident-awareness`.
- [ ] Include affected power feeds, racks, and systems in the update.
- [ ] Document the event in the handover email (`<dc-handover@example.com>`).

#### Step 3: Follow Recovery Steps
- [ ] Go to the plant room to verify UPS battery status and confirm backup generators are ready in case the brownout escalates into a full blackout.
- [ ] Walk the data hall to inspect AC/cooling units for low-voltage trips or fault alarms.
- [ ] Follow safety protocols (electrical, access, fire/cooling risk, H&S).
- [ ] Check service health and Prometheus monitoring targets on affected hosts once voltage stabilizes.

#### Step 4: Escalate if Needed
- [ ] Contact the **On-Call Facilities / Electrical Engineer** and **On-Call Manager** if utility voltage remains unstable.
- [ ] Escalate to the **Incident Manager** and prepare for controlled load shedding if UPS battery capacity drops below safe thresholds.
