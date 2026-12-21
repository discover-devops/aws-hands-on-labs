# Lab 3: EBS Volumes and Snapshots: Attach, Mount, Grow Online and Restore

[Back to EC2 labs](README.md)

## Goal

1. Create a new **EBS data volume**, attach it, format it and mount it
2. Make the mount **survive a reboot**
3. **Grow** the volume from 2 GiB to 4 GiB **while it's in use**
4. Take a **snapshot**, and restore it **in another AZ**
5. See the **one-AZ rule** for yourself

![EBS and snapshots](../diagrams/05-ebs-and-snapshots.drawio.svg)

## Lab facts

| Item | Value |
|---|---|
| Time | About 40 minutes |
| Region | `ap-south-1` (Mumbai), default VPC |
| Cost | One `t3.micro`, a few small gp3 volumes and a snapshot, for a short time |

---

## Part 1 - Launch an instance

Launch an instance (same steps as [Lab 1](01-launch-web-server.md) Parts 1 and 2; user data is optional this time):

| Field | Value |
|---|---|
| Name | `mybank-ebs-lab` |
| AMI / type | Amazon Linux 2023 / `t3.micro` |
| Key pair | Proceed without a key pair |
| Subnet | default subnet in **`ap-south-1a`** |
| Security group | one that allows **SSH from the EC2 Instance Connect prefix list** (for example `mybank-ec2-web-sg` from Lab 1) |

Note its AZ: **ap-south-1a**.

---

## Part 2 - Create and attach a 2 GiB data volume

1. **EC2 -> Elastic Block Store -> Volumes -> Create volume**.
2. **Volume type:** `gp3` (3000 IOPS, 125 MiB/s, the defaults)
3. **Size:** `2` GiB
4. **Availability Zone:** **`ap-south-1a`** (it must be the **same AZ** as the instance)
5. **Tags:** `Name` = `mybank-data`
6. **Create volume**. Wait for the state `available`.
7. Select it -> **Actions -> Attach volume**.
8. **Instance:** `mybank-ebs-lab`, **Device name:** `/dev/sdf`
9. **Attach volume**. The state becomes `in-use`.

---

## Part 3 - Format and mount the volume

Connect to `mybank-ebs-lab` with **EC2 Instance Connect**.

```bash
lsblk
```

**Expected output** (similar):

```
NAME          MAJ:MIN RM SIZE RO TYPE MOUNTPOINTS
nvme0n1       259:0    0   8G  0 disk
|-nvme0n1p1   259:1    0   8G  0 part /
...
nvme1n1       259:4    0   2G  0 disk
```

(Your real `lsblk` output may draw the tree with line characters. The layout is the same.)

> **Why `nvme1n1` and not `sdf`?** On Nitro instances, EBS volumes appear as **NVMe** devices. `/dev/sdf` is just the name you gave in the console.

Create a file system, mount it and write some data:

```bash
sudo mkfs -t xfs /dev/nvme1n1
sudo mkdir -p /data
sudo mount /dev/nvme1n1 /data
echo "MyBank statement for customer 1001" | sudo tee /data/statement-1001.txt
df -h /data
```

**Expected output** (last lines):

```
Filesystem      Size  Used Avail Use% Mounted on
/dev/nvme1n1    2.0G   47M  1.9G   3% /data
```

> **Warning:** `mkfs` **erases** the volume. Only run it on a **new, empty** volume.

---

## Part 4 - Make the mount survive a reboot

A manual `mount` is forgotten after a reboot. Add it to `/etc/fstab` using the volume's **UUID**. (Device names like `nvme1n1` can change between boots.)

```bash
UUID=$(sudo blkid -s UUID -o value /dev/nvme1n1)
echo "UUID=$UUID  /data  xfs  defaults,nofail  0  2" | sudo tee -a /etc/fstab
sudo umount /data
sudo mount -a
df -h /data
```

`df` shows `/data` mounted again. The `nofail` option means the instance still boots even if this volume is missing.

**Test it:** in the console, **Reboot** the instance, reconnect, and run `cat /data/statement-1001.txt`. The file is there.

---

## Part 5 - Grow the volume from 2 GiB to 4 GiB while it's in use

1. **Volumes** -> select `mybank-data` -> **Actions -> Modify volume**.
2. **Size:** `4` -> **Modify** -> confirm.
3. The volume state shows `in-use - modifying`, then `optimizing`. You can continue as soon as it says `optimizing`.

Back in the instance:

```bash
lsblk /dev/nvme1n1
df -h /data
```

`lsblk` shows the **disk** is now **4G**, but `df` still shows a **2.0G** file system. The OS doesn't grow the file system by itself.

Grow the XFS file system (we formatted the whole disk without a partition, so there's no partition step):

```bash
sudo xfs_growfs -d /data
df -h /data
```

**Expected output:**

```
Filesystem      Size  Used Avail Use% Mounted on
/dev/nvme1n1    4.0G   62M  3.9G   2% /data
```

The volume grew **with no downtime**. The data is still there.

> **Note:** for a **root** volume (which has a partition), you first run `sudo growpart /dev/nvme0n1 1`, and then grow the file system. Remember: you can **grow** a volume, but you can **never shrink** it.

---

## Part 6 - Snapshot and restore in another AZ

### 6.1 Take a snapshot

1. **Volumes** -> select `mybank-data` -> **Actions -> Create snapshot**.
2. **Description:** `mybank-data backup`
3. **Create snapshot**. Under **Snapshots**, wait for the status **Completed**.

### 6.2 Try the one-AZ rule

1. **Volumes -> Create volume**.
2. Choose **Snapshot ID:** the `mybank-data backup` snapshot.
3. **Availability Zone:** **`ap-south-1b`** (a **different** AZ)
4. **Tags:** `Name` = `mybank-data-restored-1b` -> **Create volume**.
5. Select the new volume -> **Actions -> Attach volume**, and open the **Instance** list.

**Expected result:** `mybank-ebs-lab` is **not in the list**. It's in ap-south-1a, and the volume is in ap-south-1b.

> **Teaching point:** EBS volumes are **AZ-locked**. **Snapshots** are **Regional**, so they're the way to move data to another AZ. (To move to another Region, **copy** the snapshot first.)

---

## Part 7 - Cleanup

1. In the instance, remove the fstab line, to avoid confusion if you keep the instance:

```bash
sudo umount /data
sudo sed -i '/\/data/d' /etc/fstab
```

2. **Volumes** -> select `mybank-data` -> **Actions -> Detach volume**.
3. **Volumes** -> delete `mybank-data` and `mybank-data-restored-1b`.
4. **Snapshots** -> delete `mybank-data backup`.
5. **Instances** -> terminate `mybank-ebs-lab`.
6. Check **Volumes** one last time: nothing in the `available` state should be left.

---

## What you proved

- A new EBS volume must be **formatted** and **mounted** in the OS before you can use it.
- Use the **UUID** in `/etc/fstab`, plus `nofail`, for mounts that survive reboots safely.
- **Elastic Volumes** grow a disk **online**, and then you grow the file system.
- EBS volumes are **tied to one AZ**. **Snapshots** let you restore anywhere in the Region.

Next: [Interview questions](../interview-questions.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
