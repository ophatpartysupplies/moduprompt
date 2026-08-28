# moduprompt

Prompt segments in bash. A `PROMPT_COMMAND` hook rebuilds `PS1` on every
command; each segment is a small function that prints text and the loader
joins whatever comes back.

## Why

- One file per segment, so a slow or noisy segment can be dropped alone.
- Config is plain JSON, read with `sed`; no parser, no dependency.
- Nothing runs at source time except loading the modules.

## Behaviour

- `sp_reload` reads the `segments` array from `config.json` and sources each module.
- `path` prints the basename of `$PWD`, falling back to the full path at `/`.
- `git` prints `(branch)` and appends `*` when `git status --porcelain` is non-empty.
- `exit_code` prints `[n]` for non-zero status and nothing for zero.
- Segment names with no matching module are skipped, not errors.
- A missing or unreadable config falls back to `path git exit_code`.

## Usage

Clone next to your dotfiles, then hook it in:

    git clone https://github.com/ophatpartysupplies/moduprompt ~/.config/shell-profiles
    printf '%s\n' 'source ~/.config/shell-profiles/prompt.bash' >> ~/.bashrc
    printf '%s\n' 'sp_install' >> ~/.bashrc
    source ~/.config/shell-profiles/prompt.bash

`PROMPT_ROOT` overrides the module directory. `PROMPT_CONFIG` overrides the
config path. Both are read when the file is sourced.

## Caveats

- `PS1` is replaced wholesale; static prefixes belong in a segment.
- The git segment shells out twice per prompt. Large repos feel it.
- bash only. `dash` will not parse the arrays.

## Tests

    bash tests/run_tests.sh

Covers config parsing, each segment, assembly order, and the fallback list.
