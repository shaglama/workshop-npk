# Writers' rules: the current text, in one place (top_8, Wed 2026-12-09 10:54 EST)

These rules apply to every program, harness and seam suite written by outside helpers (Muse, Duet, Gemini, Sol and others) on the public Nitpick compiler's main (9fab5690 and later). Almost every rule covers a compiler fault that is open on main, or one whose fix hasn't yet been confirmed; a few are notes on how the language reads (rule 174). Each stands until management says it lifts. A fault number such as DEF-418 is only a label: you needn't look it up. **This file is the master copy:** tasks and queues point here or copy it whole, and when a rule changes, this file changes first.

**Where they come from:** the two unnumbered rules below, then every numbered rule from 63 to 174 that still applies to such code. That set was found by a census of the older rules on 12-09 and checked by the compiler manager, and an outside cold read (Gemini) shaped this wording. A later widening of a rule follows it on its own line.

**The limits these rules assume:** no `wild`, `wildx`, `extern`, `mcpy`, `mmov` or `memset`. Rules that arise only with those are not listed here. If a task needs one of them, ask management first.

**Standing close, for every rule:** if a program you're writing hits one of these faults, or you think it might, stop that program and report the minimal repro. Don't probe it. No fault numbers: report a POSSIBLE FAULT.

## Terms used in these rules (a short glossary; the specs in `meta/specs/` are the authority)

- **park / parks:** an `async` task suspends and gives up its thread until it can go on: at an `await`, at a `suspend_*` call, or at a channel operation that can't proceed yet. The spec says the task *suspends* (CONCURRENCY_REFERENCE). "Across a park" means a value lives on from before the suspension to after it.
- **`when` / `then` / `end`:** a `while` loop that remembers whether its body ran. `then` runs if the body ran at least once (an early `break` included). `end` runs only if it never ran (CONTROL_REFERENCE §2.2).
- **`is`:** the ternary, `is cond : a : b`, for example `is x > 0 : 1 : -1` (OP_REFERENCE).
- **`?|`:** `r ?| d` is the `Result` `r`'s value, or `d` if it failed.
- **`??`:** `o ?? d` is the `Optional` `o`'s value, or `d` if it is `NIL`.
- **`?!`:** `r ?! E` is the `Result` `r`'s value. If it failed, the program's `failsafe` is called with the error `E`.
- **`??!`:** `o ??! E` is the `Optional` `o`'s value. If it is `NIL`, `failsafe` is called with `E` (OP_REFERENCE §0's level 17 and 18 rows).
- **`raw f(…)`:** unwraps a `Result` from a call whose callee is `never fails`: a checked, zero-cost unwrap, not a bypass (TYPE_REFERENCE, `raw` vs `drop` vs `discard`). In the rules' examples, `raw getq(sp)` just means "the value getq returns".
- **sealed page / seal:** memory from `wildx`, made executable by `wildx_seal` before it is called. Outside writers don't use `wildx`, so in rules 79, 82, 86 and 88 only the `Result` half applies to you.
- **`$$i` / `$$m`:** `$$i x` takes `x`'s address under a shared claim: many readers may hold one, and nothing may write an overlapping place while it lives. `$$m x` takes it under an exclusive claim: no other access of an overlapping place while it lives (OP_REFERENCE, D-286). "Claimed storage" is the place so claimed.
- **lending and consuming `pick`:** a lending `pick (v)` binds each name as a read-only view into the selector's own storage, and the selector can't be written while such a view is live. A consuming `pick (move(v))` takes the value apart: its bindings own their payloads and drop at the arm's end, and `v` is moved-from afterwards (CONTROL_REFERENCE, D-266, D-216).
- **a range of a parameter:** a slice of it taken with a range, `p[a..b]` (inclusive of `b`) or `p[a...b]` (exclusive of `b`). This is the reverse of Rust's dots.
- **`sys`:** the one raw-syscall builtin, `sys(NR, args…)` (BUILTIN_REFERENCE). A read-class syscall (such as `read`) writes into the buffer it's handed.
- **the encoder / a verified (`--elide`) build:** the verifier translates the program into logic (the encoder) and removes run-time checks it proves can't fire. The `--elide` rules matter only if you build that way.
- **a view:** a reference into storage it doesn't own: a slice, a `pick` binding, `string_bytes(s)` and the like. It mustn't outlive the owner, or survive a write that frees or replaces what it sees. A `pick` binding is read-only. A slice taken with a range can be written through.

