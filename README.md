## Project Summary

This project demonstrates how to detect and investigate **SSH brute force activity** using **Splunk Enterprise** in a controlled lab environment. The lab was built in VirtualBox with two virtual machines:

- **Ubuntu Server (Target + Splunk instance)** – hosted the SSH service and forwarded authentication logs into Splunk.  
- **Kali Linux (Attacker)** – generated brute-force attempts against the SSH service using a custom script.  

Splunk was configured to ingest and index authentication logs (`/var/log/auth.log`) and system logs (`/var/log/syslog`). From there, I developed search queries and dashboards to highlight failed logins, suspicious source IPs, and unusual login patterns over time.

### Highlights
- Built an **isolated virtual lab** to simulate attacker and defender scenarios.  
- Created an **attack simulation script (`attack_sim.sh`)** to automate brute-force attempts.  
- Collected and parsed **SSH authentication logs** with Splunk.  
- Wrote **SPL queries** to track failed logins by username, source IP, and time trends.  
- Designed a **custom Splunk dashboard** to visualize brute-force activity and highlight successful logins.  
- Delivered a complete **end-to-end detection workflow**: attack → log ingestion → analysis → visualization.  

This project demonstrates practical experience with **SIEM configuration, log analysis, and security monitoring** — skills that map directly to SOC analyst and security engineering roles.

## Lab Setup & Architecture

The project was built in a virtualized environment using VirtualBox to keep traffic isolated and controlled. The setup included:

- **Ubuntu Server (192.168.100.10)**  
  - Runs SSH service (OpenSSH).  
  - Hosts Splunk Enterprise instance.  
  - Collects and forwards authentication logs (`/var/log/auth.log`) and system logs (`/var/log/syslog`) into Splunk.  

- **Kali Linux (192.168.100.20)**  
  - Acts as the attacker machine.  
  - Runs a custom brute-force simulation script (`attack_sim.sh`).  
  - Executes both failed and successful SSH login attempts against the Ubuntu server.  

Both VMs were configured with **static IPs** on an **Internal Network**, ensuring that the traffic remained contained within the lab environment and did not touch the public internet.

## Attack Simulation

To generate SSH brute-force traffic, I developed a Bash script (`attack_sim.sh`) on the Kali Linux VM.  
The script repeatedly attempts SSH logins with invalid credentials to mimic attacker behavior.

### Attack Simulation Script
![Attack Simulation Script](screenshots/splunk_ssh_attack_simulation_script.png)  

### Steps Simulated
1. **Reconnaissance with Nmap**  
   - Scanned the Ubuntu target (`192.168.100.10`) for open ports.  
   - Verified that port **22/tcp (SSH)** was open before launching attacks.  

   ### Nmap Scan Results
   ![Nmap Scan Results](screenshots/nmap_scan_results_splunk_lab.png)  

2. **Brute-force against a fake user (`fakeuser`)** → 15 failed attempts.  
3. **Brute-force against a real user (`jacob`) with the wrong password** → 25 failed attempts.  
4. **Valid login attempt** → 1 successful login using the correct credentials.  

### Screenshots
- **Execution Output**  
  ![Attack Simulation Output](screenshots/attack_sim_sh_execution.png)  

- **Successful SSH Login**  
  ![Successful SSH Login](screenshots/ssh_successful_login_ubuntu.png)

## Splunk Searches (SPL Queries)

After generating SSH activity in the lab, I used Splunk to analyze the ingested logs from `/var/log/auth.log`.  
The following SPL queries were created to detect brute-force behavior.

### Failed Logins by User
```spl
index=linux_logs "Failed password"
| rex "Failed password for (invalid user )?(?<user>\w+)"
| stats count by user
```

![Failed Logins by User](screenshots/splunk_failed_logins_by_user.png)

### Failed Logins by Source IP
```spl
index=linux_logs "Failed password"
| rex "from (?<src_ip>[\d.]+)"
| stats count by src_ip
```

![Failed Logins by IP](screenshots/splunk_failed_logins_by_ip.png)


### Login Attempts Over Time (by User)
```spl
index=linux_logs "Failed password"
| rex "Failed password for (invalid user )?(?<user>\w+)"
| timechart span=1m count by user
```

![Login Attempts Over Time](screenshots/splunk_failed_logins_time_by_user.png)


### All Login Events (Failed + Successful)
```spl
index=linux_logs "sshd" ("Accepted password" OR "Failed password")
| rex "(?<status>Accepted|Failed) password for (invalid user )?(?<user>\w+)"
| rex "from (?<src_ip>[\d.]+)"
| table _time user src_ip status
```

![All Login Events](screenshots/splunk_ssh_auth_events.png)


### Localhost Brute-Force Events

This view highlights repeated **failed SSH login attempts** from `127.0.0.1` (loopback), representing brute-force traffic generated directly from the attacker VM.

![Localhost Failed SSH Attempts](screenshots/splunk_failed_ssh_attempts_localhost.png)

## Splunk Dashboard

To visualize SSH brute-force activity, I built a **custom dashboard in Splunk**.  
The dashboard panels display:

- Login attempts over time  
- Failed logins by user  
- Failed logins by source IP  
- Overall login status (failed vs successful)  

This provides an **at-a-glance view of attacker behavior** and detection patterns.

### Dashboard Overview
![Splunk Dashboard Overview](screenshots/dashboard-1.png)  
![Splunk Dashboard Overview 2](screenshots/dashboard-2.png)

### Dashboard Line Graph
This panel highlights spikes in failed SSH login attempts, making it easier to detect **brute-force bursts over time**.

![Login Attempts Line Graph](screenshots/line-graph.png)

---

## Conclusion

This project successfully showcased how a Security Information and Event Management (SIEM) platform like Splunk can be used to detect and investigate SSH brute-force attacks in a realistic lab setting. By simulating attacker behavior, collecting system logs, and building custom SPL queries and dashboards, I was able to demonstrate the complete security monitoring lifecycle:

- **Adversary Simulation** – Generated realistic brute-force activity using a scripted attack.  
- **Log Ingestion & Parsing** – Captured authentication events from Linux systems into Splunk for centralized analysis.  
- **Detection Engineering** – Developed SPL queries to identify brute-force patterns by user, source IP, and time-based anomalies.  
- **Threat Visualization** – Built dashboards that provide actionable insights into login activity, failed attempts, and successful intrusions.  

The outcome is an **end-to-end detection workflow** that mirrors the type of monitoring and investigation performed in a Security Operations Center (SOC). This project not only reinforces my understanding of SIEM configuration and log analysis, but also demonstrates skills directly aligned with **SOC analyst, incident response, and security engineering roles**.  
