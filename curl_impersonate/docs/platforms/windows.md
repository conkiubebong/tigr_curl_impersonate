# Windows x64

Tested on Windows 10 (19045) with DaoMai 0.2.7 and libcurl-impersonate 2.4.2: offline tests,
online fingerprint tests, certificate rejection, HTTP/2 and HTTP/3.

- Certificates come from the Windows store.
- The DLL is loaded at run time ([search order](../library.md)).
- Single-threaded: a request blocks the calling thread. Do not use the module from several
  threads; the receive buffers are shared.
