#!/usr/bin/env python3
"""Print or merge cargo.eclass GIT_CRATES entries parsed from a Cargo.toml.

Every git-sourced dependency declared in the manifest — in
[dependencies]/[dev-dependencies]/[build-dependencies], their workspace.*
and target.* counterparts, and [patch.*] tables — becomes one entry in
cargo.eclass format:

    [name]='<repo-url>;<sha>;<repo>-%commit%/<dir-inside-the-repo>'

The crate name is the `package` rename target when given, since that is
the name cargo (and cargo.eclass) knows the crate by. The URL is
normalized by dropping a trailing `.git`, matching what the eclass
expects when it builds the tarball download link.

The directory inside the repo is resolved in this order:
  1. the dependency's `subdirectory` key, if any;
  2. a scan of the matching <repo>-<sha>.gh.tar.gz archive in the
     distfiles directory (nothing is downloaded, no git checkout);
  3. the repository root, with a warning.

Before appending, every crate name is checked against the ebuild's
existing GIT_CRATES block: names already present are left alone (a
warning is printed when their URL or revision differs).

Usage:
  toml-git-crates.py Cargo.toml              print every entry
  toml-git-crates.py Cargo.toml ebuild       print entries the ebuild misses
  toml-git-crates.py Cargo.toml -i ebuild    append the missing entries

Options:
  -i, --in-place      append the missing entries to the ebuild's GIT_CRATES block
  -d, --distdir DIR   distfiles directory (default: /var/cache/distfiles)
"""

from __future__ import annotations

import argparse
import re
import sys
import tarfile
import tomllib
from pathlib import Path

DEP_SECTIONS = ("dependencies", "dev-dependencies", "build-dependencies")
# Tarball members under these are never a crate we need.
SKIP_DIRS = {".git", "target", "node_modules"}
# A GIT_CRATES entry inside the ebuild's declare block.
ENTRY_RE = re.compile(r"^\s*\[([^\]=]+)\]=['\"]([^'\"]+)['\"]")
BLOCK_BEGIN_RE = re.compile(r"^\s*declare\s+-A\s+GIT_CRATES=\(")


def die(message: str) -> None:
    print(f"error: {message}", file=sys.stderr)
    raise SystemExit(1)


def warn(message: str) -> None:
    print(f"warning: {message}", file=sys.stderr)


def normalize_url(url: str) -> str:
    """'git+https://host/org/repo.git' -> 'https://host/org/repo'."""
    url = url.removeprefix("git+").rstrip("/")
    return url[: -len(".git")] if url.endswith(".git") else url


def repo_name(url: str) -> str:
    return url.rstrip("/").rsplit("/", 1)[-1]


def iter_dep_tables(manifest: dict):
    """Yield (section-name, table) for every dependency table in the manifest."""
    for section in DEP_SECTIONS:
        table = manifest.get(section)
        if isinstance(table, dict):
            yield section, table

    workspace = manifest.get("workspace")
    if isinstance(workspace, dict):
        for section in DEP_SECTIONS:
            table = workspace.get(section)
            if isinstance(table, dict):
                yield f"workspace.{section}", table

    targets = manifest.get("target")
    if isinstance(targets, dict):
        for target, tables in targets.items():
            if not isinstance(tables, dict):
                continue
            for section in DEP_SECTIONS:
                table = tables.get(section)
                if isinstance(table, dict):
                    yield f"target.{target}.{section}", table

    patches = manifest.get("patch")
    if isinstance(patches, dict):
        for registry, table in patches.items():
            if isinstance(table, dict):
                yield f"patch.{registry}", table