## The two general rules

**The `#size_of` rule (v3.1, DEF-920).** In an array length, a module or local constant, a comptime value, an `assert_static`, or the operand of a same-width cast: write `#size_of` only of a scalar, or of a plain, non-generic struct declared earlier in the same file. An instance of a generic struct counts as a generic, even when the struct is declared first. For anything else (an enum, `List<…>` or any other built-in generic, an Optional, a type parameter, an array type, a type declared later), read the size at run time instead, in a variable or an `if`. Never size a struct's array field by `#size_of` of a type declared after that struct.

**The pointer-parameter rule (DEF-348).** Don't re-point a pointer parameter, and don't take the address of a pointer parameter's own slot (or a copy read back from it), to hand it on to a writer while the caller holds a view into what it reaches: the checker can miss a write made two calls down. Hand on the parameter itself (`W(pp)`); that form is checked.

## The numbered rules

**Rule 65** (DEF-494, DEF-487). In an `async` function, when a `when` body parks, read any outer local after the `await` as well as before it (`discard(x);`), or use `while`. When a loop's body parks, a local that only its `decreases` or `invariant` reads needs another mention in the loop's condition or body. Don't write a backward `fall` over a park.

**Rule 66** (DEF-496). In an `async` function, don't `await` or call `suspend_*` in a macro body, and don't call a macro whose body reads `#caller(…)` after a park: write it out.

**Rule 67** (DEF-497). Hoist a value `pick` whose arm parks inside an `if` or a loop, unless it's the statement's first evaluation.

**Rule 68** (DEF-500). In a `pick` with an arm that binds a name, over a place another pointer can name (anything but a local or by-value parameter whose address is never taken), that arm only reads, until the compiler enforces it: no store through a pointer, no call with a pointer, a `List`, a `dyn` or a generic argument, no `await`. And in any `pick` with an arm that binds, no guard on any arm may write the selector or its path: no assignment, `move`, `@`, or pointer-receiver call.

**Rule 69** (DEF-501). don't hold a view of a value across a call to a function that hands a pointer to that value to a spawned task; the compiler won't refuse it yet.

**Rule 70** (DEF-502). don't hand a `thread` task a plain pointer to anything but a lock, a channel, an atomic or a shared arena; the compiler won't refuse it yet.

**Rule 71** (DEF-505). Declare every binding that holds or can reach a lock before any binding that can come to hold its guard.

**Rule 72** (DEF-509, DEF-565). Don't store an address or a view of a macro's own local through `#caller` in an expression macro, or declare a lock there and acquire it after.

**Rule 74** (DEF-512). don't put a plain pointer or slice, a value holding one, or a guard into a `Mutex`, `RwLock`, atomic, arena or shared arena, unless what it points at outlives the cell and everything that can read it. The compiler doesn't check this yet.

**Rule 75** (DEF-515). In a function that hands back a guard or a value holding one, reach the lock through the pointer or slice parameter itself (`m.acquire(d)`, `(<-m).acquire(d)`, `pm.m.acquire(d)`, `ps[0i64].acquire(d)`), not through a local copy of it (`q = pm; q.m.acquire(d)`, `(<-q).acquire(d)`, `q = ps; q[0i64].acquire(d)`). A copy that is itself the receiver (`q = m; q.acquire(d)`) is checked. The compiler doesn't see the others yet.

**Rule 76** (DEF-517, DEF-567). A function that hands back a view, a pointer or a guard through a `for` or `pick` binding, or a variadic parameter's element, isn't checked: the compiler doesn't see that it came from the parameter. Don't hand one back past the call that owns what it reaches, and prefer `ps[i]` or `e.s`, which are checked.

**Rule 77** (DEF-519, DEF-567). Don't return a variadic tail whole or store it past the call: the compiler doesn't refuse it yet. Copy what you need.

**Rule 78** (DEF-520). A `where` guard that moves or frees a value: no later arm of that `pick` may read it, move it or select on it, and the compiler doesn't check this yet. Put the move in the arm's body.

