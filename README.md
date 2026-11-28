# 📜 Munshi (मुंशी)

> **Zero-GUI, Zero-Dependency Status Tracker.**  
> Built into a single Windows batch file. Your status is the filename. The history is hidden inside the file.

---

```text
  MUNSHI // STATUS TRACKER ─────────────────────────────── [Forest]
  FILE: submitted.bat      STATUS: + Logged: submitted
  ──────────────────────────────────────────────────────────────────
  UPDATE LOG

  ├─[2026.11.20 14:15]──(  2d)── draft
  │   :: note: received RFP specs from procurement
  ├─[2026.11.22 09:30]──(  6d)── reviewing
  ┖─▶[2026.11.28 10:00]──[ 4h ago ]── submitted  ◀◀◀
      :: note: sent signed bundle ref #9042

  ──────────────────────────────────────────────────────────────────
  [N] Add Note   [T] Theme   [C] Copy Log   [U] Undo   [R] New Tracker   [X] Close
```

---

## 💡 The Idea

Opening an Excel spreadsheet, a Jira ticket, or Notion just to log a single status update is friction you don't need.

**Munshi turns Windows Explorer into your UI:**
1. Select the file in File Explorer and press **`F2`**.
2. Rename it to your new status (e.g. `submitted.bat`, `under-review.bat`, `closed.bat`).
3. Double-click it.

Munshi records the timestamp, calculates elapsed durations, and updates the timeline—**without creating any auxiliary `.log`, `.txt`, `.json`, or database files.**

---

## 🪄 How It Works (The Secret Pocket)

Munshi stores its entire audit history and theme configuration using **NTFS Alternate Data Streams (ADS)**:

* `munshi.bat` (Default stream `:$DATA`) contains the executable script.
* `munshi.bat:tenderlog` contains the timestamped history and notes.
* `munshi.bat:theme` remembers your active color palette.

When viewed in Windows Explorer, **Munshi is always just one single, self-contained `.bat` file.**

---

## ⚡ Features

* 🏷️ **F2 Rename Workflow:** Explorer filename is the current status.
* ⏱️ **Historical Durations & Active Age:** Automatically shows how long past states lasted (`(2d)`, `(6h)`, `(24m)`) and how long the current status has been sitting (`[4h ago]`).
* 📝 **One-Line Notes (`[N]`):** Append annotations directly to any stage without extra files.
* 📋 **Copy to Clipboard (`[C]`):** Instantly copy your entire audit log for status emails or Slack chats.
* ⏪ **Undo (`[U]`):** Accidentally logged a typo? Undo pops the last entry off the timeline.
* 🐣 **Self-Replicating (`[R]`):** Spawn a fresh, zero-history tracker right in the same folder for a new project or tender.
* 🎨 **Cascade Waterfall Themes (`[T]`):** 4 custom-crafted 24-bit TrueColor themes with a cinematic 35ms line-by-line reveal animation:
  * **Forest** (Mint aqua & fern)
  * **Blood** (Crimson dark & salmon)
  * **Viz** (Monokai electric cyan & lime)
  * **Dawn** (Ryu terra cotta & warm ochre)

---

## 🚀 Quick Start

1. Download [`munshi.bat`](munshi.bat) and place it in any folder on an NTFS drive.
2. Rename it to whatever status you want to start tracking:
   ```text
   draft.bat
   ```
3. Double-click to open. That's it!

---

## ⌨️ Keyboard Shortcuts

| Key | Action | Description |
|---|---|---|
| **`N`** | **Add Note** | Attaches a quick contextual bullet point to the active status |
| **`T`** | **Cycle Theme** | Cycles through Forest, Blood, Viz, and Dawn with a cascade animation |
| **`C`** | **Copy Log** | Copies the full formatted timeline to your Windows clipboard |
| **`U`** | **Undo** | Removes the most recent status entry |
| **`R`** | **New Tracker** | Prompts for a name and creates a clean copy in the same directory |
| **`X`** | **Close** | Exits the window |

---

## ⚠️ Requirements & Notes

* **OS:** Windows 10 or 11 (requires native ANSI console support for colors).
* **Filesystem:** Must run on an **NTFS** drive (standard for internal Windows drives). *Copying across non-NTFS media like FAT32 USB sticks or standard zip archives may strip Alternate Data Streams.*

---

## 📄 License

[MIT](LICENSE) © 2026
