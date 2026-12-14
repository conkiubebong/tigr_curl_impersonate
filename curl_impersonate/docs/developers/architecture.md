# Architecture

```mermaid
flowchart LR
  A[Session / get, post] --> B[Backend.perform: one exchange]
  B --> C[CurlBackend: options]
  C --> D[WinCurlApi: LoadLibrary]
  C --> E[LinuxCurlApi: ELF imports]
```

Everything above `Backend` (redirects, cookies, parameters, credential scoping, error
classes, target aliases) is independent of libcurl. A new backend, such as a pure-Tigr TLS
and HTTP stack, subclasses `Backend`:

- `perform(req: WireRequest) -> WireResponse`: send one request, do not follow redirects, do
  not store cookies, decompress the body. Report failures in `error` with libcurl's numbers
  (-1 for an unknown target) so the public exceptions stay the same.
- `close()`, `version()`.

Pass it as `Session(backend=...)`, or `set_backend_factory(factory)` for all new sessions.
See `_backend.tg` for every field.

## FFI notes

- `curl_easy_setopt` and `curl_easy_getinfo` are variadic. Only integer and pointer arguments
  are used, which Windows x64 and SysV x86-64 pass like fixed ones.
- Windows resolves the functions with `GetProcAddress` and calls them through
  `@extern("C", indirect=True)`; the body and header callbacks are `@callback("C")`.
