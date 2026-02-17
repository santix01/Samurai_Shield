# Samurai Shield - Immutable Backup PoC

**Project:** ISO/IEC 27001:2013 Compliance Proof of Concept  
**Focus:** Control A.12.3 (Backup)

## 🛡️ Project Description

**Samurai Shield** is a Bash-based automation tool designed to simulate an **Immutable Backup** workflow. It serves as a technical Proof of Concept (PoC) for implementing robust backup procedures mandated by ISO 27001 Control A.12.3.

This control requires that "backup copies of information, software and system images shall be taken and tested regularly in accordance with an agreed backup policy." This tool demonstrates the technical implementation of a secure, verified, and isolated backup process.

## 🔐 Security Rationale: The "Air-Gap"

Modern ransomware often targets online backups to prevent recovery. To mitigate this risk, this tool simulates a logical **"Air-Gap"** strategy:

1.  **Mount:** The backup storage is only mounted (connected) precisely when needed.
2.  **Backup & Verify:** The data is archived and immediately cryptographically hashed (SHA256) to ensure integrity.
3.  **Unmount (Cut):** The storage is immediately unmounted (disconnected) after the operation.

By minimizing the time the backup storage is accessible to the operating system, we significantly reduce the attack surface, preventing malware from encrypting or deleting the backup archives.

## 🚀 Usage Instructions

### Requirements
*   Linux or WSL (Windows Subsystem for Linux) environment.
*   Standard utilities: `bash`, `tar`, `sha256sum`.

### Installation

1.  Clone or download the script.
2.  Make the script executable:
    ```bash
    chmod +x samurai_backup.sh
    ```

### Running the Backup

Run the script directly from your terminal:

```bash
./samurai_backup.sh
```

### Configuration

The script uses default directories for demonstration purposes:
*   **Source:** `test_data` (The folder you want to back up)
*   **Destination:** `backup_mount` (The simulated external drive)

You can override these defaults using environment variables:

```bash
SOURCE_DIR=/path/to/my/data MOUNT_POINT=/mnt/external_drive ./samurai_backup.sh
```

**Note:** Ensure both the source and mount point directories exist before running the script.

## ⚠️ Disclaimer

**FOR EDUCATIONAL AND AUDIT PURPOSES ONLY.**

This script is a simulation designed to demonstrate security concepts and compliance controls. It is not a production-grade enterprise backup solution. In a real-world scenario, the "mount" and "unmount" commands would interact with physical hardware or network-attached storage (NAS) protocols, and the "Air-Gap" might involve physical tape rotation or immutable cloud storage buckets (WORM).