def collect_git_deps(manifest: dict) -> dict[str, dict]:
    """Map crate name -> {url, rev, subdirectory, section} for git dependencies.

    Entries without a 'rev' cannot produce a valid GIT_CRATES value and are
    skipped with a warning; a name pinned to two different revisions keeps
    its first pin and warns about the clash.
    """
    deps: dict[str, dict] = {}
    inherited: list[str] = []
    for section, table in iter_dep_tables(manifest):
        for key, spec in table.items():
            if not isinstance(spec, dict):
                continue  # bare version requirement, no git source
            if "git" not in spec:
                if spec.get("workspace") is True:
                    inherited.append(str(spec.get("package") or key))
                continue
            url = normalize_url(str(spec["git"]))
            if not url:
                warn(f"{key} ({section}): empty git url; skipping")
                continue
            rev = spec.get("rev")
            if not rev:
                ref = spec.get("branch") or spec.get("tag")
                kind = "branch" if "branch" in spec else "tag" if "tag" in spec else "source"
                warn(f"{key} ({section}): git dependency pinned to a {kind}"
                     f"{' ' + str(ref) if ref else ''}, not a 'rev'; "
                     "GIT_CRATES needs a commit sha, skipping")
                continue
            name = str(spec.get("package") or key)
            rev = str(rev)
            if name in deps:
                old = deps[name]
                if (old["url"], old["rev"]) != (url, rev):
                    warn(f"{name} is pinned to two different revisions "
                         f"({old['url']}@{old['rev'][:12]} and {url}@{rev[:12]}); "
                         f"keeping the {old['section']} pin")
                continue
            deps[name] = {
                "url": url,
                "rev": rev,
                "subdirectory": spec.get("subdirectory"),
                "section": section,
            }

    unresolved = sorted(set(inherited) - deps.keys())
    if unresolved:
        warn("these dependencies inherit from the workspace and have no git "
             "source in this manifest: " + ", ".join(unresolved) +
             "; pass the workspace root manifest to resolve them")
    return deps


def find_tarball(repo: str, sha: str, distdir: Path) -> Path | None:
    for ext in (".gh", ".gl", ".gt", ""):
        candidate = distdir / f"{repo}-{sha}{ext}.tar.gz"
        if candidate.is_file():
            return candidate
    return None


def scan_tarball(path: Path) -> dict[str, str]:
    """Map every crate name in the archive to its directory ("" = repo root)."""
    found: dict[str, tuple[str, int]] = {}
    with tarfile.open(path) as tar:
        for member in tar.getmembers():
            parts = member.name.split("/")
            if not member.isfile() or parts[-1] != "Cargo.toml" or len(parts) < 2:
                continue
            if any(part in SKIP_DIRS for part in parts):
                continue
            directory = "/".join(parts[1:-1])
            handle = tar.extractfile(member)
            if handle is None:
                continue
            try:
                manifest = tomllib.loads(handle.read().decode("utf-8"))
            except (tomllib.TOMLDecodeError, UnicodeDecodeError):
                continue
            name = manifest.get("package", {}).get("name")
            if not name:
                continue
            if name in found:
                old_dir = found[name][0]
                warn(f"{path.name}: {name} in both {old_dir or 'repo root'} and "
                     f"{directory or 'repo root'}; keeping the shallowest")
                if directory and (not old_dir or len(directory) < len(old_dir)):
                    found[name] = (directory, len(directory))
                continue
            found[name] = (directory, len(directory))
    return {name: directory for name, (directory, _) in found.items()}


def resolve_path_template(name: str, url: str, sha: str, subdir: str | None,
                          distdir: Path, distdir_ok: bool,
                          scan_cache: dict[tuple[str, str], dict[str, str] | None],
                          ) -> str:
    """Build the '<repo>-%commit%[/<dir>]' template for one crate."""
    repo = repo_name(url)
    directory: str | None = None
    if subdir:
        directory = str(subdir).strip("/")
    elif distdir_ok:
        key = (repo, sha)
        if key not in scan_cache:
            tarball = find_tarball(repo, sha, distdir)
            if tarball is None:
                warn(f"no distfile for {repo}@{sha[:12]} in {distdir}; its crates "
                     "will be assumed to live at the repository root")
                scan_cache[key] = None
            else:
                scan_cache[key] = scan_tarball(tarball)
        layout = scan_cache[key]
        if layout is not None:
            directory = layout.get(name)
            if directory is None:
                warn(f"{name} ({repo}@{sha[:12]}): no Cargo.toml in the repo "
                     "tarball; assuming repository root")
    return f"{repo}-%commit%/{directory}" if directory else f"{repo}-%commit%"


def format_entry(name: str, url: str, sha: str, tmpl: str) -> str:
    return f"\t[{name}]='{url};{sha};{tmpl}'"


