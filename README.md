# OpenSearch Automated Backup & Restore with Ansible

[![License: CC BY-NC-SA 4.0](https://img.shields.io/badge/License-CC%20BY--NC--SA%204.0-lightgrey.svg)](https://creativecommons.org/licenses/by-nc-sa/4.0/)

> A portfolio demonstration project showcasing infrastructure automation skills using Ansible and Docker for OpenSearch data protection.

---

## 📋 Overview
This project demonstrates an automated backup and restore solution for OpenSearch nodes using Ansible playbooks orchestrated through Docker Compose. The solution ensures data durability while minimizing operational overhead.

---

## 🎯 Project Goals
- **Automate** backup workflows to eliminate human error
- **Schedule** regular backups (daily/weekly) without manual intervention
- **Enable** one-command restore capability for disaster recovery scenarios
- **Demonstrate** infrastructure-as-code practices with Ansible

---

## 🏗️ Architecture
```text
+-----------------------------------------------------------------------+
|                      Docker Compose Network                            |
|                                                                       |
|   +----------------------+          +----------------------+          |
|   |   OpenSearch         |<-------->|   Ansible            |          |
|   |   Container          |  REST    |   Container          |          |
|   |                      |  API     |                      |          |
|   |  - Data Storage      |          |  - Playbooks         |          |
|   |  - Indexes           |          |  - Backup Logic      |          |
|   +----------------------+          +----------------------+          |
|            |                                |                         |
|            | (Volume Mount)                 | (Volume Mount)          |
|            v                                v                         |
|   +----------------------+          +----------------------+          |
|   |  Volume:             |          |  Volume:             |          |
|   |  opensearch-data     |          |  backups             |          |
|   +----------------------+          +----------------------+          |
|                                                                       |
+-----------------------------------------------------------------------+
```

## 📁 Project Structure
```bash
opensearch-ansible-backup/
├── docker-compose.yml        # Container orchestration
├── ansible/
│   ├── playbook.yml          # Main backup/restore playbook
│   ├── inventory.ini         # Host configuration
│   └── roles/
│       ├── backup/           # Backup tasks
│       └── restore/          # Restore tasks
├── opensearch/
│   └── config/               # OpenSearch configuration
├── backups/                  # Local backup storage
├── LICENSE                   # CC BY-NC-SA 4.0
└── README.md
```

## ⚙️ Prerequisites
- Docker & Docker Compose
- Ansible (if running playbooks from host)
- Basic familiarity with OpenSearch APIs

## 🚀 Quick Start
1. Clone the Repository
   ```bash
   git clone <your-repo-url>
   cd opensearch-ansible-backup
   ```
2. Start OpenSearch
   ```bash
   docker-compose up -d opensearch
   ```
3. Run Backup Playbook
   ```bash
   # Using Ansible container
   docker-compose exec ansible ansible-playbook /ansible/playbook.yml --tags backup

   # Or from host (if configured)
   ansible-playbook ansible/playbook.yml --tags backup
   ```
4. Restore Data
   ```bash
   ansible-playbook ansible/playbook.yml --tags restore
   ```

## 📊 Results Achieved
| Metric | Outcome |
|-----------------|-----------------|
| Backup Automation     | Fully automated via cron/schedule     |
| Backup Window     | ~30 min (manual) → 0 min (automated)     |
| Restore Time | < 5 minutes with one command |
| Data Durability | Persistent volumes + snapshot storage |
| Operational Overhead | Significantly reduced |

## 🛠️ Key Technologies
| Technology | Purpose |
|-----------------|-----------------|
| OpenSearch | Search and analytics engine |
| Ansible | Configuration management & automation |
| Docker Compose | Container orchestration |
| OpenSearch Snapshot API | Native backup mechanism |
| Linux Cron | Scheduled task execution |

## 📝 Notes
- This is a portfolio demonstration project, not production-ready code
- For production use, implement proper credential management, monitoring, and alerting
- Backup retention policies should be configured based on compliance requirements

## 📄 License
This project is licensed under CC BY-NC-SA 4.0 — see the LICENSE file for details.

## 👤 About the Author
This project was created to demonstrate infrastructure engineering skills including:
- Container orchestration
- Infrastructure automation
- Disaster recovery planning
- DevOps best practices
