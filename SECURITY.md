# Security Policy

Burrow runs the shell and the programs that you choose. It also reads and writes the clipboard. For this reason, security problems matter. Thank you for helping to keep Burrow safe.

## Supported versions

Burrow is a preview. Only the latest code has support.

| Version | Supported |
|---|---|
| `main` branch (the source that `makepkg` builds) | Yes |
| Older commits and older installed builds | No. Run `git pull` and build again. |

Fixes go into `main`. There are no separate release branches yet.

## Report a vulnerability

**Do not open a public issue for a security problem.** Report it in private:

1. Open the **Security** tab of the repository.
2. Choose **Report a vulnerability**.
3. Describe what you found. Only the maintainer can see the report.

These details help:

- what the problem affects (for example the clipboard, escape sequences, the configuration file or a patch)
- the steps to reproduce the problem, or a short proof of concept
- what an attacker can do, and what the attacker needs first (for example a local account, a malicious program or malicious file output)
- your build (the commit that `git log -1` shows in the folder where you built Burrow) and your Linux distribution

A partial report is acceptable. Send what you have. Add more later.

## What to expect

Volunteers maintain Burrow. These times are goals. They are not guarantees.

- A first reply in **7 days**.
- A status update in **14 days**. It says if we confirm the problem and how serious we think it is.
- A fix for a serious problem as soon as we can make it safely. A smaller problem can wait for the next round of work.
- Credit in the fix notes, if you want it. Say so in your report. You can also ask to stay anonymous.

There is no bug bounty.

Give us reasonable time to fix a problem before you tell other people. We tell you what happens. We tell you when it is safe to publish.

## What counts

These parts handle data from outside the terminal. Reports about them are very welcome:

- Output of a program that makes the terminal read, write or run something that it must not. This includes escape sequences and the handling of the clipboard, the title and hyperlinks.
- The **settings** in `~/.config/cosmic/dev.lapinux.Terminal`. For example, the command or the working directory of a profile reaches files that it must not reach.
- The **patches** in `packaging/lapin-ux-terminal/`. For example, a change that weakens a protection of COSMIC Terminal. Also, a change that lets pasted text run without the paste window inside a Lapin session.
- The **package build**. For example, a way to make `makepkg` run or publish something other than the pinned COSMIC Terminal commit and these patches.

## What does not count

- Problems in the software that Burrow is built on. These are COSMIC Terminal, libcosmic, the terminal library of Alacritty, their Rust crates and your shell. Report them to their own projects. If Burrow makes the problem worse, also tell us.
- Problems that need full administrator (root) access first.
- Missing hardening with no way to attack it.
- Everyday bugs, crashes and display problems that are not a security risk. Use the [issue tracker](https://github.com/znraznra/burrow/issues) for these.

## Good faith

You can look for problems if you follow this policy:

- Test only on your own machines.
- Do not touch the data of other people.
- Do not disturb the use of other people.
- Report in private.

We treat this as help. We do not treat it as an attack. We do not take action against you.

## Stay safe in the preview

- Build and install only from this repository.
- Keep your system up to date.
- Do not paste commands from people that you do not trust into any terminal.