**Rule 79** (DEF-522, DEF-551, DEF-556, DEF-552, DEF-523, DEF-555). After a loop that may rewrite a `Result` or a sealed page, test `is_error` again before reading `.value`, and seal the page again before calling it. The analysis doesn't see the rewrite.

**Rule 80** (DEF-525, DEF-551, DEF-556, DEF-552, DEF-523). A `defer` in an inner block, an arm or a loop body runs when that block ends, and the analysis doesn't carry what it moved, freed or re-assigned past the block. Don't read it after that block.

**Rule 81** (DEF-526). In a value `pick`, don't `give` from inside an `if` or a loop before the arm has assigned or tested what's read after the pick; the analysis reads the arm's end only.

**Rule 82** (DEF-527). Don't assign, test `is_error` or seal inside a value `pick` in the branch of an `is`, or on the right of `&&`, `||`, `??` or `?|`; the analysis counts it as done even when that operand doesn't run.

**Rule 83** (DEF-528). Don't make an `arena<T>` or `shared_arena<T>` in a generic body at a `T` that owns anything or holds a guard, and count a `dyn` type as owning. The compiler asks only where the type is spelled. Write `move(x)` when you put an owner into any arena.

**Rule 84** (DEF-530). Don't put a guard inside a `dyn`, and don't hand one back in a `dyn`: the lock-order check can't see the hold. That covers a generic's `T`-to-`dyn` too.

**Rule 85** (DEF-533). In a generic `async` function, don't declare a `T` local before an `await` unless you use it after that `await`: its drop reads a slot the function didn't keep.

**Rule 86** (DEF-535, DEF-551, DEF-556, DEF-552, DEF-523). In a value `pick`, don't `defer` a rewrite of a `Result` or a page before a `give`: test `is_error` again after the pick, and seal again.

**Rule 87** (DEF-536, DEF-551, DEF-556). Don't `fall` into an arm that relies on its pattern or its guard: neither what the pattern proves nor what the guard assigns holds on the `fall` road.

**Rule 88** (DEF-537, DEF-551, DEF-556, DEF-523). After a `pick` that destructures a struct, if an arm rewrote a `Result` or a page, test `is_error` again and seal again.

**Rule 94** (DEF-551). A `decreases`, `invariant` or `ensures` clause isn't checked for what it reads. Don't read in one anything the body may leave unassigned, move or free, or a `Result` not tested on every road to it: bind a plain value first. `pass v;` moves an owning `v`, so an `ensures` reading `v` reads the vacated bytes: write `result`. Don't read a `Result` parameter's `.value` or `.err` in `old(…)`.

**Rule 95** (DEF-552). In a `pick` on `r.is_error`, no `where` guard may rewrite `r`: a later `(false)` or `(true)` arm is read as if it hadn't. Rewrite it outside the `pick`.

**Rule 96** (DEF-555). In a `for` over anything but a range, don't read the loop's own binding in its `invariant`: the head runs before the first element is stored, and the compiler doesn't refuse it yet. Read it in the body, or use a range `for`.

**Rule 97** (DEF-556). A `requires` or a recursive function's own `decreases` isn't checked for what it reads. Don't read a `Result` parameter's `.value` or `.err` in one.

**Rule 98** (DEF-558). In a trait's default body, don't `move` or `pass` a value of type `Self`, or of a type built over `Self` such as `Self?`: the function's exit drops it a second time, since the compiler doesn't vacate it. Write that method in each impl.

**Rule 99** (DEF-561). In a default body of a trait another module may implement, don't name a type of your own module (a local's type, a literal, `#size_of<T>`). The body reads that name in the implementing module: a same-named type there gives the wrong drop or the wrong size, and no such name gives TYPE-001 at your line. Write that method in each impl.
  - Widened 11-04 22:36: The same holds for a member's signature, default or not, in a trait another module may call or implement. A type of your module named there is read in the caller's module, and in the implementer's: a same-named type there takes its place silently (the same field names in another order give a wrong value; another layout, a fault), and no such name gives TYPE-001 at your line. Until DEF-561 is fixed: don't add such a signature, and a module that calls or implements one must `use` that very type and declare none of that name.

**Rule 102** (DEF-566). In a value `pick`'s arm, don't `give` a view, an address or a lock's address of a local declared in that arm, or of a binding of a selector declared in it. The holder outlives the arm: it reads freed bytes, or hangs on a freed lock, and the compiler accepts it. Copy the value out.

