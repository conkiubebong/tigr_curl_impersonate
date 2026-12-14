# The native library

Impersonation is done by [lexiforest/curl-impersonate](https://github.com/lexiforest/curl-impersonate),
a patched libcurl built with BoringSSL. This repository contains no binaries.

## Tested release

Version 2.4.2 (libcurl 8.23.0), from the
[official release page](https://github.com/lexiforest/curl-impersonate/releases/tag/v2.4.2).

| Archive | SHA-256 of the archive | Library inside | SHA-256 of the library |
| --- | --- | --- | --- |
| [libcurl-impersonate-v2.4.2.x86_64-win32.tar.gz](https://github.com/lexiforest/curl-impersonate/releases/download/v2.4.2/libcurl-impersonate-v2.4.2.x86_64-win32.tar.gz) | `ffcbd64545c6109c826976b22b46b7bea64d0b72e7ef3b65767364193499cef4` | `lib/libcurl-impersonate.dll` | `8e2a27920f191606ff755fd1fecd88543cd02621aaadd45d6e71f6ee77b81c41` |
| [libcurl-impersonate-v2.4.2.x86_64-linux-gnu.tar.gz](https://github.com/lexiforest/curl-impersonate/releases/download/v2.4.2/libcurl-impersonate-v2.4.2.x86_64-linux-gnu.tar.gz) | `41ef1eabf946270ba55056f5e1505ce28728fc736371a6d1c8810ad6ad2c8dba` | `libcurl-impersonate.so.4.8.0` | `17ee6420a4065348c5d4aad2d0dda76a82ac44af0c50683a1815638bcda7f6c8` |

## How the DLL is found (Windows)

In this order; the first that applies is the only one tried:

1. The absolute path given to `set_library_path(path)` before the first request.
2. The absolute path in the environment variable `CURL_IMPERSONATE_DLL`.
3. `libcurl-impersonate.dll` in the directory of the executable (the Windows default
   directories: application directory and System32).

The current directory and `PATH` are never searched, so a DLL planted in a download folder is
not picked up. Relative paths are refused. The DLL is loaded on the first request; a failure
is a `BackendError`. `library_path()` tells which one was loaded.

The library runs inside your process with full rights: take it only from the official
releases and check the hash.

## Linux

`libcurl-impersonate.so.4` is an ordinary ELF dependency. Put it in a library directory or set
`LD_LIBRARY_PATH`. The `.tar.gz` holds `libcurl-impersonate.so.4.8.0` plus symlinks.

## Licences and redistribution

If you ship the library with a program, ship the `LICENSE*` files of its archive too.

- Windows archive: curl-impersonate (MIT), curl (curl licence), BoringSSL (Apache-2.0 and
  others), brotli (MIT), c-ares (MIT), nghttp2, nghttp3, ngtcp2 (MIT), zlib, zstd. These are
  permissive: redistribution with the notices is allowed.
- Linux archive: the same plus **libidn2** (GPL-2.0-or-later or LGPL-3.0-or-later). Shipping
  that build carries LGPL/GPL obligations; review them first.

This is a summary of the files in the archives, not legal advice.