def find_block(lines: list[str], ebuild: Path) -> tuple[int, int]:
    """Locate the 'declare -A GIT_CRATES=(' ... ')' block; die if unusable."""
    begin = next((i for i, line in enumerate(lines)
                  if BLOCK_BEGIN_RE.match(line)), None)
    if begin is None:
        die(f"{ebuild}: no 'declare -A GIT_CRATES=(' block found; "
            "run pycargoebuild -i on it first")
    end = next((i for i in range(begin + 1, len(lines))
                if lines[i].strip() == ")"), None)
    if end is None:
        die(f"{ebuild}: unterminated 'declare -A GIT_CRATES=(' block")
    return begin, end


def existing_entries(lines: list[str], begin: int, end: int) -> dict[str, str]:
    entries = {}
    for line in lines[begin + 1:end]:
        match = ENTRY_RE.match(line)
        if match:
            entries[match.group(1)] = match.group(2)
    return entries


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Print or merge GIT_CRATES entries parsed from a Cargo.toml.",
        epilog="Without an ebuild argument every generated entry is printed; "
               "with one, only the entries the ebuild is missing.",
    )
    parser.add_argument("manifest", type=Path, help="path to Cargo.toml")
    parser.add_argument("ebuild", type=Path, nargs="?",
                        help="ebuild to compare against or update")
    parser.add_argument("-i", "--in-place", action="store_true",
                        help="append the missing entries to the ebuild")
    parser.add_argument("-d", "--distdir", type=Path,
                        default=Path("/var/cache/distfiles"),
                        help="distfiles directory (default: %(default)s)")
    args = parser.parse_args(argv)

    if args.in_place and args.ebuild is None:
        parser.error("-i/--in-place requires an ebuild argument")

    try:
        manifest = tomllib.loads(args.manifest.read_text(encoding="utf-8"))
    except OSError as exc:
        die(f"cannot read {args.manifest}: {exc}")
    except tomllib.TOMLDecodeError as exc:
        die(f"cannot parse {args.manifest}: {exc}")

    deps = collect_git_deps(manifest)
    if not deps:
        warn("no git-sourced dependencies in the manifest")
        return 0

    distdir_ok = args.distdir.is_dir()
    if not distdir_ok:
        warn(f"{args.distdir} is not a directory; in-repo crate paths will "
             "default to the repository root")

    scan_cache: dict[tuple[str, str], dict[str, str] | None] = {}
    entries: list[tuple[str, str, str, str]] = []
    for name in sorted(deps):
        dep = deps[name]
        tmpl = resolve_path_template(name, dep["url"], dep["rev"],
                                     dep["subdirectory"], args.distdir,
                                     distdir_ok, scan_cache)
        entries.append((name, dep["url"], dep["rev"], tmpl))

    if args.ebuild is None:
        for entry in entries:
            print(format_entry(*entry))
        return 0

    try:
        text = args.ebuild.read_text(encoding="utf-8")
    except OSError as exc:
        die(f"cannot read {args.ebuild}: {exc}")

    lines = text.splitlines(keepends=True)
    begin, end = find_block(lines, args.ebuild)
    existing = existing_entries(lines, begin, end)

    missing: list[tuple[str, str, str, str]] = []
    present = differing = 0
    for name, url, sha, tmpl in entries:
        want = f"{url};{sha};{tmpl}"
        current = existing.get(name)
        if current is None:
            missing.append((name, url, sha, tmpl))
            continue
        present += 1
        fields = current.split(";")
        if (fields[0], fields[1] if len(fields) > 1 else "") != (url, sha):
            warn(f"{args.ebuild.name} pins {name} to a different revision: "
                 f"{fields[0]}@{(fields[1] if len(fields) > 1 else '')[:12]} "
                 f"!= {url}@{sha[:12]}")
            differing += 1
        elif fields[:3] != want.split(";"):
            warn(f"{args.ebuild.name} pins {name} to the same revision but with "
                 f"a different path: '{current}' != '{want}'")
            differing += 1

    summary = (f"{present} of {len(entries)} entries already present"
               + (f", {differing} with a different value" if differing else ""))

    if not args.in_place:
        for entry in missing:
            print(format_entry(*entry))
        print(summary, file=sys.stderr)
        return 0

    if not missing:
        print(f"all {len(entries)} entries already present in {args.ebuild}",
              file=sys.stderr)
        return 0

    lines[end:end] = [format_entry(*entry) + "\n" for entry in missing]
    args.ebuild.write_text("".join(lines), encoding="utf-8")
    print(f"added {len(missing)} entries to {args.ebuild} ({summary})",
          file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())