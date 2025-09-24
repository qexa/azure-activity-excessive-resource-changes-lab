# Azure Activity — Excessive Resource Creation/Deletion Lab

**Tagline:** Detect and investigate bursty Azure resource writes/deletes with Sentinel.

This hands-on lab ships a working KQL detection that flags Callers (users/apps) performing **5+ successful `WRITE` or `DELETE`** operations in Azure subscriptions within your Log Analytics workspace (via the `AzureActivity` table). You’ll also get an investigation query, a step‑by‑step **Sentinel analytics rule setup**, **MITRE ATT&CK mapping**, a **NIST 800‑61 incident workflow**, and a careful cleanup checklist.

---

## TL;DR (Quick Start)
1) Open **Microsoft Sentinel → Logs** and paste the detection at `kql/excessive_resource_changes.kql`.  
2) Save it as a **Scheduled analytics rule** (settings below).  
3) **Generate test logs** by repeatedly creating and deleting a small VM and its resources.  
4) When the alert fires, **work the incident** using `docs/incident-playbook.md`.  
5) Clean up your lab using `docs/cleanup.md`.

---

## Features
- Production‑ready **KQL detection** for excessive Azure resource creation/deletion
- **Investigation KQL** for drilling into a specific user’s activity
- **MITRE ATT&CK** context: T1485 (Data Destruction), T1496 (Resource Hijacking)
- **NIST 800‑61** aligned incident workflow (analyze → contain → recover → lessons learned)
- Clear **Sentinel analytics rule** configuration and entity mappings

## Architecture
```mermaid
flowchart LR
  A[Azure Resource Manager] -->|Activity Logs| B[AzureActivity (Log Analytics)]
  B --> C[Microsoft Sentinel Analytics Rule]
  C --> D[Alert]
  D --> E[Incident]
  E --> F[Investigation & Response]
```

---

## Detection KQL (Primary)
See **`kql/excessive_resource_changes.kql`**. It filters out Sentinel rule/incident writes, counts successful resource **WRITE** and **DELETE** operations by caller, and flags those with **≥5** in either category.

## Investigation KQL
See **`kql/user_activity_investigation.kql`**. Replace the `UserInQuestion` variable with a UPN fragment or other identifier to expand context on what the entity created/deleted.

---

## Create the Analytics Rule (Sentinel)
**Sentinel → Analytics → Create → Scheduled query rule**

**Name**: Excessive Azure Resource Creation/Deletion  
**Description**: Flags Callers with ≥5 successful resource `WRITE` or `DELETE` ops (excludes Sentinel rules/incidents). Potential unauthorized access, misconfigured automation, or abuse.  
**Rule query**: Use `kql/excessive_resource_changes.kql`  
**Run query every**: 4 hours  
**Lookup data from last**: 7 days (adjust as needed)  
**Stop running query after alert is generated**: Yes

**MITRE ATT&CK**
- Technique: **T1485 — Data Destruction**
- Technique: **T1496 — Resource Hijacking**

**Entity mappings**
- **Account** → Identifier: `Sid` → Value: `ObjectIdentifier`
- **IP** → Identifier: `Address` → Value: `CallerIpAddress`

**Incident**
- Automatically create an Incident when the rule triggers
- Group all alerts into a single Incident per 24 hours
- Stop running query after alert is generated (24 hours)

---

## Generate Test Logs
Repeatedly **create and delete** a small VM (and its NIC, IP, disk, NSG). You can use Azure Portal or CLI. A burst of successful `WRITE`/`DELETE` operations should trigger the rule.

```bash
# Example (make sure you're in a safe, non-prod subscription!)
az group create -n rg-lab-demo -l eastus
for i in $(seq 1 3); do
  az vm create -g rg-lab-demo -n vm-demo-$i --image Ubuntu2204 --size Standard_B1s --generate-ssh-keys
  az vm delete -g rg-lab-demo -n vm-demo-$i --yes
done
az group delete -n rg-lab-demo --yes --no-wait
```

---

## Work the Incident
Follow **`docs/incident-playbook.md`** (aligned to NIST 800‑61). It includes suggested **TRUE/FALSE positive** notations and containment/eradication guidance.

## Cleanup
Use **`docs/cleanup.md`** to remove the incident and the analytics rule you created (be extremely careful to only delete your own artefacts).

---

## Repo Layout
```
azure-activity-excessive-resource-changes-lab/
├─ kql/
│  ├─ excessive_resource_changes.kql
│  └─ user_activity_investigation.kql
├─ docs/
│  ├─ analytics-rule.md
│  ├─ incident-playbook.md
│  └─ cleanup.md
├─ .github/workflows/ci.yml
├─ .editorconfig
├─ .gitignore
├─ CHANGELOG.md
├─ CODE_OF_CONDUCT.md
├─ CONTRIBUTING.md
├─ LICENSE
├─ Makefile
└─ SECURITY.md
```

---

## Make Targets
```bash
make help           # Show common targets
make package        # Create release ZIP (dist/*.zip)
```

## License
MIT © 2025 Alex Curtis (https://github.com/qexa)