**Rule 103** (DEF-567). Don't take a variadic tail's address, `@vs` or `@vs[i]`, and hand back what it reads or a call's result over it. It reads dead stack, or for a tail of pointers a local of a frame that's gone, and the compiler accepts it. Read the tail by its name, and copy what you need.

**Rule 107** (DEF-575, DEF-584, DEF-585, DEF-590, DEF-593, DEF-595, DEF-596, DEF-600, DEF-601, DEF-602, DEF-603, DEF-604, DEF-606, DEF-610, DEF-611, DEF-612, DEF-613, DEF-615, DEF-618, DEF-619, DEF-621, DEF-350). Don't keep or use a pointer a function returned from `@x`, or from a pointer to `x` (a parameter included), where `x` is or holds a `List`, past anything that grows, replaces or moves that `List`, in the same statement or later, whatever type you cast it to. Read the element by index instead.
  - Widened 11-10 14:50: Don't store through a pointer held in a `for` binding's member, and don't hand the binding's address (`@b`, where `b` is the `for` binding) to a function that stores into it.

**Rule 108** (DEF-580). Don't call a `Self->` method on an element of a `List`, or on a field of one, when an argument of that call grows, replaces or moves that `List`, by its name, through `self` or through a pointer. Bind the argument to a name first, then call.

**Rule 112** (DEF-591, DEF-615, DEF-348, DEF-350, DEF-312, DEF-657). Don't keep a pointer into a `List`, or one a function returned from it, past a write through a pointer that another function returned (a getter like `pass @w.l`), or past a call handed a struct that points at the `List`'s holder. Read the element by index after it.
  - Widened 11-10 04:06: Also don't keep a pointer you took through a pointer that a getter or method hands out of a holder's field past any growth of the `List` it points into, by any road, by name too. Read the element by index after the growth.

**Rule 114** (DEF-597, DEF-598). Take `self` by pointer (`V->:self`) for a method that returns a view or a slice of `self`'s storage, or of what `self` points at. With a by-value `self`, the compiler accepts a view through `self`'s pointer member that it refuses in a function (DEF-598). And called on `<-` of a call's result, the view is tied to nothing (DEF-597), so a growth of the `List` behind it isn't refused.

**Rule 115** (DEF-599). Don't store a pointer a function was handed through an element of an array or slice of pointers that the function took by value: `ps[i].p = v;`, the same through `for (PE->:m in ps)`, or through a copy of `ps[i]`. The compiler doesn't record that store. So a caller that then grows the `List` the pointer points into isn't refused, and its next read through the stored pointer reads freed memory. It happens with the element's address passed directly (`g(arr, @h.l[0i64])`), so rule 107 doesn't cover it. Take the struct by pointer instead (`PE->:q`, then `q.p = v;`): the compiler records that store. A pointer a function returned stays under rule 107.

**Rule 118** (DEF-631, DEF-418). don't hand one call both a pointer to a value and a pointer to something that holds a pointer into that value, when the callee may write, grow or free through either. Hand it one of them.

**Rule 120** (DEF-634). after storing a pointer through a pointer or slice parameter, or through a local pointer to storage you were handed, don't take a pointer through the stored copy and keep it across anything that grows, replaces or moves the `List` it points into. Take it from the original pointer you were handed, where the checker sees it.

**Rule 121** (DEF-637). don't grow a list through a pointer-to-pointer parameter inside the function. Grow it where the list is named, or have the caller take its views and pointers after the call.

**Rule 122** (DEF-643). don't hand a function that grows, writes, stores through or frees through its pointer parameter any pointer but `@name` of the variable itself: no ternary, `pick` value, `??` or `??!`, whether inline or held first in a local. Call it once in each arm with `@name`.
  - Widened 11-15: Don't store, write, grow or free through a pointer a function returned out of what a pointer parameter points to (a getter like `pass (<-w).q`), whether you copy it into a local struct first (`SQ:b = SQ{ q: raw getq(sp) }; (<-(b.q)).lp = v`) or dereference it at once (`(<-(raw getq(sp))).lp = v`). The compiler doesn't record that store at the call, so a pointer the caller takes into what was stored isn't checked. Grow, write or free through the parameter by name instead (`(<-((<-sp).q))…`), or through a copy read straight off the parameter (`SQ:b = <-sp`); the compiler checks both. To store a pointer or a view (or a value holding one), rule 123 applies: store it where its holder has a name (`m.lp = v`), or through one plain pointer local set from `@name`. The getter spelling isn't yet promised to be checked: DEF-643 is still open.

