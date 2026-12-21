# 4. EBS Volumes, Snapshots and Instance Store: Storage for EC2

[Back to EC2](README.md) | [Previous: AMIs](03-amis.md) | [Next: User data and metadata](05-user-data-and-metadata.md)

---

## What is EBS?

> **Amazon EBS (Elastic Block Store) gives your EC2 instance network-attached virtual disks. The data stays on the volume even when the instance is stopped or replaced.**

![EBS and snapshots](diagrams/05-ebs-and-snapshots.drawio.svg)

**Key facts**

- An EBS volume lives in **one Availability Zone**. It can only attach to instances **in the same AZ**.
- It's **replicated inside its AZ** to protect against hardware failure.
- One instance can have **many** volumes (a root volume plus data volumes).
- Normally a volume attaches to **one instance at a time**. (io1 and io2 support **Multi-Attach** for special cluster cases.)
- You can **detach** a volume and attach it to another instance in the same AZ.
- Billed per **GB provisioned per month**, whether you use the space or not.

---

## EBS volume types

| Type | Kind | What it's for |
|---|---|---|
| **gp3** | General purpose SSD | **The default for almost everything.** Boot volumes, app servers, most databases. |
| **gp2** | General purpose SSD (older) | Legacy. Performance is tied to size. Migrate to gp3. |
| **io2 Block Express** | Provisioned IOPS SSD | Business-critical databases that need very high, steady IOPS and sub-millisecond latency (Oracle, SQL Server, SAP) |
| **st1** | Throughput optimized HDD | Big sequential reads: log processing, data warehouses. Can't be a boot volume. |
| **sc1** | Cold HDD | Rarely used data. Lowest cost. Can't be a boot volume. |

### gp3 in more detail

- Every gp3 volume includes a **baseline of 3,000 IOPS and 125 MiB/s**, whatever its size.
- You can pay for **more IOPS and throughput separately**, without making the disk bigger.
- Since September 2025, gp3 goes up to **64 TiB, 80,000 IOPS and 2,000 MiB/s** per volume.

**Real-world tip:** moving from gp2 to gp3 is often an **easy cost saving**, and you can do it **online**, with no downtime (see Elastic Volumes below).

---

## Elastic Volumes: change a volume while it's in use

You can **increase the size**, **change the type** (for example gp2 to gp3) or **change IOPS and throughput** of a volume **without detaching it or stopping the instance**.

- After you increase the size, you must also **grow the partition and file system** inside the OS (we do this in the lab).
- You **cannot shrink** a volume. To get a smaller one, create a new volume and copy the data.
- After a change, you must wait (up to 6 hours) before you can change the same volume again.

---

## Snapshots

> **A snapshot is a point-in-time backup of an EBS volume, stored in Amazon S3 (managed by AWS, you don't see the bucket).**

- Snapshots are **incremental**: the first one copies everything, and later ones copy only the blocks that changed. That saves money.
- Snapshots are **Regional**, so you can restore a volume from them in **any AZ** of that Region. **This is how you move a volume to another AZ.**
- You can **copy** snapshots to other Regions (for disaster recovery) and **share** them with other accounts.
- Automate snapshots with **Amazon Data Lifecycle Manager** or **AWS Backup** (for example: daily, keep 7 days).
- **Snapshot archive tier** and **Recycle Bin** (to recover snapshots deleted by mistake) are useful extras.

---

## Encryption

- EBS encryption uses **AWS KMS** keys. Data at rest, data moving between the instance and the volume, and snapshots are all encrypted.
- Little or no performance impact.
- **Best practice:** turn on **EBS encryption by default** for the account in each Region (EC2 -> Settings -> Data protection and security).
- To encrypt an existing unencrypted volume: create a snapshot, copy the snapshot **with encryption**, then create a new volume from the encrypted copy.

---

## Instance store

Some instance types (with `d` in the name, like `m7gd`, or the `i` family) come with **instance store**: NVMe disks **physically attached** to the host.

| | **EBS** | **Instance store** |
|---|---|---|
| Where | Over the network | On the physical host |
| Speed | Fast | **Very fast** (very high IOPS, low latency) |
| Survives stop / start? | **Yes** | **No, the data is lost** |
| Survives host failure? | Yes | No |
| Snapshots | Yes | No |
| Use for | Almost everything | Caches, buffers, scratch data, or data that is replicated elsewhere (for example Cassandra) |

> **Remember:** instance store is **ephemeral** (temporary). Never keep the only copy of important data there.

---

## Delete on termination

Each volume has a **Delete on termination** setting:

- **Root volume:** `true` by default, so it's deleted when the instance is terminated.
- **Extra volumes added at launch or later:** `false` by default, so they stay (and stay **billed**) after termination.

**Cleanup tip:** after terminating instances, check **EC2 -> Volumes** for volumes in the `available` state. These are unattached, and you're still paying for them.

---

[Previous: AMIs](03-amis.md) | [Next: User data and metadata](05-user-data-and-metadata.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
