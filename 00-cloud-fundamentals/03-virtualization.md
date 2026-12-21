# 3. Virtualization: The Technology Behind the Cloud

[Back to Cloud Fundamentals](README.md) | [Previous: What is cloud computing](02-what-is-cloud-computing.md) | [Next: IaaS, PaaS, SaaS](04-service-models-iaas-paas-saas.md)

---

## Context

In topic 1 we saw that companies ran **one app per physical server**, and most servers used only 10 to 20 percent of their CPU.

How does AWS give **millions of customers** their own "servers" in minutes, without buying a new machine for each one?
The answer is **virtualization**.

---

## What is virtualization?

> **Virtualization is creating many virtual computers (Virtual Machines, or VMs) on one physical computer.**

Each VM has its own CPU, memory, disk and network card. It runs its own operating system and thinks it is a real machine. But underneath, many VMs share **one physical server**.

![Virtualization before and after](diagrams/04-virtualization.drawio.svg)

| Before virtualization | After virtualization |
|---|---|
| 1 physical server = 1 app | 1 physical server = many VMs = many apps |
| Server mostly idle (10 to 20 percent used) | Server well used (60 to 80 percent) |
| New app = buy a new server (weeks) | New app = create a new VM (minutes) |
| One app crash can need a full server rebuild | VMs are isolated. One VM crashing does not affect the others. |

**Key word:** the software that creates and runs the VMs is called the **hypervisor**.

---

## What does a hypervisor do?

- Splits the physical CPU, memory, disk and network among the VMs
- Keeps the VMs **isolated** from each other (one VM cannot see another VM's memory)
- Starts, stops and moves VMs

**Connection to AWS:** every **EC2 instance is a VM**. When you click "Launch instance", AWS asks its hypervisor to create a new VM on one of its physical hosts.

---

## Types of hypervisors

![Hypervisor types](diagrams/05-hypervisor-types.drawio.svg)

| | **Type 1: bare metal** | **Type 2: hosted** |
|---|---|---|
| Runs on | Directly on the hardware | As an app on top of a normal OS |
| Speed | Fast, very little overhead | Slower, because there is an extra OS layer |
| Used for | Data centers and cloud providers | Laptops, learning, testing |
| Examples | VMware ESXi, Microsoft Hyper-V, KVM, Xen, **AWS Nitro** | Oracle VirtualBox, VMware Workstation |

**About AWS:** Older EC2 instances ran on the **Xen** hypervisor. Modern EC2 instances run on the **AWS Nitro System**, a lightweight hypervisor (based on KVM) plus dedicated hardware cards that handle networking, storage and security. This gives almost bare-metal performance.

---

## Types of virtualization

Virtualization is not only about servers. You can virtualize many things.

| Type | What is virtualized | Example |
|---|---|---|
| **Server virtualization** | One physical server becomes many VMs | EC2 instances |
| **Storage virtualization** | Many physical disks appear as one big pool, and you get virtual disks from it | EBS volumes, S3 |
| **Network virtualization** | Networks are created in software, not with cables | VPC, subnets, security groups |
| **Desktop virtualization** | Your desktop runs in a data center and you see it remotely | Amazon WorkSpaces |
| **Application virtualization** | An app runs in an isolated package, separate from the OS | App streaming tools |
| **OS-level virtualization (containers)** | Many isolated apps share one OS kernel | Docker, Amazon ECS, Amazon EKS |

### Server virtualization techniques (good to know)

| Technique | Simple meaning |
|---|---|
| **Full virtualization** | The guest OS is not changed. The hypervisor fully imitates the hardware. |
| **Para-virtualization** | The guest OS is modified to talk to the hypervisor directly. It is faster. (Older Xen-based EC2 used this.) |
| **Hardware-assisted virtualization** | The CPU itself helps (Intel VT-x, AMD-V). This is the standard today. |

---

## Virtual machines vs containers

Containers are a lighter form of virtualization. You will see them again in Docker and Kubernetes.

![VM vs container](diagrams/06-vm-vs-container.drawio.svg)

| | **Virtual machine** | **Container** |
|---|---|---|
| What is shared | Only the hardware | The hardware **and** the host OS kernel |
| Has its own full OS? | Yes | No, only the app and its libraries |
| Size | Gigabytes | Megabytes |
| Start time | Minutes | Seconds |
| Isolation | Very strong | Good, but weaker than a VM |
| AWS examples | EC2 | ECS, EKS, Fargate |

**Real-world example:** Big streaming and food-delivery apps run hundreds of microservices. Each microservice runs in containers, because containers start in seconds. That is perfect when traffic jumps suddenly, for example at lunch and dinner time.

---

## Summary

- Virtualization = many virtual machines on one physical machine.
- The **hypervisor** makes it possible. Type 1 runs on the hardware, Type 2 runs on an OS.
- **Every EC2 instance is a VM** running on the AWS Nitro hypervisor.
- Containers are lighter: they share the OS kernel.
- Without virtualization, there would be no cloud as we know it.

---

[Previous: What is cloud computing](02-what-is-cloud-computing.md) | [Next: IaaS, PaaS, SaaS](04-service-models-iaas-paas-saas.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
