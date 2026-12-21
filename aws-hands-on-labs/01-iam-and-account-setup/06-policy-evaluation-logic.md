# 6. Policy Evaluation Logic: How AWS Decides Allow or Deny

[Back to IAM module](README.md) | [Previous: IAM roles](05-iam-roles.md) | [Next: Identity Center](07-identity-center-vs-iam-users.md)

---

## The three rules

Every request to AWS (a console click, a CLI command, an API call) is checked against the policies. Remember three rules, in this order:

1. **By default, everything is denied.** This is called an **implicit deny**.
2. **An explicit `Allow`** in a policy overrides the default deny.
3. **An explicit `Deny`** in any policy **always wins**, even if another policy allows it.

![Policy evaluation](diagrams/05-policy-evaluation.drawio.svg)

---

## Examples

| Situation | Result | Why |
|---|---|---|
| New user, no policies attached, tries to list S3 buckets | **Denied** | Implicit deny: nothing allows it |
| User has `AmazonS3ReadOnlyAccess` and lists buckets | **Allowed** | An explicit allow exists |
| User has `AdministratorAccess`, plus a policy that denies `ec2:TerminateInstances` | **Denied** for terminate, allowed for everything else | Explicit deny beats allow |
| A user is in two groups: one allows `s3:*`, the other denies `s3:DeleteBucket` | Can do everything in S3 **except** delete buckets | Explicit deny wins |

**Real-world example:** A company gives developers broad power in the dev account, but adds an explicit **Deny** on deleting CloudTrail logs and on leaving the organization. Even an "admin" developer can't turn off the audit trail.

---

## When more policy types are involved

Inside one account, the main types combine like this:

| Combination | Result |
|---|---|
| **Identity-based + resource-based** policy (for example a user policy and an S3 bucket policy) | **Union**: allowed if **either** one allows it (and no explicit deny) |
| **Identity-based + permissions boundary** | **Intersection**: allowed only if **both** allow it |
| **Identity-based + SCP / RCP** (AWS Organizations) | **Intersection**: the action must be allowed by all of them |

In every case, **an explicit deny anywhere overrides any allow.**

Don't worry about permissions boundaries, SCPs and RCPs for now. Just remember:

> **Deny wins. Then allow. Otherwise denied.**

---

## Tools to test policies

- **IAM Policy Simulator:** test "would this user be allowed to do X?" without actually doing it.
- **IAM Access Analyzer:** finds resources shared outside your account, and can check your policies for problems.
- **CloudTrail:** shows every API call, who made it, and whether it was denied (`AccessDenied` errors).

---

[Previous: IAM roles](05-iam-roles.md) | [Next: Identity Center](07-identity-center-vs-iam-users.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
