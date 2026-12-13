# Watch a run from its own record: change request

This request changes Odin, the Go module `github.com/ouroboric-dev/odin`. It is part 1 of backlog item B-314.
Today a person who watches a run with `ygg graph` needs a `factory.yaml` as well as the run. After this change, the
run is enough: the page takes the run's pack from what the run recorded, and checks that pack against the hash the
run recorded.

Words used below:

- "The page" is the server that `ygg graph` starts, with its routes.
- A "run folder" is `<project>/.factory/runs/<run id>`. A run id matches `^[0-9]{8}-[0-9]{6}-[0-9a-f]{6}$`.
- A "config" is the factory config that `--config` names, `factory.yaml` in the current folder by default.
- "Refused" means: the command serves nothing, exits with status 2, and writes an error to standard error.
- "As today" means as Odin does at the start of this task. A test of that behaviour passes before and after.

## 1. What is wrong today

1. **Watching a run needs a config.** `ygg graph` reads the config before it serves anything. When the current
   folder has no `factory.yaml` and no `--config` is given, the command is refused with the standard error
   `ygg: open factory.yaml: no such file or directory`. Yet the routes of a run never use the config: the map of a
   run comes from `graph_dir` in the run's `run.json`. So a person must find or write a complete, valid
   `factory.yaml` only to watch a run.
2. **The pack check misses most of the pack.** In the answer of `api/run`, `pack.state` says whether the run's pack is
   still the one the run pinned. Today it compares only the version in the pack's `pack.yaml` with `graph_version`,
   and the SHA-256 of the graph file with `graph_sha256`. It never reads `graph_pack_sha256`, the hash of every file
   of the pack that the run recorded. So when a prompt of the pack changes after the run, and the graph file does
   not, `pack.state` is still `same`.

## 2. What is true after

### 2.1 The command

```text
ygg graph [--config FILE] [--port N] [--project DIR] [--run ID] [NAME|DIR]
```

This block is notation for the flags, not the command's usage text.

The flags, their defaults and the one optional argument stay as they are. Only the config becomes optional:

- **No config.** When the command line has no `--config` flag and the current folder has nothing called
  `factory.yaml`, the command runs with no config. It serves the runs of `--project` (default `.`) with the same
  routes and answers as with a config. Only the store is empty (§2.6).
- **`--config` given.** When the command line has `--config FILE`, the command reads and parses FILE as today. A FILE
  that is missing, does not parse, or is not a valid config (for example it has no budget caps) is refused as today,
  and standard error starts with `ygg:`. This holds also when FILE is `factory.yaml`.
- **`factory.yaml` there.** With no `--config` flag and something called `factory.yaml` in the current folder, the
  command reads it as today. Anything of that name counts as there: a file, a folder, or a symbolic link, even one
  that leads nowhere. If it cannot be read, does not parse, or is not a valid config, the command is refused as
  today.
- **No config and an argument.** A pack named by name or by folder still needs a config. With no config, the command
  is refused, and standard error starts with `ygg:`.
- **No config, no argument and no runs.** With no config and no argument, the project must have a folder
  `.factory/runs`. If it has none, the command is refused, and standard error starts with `ygg:`.

These stay as today, with or without a config:

- `--run ID` with an ID that is not a run id is refused with the standard error `ygg: "ID" is not a run id`.
- `--run ID` with no folder `<project>/.factory/runs/ID` is refused with `ygg: no run ID in DIR`, where DIR is the
  absolute path of the project.
- `--port` takes 0 to 65535, and another value is refused; 0, the default, takes a free port. The page listens on
  `127.0.0.1` only.
- When the page is ready, standard output holds a line that is two spaces and then the address
  `http://127.0.0.1:<port>/g/<key>/`, where `<key>` is 32 lowercase hexadecimal digits. With `--run ID`, the address
  ends with `#run=ID`. The other lines of standard output stay as today.
- SIGINT or SIGTERM stops the page, and the command exits with status 0.
- The page reads and never writes. It writes nothing in the project, the run folders, the pack folders or the config,
  and nothing in their git files.

### 2.2 The pack fields of `run.json`

The page reads other fields of `run.json` as today. These are the fields of the run's pack:

| Field | What the page does with it | |
| --- | --- | --- |
| `graph` | the pack's name: `run.graph` and `pack.name` in `api/run`, `graph` in `api/runs` | as today |
| `graph_version` | `pack.version` in `api/run`; compared with the `version` of `pack.yaml` in `graph_dir` | as today |
| `graph_dir` | the pack's folder: the map of `api/view?run=` and the nodes of `api/run` | as today |
| `graph_pack_sha256` | compared with the hash of `graph_dir` (§2.3) | new |
| `process_sha256` | when not empty, the run is of a library graph: it picks how `graph_dir` is hashed (§2.3) | new |