**Rule 123** (DEF-644, DEF-348, DEF-350). store a pointer or a view, or a value that holds one, only by the holder's own name (`m.f = …`) or through one plain pointer local set from `@name` (`(<-mp).f = …`). Don't store it through a pointer read out of a member, an element or another pointer. Don't hand a pointer to a pointer, a pointer to a struct or array holding pointers, or a slice of pointers to a function that stores through what they reach.
  - Also: don't hand a pointer read out of a member or an element to a function that stores through it.
  - And: Read "stores through" there as any write through what they reach, a write alone included (replacing or growing an owned field).

**Rule 127** (DEF-657). Don't grow or write a `List` through a pointer a function returned when the function was handed a local that holds a slice (`HS:loc = HS{ s: s }; growl(raw geths(@loc))`). Reach it by index through the local (`@loc.s[i]`), which the compiler checks. The compiler doesn't refuse the getter's spelling there yet (DEF-657).

**Rule 129** (DEF-663, DEF-665, DEF-418). Don't point a struct's pointer member into that same struct (`s.p = @s.own`) and then hand the struct by pointer (`h(@s)`) to a function that takes a pointer into the member by one road (`@sp.own…`, or through `sp.p`) and writes or grows the member by the other. Inside the callee the compiler doesn't relate the two (DEF-418).

**Rule 133** (DEF-671). Don't store a pointer or a view through an Optional or `Result` pointer parameter after unwrapping it in the function, and don't grow or change storage reached through one (`(<-(p ??! E)).f = v`, `list_push(@((<-(p ??! E)).own), x)`, `p ?? d`, `p ?! E`, or a local bound from the unwrap). The compiler doesn't record that store or write at the call, so a pointer the caller keeps into what was stored or changed isn't checked. Take a plain pointer parameter and unwrap at the call site.
  - Widened 11-20: Rule 133 covers any write through the unwrap, a whole value as well as a pointer or a view.

**Rule 138** (DEF-681, DEF-728). Don't take a pointer into a container (an element's address, a view or a slice) through a pointer that a function handed back out of what one of its pointer parameters points to (a getter like `pass (<-w).q` or `pass <-pp`, or a store like `(<-a).p = (<-b).p` into what another of your pointers points to), and then grow, replace or free that container under another name while you still read that pointer: the compiler ties it to nothing. Read the field through the parameter by name (`(<-sp).q`), which the compiler checks. A local copy of the parameter isn't checked (rule 160).
  - Also: a view taken two hops down, `string_bytes((<-((<-o).lf)).s)`, is open on main even written straight from the parameter (DEF-681). Don't hand such a view back from a function while its owner can be written.

**Rule 140** (DEF-313). Don't store a pointer into a pointer parameter's pointee and then use it again through that parameter in the same function. That means don't store through it (`(<-p).q = r; (<-((<-p).q)).f = v`), read it into a local, return it, grow through it, or hold a view through it across a growth (`(<-p).lp = h; e = f((<-p).lp)`). The compiler reads back what the pointee held when the function was called, so a pointer the caller keeps into what was stored or changed isn't checked. Use the pointer you stored (`r`, `h`) directly.

**Rule 141** (DEF-698). Don't store into a consuming `pick` arm's binding through a view or pointer that a function hands back. Copy the payload into a local first, or store by name (the compiler refuses that form, so a mistake there is caught).

**Rule 142** (DEF-699). In a `for` over your own `Iterator`, don't write the iterator's storage in the body while `next` hands back views of it, or have `next` hand back a copy.

**Rule 143** (DEF-701). before a `=>!` narrowing of a plain integer, check the value's range, or it truncates silently.

**Rule 146** (DEF-708). Don't hand a struct holding a pointer to a list to a callee that may grow the list while you hold an element's address (`@l[i]`). Take the address again after the call.

**Rule 147** (DEF-709). Treat a `string` made by `string_from_bytes` as a view of those bytes. Don't `move` or return it past the bytes' owner, and don't send it on a channel. Copy it into an owned string first.

