# Linux x86-64

Call `use_linux()` once before the first request:

```python
from curl_impersonate import Response, get
from curl_impersonate.linux import use_linux


def main() -> None:
    use_linux()
    r: Response = get("https://tls.browserleaks.com/json", impersonate="chrome")
    print(r.text)


main()
```

```sh
daomai build app.tg -o app --target=linux --path <repository> --path <each dependency>
LD_LIBRARY_PATH=<directory with libcurl-impersonate.so.4> ./app
```

Verified with `tests/test_linux.tg` on Debian 13 under WSL2 (cross-built on Windows): TLS
fingerprints, a redirect with a cookie, a POST, certificate rejection. The offline test suite
has not been run on Linux. `set_library_path` and `CURL_IMPERSONATE_DLL` have no effect there.
Responses are collected with `open_memstream`, because Tigr has no C callbacks on Linux.

See [the library licences](../library.md) before shipping the Linux `.so`.
