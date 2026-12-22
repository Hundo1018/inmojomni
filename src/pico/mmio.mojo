"""Volatile memory-mapped I/O primitives.

Everything the SDK does ultimately funnels through these two functions,
which compile to single `ldr`/`str` instructions with LLVM `volatile`
semantics (never elided, never reordered against each other).
"""

# RP2040 atomic register aliases (datasheet §2.1.2): writing to
# BASE + alias performs the bitwise op in hardware, race-free.
comptime XOR_ALIAS: UInt32 = 0x1000
comptime SET_ALIAS: UInt32 = 0x2000
comptime CLR_ALIAS: UInt32 = 0x3000


@always_inline
def ptr_at[T: AnyType](addr: UInt32) -> Pointer[T, MutUntrackedOrigin]:
    """Pointer to a hardware or RAM address.

    Since Mojo 1.3.0 `Pointer(unsafe_from_address=...)` compares a runtime
    address with 0 and aborts in every build mode (`ASSERT=none` does not
    remove it). That adds a branch to each access and links the stdlib's
    print path (write/dup/fdopen/memcpy), which bare metal does not have.
    Reading the address word back as a pointer has no check and lowers to
    the IR that the constructor produced up to 1.1.0.
    """
    var word = addr
    return Pointer(to=word).unsafe_bitcast[
        Pointer[T, MutUntrackedOrigin]
    ]()[]


@always_inline
def read32(addr: UInt32) -> UInt32:
    var p = ptr_at[UInt32](addr)
    return p.unsafe_load[volatile=True]()


@always_inline
def write32(addr: UInt32, value: UInt32):
    var p = ptr_at[UInt32](addr)
    p.unsafe_store[volatile=True](0, value)


@always_inline
def read8(addr: UInt32) -> UInt8:
    var p = ptr_at[UInt8](addr)
    return p.unsafe_load[volatile=True]()


@always_inline
def write8(addr: UInt32, value: UInt8):
    var p = ptr_at[UInt8](addr)
    p.unsafe_store[volatile=True](0, value)


@always_inline
def write32_set(addr: UInt32, mask: UInt32):
    write32(addr + SET_ALIAS, mask)


@always_inline
def write32_clr(addr: UInt32, mask: UInt32):
    write32(addr + CLR_ALIAS, mask)


@always_inline
def write32_xor(addr: UInt32, mask: UInt32):
    write32(addr + XOR_ALIAS, mask)
