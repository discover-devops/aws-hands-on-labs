# 3. Amazon Machine Images (AMIs): OS Templates and Golden Images

[Back to EC2](README.md) | [Previous: Instance types](02-instance-types.md) | [Next: EBS and instance store](04-ebs-and-instance-store.md)

---

## What is an AMI?

> **An AMI (Amazon Machine Image) is a template that contains everything needed to boot an instance: the operating system, any pre-installed software, and settings.**

Behind the scenes, an EBS-backed AMI is made of one or more **EBS snapshots** (the disk content) plus metadata (architecture, virtualization type, block device mapping, launch permissions).

**Important facts**

- An AMI is **Regional**. You can only launch it in the Region where it lives, but you can **copy** it to other Regions.
- The AMI's **architecture** must match the instance type: an `arm64` AMI needs a Graviton instance, and an `x86_64` AMI needs an Intel or AMD instance.

---

## Where AMIs come from

| Source | Examples | Notes |
|---|---|---|
| **AWS (Quick Start)** | Amazon Linux 2023, Ubuntu, Red Hat, Windows Server | Maintained and patched regularly. Amazon Linux 2023 is the default choice for labs. |
| **AWS Marketplace** | A pre-installed firewall, WordPress, a hardened CIS image | Some charge an extra hourly software fee |
| **Community AMIs** | Shared publicly by anyone | **Be careful.** Use only trusted publishers. |
| **My AMIs (custom)** | Images you create yourself | The "golden image" for your own app |

---

## Custom AMIs: bake once, launch many

![AMI flow](diagrams/04-ami-flow.drawio.svg)

1. Launch an instance and set it up: install the app, patch the OS, harden security.
2. Choose **Actions -> Image and templates -> Create image**. AWS takes snapshots of the volumes and registers a new AMI.
3. Launch as many identical instances as you want from that AMI.

### Why companies use golden AMIs

| Without a custom AMI | With a custom AMI |
|---|---|
| Every new server runs a long install script at boot (several minutes) | Software is already installed. Boot is fast. |
| A package mirror is down, so new servers fail during a traffic spike | No downloads at boot, so nothing to fail |
| Small differences between servers | Every server is **identical** |

**Real-world example:** On a big sale day, an e-commerce site needs 50 new servers in a few minutes. If each server spends 6 minutes installing packages, the sale has already started before they're ready. A pre-baked AMI starts serving traffic much faster.

**Best practice:** bake the slow, stable parts (OS patches, runtime, the app) into the AMI. Keep small, changing settings (environment name, config values) in **user data**. Build AMIs automatically with a pipeline tool such as **EC2 Image Builder** or Packer.

---

## Copying and sharing AMIs

- **Copy to another Region:** for disaster recovery, or to launch closer to users. **Actions -> Copy AMI.**
- **Share with other accounts:** for example, a central security team builds hardened AMIs and shares them with all project accounts.
- You can **encrypt** the AMI's snapshots while copying.

---

## Cleaning up AMIs

Deleting an AMI takes **two steps**, and people often forget the second one:

1. **Deregister** the AMI.
2. **Delete the snapshots** it used (EC2 -> Snapshots). Snapshots are billed until you delete them.

---

[Previous: Instance types](02-instance-types.md) | [Next: EBS and instance store](04-ebs-and-instance-store.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