**Rule 148** (DEF-710, DEF-715). Don't pass an owning value (a `buffer`, `string`, list or struct that owns memory) by name to a parameter of its Optional type (`T?`). Write `move(x)` and stop using `x`, or give the parameter the plain type.

**Rule 149** (DEF-711). Don't keep a view or slice of a guarded value across a `CondVar` wait. The lock is released during the wait, and another task can replace the value. Take the view again after the wait returns.

**Rule 151** (DEF-714). Don't hand a pointer member of a pointer parameter's pointee to a function that writes through it while an element of what it points at is held through a local copy of that member.

**Rule 153** (DEF-718). never store a pointer to a struct's own field into that struct through a pointer to the struct (`(<-p).f = @((<-p).g)` or `p.f = @(p.g)`). If a struct must hold an address of its own storage, write the store by name (`s.f = @s.g`), which the compiler checks.
  - Widened 11-20: the same holds when the pointer or view through which a struct's own field is stored came from a getter, a method, or a slice of the struct (`S->:sp = raw gq(@h); (<-sp).p = @((<-sp).k);`, or `sl[0].p = @(sl[0].k)` with `sl` a slice of the struct's array).

**Rule 155** (DEF-720). don't take a view through the dereference of an inline unwrap, call result or ternary while its target can grow or be freed. Bind the pointer to a plain pointer local first (`L->:p = …;`) and view through `p`. The compiler checks that, for a call result, a ternary and an unwrap alike. Or finish with the view first.

**Rule 156** (DEF-728). a function that returns a view or a pointer into what a pointer parameter points to must build it from that parameter itself, unchanged. Never build it from a local copy of the parameter, and never after reassigning the parameter (`o = o2; pass string_bytes((<-o).s);`).
  - A "local copy of the parameter" includes: a `for` binding over a list or array of parameters (`for (LF->:p in a) { pass string_bytes((<-p).s); }`); a local holding a pointer loaded through the parameter (`LF->:p = <-oo;`, or `SS->:c = (<-o).p ??! E5;`).

**Rule 158** (DEF-733). don't hand an `OwnedFd`'s `.value`, a descriptor already given to `own_fd`, or any copy of either to `close` or to `own_fd`. Main accepts each of `close(o.value)`, `close(f0)` after `own_fd(f0)`, `own_fd(o.value)` (a second owner) and `g = f0; own_fd(move(f0)); close(g)`, and each closes a descriptor twice, the second time after the number has been reused.

**Rule 159** (DEF-735, DEF-386). don't take a view through a pointer local that holds a member's address taken through another pointer local (`r = @((<-lp).f)`) while that member is written by name. Take the address by name (`@li.f`), or take the view directly (`@((<-lp).f.l[0])`).
  - The same shape with the address taken inline through a call result, a ternary or an unwrap (`@((<-(raw idli(@li))).inner)`, `@((<-(is c : @a : @b)).inner)`, `@((<-(oi ??! E5)).inner)`) is open on main. Treat it like rule 159.

**Rule 160** (DEF-756). Don't keep an address taken through a local copy of a pointer parameter (any of the spellings below), or through a getter handed that parameter, across a call, push or store that writes through one of the parameter's members. Take it through the parameter by name, which the compiler checks, or take it again after the write.
  - The spellings of a local copy: On main, an element address taken through a local copy of a pointer parameter is also unchecked when: the local is a pointer to the parameter (`ps = @sp`), a by-value copy of what it points at (`S:c = <-sp`), a struct field holding it, or a copy of a copy; the address is spelled with an implied dereference (`@((x.q).l[0])`) as well as an explicit one; the write is a push or a store through the parameter by name, not only a call.

**Rule 162** (DEF-775). don't keep a view a function returns of its by-value parameter past the owner of what was passed. Take the parameter by pointer (`string->:p`, called with `@s`), which the compiler checks, or store an owned copy.

**Rule 163** (DEF-781). in a block that takes a `$$m` claim with a computed index, don't reassign either holder of an address into the claimed storage (the local you read it into, or the struct's field) while the other still lives. Keep the read-out in its own local, with neither reassigned, or claim first.

**Rule 164** (DEF-783). don't call `.min()` or `.max()` on a float `simd` that may hold a NaN lane until DEF-783 is fixed. Test `(v != v).any()` first and handle the NaN yourself.

