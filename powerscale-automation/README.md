# PowerScale OneFS automation (Ansible, run from your laptop)

Replaces the OneFS WebUI clicks with a menu-driven Ansible run. It uses the official
[`dellemc.powerscale`](https://github.com/dell/ansible-powerscale) collection and talks to the
OneFS REST API (`https://<cluster>:8080`) — nothing is installed on the cluster.

## Setup (once)
1. Edit `group_vars/all.yml`: `ps_host`, `ps_user`, `ps_verify_ssl`.
2. `export POWERSCALE_PASSWORD='...'` (or just type it when prompted; it is never stored).
3. `./run.sh` — first run builds `.venv` and installs the collection (needs Python 3.9+).

## Use
```
./run.sh                 # menu: pick an activity, answer prompts
./run.sh nfs_create      # skip the menu
./run.sh nfs_provision -e @examples/nfs_provision.yml   # no prompts at all
```
Any prompt is skipped when you pass its variable with `-e var=value` or `-e @file.yml`.
Blank answers on optional prompts mean "don't set / leave unchanged".

| Activity | What it does |
|---|---|
| `tenant_create` / `tenant_delete` | Access zone (tenant) with its own base dir |
| `user_create` / `user_modify` / `user_delete` | Local users (password, primary group, shell, enable/disable…) |
| `group_create` / `group_members` / `group_delete` | Local groups and membership |
| `directory_create` | Dir with owner/group/POSIX mode, optional hard quota |
| `nfs_create` | Export with rw / ro / root client lists, root mapping, security flavors |
| `nfs_add_clients` / `nfs_remove_clients` | Grant / revoke client access on an existing export |
| `nfs_delete` | Remove export (data is untouched) |
| `quota_set` | Directory SmartQuota (hard + advisory) |
| `nfs_provision` | Workflow: dir → owner/mode → quota → export → clients |
| `list` | Show zones / users / groups / exports |

Deletes ask you to retype the name. Everything is idempotent: re-running reports `ok` if nothing changes.
Add `--check` for a dry run (support depends on the module).

## Adding an activity
Create `tasks/<name>.yml` (use `_ask.yml` for prompts, see any existing file) and add it to the menu and
`activity_map` in `site.yml`.

## Notes
- The account needs OneFS privileges for NFS, auth (users/groups), namespace, quota and zones; `root`/`admin` is simplest.
- Module parameters were checked against `dellemc.powerscale` 3.11 and validated by running every activity
  against a dead endpoint (arguments accepted, fails only at connect). I have not run it against a real cluster —
  try on a throwaway export first.
