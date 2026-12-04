# Inflate part

`png_inflate.npk` ports the stored, fixed and dynamic block decoders and block loop from Mark Adler’s puff 2.3. The zlib wrapper checks CM, CINFO, FCHECK, FDICT, the advertised distance limit and the big-endian Adler-32 trailer. Both public entry points return the number of bytes consumed through the trailer, even when a refill has copied additional bytes. [puff source](https://raw.githubusercontent.com/madler/zlib/develop/contrib/puff/puff.c) · [RFC 1950](https://www.rfc-editor.org/rfc/rfc1950.html)

Each bit operation borrows the filled prefix of the 8192-byte window. A successful read commits its cursor. A short read leaves the cursor intact so refill can preserve the unread bytes and retry. A zero return from `idat_next` while more bytes are needed yields `IdatTooShort`. Exhausting the plain byte source yields `TruncatedInput`. Source errors propagate directly.

The contract supplies an exact output size. The part uses `TruncatedInput` if that buffer is too short for a literal, match or stored run, or if the final block produces too few bytes. Each match can read across block boundaries and from bytes written earlier in the same match.

## Part harness

Run `sh png/src/inflate/check.sh` from the repository root. The byte build uses the checkout’s dependencies. The stream build compiles the same Inflate source with a one-byte IDAT test double in a temporary directory under this part.

The harness compares output with the original bytes and checks the compressed byte count with trailing data present. Fixtures cover zlib levels 0–9, empty output, all three block types across refills, overlapping copies, a 32768-byte distance across blocks, and trailers at window boundaries. Refusal cases check the wrapper, both output-size mismatches, all eleven negative puff error mappings, truncation, and an injected IDAT CRC failure.

```text
Compiler commit 369603c4
npkc SHA-256 a924fbf0a6eaaaa565bc46f084bf8afafac6d7725746d3ddeb34cbbbbe5a2cbd
inflate_bytes -O0: 74 cases passed
inflate_bytes -O2: 74 cases passed
inflate_stream -O0: 75 cases passed
inflate_stream -O2: 75 cases passed
```

## Compiler notes

Possible borrow-checker over-refusal at `369603c4`. When the call below unwraps an optional pointer field, `npkc` reports `NITPICK-BORROW-015` on the first argument. The diagnostic treats the write through the pointer as a write to the containing struct. The expected result is acceptance because the callee writes the pointed-to integer and reads the byte array. The equivalent with a plain pointer field and no unwrap compiles. The refill path passes the optional by value to `pull` and unwraps it there.

```nitpick
mod:borrow;
struct:S = { int32->?:p; uint8[1]:buf; };
func:put = NIL(int32->:p, uint8[]:b) never fails {
    <-p = b[0i64] => int32;
    pass NIL;
};
func:fill = NIL(S->:s) never fails {
    pass (raw put(s.p ??! Unreachable, s.buf[0i64...1i64]));
};
```

The retry loop also encountered the pin’s documented DEF-399 limitation. A `while` condition testing `r.is_error` does not establish the error guard inside the body. This example receives `NITPICK-TAINT-001` at `r.err`. The implementation uses an explicit `if` guard.

```nitpick
mod:guard;
func:check = int32(Result<int32>:r) {
    while (r.is_error) unbounded { fail r.err; }
    pass 0i32;
};
```

## Delivery record

Queue line 29, **inflate part**, delivered by Astra (OpenAI, `gpt-6.2-astra`) on 2026-12-04 in `png/src/inflate/`.
