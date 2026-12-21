# 2. EC2 Instance Types: How to Read Names and Pick the Right One

[Back to EC2](README.md) | [Previous: EC2 and lifecycle](01-what-is-ec2-and-lifecycle.md) | [Next: AMIs](03-amis.md)

---

## Context

AWS has hundreds of instance types. They look confusing, but the names follow a simple pattern. Once you can read the name, you know roughly what the machine is.

---

## Reading an instance type name

![Instance type naming](diagrams/03-instance-type-naming.drawio.svg)

Take `m7g.large`:

| Part | Value | Meaning |
|---|---|---|
| **Family** | `m` | General purpose |
| **Generation** | `7` | 7th generation. Higher = newer, and usually better price-performance. |
| **Processor / options** | `g` | AWS **Graviton** (Arm) processor |
| **Size** | `large` | How big within the family |

More option letters you will see after the generation number:

| Letter | Meaning | Example |
|---|---|---|
| `g` | AWS Graviton (Arm-based) | `c7g` |
| `a` | AMD processor | `m7a` |
| `i` | Intel processor | `m7i` |
| `d` | Local NVMe **instance store** disk included | `m7gd` |
| `n` | Extra network bandwidth | `c7gn` |
| `e` | Extra memory or storage | `r7iz`, `x2iedn` |

### Sizes

`nano`, `micro`, `small`, `medium`, `large`, `xlarge`, `2xlarge`, `4xlarge`, ... and `metal` (the whole physical server, no hypervisor in between).

**Rule of thumb:** each step up (`large` -> `xlarge` -> `2xlarge`) roughly **doubles** the vCPUs, the RAM and the price.

---

## Instance families

| Family | Optimized for | Real-world use |
|---|---|---|
| **T** (`t3`, `t4g`) | **Burstable** general purpose | Labs, dev servers, small websites, low-traffic apps |
| **M** (`m7g`, `m7i`) | General purpose, balanced | App servers, small and medium databases, backends |
| **C** (`c7g`, `c7i`) | **Compute** (more CPU per GB of RAM) | Video encoding, gaming servers, high-traffic APIs, batch processing |
| **R / X** (`r7g`, `x2idn`) | **Memory** (more RAM per CPU) | Databases, Redis caches, in-memory analytics, SAP HANA |
| **I / D** (`i4i`, `d3`) | **Storage** (fast local disks) | NoSQL databases like Cassandra, search engines, data warehouses |
| **G / P** (`g6`, `p5`) | **Accelerated computing** (GPUs) | AI training and inference, video rendering |
| **Inf / Trn** | AWS AI chips (Inferentia, Trainium) | Low-cost AI inference and training |

**Real-world example:** A video streaming company may use **C** instances to encode videos into many resolutions, **R** instances for its recommendation cache, and **G** instances for AI features, all for the same product.

---

## Burstable instances (T family)

T instances give you a **baseline** CPU level (for example 10 or 20 percent), and earn **CPU credits** while they're below the baseline. When load jumps, they spend credits to **burst** above the baseline.

- **Standard mode:** when credits run out, the CPU is held at the baseline. The app gets slow.
- **Unlimited mode** (the default for T3 and T4g): it can keep bursting, but you **pay extra** for the extra CPU.

**Good for:** workloads that are mostly idle with short spikes, like labs, dev boxes and small websites.
**Bad for:** steady high CPU (use M or C instead).

---

## Graviton (Arm) instances

AWS designs its own **Graviton** processors (the `g` in the name). They usually give **better price-performance** than similar x86 instances, and use less energy.

- Works great for Linux, containers, Java, Python, Node.js, Go and most open-source software.
- Check that your software (or Docker image) supports the **arm64** architecture before switching.

---

## How to choose

1. Start with **general purpose** (M, or T for small and spiky workloads).
2. **Measure** CPU and memory in CloudWatch.
3. If CPU is always high and memory is low, move to **C**. If memory is high, move to **R**.
4. Use **AWS Compute Optimizer** for right-sizing recommendations based on real usage.
5. Prefer the **newest generation** you can, for better price-performance.

You can **change the instance type** later: stop the instance, choose **Actions -> Instance settings -> Change instance type**, then start it again. (This is vertical scaling.)

---

[Previous: EC2 and lifecycle](01-what-is-ec2-and-lifecycle.md) | [Next: AMIs](03-amis.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