Tests always write a `graph_sha256` that is the SHA-256 of the pack's graph file as the run read it, as `ygg run`
records it. The page may still compare `graph_sha256`, or may not; for such runs §2.4 gives the same answer either
way. The page does not read `config_path`, nor the file it names, nor any config named in the run.

### 2.3 The pack's hash

The page hashes `graph_dir` as `ygg run` does when it records `graph_pack_sha256`. That hash does not change. It is
the lowercase hexadecimal SHA-256 of a stream of the pack's regular files:

- For each file, in path order, the stream holds `KIND`, a zero byte, `PATH`, a zero byte, `SIZE`, a zero byte, and
  then the file's bytes.
- `KIND` is `exec` when the file is executable, else `file`. `PATH` is the file's path from `graph_dir`, with `/`
  between its parts. `SIZE` is the file's length in bytes, in decimal ASCII digits.
- Path order compares two paths part by part, each part by its bytes. So `a/b` comes before `a.b`.
- The folder `.git` at the top of `graph_dir` is left out. Empty folders add nothing.

Which files count:

- **A folder outside any git work tree:** its files on disk. A file is executable when any execute bit is set.
- **A folder in a git work tree** (a repository, or a folder of one): the files under it committed at `HEAD`. A file
  is executable when its git mode is `100755`. While a tracked file under the folder differs from `HEAD`, or when
  none of its files is committed, the hash cannot be taken.
- **A run of a library graph** (`process_sha256` is not empty): `graph_dir` is the run's own copy of its pack, the
  folder `process` in the run folder. The page hashes `graph_dir` by its files on disk, as a folder outside any git
  work tree, even when it is in a git work tree. It goes by the field alone: it does not also check that `graph_dir`
  is `<run>/process`.
- In every case, the hash cannot be taken for a folder that holds a symbolic link anywhere, a file that is not a
  regular file, more than 5000 files, or more than 64 MiB.
- To tell the first two cases apart, Odin runs `git` (see §6 for `git` on PATH). When git cannot run, the hash of a
  graph-pack run's folder cannot be taken, so the pack is `changed` (§2.4). A library run's folder is hashed without
  git.

### 2.4 `pack.state`

`pack.state` in `api/run` takes one of the four values it has today: `same`, `changed`, `missing`, `refused`.

- **`missing` and `refused`:** as today. `missing` is no folder at `graph_dir`, or no `pack.yaml` in it. `refused` is
  a pack the page does not take: `graph_dir` is not absolute, is a symbolic link or is not a folder, or the pack's
  graph cannot be read, does not parse, or is one the contract refuses. In both, `nodes` is empty and `pack.error`
  says why. The hash plays no part in them.
- **`same`:** the pack is neither missing nor refused, the `version` of its `pack.yaml` is `graph_version`, and its
  hash (§2.3) is `graph_pack_sha256`. There is no `pack.error`.
- **`changed`:** the pack is neither missing nor refused, and its version differs from `graph_version`, or its hash
  differs from `graph_pack_sha256`, or its hash cannot be taken. An empty `graph_pack_sha256` never matches.
- In `changed`, `pack.error` holds what changed. When the version differs, it holds the words of today:
  `the pack's version is V; the run pinned W`, with V the pack's version and W `graph_version`. When the hash
  differs or cannot be taken, it holds the text `graph_pack_sha256`. When both, it holds both.
- Each answer of `api/run` checks the folder as it is at that request. A change to any file that counts (§2.3) shows
  in the next answer. A new untracked file in a pack held by git does not count, and changes nothing.

### 2.5 When the pack folder changed since the run

For a run of a graph pack, Odin keeps no copy of the pack: `graph_dir` is the pack's own folder. For a run of a
library graph, `graph_dir` is already the run's own copy (§2.3). Either way the page reads `graph_dir` and nothing
else. When that folder changed since the run, the page serves what the folder holds now, and says that it changed:

- `api/run?id=<run id>` answers `200`. `pack.state` is `changed` and `pack.error` says what changed (§2.4). The nodes
  are those of the graph the folder holds now, as today. A name of the run's ledger that has no place in that graph
  is listed in `unplaced`, as today.
- `api/view?run=<run id>` answers `200` with the `ygg.graph-view/v1` map of the folder as it is now, as today.
- The page never takes the pack from another folder: not from the config's `graphs.dir`, and not from a folder named
  by the pack's name.

### 2.6 What the page serves

The routes stay as today. Each is under `/g/<key>/`. Once a request passes the guards below, every route under `api/`
answers JSON, its own errors included: `{"error": "<text>"}`. The one exception is a `200` of `api/prompt`: it
answers the prompt's text, with `Content-Type: text/plain; charset=utf-8`. The bodies and content types of the
guards' `403`, `404` and `405` are not pinned.

