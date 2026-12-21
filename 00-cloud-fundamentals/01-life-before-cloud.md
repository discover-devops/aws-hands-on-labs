# 1. Life Before Cloud Computing (On-Premises IT)

[Back to Cloud Fundamentals](README.md) | [Next: What is cloud computing](02-what-is-cloud-computing.md)

---

## Context

Think of any Indian company 15 years ago that wanted to launch a website or an app. It might be a bank, an online shop or a ticket-booking site.

There was no "cloud". If you needed a server, you had to **buy it, keep it and look after it yourself**. This is called **on-premises** (or "on-prem") IT: the servers sit in your own building or in a data center you rent space in.

---

## How you got one new server

![On-premises vs cloud](diagrams/01-on-premises-vs-cloud.drawio.svg)

| Step | What happens | Time |
|---|---|---|
| 1. Ask for budget | Write a proposal, get approval from finance | 1 to 3 weeks |
| 2. Order from vendor | Get quotes from Dell, HP, IBM, raise a purchase order | 1 week |
| 3. Wait for delivery | The hardware is shipped to you | 1 to 4 weeks |
| 4. Rack, power, cabling | Install it in the data center, connect power, cooling and network | Days |
| 5. Install OS and app | Install the OS, patch it, install the software | Days |

**Total: 4 to 12 weeks for ONE server.** And you pay the full price **before** you earn anything from it.

---

## The problems with on-premises

### Problem 1: Big money up front (CapEx)

You pay for servers, storage, network switches, the data center space, power, cooling and security guards **on day one**. This is called **Capital Expenditure (CapEx)**. If the project fails, the money is already spent.

### Problem 2: You must guess your capacity

This is the biggest problem. Look at this picture.

![Capacity problem](diagrams/02-capacity-problem.drawio.svg)

You must decide **today** how many servers you will need for the next 3 to 5 years.

- **Guess too low:** on your busiest day the site is slow or down, and customers leave.
- **Guess too high:** most of the year the servers sit idle, and that is wasted money.

**Real-world example: sale days and Tatkal bookings.**
An e-commerce site gets 10 to 20 times its normal traffic during a festival sale. A train-booking site gets a huge rush at exactly 10 AM when Tatkal booking opens. On-premises, you must buy enough servers for that **one peak**, and those servers sit almost empty for the rest of the year.

### Problem 3: Slow to change

A new idea needs new servers, and new servers need weeks. By the time the hardware arrives, the business opportunity may be gone.

### Problem 4: You run everything yourself

You need people for hardware repair, power backup, cooling, physical security, network cabling, OS patching and disaster recovery. None of this is your actual business.

### Problem 5: Hard to go global

To serve users in the US or Europe with low latency, you need servers **there**. That means a new data center in another country. That is months of work and a lot of money.

### Problem 6: Low utilization

Most companies ran **one application per physical server** to keep apps separate. Many of those servers used only about 10 to 20 percent of their CPU. The rest of the machine was wasted. (We fix this with **virtualization**, in topic 3.)

---

## Summary

| On-premises problem | What it means |
|---|---|
| CapEx | Pay a big amount before you earn |
| Capacity guessing | Too few servers means lost customers. Too many means wasted money. |
| Slow | Weeks to get a server |
| Heavy operations | You run power, cooling, hardware and security yourself |
| Hard to go global | New country = new data center |
| Low utilization | Servers sit mostly idle |

**Real-world example: Netflix.** In 2008, Netflix had a major database corruption in its own data center and could not ship DVDs for about three days. After that, Netflix decided to move to AWS. It finished the move to the cloud in 2016.

---

[Next: What is cloud computing](02-what-is-cloud-computing.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
