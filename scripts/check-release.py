"""Check source notices, release tags and locally built kit images."""

import argparse
import os
import re
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
VERSION = (ROOT / "VERSION").read_text().strip()
IMAGES = {
    "WOTBOT_DEMO_KIT_AIMOCK_IMAGE": f"localhost/wotbot-demo-kit-aimock:{VERSION}",
    "WOTBOT_DEMO_KIT_DIRECTORY_IMAGE": f"localhost/wotbot-demo-kit-directory:{VERSION}",
}


def check_source():
    assert re.fullmatch(r"\d+\.\d+\.\d+", VERSION), "Invalid VERSION"
    if os.getenv("GITHUB_REF_TYPE") == "tag":
        assert os.getenv("GITHUB_REF_NAME") == f"v{VERSION}", "Release tag differs from VERSION"
    assert (ROOT / "LICENSE").read_text().startswith("MIT License")
    assert "DFKI" in (ROOT / "NOTICE.md").read_text()
    credits = (ROOT / "THIRD_PARTY_NOTICES.md").read_text()
    for path in re.findall(r"\]\((licenses/[^)]+)\)", credits):
        assert (ROOT / path).read_text().strip(), path
    base = (ROOT / "aimock/Dockerfile").read_text().splitlines()[0]
    assert base.endswith(
        "@sha256:163ecad18171e7d28752c386f448cc168bae71b2278d6b9e61a50f454860d8ed"
    ), "Review AI Mock and Node.js notices after changing the upstream base"
    assert "2025 CopilotKit" in (ROOT / "licenses/AIMock.txt").read_text()
    assert "Node.js contributors" in (ROOT / "licenses/Node-22.23.2.txt").read_text()


def check_images():
    settings = (ROOT / ".generated/images.env").read_text().splitlines()
    assert settings == [f"{key}={value}" for key, value in IMAGES.items()]
    for image in IMAGES.values():
        container = subprocess.check_output(["docker", "create", "--pull=never", image], text=True).strip()
        try:
            with tempfile.TemporaryDirectory() as tmp:
                subprocess.run(["docker", "cp", f"{container}:/usr/share/doc/wotbot-demo-kit/.", tmp], check=True)
                for name in ("LICENSE", "NOTICE.md", "THIRD_PARTY_NOTICES.md", "licenses"):
                    subprocess.run(["diff", "-r", ROOT / name, Path(tmp) / name], check=True)
        finally:
            subprocess.run(["docker", "rm", "-v", container], check=True, stdout=subprocess.DEVNULL)

    node = subprocess.check_output([
        "docker", "run", "--pull=never", "--rm", "--network=none", "--entrypoint", "node",
        IMAGES["WOTBOT_DEMO_KIT_AIMOCK_IMAGE"], "--version",
    ], text=True).strip()
    assert node == "v22.23.2", "Review Node.js notices after changing the AI Mock base"


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--images", action="store_true")
    args = parser.parse_args()
    check_source()
    if args.images:
        check_images()
    print(f"WoTBot demo kit {VERSION} checks passed")
