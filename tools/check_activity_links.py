#!/usr/bin/env python3
"""Check rendered exercise handoffs locally; does not assert public deployment."""

from html.parser import HTMLParser
import json
from pathlib import Path
from urllib.parse import urlsplit
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parent.parent


class Node:
    def __init__(self, tag, attrs=None):
        self.tag = tag
        self.attrs = dict(attrs or [])
        self.children = []

    def text(self):
        return " ".join(child.text() if isinstance(child, Node) else child
                        for child in self.children)

    def has_class(self, value):
        return value in self.attrs.get("class", "").split()


class Document(HTMLParser):
    VOID = {"area", "base", "br", "col", "embed", "hr", "img", "input",
            "link", "meta", "param", "source", "track", "wbr"}

    def __init__(self, path):
        super().__init__(convert_charrefs=True)
        self.nodes = []
        self.ids = {}
        self.stack = [Node("document")]
        self.feed(path.read_text())

    def handle_starttag(self, tag, attrs):
        node = Node(tag, attrs)
        self.stack[-1].children.append(node)
        self.nodes.append(node)
        if "id" in node.attrs:
            self.ids[node.attrs["id"]] = node
        if tag not in self.VOID:
            self.stack.append(node)

    def handle_startendtag(self, tag, attrs):
        self.handle_starttag(tag, attrs)
        if tag not in self.VOID:
            self.handle_endtag(tag)

    def handle_endtag(self, tag):
        for index in range(len(self.stack) - 1, 0, -1):
            if self.stack[index].tag == tag:
                self.stack = self.stack[:index]
                break

    def handle_data(self, text):
        self.stack[-1].children.append(text)


def normalise(text):
    return " ".join(text.split())


def require(condition, message):
    if not condition:
        raise SystemExit("FAIL: " + message)


def activity_node(document, activity, css_class):
    matches = [node for node in document.nodes
               if node.attrs.get("data-activity") == activity["id"]
               and node.has_class(css_class)]
    require(len(matches) == 1, f'{activity["id"]}: expected one {css_class}')
    return matches[0]


def main():
    manifest = json.loads((ROOT / "activities.json").read_text())
    slides_path = ROOT / "slides/_output/index.html"
    require(slides_path.exists(), "Render slides and site before checking handoffs.")
    slides = Document(slides_path)
    require("thursday" not in (ROOT / "slides/index.qmd").read_text().lower(),
            "Use generic workflow framing in the deck; keep extension details in the notes.")
    notes_root = ROOT / "site/_site"
    index = Document(notes_root / "index.html")
    require("exercises" in index.ids, "Notes exercise index is missing.")
    index_links = {n.attrs.get("href") for n in index.nodes if n.tag == "a"}

    for activity in manifest["activities"]:
        identity = activity["id"]
        notes = Document(notes_root / activity["path"])
        require(activity["anchor"] in notes.ids, identity + ": missing start anchor")
        require(activity["finish_anchor"] in notes.ids, identity + ": missing finish anchor")
        require(identity + "-slide" in slides.ids, identity + ": missing exercise slide")
        title = activity["label"] + " — " + activity["title"]
        require(title in normalise(notes.ids[activity["anchor"]].text()),
                identity + ": notes title differs")
        require(title in normalise(slides.ids[identity + "-slide"].text()),
                identity + ": slide title differs")
        slide_card = activity_node(slides, activity, "activity-handoff")
        notes_card = activity_node(notes, activity, "activity-checkpoint")
        for field in ("start", "finish", "outcome"):
            require(normalise(activity[field]) in normalise(slide_card.text()),
                    identity + ": slide " + field + " differs")
            require(normalise(activity[field]) in normalise(notes_card.text()),
                    identity + ": notes " + field + " differs")

        url = manifest["notes_base_url"] + activity["path"] + "#" + activity["anchor"]
        links = {n.attrs.get("href") for n in slides.nodes if n.tag == "a"}
        require(url in links, identity + ": missing online instructions link")
        finish_url = (manifest["notes_base_url"]
                      + activity.get("continuation_path", activity["path"]) + "#"
                      + activity.get("continuation_finish_anchor", activity["finish_anchor"]))
        require(finish_url in links, identity + ": missing direct finish-checkpoint link")
        local = "../../site/_site/" + activity["path"] + "#" + activity["anchor"]
        require(local in links, identity + ": missing local instructions link")
        require((slides_path.parent / urlsplit(local).path).resolve().exists(),
                identity + ": local notes file does not exist")
        require(activity["path"] + "#" + activity["anchor"] in index_links,
                identity + ": missing exercise-index link")
        svg = ET.parse(ROOT / "slides/assets/activities" / (identity + ".svg"))
        description = svg.getroot().find("{http://www.w3.org/2000/svg}desc")
        require(description is not None and description.text == url,
                identity + ": QR destination metadata is stale; regenerate QR artwork")
        if activity.get("continuation_path"):
            continuation = Document(notes_root / activity["continuation_path"])
            for field in ("continuation_anchor", "continuation_finish_anchor"):
                require(activity[field] in continuation.ids,
                        identity + ": missing Part B anchor " + activity[field])
            part_b = "../" + activity["continuation_path"] + "#" + activity["continuation_anchor"]
            require(any(n.attrs.get("href") == part_b for n in notes.nodes if n.tag == "a"),
                    identity + ": Part A does not link to Part B")
        print("PASS:", title)
    print("Local targets, shared checkpoints and QR metadata match.")
    print("Public/internal hosting availability is a separate delivery check.")


if __name__ == "__main__":
    main()
