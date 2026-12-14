# WoTBot demo kit

Reusable runtime pieces for WoTBot demos. Version `0.2.0` contains the AI Mock
adapter and read-only WoT Thing Description Directory. Each demo owns its TDs,
participant manifest, recordings, prompts, data services, and Compose wiring.

## Shared components

- `aimock/wotbot-aimock.mjs` adds proxy, record, hybrid, replay, and rekey
  modes around CopilotKit AI Mock. It handles OpenAI and OpenRouter upstreams,
  stable request matching, ID remapping, request dumps, and replay speed.
- `aimock/rewrite-aimock-fixtures.mjs` updates recorded fixtures after text
  changes. Run it from a demo repository root so paths resolve there.
- `directory/wot_directory.py` implements the three read-only endpoints used by
  WoTBot's `wot-tdd` provider. `manifest_directory.py` serves a participant
  selected from a demo-owned JSON manifest.

## Build from source

From 0.2.0, build both images from this checkout with Docker and Buildx.
GitHub Actions verifies builds on branches, pull requests and tags without
publishing images. The directory now uses Python directly and needs no WoT
Replay image. The adapter still uses the upstream CopilotKit AI Mock base.
Both Dockerfiles pin their base images by digest.

```sh
make build
```

This runs `./build-images.sh` for the builder's platform and writes
`.generated/images.env` with the local image names.

```dotenv
WOTBOT_DEMO_KIT_AIMOCK_IMAGE=localhost/wotbot-demo-kit-aimock:0.2.0
WOTBOT_DEMO_KIT_DIRECTORY_IMAGE=localhost/wotbot-demo-kit-directory:0.2.0
```

To migrate a demo from 0.1.3, replace its two published image references
with the following Compose settings. Keep the demo's service names, mounts,
environment and ports. Remove any policy that forces pulls for local builds.

```yaml
services:
  aimock:
    image: ${WOTBOT_DEMO_KIT_AIMOCK_IMAGE:?Build the demo kit first}
  directory:
    image: ${WOTBOT_DEMO_KIT_DIRECTORY_IMAGE:?Build the demo kit first}
```

From a sibling demo checkout with a `.env` file, start the services with
the generated settings.

```sh
docker compose --env-file .env --env-file ../wotbot-demo-kit/.generated/images.env up -d
```

Only `./build-images.sh --registry registry.example.org/team` pushes images.
That mode requires registry credentials and `jq` and writes digest references.
Use `--output DIR` to write `DIR/images.env` elsewhere. For releases, update
`VERSION`, rebuild and use a matching `v<version>` tag.

Each demo mounts its own configuration, participant code, TDs and fixtures.
To rewrite a demo's recorded fixtures, run the kit script from that demo's root.

```sh
node ../wotbot-demo-kit/aimock/rewrite-aimock-fixtures.mjs <rules.json>
```

## Configuration

AI Mock expects `/fixtures` for recordings and `/requests` for optional request
dumps. `AIMOCK_MODE=live` is accepted as an alias for `proxy` for older Data
Summit setups. `AIMOCK_PROVIDER` is `openai` or `openrouter`.
`AIMOCK_UPSTREAM_URL` specifies a provider origin. The older
`AIMOCK_UPSTREAM_BASE_URL` setting accepts an OpenAI-compatible `/v1` base URL.
The upstream key is `AIMOCK_UPSTREAM_API_KEY`.

The manifest directory expects `PARTICIPANT_KEY` and
`PARTICIPANT_BASE_URL`. `PARTICIPANT_MANIFEST` points to the demo's JSON
manifest and `PARTICIPANT_TD_DIR` to its TD directory. A manifest entry has
`service`, `title`, `description`, `tags`, and a list of TD filenames in
`things`. The directory image serves metadata only. TD forms may call other
services.

## Checks

Use Node.js 22 and a Python 3.12 virtual environment for the source tests.
The image checks also need Docker with Buildx.

```sh
python -m pip install -r directory/requirements.txt
make check
make check-images
```

Each demo also runs its own manifest and Compose checks.

## License

The kit uses the [MIT License](LICENSE). See [NOTICE.md](NOTICE.md),
[third-party notices](THIRD_PARTY_NOTICES.md) and [license texts](licenses/).
Both images include these files in `/usr/share/doc/wotbot-demo-kit/`.
Demo recordings, manifests and TDs have their own terms.
