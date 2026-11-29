#!/usr/bin/env python3
"""Assemble only rendered public files and validate their internal links."""

import argparse
import json
from pathlib import Path
import shutil
from urllib.parse import unquote, urlsplit

from check_activity_links import Document, require

ROOT = Path(__file__).resolve().parent.parent


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=ROOT / "_publish")
    args = parser.parse_args()
    output = args.output.resolve()
    require(not output.exists(), "Choose a new output directory; refusing to overwrite it.")
    manifest = json.loads((ROOT / "activities.json").read_text())
    require(manifest["delivery_url_configured"], "Configure the public notes URL first.")
    notes = ROOT / "site/_site"
    slides = ROOT / "slides/_output"
    require((notes / "index.html").is_file(), "Render the notes first.")
    require((slides / "index.html").is_file(), "Render the slides first.")
    require((slides / "workshop.pdf").is_file(), "Generate the slide PDF first.")
    require((slides / "worktree-fallbacks.zip").is_file(), "Build the fallback patch ZIP first.")
    shutil.copytree(notes, output)
    (output / "slides").mkdir()
    html = (slides / "index.html").read_text()
    html = html.replace('href="../../site/_site/', 'href="../')
    html = html.replace("Open local notes build", "Open notes on this site")
    (output / "slides/index.html").write_text(html)
    shutil.copy2(slides / "workshop.pdf", output / "slides/workshop.pdf")
    shutil.copy2(slides / "worktree-fallbacks.zip", output / "slides/worktree-fallbacks.zip")
    (output / ".nojekyll").touch()

    documents = {p: Document(p) for p in output.rglob("*.html")}
    prefix = urlsplit(manifest["notes_base_url"]).path
    for page, document in documents.items():
        for node in document.nodes:
            for attribute in ("href", "src"):
                href = node.attrs.get(attribute)
                if not href:
                    continue
                url = urlsplit(href)
                if url.scheme or url.netloc:
                    continue
                path = unquote(url.path)
                if path.startswith("/"):
                    require(path.startswith(prefix), f"Link escapes project URL: {href}")
                    target = output / path[len(prefix):]
                else:
                    target = page.parent / path if path else page
                target = target.resolve()
                require(target.is_relative_to(output), f"Link escapes publication: {href}")
                if target.is_dir():
                    target /= "index.html"
                require(target.exists(), f"{page.relative_to(output)}: missing {href}")
                if url.fragment and target in documents:
                    # Reveal fragment state is not an ordinary element ID.
                    if page == output / "slides/index.html" and path == "":
                        continue
                    require(unquote(url.fragment) in documents[target].ids,
                            f"{page.relative_to(output)}: missing anchor {href}")
    require((output / "setup/setup.sh").is_file(), "The setup-script download is missing.")
    print(f"PASS: publication files and internal links checked in {output}")


if __name__ == "__main__":
    main()
