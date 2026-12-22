# t7

t7 is your own platform for building and running your projects, with Claude working inside it. It runs on a server you own and you open it from any browser on your own devices, through your private Tailscale network.

## Install

On a fresh Ubuntu 26.04 server (4 GB memory, 40 GB disk), signed in over SSH or the server's web console as your normal user (not root), paste this one line:

```bash
curl -fsSL https://raw.githubusercontent.com/t7os/install/main/start.sh | bash
```

It downloads t7 and sets it up in four stages, each checked before the next:

1. **Download and tools**: Docker, Node.js, Tailscale and Claude Code.
2. **Sign-ins**: Claude and Tailscale each show a link. Open it on your phone or PC and approve. Claude then shows a key: copy it and paste it in.
3. **Web address and settings**: t7's web address (such as t7.example.com), how certificates are made (Cloudflare, or your own), the server's name and admin access. Every question shows a default: press Enter to take it.
4. **Start t7**: everything starts and is checked, then it shows the address to open.

**You need:** a Claude plan (Pro or Max), a free Tailscale account (with Tailscale on your phone or PC), and a domain (on Cloudflare is easiest). While t7 is private, the starter shows a line to send to whoever gave you t7. Send it, wait until they say it's added, then press Enter.

**If it stops:** each stage says what went wrong and what to do. Press Enter to try again, or paste `t7-install` later to carry on where it stopped. Ctrl+C always stops it.

**Downloads stall?** Some networks (such as Hyper-V's Default Switch) drop big packets. The install spots this and offers to lower the packet size, never so low that Tailscale stops working.

## Prepare a server for someone else

Signed in as the user they will use, paste:

```bash
curl -fsSL https://raw.githubusercontent.com/t7os/install/main/start.sh | bash -s -- prepare
```

It downloads and builds everything with no accounts, and starts nothing. Later, sign in together and type `t7-install`: only their sign-ins, the web address and settings, and the start are left (a few minutes). They change the server password with `passwd`. The download key belongs to the server, so it stays.