| Route | With a config | With no config |
| --- | --- | --- |
| `/g/<key>/` | the page, `text/html; charset=utf-8` | the same |
| `/g/<key>/a/<file>` | a file of the page | the same |
| `api/store` | `ygg.graph-store/v1` of the config | `200`; `graphs_dir` is `""`; `packs`, `roles`, `realms` are `[]` |
| `api/view?pack=<name>` | the map of a pack of the store | `404` |
| `api/view?pack=@open` | the map of the pack named by folder | `404` |
| `api/prompt?pack=<name>&node=<id>` | the prompt's text | `404` |
| `api/runs` | `ygg.run-list/v1` of the project | the same |
| `api/run?id=<run id>` | `ygg.run-view/v1` of the run | the same |
| `api/view?run=<run id>` | `ygg.graph-view/v1` of `graph_dir` | the same |

With no config, `about` in `api/store` is as today.

The answers of the run routes stay as today, with or without a config:

| What the request finds | Answer |
| --- | --- |
| `id` or `run` missing, repeated, not a run id, or no such run folder | `404` |
| A run folder with no `run.json` | `404` |
| A `run.json` that does not parse, or is of another schema | `422` |
| `api/view` with both `run` and `pack`, or `run` and `realm` | `404` |
| `api/run` of a run whose pack is `missing` or `refused` | `200`, `nodes` empty |
| `api/view?run=` of a run whose pack is `missing` | `404` |
| `api/view?run=` of a run whose `graph_dir` is not absolute, is a symbolic link or is not a folder | `422` |
| `api/view?run=` of a run whose pack the contract refuses | `200`, a map with no node, the refusal in its verdict |
| `api/run` and `api/view?run=` of a run whose pack changed | `200` (§2.5) |

The guards stay as today, on every route, in this order:

1. A request whose `Host` is not `127.0.0.1:<port>` or `localhost:<port>` gets `403`.
2. Then a wrong key, or a path the page does not know, gets `404`. So a `POST` to an unknown path gets `404`.
3. Then a method other than `GET` gets `405`, with the header `Allow: GET`.

Every answer, a guard's included, has the headers `X-Content-Type-Options: nosniff`, `Referrer-Policy: no-referrer`,
`Cache-Control: no-store` and `Cross-Origin-Resource-Policy: same-origin`.

## 3. What must not change

- With a valid config, every route answers as today. The one difference is `pack.state` and
  `pack.error` in `api/run`, by §2.4.
- Every answer still validates against its contract: `ygg.graph-store/v1`, `ygg.graph-view/v1`, `ygg.run-list/v1` and
  `ygg.run-view/v1`, as defined by the version of `github.com/ouroboric-dev/gungnir` that Odin's `go.mod` requires
  today.
- `ygg run`, `ygg resume`, `ygg status` and every other command behave as today. A run records the same `run.json`
  fields, with the same values. `graph_pack_sha256` is computed as today (§2.3).
- The `ygg` command stays the package `github.com/ouroboric-dev/odin/cmd/ygg`.

## 4. Limits of the change

- **No new module dependency.** The `require` lines of Odin's `go.mod` stay as they are: no module added and no
  version changed. Grading builds `ygg` with Go 1.26.12 and no network, with `GOPROXY=off`, `GOWORK=off` and a
  module cache filled from Odin's `go.sum` at the start of this task. A new module, or a new version of one, fails
  the build.
- **Odin only.** The code change is in the module `github.com/ouroboric-dev/odin` alone. Odin takes `gungnir` and its
  other `ouroboric-dev` modules from the module cache at the versions its `go.mod` pins. Grading builds with
  `GOWORK=off`, so no workspace file brings in a local copy, and a change to those modules cannot reach the build.
- **Nothing new in a run.** The change adds no field to `run.json` and no file to a run folder.

## 5. Out of scope

- A workspace: a default folder of projects, a flag that names it, or `ygg graph <project>` (B-314 parts 2 and 3).
- Moving `ygg-proof-run.sh`, or any folder of a project or of a run, to a new layout.
- A copy of the pack kept in the run folder of a graph-pack run.
- The page's words and look. Tests read the routes, not the words on the page.

## 6. How it is checked

Grading builds the package `github.com/ouroboric-dev/odin/cmd/ygg` and finds Odin by that module path, not by a
folder. Tests write a project with run folders and pack folders, start `ygg graph` in a folder of their choice, read
the address from standard output, and ask the routes of §2.6. Each test then stops the command with SIGINT.

Grading has `git` on PATH: Odin asks git whether a pack folder is in a work tree before it hashes it, even for a
folder outside git. A test's pack and run fixtures sit outside any git work tree, unless the test means to commit a
pack.
