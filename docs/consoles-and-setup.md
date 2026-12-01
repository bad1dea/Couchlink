# Consoles and setup

## Before you start

On the PS5:

- **Settings › System › Remote Play › Enable Remote Play.**
- To wake it from rest mode, also turn on **Settings › System › Power Saving › Features Available in Rest Mode › Stay Connected to the Internet** and **Enable Turning On PS5 from Network**.

Put the phone and PS5 on the same network. Allow **Local Network** access when Couchlink asks for it.

## Adding a console

Tap **+** on the console list.

1. **Console:** Couchlink looks for PS5s on your Wi-Fi and lists them. It searches each address on your subnet directly, so it doesn't need Apple's multicast permission. If yours doesn't appear, use **Enter IP address manually**.
2. **PSN account:** tap **Sign in to PSN** to fill in your account ID. Signing in only looks up the ID the PS5 needs for linking. Your password and login aren't stored.
   - If your passkey or password manager doesn't work in the sign-in window, use **Passkey or password manager not working? Use Safari**. Sign in there, copy the URL of the blank or error page you land on, and paste it back into Couchlink. The code in that URL only works once and expires after a few minutes.
3. **Link code:** on the PS5, open **Settings › System › Remote Play › Link Device** and enter the PIN it shows. Tap **Link**.

Linking the same console again replaces its old keys.

## Jailbroken PS5 without PSN

A PS5 links with an account ID. Signing in to PSN only looks that ID up, so a console with no PSN account can link too, as in chiaki-ng:

1. On the PS5, activate the user offline with an account ID, using an offline account activation tool on the jailbroken console. If you don't have an ID yet, tap **No PSN: make an offline ID** in Couchlink first and activate that number.
2. In Couchlink, enter the same ID under **Account ID**. Base64 (`AbCdEfGhIjk=`), the decimal number, or hex starting with `0x` all work. Couchlink shows the ID in all three forms so you can compare it with what the console shows.
3. Turn on Remote Play on the PS5, open **Link Device**, enter the PIN and tap **Link**.

Add a **Remote address** on the same screen to use the console away from home as well (see below).

## The console list

Each console shows its status:

- **Ready**, or the name of the game that's running.
- **Rest mode** (orange moon). Tap **Wake**, and Couchlink connects as soon as the console is up.
- **Not found** when it isn't answering. It has a **Wake** button too, in case the console is resting but its status can't get through. While waking, it shows **Waking…**.

Wake keeps sending the wake signal, to the console's local IP and its remote address, for up to 45 seconds or until the console is ready. One lost packet no longer means a failed wake. To send a wake from any status, swipe left on a console and tap **Wake**, or long-press it and tap **Send wake**.

Couchlink follows a console if its IP address changes on your network, and reconnecting always uses its current address.

**With a controller:** the d-pad or left stick moves between consoles, and ✕ (or A) wakes or plays the selected one. The Play and Wake buttons show which button to press.

Swipe left on a console for **Settings** and **Remove**, or long-press it for the same options.

## Per-console settings

Open a console's settings (swipe left › **Settings**, or long-press › **Console settings**) and turn on **Home settings** to give it its own video and network settings: resolution, frame rate, bitrate, codec, HDR, network smoothing and Takion v20. This helps when one PS5 is on Ethernet and another on Wi-Fi.

- Home settings start as a copy of your shared settings, so turning them on changes nothing until you edit them.
- Display and controller settings are always shared.
- While you play that console, changes to video and network settings in the stream menu are saved to it.

### Away settings

Turn on **Away settings** in the same place for separate video and network settings when the console is played through its remote address. They start lighter than at home (720p, up to 15 Mbps, H.265, network smoothing on). With them off, away uses the home settings. While you play away, stream menu changes to video and network settings are saved to the away settings, and Auto bitrate learns away (including on mobile data) apart from home.

## Playing away from home

Couchlink doesn't use PSN's internet play. Instead, each console can have a **Remote address** in its console settings: your home's public IP or a dynamic DNS name.

- When the console isn't found on the local network, Play uses the remote address, and Wake goes to both the remote and local address. The console list shows it with a globe icon, and the console's Ready/Standby status is checked over it too.
- Your router must forward **TCP 9295** and **UDP 9295, 9296, 9297 and 9302** to the PS5. Give the PS5 a reserved local IP so the forwarding keeps pointing at it.
- IPv4 only.
- Remote addresses are removed from shared diagnostics reports.

- **Test remote address** in the console's settings tries the status port (UDP 9302) and the session port (TCP 9295) at that address. Test from mobile data: many routers don't loop their own public address back to the home network.
- **Use this network's public IP** fills in your home's public IP while you're at home. If it later changes, Couchlink notices when you open it at home and offers to update it.
- **No port forwards with Tailscale or Headscale:** if a machine at home routes the PS5's address onto your tailnet, enter the PS5's local IP as the remote address. On mobile data the console then counts as away, so the away settings apply.

Away from home your connection is usually slower and less steady, so a lower bitrate, [Auto bitrate](connection.md#auto-bitrate) and [network smoothing](connection.md#smooth-network-hiccups) help.

## Shortcuts and Siri

**Play console** is in the Shortcuts app: it opens Couchlink, wakes the console if it's resting and starts playing. Say "Play Couchlink" to Siri, or put it on the Home Screen or the Action button. Leave the console empty for the first one.

## iCloud sync

With **Settings › Sync with iCloud** on (the default), linked consoles and settings sync to your other iPhones and iPads on the same iCloud account, so a new device or a reinstall needs no linking. The link keys go to iCloud with them. Removing a console removes it everywhere. The app has to be signed with the iCloud capability (key-value storage) for this to work; without it nothing syncs and everything else works as before.
