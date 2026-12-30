<img src="lib/icon.png" alt="DiffReceipt" width="92" height="92">

# DiffReceipt

**Stop reviewing your agent’s code blind.**

See which files changed, what the author intended, where to start reviewing and which tests actually ran. DiffReceipt reads Git, so it works with changes from any coding assistant. It runs locally without a model, account or runtime package dependencies.

[![Docker pulls](https://img.shields.io/docker/pulls/uniqueoss/diffreceipt?logo=docker&logoColor=white&label=docker%20pulls&color=2496ED)](https://hub.docker.com/r/uniqueoss/diffreceipt) [![Build checks](https://github.com/uniqueopensource/DiffReceipt/actions/workflows/ci.yml/badge.svg)](https://github.com/uniqueopensource/DiffReceipt/actions/workflows/ci.yml) · [Release 0.1.0](https://github.com/uniqueopensource/DiffReceipt/releases/tag/v0.1.0) · [MIT](LICENSE)

| Get started | Download or open |
| --- | --- |
| VS Code and compatible editors | [Installable VSIX](https://github.com/uniqueopensource/DiffReceipt/releases/download/v0.1.0/diffreceipt-0.1.0.vsix) |
| CLI and MCP server | [Node package](https://github.com/uniqueopensource/DiffReceipt/releases/download/v0.1.0/uniqueoss-diffreceipt-0.1.0.tgz) |
| GitHub Action | [Copy the pull request workflow](examples/pull-request.yml) |
| Example review | [Download the offline HTML report](https://github.com/uniqueopensource/DiffReceipt/releases/download/v0.1.0/DiffReceipt-example.html) |
| Verify downloads | [SHA-256 checksums](https://github.com/uniqueopensource/DiffReceipt/releases/download/v0.1.0/SHA256SUMS) |

## Try a review

Install Git and Node.js 20 or newer. From a clone, run `npm run demo`. It creates an isolated example shop, changes the access rules, runs four real tests and prints the path to an offline HTML report. The temporary shop is removed afterward.

To install the CLI and MCP server, download the tarball from the release and run this in your downloads folder.

```sh
npm install -g ./uniqueoss-diffreceipt-0.1.0.tgz
```

In a trusted project with saved changes, run one of these commands.

```sh
diffreceipt
diffreceipt --why "Only the buyer can open an order" -- node --test
diffreceipt --staged --format markdown
diffreceipt --mode range --base origin/main --head HEAD
diffreceipt --repo ../api --repo ../web --out ../review-01
git diff | diffreceipt --patch - --format json
```

The default output is a fresh temporary directory. Use `--out` to choose a new folder outside the reviewed projects. Existing pack files are never overwritten. Use `--format json`, `--format markdown` or `--format html` to write one format to stdout. Add `--out` as well to save all three.

| File | What to use it for |
| --- | --- |
| `review.html` | Filter by risk or file name, mark reviewed files, expand changed ranges and print the report. Review marks last for that session. |
| `review.md` | Copy the review order and command results into a pull request. |
| `review.json` | Read file counts, changed ranges, signals, timestamps, snapshot identifiers and test results from CI. |

## Run with Docker

No Node.js or Git setup needed. In a project with saved changes:

```sh
docker run --rm -v "${PWD}:/work" uniqueoss/diffreceipt
```

The review prints to your terminal as Markdown. The command is the same in Bash, zsh and PowerShell.

## Editor

Install the VSIX using **Extensions → Install from VSIX** in VS Code or a compatible editor. The extension ID is `uniqueoss.diffreceipt`. Open a trusted Git project, then use the checklist in Source Control for a quick review.

Choose **DiffReceipt: Run Tests and Review** to confirm a command and its working directories. **Review Changes** accepts an optional reason. The Command Palette also includes staged and branch reviews, patch import, export and **Copy PR Summary**. The report opens files at changed lines in the current checkout. For a staged review those lines can differ from your unstaged copy. Refreshing does not rerun tests.

## GitHub and GitLab

Use the [pull request workflow](examples/pull-request.yml) for full checkout history, a GitHub job summary and downloadable artifacts. The default Action runs no test command. In a trusted workflow with a clean checkout and installed dependencies, use static test arguments.

```yaml
- uses: actions/checkout@d23441a48e516b6c34aea4fa41551a30e30af803
  with:
    fetch-depth: 0
    ref: ${{ github.event.pull_request.head.sha }}
    persist-credentials: false
- uses: uniqueopensource/DiffReceipt@v0.1.0
  id: receipt
  with:
    tests: '[["node","--test"]]'
    fail-on: unverified
```

The Action uses the PR base and head or the previous push and current HEAD. Override `base`, `head`, `why` and `timeout` as needed. It emits `status`, `unverified`, `high`, `path` and `digest` before enforcing the gate. The path is under the runner's temporary directory. Use `if: always()` on the artifact step to preserve failed evidence.

Use read-only repository permissions. Never interpolate untrusted PR data into test commands. Treat tests as arbitrary code. Do not expose secrets to untrusted checkouts. The Action rejects test execution on `pull_request_target`. A [GitLab CI example](examples/gitlab-ci.yml) is included.

## MCP and JavaScript

Start `diffreceipt-mcp --repo /absolute/path/to/project` over stdio. Repeat `--repo` to bind additional roots at launch. [Example configuration](examples/mcp.json). The `review_diff` tool accepts only `staged` and `why`. It cannot run tests, choose a new directory or write reports. A client can send the returned text to a model, so review its data policy before using private code.

```js
const { review, save, gate } = require('@uniqueoss/diffreceipt')
async function inspect() {
  const pack = await review({ repos: ['.'], commands: [['node', '--test']] })
  console.log(await save(pack))
  if (gate(pack, 'unverified')) process.exitCode = 1
}
inspect().catch(error => { console.error(error.message); process.exitCode = 2 })
```

## How to read evidence

DiffReceipt reviews on-disk changes against HEAD, including non-ignored untracked files. Use `--staged` to restrict the diff to the index. A range uses the common ancestor unless `--direct` is supplied. Imported unified patches never run commands. Supply intent with `--why`. In a range, the latest commit subject is shown separately. The tool never infers the author's motivation.

Pass one program and its arguments after `--`, or repeat `--run '["node","--test"]'`. Commands run without an implicit shell in every selected root with changes. The default timeout is 120 seconds per command. Use `--timeout 300` for a longer run.

| State | Meaning |
| --- | --- |
| `passed` | All selected commands returned zero, reported positive test counts with no known failures or skips, and the compared snapshot stayed consistent. |
| `unverified` | No evidence, empty or imported diff, misaligned checkout, skipped tests, unsupported summary, zero tests or changes during checks. |
| `failed` | A command failed, reported a failing test, timed out or could not run. The unverified flag also stays true. |

Recognized summaries include Node's test runner, TAP counters, pytest, unittest, Jest, Vitest and Rust test output. Other commands still report their exit status. Results are observations of command output, not authenticated attestations. A program can print a misleading summary. A passing suite cannot prove coverage or correctness. No changes to test files is a review hint.

The exit code is 0 when policy permits, 1 when policy blocks and 2 for tool or input errors. `--fail-on failed` is the default. Use `unverified` to require passing evidence, `high` to block high-priority files or failed checks, and `none` for reports only.

## Scope and privacy

- Review up to 20 Git roots, 2,000 changed files, 16 MiB of combined diff and untracked input, and 20 commands per root. A repository needs an initial commit. Resolve conflicts first.
- File paths and changed statements trigger review hints. These rules can miss risks or flag harmless code. Only the first 40 change ranges and eight added declarations per file appear in the summary. Review the full diff in Git.
- Tests and Git filters can execute local code. Only open trusted repositories. Ignored files, transient changes between observations, external services, submodule contents and unsaved buffers are outside the snapshot guarantee.
- Packs omit raw source and test logs. They retain paths, declaration names, short command labels, intent and commit context. Redaction is best effort. Keep secrets out of arguments and inspect reports before sharing.
- The snapshot digest identifies compared content. It cannot establish authorship or protect a report from later edits.

## Development

Run `npm test` with Node.js 20 or newer. To build the editor package on Node.js 24.5 or newer, run the following from the repository root.

```sh
npm ci --prefix tools --ignore-scripts
node scripts/ui-test.js
npm run build:extension
npm run test:editor
cd dist/extension
../../tools/node_modules/.bin/vsce package --no-dependencies
```

The editor integration test opens a temporary VS Code workspace. On headless Linux, prefix that test with `xvfb-run -a`. CI tests Linux, Windows and macOS. The Linux job also checks the tagged Action, downloads and verifies the published packages, and opens the installed extension in VS Code.

<!-- CONTRIBUTORS:START -->
<h2>Contributors <a href="https://github.com/uniqueopensource/DiffReceipt/graphs/contributors"><img src="https://raw.githubusercontent.com/uniqueopensource/DiffReceipt/main/.github/contributors/count.svg" alt="2" height="20" align="top"/></a></h2>
<p>
  <a href="https://github.com/KPhanindraReddy" title="KPhanindraReddy"><img src="https://raw.githubusercontent.com/uniqueopensource/DiffReceipt/main/.github/contributors/kphanindrareddy.svg" width="40" height="40" alt="KPhanindraReddy"/></a>
  <a href="https://github.com/ame-ml-ai" title="ame-ml-ai"><img src="https://raw.githubusercontent.com/uniqueopensource/DiffReceipt/main/.github/contributors/ame-ml-ai.svg" width="40" height="40" alt="ame-ml-ai"/></a>
</p>
<!-- CONTRIBUTORS:END -->