**Rule 169** (DEF-298, DEF-422, DEF-418). Don't hand a function a struct by value if it writes through one of the struct's slice or pointer fields while another view of the same storage is live: another field of the struct, or a view the caller holds. With an owning element (a `string`, a `buffer`), a replacing store through the element's address (`p = @rows.current[0]; <-p = x;`) frees the old value under the view, on main, with no `wild`.
  - The two-parameter road, the form measured to hold: Hand the view itself as a slice or byte-view parameter (`T[]`, `fixed uint8[]`), and the place written as a pointer parameter (`@root` or `@root[i]`): `f(v, @root)`. The call refuses it when they overlap. Never a struct holding the view, never two pointers, never one slice local passed twice. Copy first stays the default.

**Rule 171** (DEF-926, DEF-912, DEF-916). Don't write through a range of a parameter you take by value, or through a `pick` binding of one (or of a `fixed` binding): the language gives the function no write there, but the compiler doesn't yet stop it, and a replacing write there can free memory the caller still holds a view of (DEF-926). To write, take the parameter by pointer (`T->`) and say so in the signature. Don't cross a `pick` binding's `.ptr` with `=>!`. Don't hand the `.ptr` of a by-value parameter, or of a view of one, to `sys`: a read-class syscall writes the caller's storage, and the compiler doesn't yet stop it.

**Rule 172** (DEF-418). Don't hand one place to two parameters of one call when the function writes through one of them (a replacing store, a growth) while it reads or holds a view through the other: two pointers (`f(@s, @s)`, `f(@arr, @arr[i])`), or one slice or view local passed twice (`f(v, v)`). The compiler doesn't relate them, so the old value can be freed under the view (DEF-418). Pass the place once, or copy first.

**Rule 173** (DEF-930). Don't copy a slice parameter to a slice local and then write through a pointer to the local's element (`string[]:t = sl; string->:p = @t[i]; <-p = …`). The compiler doesn't trace the local back to the parameter on that road, so the caller's view can be freed under it (DEF-930). Write through the parameter itself (`sl[i] = …`, or a pointer `@sl[i]`), which the compiler checks.

**Rule 174** (a precedence note; DEF-932 was withdrawn: not a fault). A cast binds tighter than a prefix `~` (OP_REFERENCE §0: Cast is level 4, Unary level 5). `~K => T` is `~(K => T)`: the complement is taken at the wide type, so `~0u32 => uint64` is all ones in 64 bits. To widen a narrow complement, write `(~K) => T`. Rust reads `!x as T` the other way, so take care when porting.

## If you build with `--elide` (a verified build)

These three apply only to a verified build, one compiled with `--elide`, which removes run-time checks the verifier proves. In an ordinary build they don't arise.

**Rule 90** (DEF-541, DEF-542, DEF-543, DEF-544). A verified (`--elide`) build removes a check on what the encoder proves, and the encoder gets four roads wrong. A `fall` target is read as entered from the `pick`'s start. A later arm is read as if a failed `where` guard wrote nothing. The right of `??` and `?|` is read as always run. After a `break` in a `when`'s `then` or `end`, the enclosing loop's exit facts are assumed. Don't lean on a bound, a divisor or an invariant for a variable written on one of those roads: write it where the write can't be skipped, or check it again.

**Rule 100** (DEF-563). In a verified build, a type named in a contract clause is read in the caller's module, or the implementer's for a trait's clause. Don't rely on `--elide` for a clause naming a type of your module (`#size_of<T>`, `#align_of<T>`) that another module can reach.

**Rule 101** (DEF-564). In a verified build, a trait member's `ensures` is assumed at a call through a generic or through `dyn`, and nothing checks it for an impl that doesn't state it, states a weaker one, or states it of a parameter its body writes. Don't write a trait `ensures` for `--elide` to rely on, or state the same clause on every impl and write `old(k)` for a parameter the body changes.

## Known false refusals (safe: the compiler refuses wrongly; use the road)
- `list_remove` and `list_swap_remove` over a `List` of payload-carrying enums are refused (BORROW-015). Use `list_pop`.
- String `+` with a view operand is refused (BORROW-002). Use `string_concat(a, b)`; stay under 84 nested calls.
