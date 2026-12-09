"""Generate player-facing build notes from conventional commit subjects."""

import argparse
import os
from pathlib import Path
import re
import subprocess
from urllib.parse import quote
import uuid


PREFIX = re.compile(r"^(feat|fix|perf)(?:\(([^)]+)\))?(!)?:\s+(.+)$")
VERSION = re.compile(r"^v?\d+(?:\.\d+)*(?:[-+][0-9A-Za-z.-]+)?$")
SECTIONS = {"feat": "Added", "fix": "Fixed", "perf": "Improved"}


def git(*args, check=True):
    return subprocess.run(
        ["git", *args], check=check, capture_output=True, text=True, encoding="utf-8"
    )


def previous_tag(tagged):
    # Exclude the current release commit when finding the previous version.
    start = "HEAD^" if tagged else "HEAD"
    if git("rev-parse", "--verify", start, check=False).returncode:
        return None
    tags = git("tag", "--merged", start).stdout.splitlines()
    matches = [f"--match={tag}" for tag in tags if VERSION.fullmatch(tag)]
    if not matches:
        return None
    return git("describe", "--tags", "--abbrev=0", *matches, start).stdout.strip()


def notes_from_subjects(subjects):
    grouped = {kind: [] for kind in SECTIONS}
    seen = set()
    for subject in subjects:
        match = PREFIX.fullmatch(subject.strip())
        if not match:
            continue
        kind, scope, breaking, text = match.groups()
        if scope and scope.lower() == "internal":
            continue
        text = ("**Breaking change:** " if breaking else "") + text
        if text not in seen:
            grouped[kind].append(text)
            seen.add(text)
    sections = [
        f"### {SECTIONS[kind]}\n" + "\n".join(f"- {text}" for text in items)
        for kind, items in grouped.items() if items
    ]
    return "\n\n".join(sections) or "Maintenance release."


def discord_message(version, notes, release_url):
    # Preserve whole lines and reserve room for links within Discord's content limit.
    notes = notes.replace("@", "@\u200b")
    lines = []
    for line in notes.splitlines():
        candidate = "\n".join([*lines, line])
        if len(candidate.encode("utf-16-le")) // 2 > 1000:
            lines.append("… Full changelog linked below.")
            break
        lines.append(line)
    title = version.replace("@", "@\u200b")
    return (
        f"**Quick Aura Filters — {title}**\n\n"
        + "\n".join(lines)
        + f"\n\n[Full changelog & download](<{release_url}>)"
        + "\n[CurseForge](<https://www.curseforge.com/wow/addons/quick-aura-filters-elvui-plugin>)"
        + " • [Wago](<https://addons.wago.io/addons/quick-aura-filters-elvui-plugin>)"
        + "\n[Help & community](<https://repoocreforged.dev/discord>)"
        + " • [Support Repooc Reforged](<https://discord.com/servers/repooc-reforged-1162274244487561216>)"
    )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=Path("CHANGELOG.md"))
    args = parser.parse_args()
    if git("rev-parse", "--is-shallow-repository").stdout.strip() == "true":
        raise SystemExit("Changelog requires full history. Use fetch-depth: 0.")
    tagged = os.environ.get("GITHUB_REF_TYPE") == "tag"
    tag = os.environ.get("GITHUB_REF_NAME", "") if tagged else ""
    if tagged and not VERSION.fullmatch(tag):
        raise SystemExit("Release tags must be version numbers, such as 0.1.0 or v0.1.0-beta.1.")
    previous = previous_tag(tagged)
    revision_range = f"{previous}..HEAD" if previous else "HEAD"
    subjects = git("log", "--no-merges", "--reverse", "--format=%s", revision_range).stdout.splitlines()
    notes = notes_from_subjects(subjects)
    version = tag or f"Development ({git('rev-parse', '--short', 'HEAD').stdout.strip()})"
    args.output.write_text(f"## {version}\n\n{notes}\n", encoding="utf-8")
    summary = os.environ.get("GITHUB_STEP_SUMMARY")
    if summary:
        with open(summary, "a", encoding="utf-8") as handle:
            handle.write(args.output.read_text(encoding="utf-8"))
    output = os.environ.get("GITHUB_OUTPUT")
    if output and tagged:
        repository = os.environ["GITHUB_REPOSITORY"]
        server = os.environ.get("GITHUB_SERVER_URL", "https://github.com")
        release_url = f"{server}/{repository}/releases/tag/{quote(tag, safe='')}"
        content = discord_message(version, notes, release_url)
        delimiter = uuid.uuid4().hex
        with open(output, "a", encoding="utf-8") as handle:
            handle.write(f"discord_content<<{delimiter}\n{content}\n{delimiter}\n")
    print(f"Generated {args.output} from {revision_range}")


if __name__ == "__main__":
    main()
