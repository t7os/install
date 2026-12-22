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
3. **Web address and settings**: your domain, how certificates are made (Cloudflare, or your own), the server's name and admin access. Every question shows a default: press Enter to take it.
4. **Start t7**: everything starts and is checked, then it shows the address to open.

**You need:** a Claude plan (Pro or Max), a free Tailscale account (with Tailscale on your phone or PC), and a domain (on Cloudflare is easiest). While t7 is private, the starter shows a line to send to whoever gave you t7. Send it, wait until they say it's added, then press Enter.

**If it stops:** each stage says what went wrong and what to do. Press Enter to try again, or paste `t7-install` later to carry on where it stopped. Ctrl+C always stops it.
