# Sessions and cookies

```python
from curl_impersonate import Response, Session


def main() -> None:
    s: Session = Session(impersonate="chrome", headers={"Accept-Language": "vi"}, timeout=20.0)
    s.get("https://httpbin.org/cookies/set/a/1")
    print(s.cookies.get("a"))
    r: Response = s.get("https://httpbin.org/cookies")
    print(r.text)
    s.close()


main()
```

A `Session` keeps cookies and reuses connections. Call `close()` when done (Tigr has no `with`).
It takes `impersonate`, `headers`, `params`, `cookies`, `auth`, `proxy`, `proxies`,
`proxy_auth`, `timeout`, `verify`, `ca_bundle`, `allow_redirects`, `max_redirects`,
`default_headers`, `base_url`, `http_version`, `psl`, `backend`. Settings given to a request
win; `verify`, `allow_redirects` and `default_headers` are on only if both leave them on.

Changing `impersonate` between requests drops the kept connections, so that each request has
the fingerprint it asked for.

## Cookies

`s.cookies` has `get(name)`, `get_dict()`, `all()`, `set(name, value, domain="", path="/")`,
`delete(name)`, `clear()`, `len()` and `in`.

Server cookies live in a [tigr_cookie](https://github.com/conkiubebong/tigr_cookie) jar and go
only where their host, Domain, Path and Secure attributes allow. A cookie you set without a
domain, or pass as `cookies=` to one request, goes to the host of your URL but not along a
redirect to another host.

The jar has no public suffix list by default, so only single-label suffixes such as `com` are
refused as a cookie Domain. If you talk to untrusted sites under suffixes like `co.uk`, pass
`psl=from_text(...)` from the `cookie` module.
