# Third-party notices

## AI Mock adapter

The default base is [CopilotKit AI Mock 1.43.0](https://github.com/CopilotKit/aimock/tree/e86388010a33a524379dcd43e57a83a07096e7c0).
Copyright (c) 2025 CopilotKit. See the [upstream MIT terms](licenses/AIMock.txt).
The kit adds its launcher and request-context module alongside the upstream
bundle. The base image also contains upstream sample fixtures in
`/app/fixtures`. Demo recordings are mounted separately at `/fixtures`.

The base runs [Node.js 22.23.2](https://github.com/nodejs/node/tree/v22.23.2)
on Alpine Linux. The [Node.js notices](licenses/Node-22.23.2.txt) cover the
runtime and its bundled components. For Alpine packages such as BusyBox
and Git, consult `/lib/apk/db/installed` and the
[Alpine build recipes](https://gitlab.alpinelinux.org/alpine/aports).
Review these credits if replacing the pinned upstream image.

## Thing Description Directory

The directory uses [FastAPI](https://github.com/fastapi/fastapi) and
[Uvicorn](https://github.com/encode/uvicorn). The runtime test client uses
[HTTPX](https://github.com/encode/httpx). The direct dependencies are listed
in `directory/requirements.txt`. FastAPI uses the OpenTelemetry API under
[Apache 2.0](licenses/Apache-2.0.txt). The directory serves demo-owned documents
that reference the W3C WoT Thing Description and Discovery contexts.

The Python image retains the Python Software Foundation license at
`/usr/local/lib/python3.12/LICENSE.txt`. The installed packages, version
metadata and packaged licenses are in `/usr/local/lib/python3.12/site-packages`.
They include [certifi](https://github.com/certifi/python-certifi) and its
certificate bundle under [MPL 2.0](licenses/MPL-2.0.txt). The installed
`certifi` directory contains the Python sources and certificate data.
See [Debian sources](https://sources.debian.org/) for the system packages
and `/usr/share/doc` for their packaged copyright files.

## Redistributing builds

Third-party components retain their own licenses. Check the versions in
the actual layers, retain upstream credits and warranty disclaimers and
provide corresponding source when required. Rebuilding can change the set
of transitive dependencies.

GNU components come without warranty. See [GPL v2](licenses/GPL-2.0.txt),
[GPL v3](licenses/GPL-3.0.txt), [Library GPL v2](licenses/LGPL-2.0.txt),
[LGPL v2.1](licenses/LGPL-2.1.txt), [LGPL v3](licenses/LGPL-3.0.txt) and
the [GCC Runtime Library Exception](licenses/GCC-exception-3.1.txt)
where applicable. Users may replace LGPL libraries with compatible
modified versions and reverse engineer the application to debug those changes.
