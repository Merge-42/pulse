<img align="left" src="assets/icon.svg" width="76" height="76" alt="">

# Pulse

**WSL Container Manager**

Pulse is a small native Windows app for [WSL containers](https://learn.microsoft.com/en-us/windows/wsl/wsl-container), written entirely in [Blood](https://github.com/anomalyco/blood/tree/dev). It is one 4 MB `pulse.exe` that draws its own window with Direct3D 12 and DirectWrite and talks directly to `wslc.exe`. Image searches use the `curl.exe` that comes with Windows. There is no browser, web server, Docker daemon or Linux process behind it.

**Pulse was built entirely by AI** to test how well Blood performs in a real Windows desktop app.

- Blood’s [native UI library](https://blood-lang.org/#ui) draws the container list, live graphs and embedded terminal.
- [Structured concurrency](https://blood-lang.org/#concurrency) lets you keep using the terminal while Pulse downloads an image or refreshes container stats.
- [Typed effects](https://blood-lang.org/#effects) let the same interface switch between real WSL containers and an in-memory demo.
- [Model checking](#model-checking) tests cleanup and confirmation dialogs, including late replies and repeated clicks.

> **Engineering sample only.** Pulse is provided as is, without warranty of any kind. Use it at your own risk.

![Pulse in demo mode, showing the containers table and a terminal inside one of them](docs/demo.png)

## 1. Start with the demo

Build Pulse in x86-64 WSL. The app runs on Windows.

### Install mise in WSL

Pulse uses [mise](https://mise.jdx.dev/getting-started.html) to install the build tools and run project tasks. If `mise --version` already works in WSL, skip to [Set up Pulse](#set-up-pulse).

For Bash, run these commands once in your WSL terminal. The installer adds mise to `~/.bashrc`, and `source` loads it in the current shell.

```bash
curl -fsSL https://mise.run/bash | sh
source ~/.bashrc
mise --version
```

For other shells, follow the [mise shell setup guide](https://mise.jdx.dev/shell-setup.html).

### Set up Pulse

From the root of the Pulse checkout, review [mise.toml](mise.toml), then run these commands once to install the build tools, Blood and the Windows SDK.

```sh
mise trust
mise install
curl -fsSL https://blood-lang.org/install.sh -o /tmp/install-blood.sh
sh /tmp/install-blood.sh --version 0.0.30
mise exec -- blood pkg fetch
mise run sdk      # asks you to accept Microsoft's SDK license, once
```

### Run the demo

Run this from the project root whenever you want to build and open the demo.

```sh
mise run demo
```

The amber **Demo** badge means all data lives in memory. Try the following.

1. Press **/** and search for `orders-db`. Click the row to open it, then choose **Details** to see its network, ports and volumes.
2. Click the terminal icon on `storefront` and type `ls`. The arrows in the panel's corner make it fill the window.
3. Choose **Stats** and watch the graphs fill. Point at one to read all four at that moment.
4. Choose **Files** and open `app`. Each file has a save button, and **Add files** copies the other way.
5. Choose **Logs** and filter for `cart`. Click **Following** to pause. The copy button copies the visible lines.
6. Choose **Run container**, then **Choose** beside the image box. Pick an image from **This PC**, or search **Docker Hub** for `nginx` and pick a version. The form fills in the ports the image exposes and shows what it starts. Add a folder or an environment variable with the **Add** links.
7. Open **Images** and **Volumes**. Anything in use has no bin. **Remove 2 unused** lists exactly what it will delete before it does.

| Key | Action |
| --- | --- |
| **/** | Search |
| **R** | Refresh |
| **Enter** | Submit the run form, or take the first match in the image picker |
| **Esc** | Go back or close the dialog, then the panel |
| **Ctrl+V**, **Ctrl+C** | In the terminal: paste, and copy when text is selected |

The terminal takes every key while it has the focus, including **Esc**. Close the panel with its **×**.

Close the window to quit. If a command is still running, the process finishes it before exiting.

## 2. Use it on Windows

```sh
mise run start      # build and open the real WSLC session
mise run install    # copy to %LOCALAPPDATA%\Programs\Pulse and add to the Start menu
```

Installing needs no administrator rights. To uninstall, delete that folder and the **Pulse** Start menu entry. The executable isn't signed, so Windows may warn you about it. See [Troubleshooting](#troubleshooting). That PC also needs the [Visual C++ runtime](https://learn.microsoft.com/en-us/cpp/windows/latest-supported-vc-redist).

The green **WSLC connected** badge means you are working on the real default session. An empty list is normal on first use. Containers managed by Docker Desktop are separate.

To try a web server, choose **Run container**, enter `nginx:alpine` and the name `pulse-web`, and run it. The image exposes port 80, so the form publishes it as `8080` on `127.0.0.1` only. WSLC downloads the image if needed. Click the **8080:80** link to open it in your browser. Removing a container discards its writable layer and keeps images and volumes.

- The list refreshes every eight seconds.
- **Following** fetches the last 200 log lines every three seconds and scrolls to the end when they change. A faster log can skip lines. Use `wslc logs --follow NAME` for a continuous stream.
- A folder mount needs a full Windows path that exists. Any other name is a WSLC volume, created on first use.
- **Restart automatically** uses the `always` policy, the only one WSLC 3.0 offers besides `no`.
- Environment values are visible to anyone who can run `wslc inspect`, as with Docker.
- Use the [WSLC CLI](https://learn.microsoft.com/en-us/windows/wsl/tutorials/wsl-containers) for networks, limits and registries.

**Choose** in the run form finds an image. **This PC** lists the images you already have. **Docker Hub** and **Quay** search those registries and then list up to 50 versions, and picking one fills the image box. Official Docker Hub images come first and carry a badge; anyone can publish the rest, so check the publisher. Other registries, such as `ghcr.io`, have no public search, so type the full reference in the image box. Searches cover public images only.

![The run form for nginx: port 80 comes from the image, and the entrypoint and command are its defaults](docs/run.png)

**Ports** starts with every port the image exposes, marked **From image**. Ports you add are marked **Added**.

- Ports below 1024 move up by 8000, so 80 becomes 8080 on this PC. A port that a running container already holds moves to the next free number. If another Windows program has it, WSLC says so and the form keeps your input.
- Remove a row to keep that port closed. The form then lists it as exposed but not published.
- Write a UDP port as `53/udp`.
- An image that exposes more than 20 ports gets the first 20, and the form lists the rest.

**Entrypoint** and **Command** show the image's own in grey, marked **Image default**. Leave them empty to keep those. Type in a box to replace that part, which marks it **Overridden**; **Use image default** goes back. **Will run** shows the result. A container's **Details** tab makes the same comparison after it was created.

- Both split into words as in a Linux shell, so quote anything with spaces. Nothing is expanded, so start a shell when you need `$HOME`, `&&` or `*`: entrypoint `sh -c`, command `"echo $HOME && ls"`.
- Setting an entrypoint also drops the image's own command, as with Docker. An entrypoint of `""` clears the image's.
- A container whose command finishes straight away appears under **Stopped**, with its output in **Logs**.

For an image that isn't on this PC, Pulse reads these facts from its registry without downloading it: Docker Hub, Quay, `ghcr.io` or `mcr.microsoft.com`. Other registries and private images work too, but the form can't show their ports until the image is on this PC. Each check of a new Docker Hub image counts toward Docker's hourly limit for anonymous downloads.

Pulse sends a registry only two things: what you type in its search, and the name in the image box when that image isn't on this PC. The second happens when you pause typing.

**Stats** graphs CPU, memory, network and disk over the last five minutes.

![Four graphs for one demo container: CPU, memory, network and disk](docs/stats.png)

- WSLC only reports the present, so Pulse keeps the history itself, in memory. It starts when Pulse opens and ends when you close it.
- It measures every eight seconds, or about every three while the graphs are open. A gap in a line means the container wasn't running.
- 100% CPU is one core, so a busy container can go higher.
- Network and disk speeds come from WSLC's running totals, which it rounds to about three digits. After a few gigabytes, slow traffic shows up in steps.

**Terminal** opens `bash` if the image has it, otherwise `sh`. Switching tabs keeps the shell. Closing the panel or picking another container ends it and whatever runs in it. Start a program with `nohup` to leave it running.

**Files** lists a running container with its own `ls`, so an image without one can't be browsed. Saving follows Linux links. Windows can't create links, so saving a folder that contains one fails. Save its files instead.

**Clean-up** never touches anything running or in use, and never forces. Deleting a volume deletes its data for good.

## 3. How the code fits together

Start at [src/main.blood](src/main.blood) in the middle of the diagram. The window thread owns `App`. Above it, `view` builds widgets from that state and `update` handles messages. Below it, five workers handle jobs through `Engine`. A separate `Shells` worker keeps the terminal responsive during downloads and file copies.

![Pulse components and their source files. The window exchanges orders and replies with job workers and terminal events with the shell worker. Each worker depends on a Blood service with live and demo layers.](docs/components.svg)

To follow an action through the code, open [the interactive diagram](docs/architecture.html) in a browser from your checkout and choose a **Trace**. It works offline. For a quick comparison, see the [overview of all six lanes](docs/architecture.png).

### How a stats sample reaches a graph

1. A timer sends `Msg.Sample`. If a reading is due, `update` queues `Job.Stats`. The event loop sends it to the `Meter` lane over a typed `std.sync.Channel<Order>`.
2. The worker calls `perform`, which declares `needs { Engine }`. At startup, `main` uses `provide` to supply `Engine.Live` and `Shells.Live`, or their demo layers with `--demo`. The same `Engine.stats()` call reads WSLC counters or generates sample readings.
3. The service declares `fails { Problem }`. The worker sends `Reply.Stats` or `Reply.Failed` through the reply channel, then calls `Bell.ring` to wake the window. The event loop wraps the reply in `Msg.Arrived`. On success, `update` records the readings and `view` draws the graphs from that history.

### Source files

| File | Responsibility |
| --- | --- |
| [src/engine.blood](src/engine.blood) | The `Engine` service and its live layer, which checks every argument and runs `wslc.exe`. |
| [src/demo.blood](src/demo.blood) | The same service in memory. |
| [src/files.blood](src/files.blood) | Reads `ls` output and handles paths. |
| [src/defaults.blood](src/defaults.blood) | What an image starts and exposes, and how a container differs from it. |
| [src/registry.blood](src/registry.blood) | Searches Docker Hub and Quay, reads an image's defaults from its registry, and checks every name they return. |
| [src/usage.blood](src/usage.blood) | Keeps recent usage, turns totals into speeds and picks each graph's scale. |
| [src/shells.blood](src/shells.blood) | The `Shells` service: a live layer on a Windows pseudoconsole and a demo layer. |
| [src/app.blood](src/app.blood), [src/form.blood](src/form.blood), [src/finder.blood](src/finder.blood) | State, messages and `update`. They perform no I/O and queue jobs instead. |
| [src/pane.blood](src/pane.blood) | Connects keys and mouse to Blood's `ui.terminal`. |
| [src/window.blood](src/window.blood), [src/inspector.blood](src/inspector.blood), [src/graphs.blood](src/graphs.blood), [src/dialogs.blood](src/dialogs.blood) | `view`, which turns the state into widgets. |
| [src/main.blood](src/main.blood) | Opens the window, runs the worker lanes, and opens links and file dialogs. |
| [package.blood](package.blood) | Dependencies, the icon and version details, and the switch that makes this a windowed app with no console. |

Row actions, search and clickable ports come from [Docker Desktop](https://docs.docker.com/desktop/use-desktop/container/), and the separate image and container pages from [Podman Desktop](https://podman-desktop.io/docs/containers). Logs stay below the list so you can switch containers without leaving the page.

Workers wake the window with `blood_ui_post_event`, the one `ui` call that is safe from any thread, so the window sleeps between events. Blood's own [terminal app](https://github.com/anomalyco/blood/tree/dev/apps/bterm) uses the same pattern.

Blood has its own HTTP client, but its documentation says its TLS is unaudited and not for production. `src/registry.blood` therefore calls `curl.exe`, which uses Windows' TLS and certificates, the same way the engine calls `wslc.exe`.

Two safety rules are worth knowing before you change the terminal. Ending `wslc exec` leaves its shell running in the container, so `src/shells.blood` marks each shell and hangs it up on close. And a program's output may draw on the screen but never set your clipboard or open a link, so `src/pane.blood` ignores those requests unless you made them.

`ui.terminal` can also attach to remote terminals, so [package.blood](package.blood) has to approve its HTTP dependencies. Pulse doesn't use them.

For a first edit, change a sample row in `src/demo.blood` and run `mise run demo`. To add a command, implement it in both engine layers, add a `Msg`, then test it in `src/app_tests.blood`. Those tests press real buttons in an off-screen window and never touch WSLC.

```sh
mise run check     # blood check, blood test, blood lint (runs in WSL)
mise run build     # optimized pulse.exe
```

### Model checking

`mise run check` uses Blood’s `verify` library to explore every reachable state in three small models. They check what Pulse queues without calling WSLC.

- [Container cleanup](src/cleanup_tests.blood) checks 256 combinations of two containers’ states at selection and confirmation. It caught a bug where Pulse could still queue removal after a container restarted. Pulse now cancels the batch if a selected container is running or missing.
- [Volume deletion](src/volume_tests.blood) checks 17 refresh states for both single and bulk removal. Pulse requires both lists to load successfully and cancels removal if a selected volume disappears or any container uses it, even a stopped one.
- [Confirmation dialogs](src/confirmation_tests.blood) replays button clicks across all 16 pairs of container, image, volume and file replacement prompts. A click can approve its own dialog only once, even if you cancel and reopen the same request.

## 4. What mise provides

Blood compiles for Windows from WSL with `--target x86_64-pc-windows-msvc`, so nothing needs Visual Studio. [mise.toml](mise.toml) pins Clang, LLVM's linker and [xwin](https://github.com/Jake-Shadle/xwin), which downloads the Microsoft C runtime and Windows SDK after you accept [their license](https://go.microsoft.com/fwlink/?LinkId=2086102).

Blood only trusts C headers that sit beside its compiler. [tools/toolchain](tools/toolchain) therefore assembles one prefix per target in `.native/`, about 650 MB in total. Git ignores that folder. Delete it to rebuild it.

## Troubleshooting

- **WSLC unavailable**: Run `wslc version` in a Windows terminal. See [Microsoft's setup instructions](https://learn.microsoft.com/en-us/windows/wsl/tutorials/wsl-containers).
- **Defender quarantines `pulse.exe`**: During development, Defender blocked some builds, including one of 0.5.0, as `Trojan:Win32/Bearfoos.B!ml`. The `!ml` ending marks a guess by its machine-learning model, which new unsigned programs can trigger. If you built it yourself and trust the source, [report it to Microsoft](https://www.microsoft.com/en-us/wdsi/filesubmission) or sign the executable. Don't turn Defender off.
- **The build can't replace `pulse.exe`**: Close Pulse first. Windows locks a running executable.
- **Image search fails, or the form can't tell which ports an image exposes**: Both need `curl.exe` and direct HTTPS access to the registry. Behind a proxy, set `HTTPS_PROXY`. You can always type the image name and ports instead.
- **A command takes a while**: Pulls and copies can take up to 15 minutes and other commands 45 seconds. After a timeout, refresh to check the container before retrying.
- **A new Blood release**: Blood is pre-alpha and its Windows support is experimental. The package pins 0.0.30 and locks its dependencies, so upgrade on purpose.
