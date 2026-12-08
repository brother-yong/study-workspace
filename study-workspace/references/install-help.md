# Install help for students who have never installed software like this

Read this to the student one program at a time. Assume they have never used a terminal and do not
know what Python or PowerShell are. Give the short numbered list for ONE program, wait until they
say "done", then give the next. Never paste the whole file at them.

Describe the workspace folder in words ("the Uni Workspace folder in your Documents"), not as a
raw path. Tell them up front that after the installs and one restart, you will ask a few quick
questions about their course and then build everything.

## What to say first (plain words)

"Before I build your workspace, your computer needs two free programs from big, trusted
companies. They work in the background: you will never have to open them yourself.

- **Python** (from the Python Software Foundation) runs the setup.
- **PowerShell 7** (from Microsoft) runs the workspace's checking tools.

I checked and you are missing: <list>. I will walk you through it. It takes about 5 minutes each."

Then work out their computer type from your environment (Windows or Mac) and use the matching
section. On a Mac with PowerShell missing, ask the chip question (below) in this same first
message, so the PowerShell step needs no extra round trip.

---

## Windows

### Python

Option A, the easiest (Microsoft Store):

1. Click the Start button (the Windows logo, bottom left), type **Microsoft Store**, and open it.
2. In the Store's search bar at the top, type **Python install manager**.
3. Open the result named **Python install manager** made by the **Python Software Foundation**.
   Ignore anything made by anyone else.
4. Click **Get** (or **Install**) and wait until it says it is installed.
5. Tell me "done".

Option B (from the website), if the Store does not work on their computer:

1. Open **python.org/downloads** in a web browser.
2. Click the big yellow **Download** button for Windows and open the file when it finishes.
3. Follow the installer, clicking **Yes** or **Next** until it finishes. If it asks whether to add
   Python to your PATH (a list of places your computer looks for programs), say **Yes**.
4. Tell me "done".

### PowerShell 7

Option A (Microsoft Store):

1. Open the **Microsoft Store** again and search **PowerShell**.
2. Open the result named **PowerShell** made by **Microsoft Corporation** (not "PowerShell
   Preview", and nothing from another publisher).
3. Click **Get** (or **Install**) and wait until it finishes.
4. Tell me "done".

Option B (I install it for you): I can run Microsoft's own install command,
`winget install --id Microsoft.PowerShell --source winget`, which downloads PowerShell from
Microsoft. Only do this if the student says yes to that exact offer. Windows may show a
**"Do you want to allow this app to make changes?"** box: tell them to click **Yes**.

---

## Mac

### Which chip does your Mac have?

"Click the Apple logo at the top left of your screen,
then **About This Mac**. Next to **Chip** it says **Apple M-something**, or next to **Processor**
it says **Intel**. Which one is it?"

### Python

Checking for Python on a Mac can make a box pop up saying the `python3` command needs the
**command line developer tools**. If the student sees it: "Click **Install**, then **Agree**, and
wait (it can take 10 minutes). That installs Python too." After it finishes, recheck; if
`python3 --version` now starts with `Python 3`, skip the steps below.

Otherwise:

1. Open **python.org/downloads** in a web browser.
2. Click the big yellow **Download Python 3...** button for macOS.
3. Open the downloaded file (it ends in `.pkg`, usually in your Downloads folder).
4. Click **Continue** through each screen, then **Install**. Type your Mac login password when it
   asks (that is your own password for the computer, which I never see).
5. When it finishes, a folder window may open with a file called "Install Certificates". You do
   not need it: just close that window. Click **Close** on the installer. Tell me "done".

### PowerShell 7

1. Open **github.com/PowerShell/PowerShell/releases/latest** in a web browser. (This is
   Microsoft's own official download page; GitHub is where Microsoft publishes it.)
2. Scroll down to the list called **Assets**. You may need to click "Show all assets".
3. Click exactly one file, depending on your chip:
   - **Apple M chip:** the name starts with `powershell-` and ends with **`-osx-arm64.pkg`**
   - **Intel:** the name starts with `powershell-` and ends with **`-osx-x64.pkg`**
   Ignore any file with **lts**, **preview** or **.tar.gz** in its name.
4. Open the downloaded file, click **Continue**, then **Install**, and type your Mac login
   password when it asks.
5. Only if the Mac refuses to open it: open **System Settings**, then **Privacy & Security**,
   scroll down, click **Open Anyway** next to the PowerShell message, and open the file again.
6. Tell me "done".

---

## After installing (both computers)

Programs installed while Claude is open are often not visible until Claude restarts.

1. Tell the student: "Fully close the Claude app (on Windows: right-click its icon at the bottom of
   the screen and choose Close; on a Mac: press Cmd + Q), open it again, open the same folder in
   the Code tab, and say **set up my study workspace** again."
2. On the rerun, check again. Do not continue until both checks pass.

## If something still fails

- Python still not found after a restart on Windows: run `py --version`. If `py` exists but says
  no Python is installed yet, run `py help` to see its install command, then offer to run that
  command for the student and only run it on their yes.
- Ask for a screenshot of any error box and explain it in one plain sentence.
- Never ask for, type or see their passwords. Never download installers yourself from anywhere
  except the official pages named above, and only after the student says yes.
