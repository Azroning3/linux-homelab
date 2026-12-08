# Obsidian LiveSync stayed paused

[Back to the homelab](../README.md)

## Symptom

The desktop stopped sending changes to CouchDB. Automatic LiveSync was disabled, and the plugin had suspended both file watching and the application of incoming changes.

## Investigation

- Confirmed that CouchDB was running and that its private HTTPS endpoint was reachable over Tailscale.
- Verified that authenticated CouchDB health returned `ok` and that the iOS CORS preflight received an allowed response.
- Inspected the local recovery state. A scheduled fetch was still pending.
- Watched the fetch finish and then fail during cleanup. The SFTP-mounted vault could not move `flag_fetch.md` to the system trash, so the plugin returned to its paused state.

## Recovery and verification

1. Saved a copy of the vault and exported the CouchDB records before continuing.
2. Set Obsidian's deletion mode for the SFTP vault to its local `.trash` folder.
3. Resumed the pending fetch with the existing setting that preserved local files. The recovery completed and the flag cleared.
4. Enabled automatic LiveSync and restarted Obsidian to confirm it reconnected.

All four original notes still matched their pre-recovery checksums. A test note created on the laptop reached CouchDB. The phone's end-to-end sync was outside this verification.

## Useful distinction

There were three separate checks in this incident. A working HTTPS endpoint proved connectivity, successful fetch confirmed the server data could be downloaded, and a new note appearing in CouchDB confirmed the desktop could upload changes again.
