# Model checking in Pulse

Run `mise run check` in WSL. These checks run as ordinary Blood tests. They use the real application logic with simulated events and inspect what Pulse displays or queues. They never call WSLC or contact a registry.

Blood’s `verify` library explores every reachable state in each finite model. The tests require a complete exploration and check the state count. For models that use `conform`, Blood also replays each transition against the application and compares the observed result with the model’s prediction.

## Cleanup

- [Containers](../src/cleanup_tests.blood) covers all 256 combinations of two containers’ states when the dialog opens and when you confirm. Each can be running, exited, created or missing. The model caught a case where Pulse could still queue removal after a restart. A running or missing selection now cancels the batch.
- [Volumes](../src/volume_tests.blood) checks 17 refresh states for both single and bulk removal. Pulse needs successful container and volume listings. If a volume disappears or even a stopped container mounts it, the whole selection is rejected.

## Confirmation dialogs

[The confirmation model](../src/confirmation_tests.blood) captures real button messages in an off-screen window. It checks seven states for each of the 16 ordered pairs of container, image, volume and file replacement prompts. Only the current dialog can approve an operation, once. A click from a cancelled dialog must have no effect even if you reopen the same request.

## Registry searches

[The search model](../src/search_tests.blood) checks 35 states for both successful and failed replies. It changes queries, switches registries, returns to local images and closes or reopens the picker. A reply can arrive before or after the typing timer. Only the latest edit can supply results or errors, even when the text matches an earlier search.

## Terminal lifecycle

[The terminal model](../src/terminal_tests.blood) checks 17 states across two shell sessions. It replays window events and feeds the resulting orders to a simulated worker. Switching tabs keeps a live shell. Closing the panel, switching containers or seeing a stopped or missing container must release it. Late exit and reopen messages from the previous session cannot affect the new one.

## Background jobs

[The jobs model](../src/job_tests.blood) starts 14 jobs across five worker queues. Each worker processes its queue in order, but any worker can finish next. The model checks 630 states and 4,278 transitions, including success and failure. It compares the window’s busy indicators with the jobs still pending, including any refreshes added by a reply.

## Scope

The models check Pulse’s decisions for the events and data described here. They cannot establish what happens outside Pulse after it queues a command, such as a container restarting before WSLC executes a removal. The terminal check ends at the close order. A process inside a container can ignore a hangup signal.
