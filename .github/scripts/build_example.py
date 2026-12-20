"""Build the example using its locked release or the current SDK checkout."""

import argparse
import base64
import json
import os
from pathlib import Path
import re
import subprocess
from urllib.parse import urljoin, urlparse
from urllib.request import url2pathname


PACKAGE = "open_video_flutter_sdk"
WRAPPER_URL = "https://github.com/ezoic/open-video-flutter-sdk.git"
REPO = Path(__file__).resolve().parents[2]
EXAMPLE = REPO / "example"
LOCKFILE = EXAMPLE / "pubspec.lock"
OVERRIDE = EXAMPLE / "pubspec_overrides.yaml"
PACKAGE_CONFIG = EXAMPLE / ".dart_tool/package_config.json"
BUILD_ARGS = {
    "android": ["apk", "--debug"],
    "ios": ["ios", "--simulator", "--debug", "--no-codesign"],
}


def sdk_block(path):
    # Match the SDK entry at the indentation used by pubspec and pub's lockfile.
    blocks = re.findall(rf"^  {PACKAGE}:[ \t]*\n((?:^ {{4}}[^\n]*\n?)+)", path.read_text(), re.M)
    if len(blocks) != 1:
        raise ValueError(f"Expected one {PACKAGE} block in {path.name}")
    return blocks[0]


def sdk_field(block, indent, name):
    values = re.findall(rf"^ {{{indent}}}{name}:[ \t]+([^\n]+)$", block, re.M)
    if len(values) != 1:
        raise ValueError(f"Expected one SDK {name} field")
    return values[0].strip().strip("\"'")


def release_pin_matches():
    version = re.findall(r"^version:[ \t]+([^\s]+)[ \t]*$", (REPO / "pubspec.yaml").read_text(), re.M)
    if len(version) != 1 or not re.fullmatch(r"\d+\.\d+\.\d+(?:-[0-9A-Za-z.]+)?", version[0]):
        raise ValueError("Expected one SDK version in pubspec.yaml")
    return sdk_field(sdk_block(EXAMPLE / "pubspec.yaml"), 6, "ref") == f"v{version[0]}"


def package_root():
    packages = json.loads(PACKAGE_CONFIG.read_text())["packages"]
    roots = [item["rootUri"] for item in packages if item["name"] == PACKAGE]
    if len(roots) != 1:
        raise ValueError(f"Expected one {PACKAGE} in package_config.json")
    uri = urlparse(urljoin(PACKAGE_CONFIG.as_uri(), roots[0]))
    if uri.scheme != "file" or uri.netloc or uri.query or uri.fragment:
        raise ValueError("Expected a local file URI for the SDK package root")
    return Path(url2pathname(uri.path)).resolve(strict=True)


def flutter(*args, env=None):
    subprocess.run(["flutter", *args], cwd=EXAMPLE, env=env, check=True)


def resolve_release(github_auth):
    if not github_auth:
        flutter("pub", "get", "--enforce-lockfile")
        return

    token = os.environ.pop("WRAPPER_READ_TOKEN", "")
    if not token:
        raise ValueError("Missing wrapper read token")
    encoded = base64.b64encode(f"x-access-token:{token}".encode()).decode("ascii")
    header = f"AUTHORIZATION: basic {encoded}"
    for secret in (token, encoded, header):
        print(f"::add-mask::{secret}", flush=True)
    flutter("pub", "get", "--enforce-lockfile", env={
        **os.environ,
        "GIT_CONFIG_COUNT": "1",
        "GIT_CONFIG_KEY_0": f"http.{WRAPPER_URL}.extraheader",
        "GIT_CONFIG_VALUE_0": header,
    })


def build_release(build_args, github_auth):
    if not release_pin_matches():
        raise ValueError("The example tag differs from the current SDK version")
    if OVERRIDE.exists() or OVERRIDE.is_symlink():
        raise ValueError("Remove the existing example override before building a release")
    original_lock = LOCKFILE.read_bytes()
    resolve_release(github_auth)
    if LOCKFILE.read_bytes() != original_lock:
        raise ValueError("Released dependency resolution changed example/pubspec.lock")

    manifest = sdk_block(EXAMPLE / "pubspec.yaml")
    locked = sdk_block(LOCKFILE)
    tag = sdk_field(manifest, 6, "ref")
    commit = sdk_field(locked, 6, "resolved-ref")
    if (
        sdk_field(locked, 4, "source") != "git"
        or sdk_field(locked, 6, "path") != "."
        or sdk_field(manifest, 6, "url") != WRAPPER_URL
        or sdk_field(locked, 6, "url") != WRAPPER_URL
        or sdk_field(locked, 6, "ref") != tag
        or not re.fullmatch(r"v\d+\.\d+\.\d+(?:-[0-9A-Za-z.]+)?", tag)
        or not re.fullmatch(r"[0-9a-f]{40}", commit)
    ):
        raise ValueError("Expected the SDK lockfile to match the released Git pin in pubspec.yaml")

    root = package_root()
    if root == REPO:
        raise ValueError("Expected a separate SDK Git checkout for the released build")
    git = subprocess.check_output(
        ["git", "-C", str(root), "rev-parse", "--show-toplevel", "HEAD"], text=True,
    ).splitlines()
    if git != [str(root), commit]:
        raise ValueError(f"Expected the SDK Git checkout at locked commit {commit}")
    print(f"Released SDK {tag} ({commit}): {root}", flush=True)
    flutter("build", *build_args, "--no-pub")


def build_checkout(build_args):
    original_lock = LOCKFILE.read_bytes()
    # Exclusive creation protects any override already present on the machine.
    override_file = OVERRIDE.open("x")
    try:
        with override_file:
            override_file.write(f"dependency_overrides:\n  {PACKAGE}:\n    path: ../\n")
        flutter("pub", "get")
        if package_root() != REPO:
            raise ValueError(f"Expected the SDK package root to be {REPO}")
        print(f"Checkout SDK: {REPO}", flush=True)
        flutter("build", *build_args, "--no-pub")
    finally:
        try:
            LOCKFILE.write_bytes(original_lock)
        finally:
            OVERRIDE.unlink()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("mode", choices=("released-pin", "released", "checkout"))
    parser.add_argument("platform", choices=BUILD_ARGS, nargs="?")
    parser.add_argument("--github-auth", action="store_true", help="Use the workflow's wrapper read token")
    args = parser.parse_args()
    if args.mode == "released-pin":
        if args.platform:
            parser.error("released-pin does not take a platform")
    elif not args.platform:
        parser.error("a platform is required for builds")
    if args.github_auth and args.mode != "released":
        parser.error("--github-auth is only available for released builds")
    if not args.github_auth:
        os.environ.pop("WRAPPER_READ_TOKEN", None)

    try:
        if args.mode == "released-pin":
            print("true" if release_pin_matches() else "false")
        elif args.mode == "released":
            build_release(BUILD_ARGS[args.platform], args.github_auth)
        else:
            build_checkout(BUILD_ARGS[args.platform])
    except (OSError, ValueError, KeyError, TypeError, subprocess.CalledProcessError) as error:
        parser.exit(1, f"Example {args.mode} build failed: {error}\n")


if __name__ == "__main__":
    main()
