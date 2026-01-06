.text
.align 2

// u64 _umul128(u64 m1, u64 m2, u64* hi).
// Returns the low 64 bits of m1 * m2 and stores the high 64 bits at *hi.
.global _umul128
.type _umul128, @function
_umul128:
    umulh   x3, x0, x1      // Compute high 64 bits of the product.
    mul     x0, x0, x1      // Compute low 64 bits of the product.
    str     x3, [x2]        // Store high bits.
    ret
.size _umul128, .-_umul128


// u8 _addcarry_u64(u8 c_in, u64 a, u64 b, u64* out).
// Computes a + b + c_in, stores the result at *out, and returns the carry-out.
.global _addcarry_u64
.type _addcarry_u64, @function
_addcarry_u64:
    // x0 = c_in, x1 = a, x2 = b, x3 = out.
    and     x0, x0, #1      // Ensure carry-in is 0 or 1.

    adds    x4, x1, x2      // Compute a + b.
    cset    x5, cs          // Capture carry from a + b.

    adds    x4, x4, x0      // Add carry-in.
    cset    x6, cs          // Capture carry from adding c_in.

    orr     x0, x5, x6      // Final carry-out.
    str     x4, [x3]        // Store result.
    ret
.size _addcarry_u64, .-_addcarry_u64


// u8 _subborrow_u64(u8 b_in, u64 a, u64 b, u64* out).
// Computes a − b − b_in, stores the result at *out, and returns the borrow-out.
.global _subborrow_u64
.type _subborrow_u64, @function
_subborrow_u64:
    // x0 = b_in, x1 = a, x2 = b, x3 = out.
    and     x0, x0, #1      // Ensure borrow-in is 0 or 1.

    subs    x4, x1, x2      // Compute a − b.
    cset    x5, cc          // Capture borrow from a − b.

    subs    x4, x4, x0      // Subtract borrow-in.
    cset    x6, cc          // Capture borrow from subtracting b_in.

    orr     x0, x5, x6      // Final borrow-out.
    str     x4, [x3]        // Store result.
    ret
.size _subborrow_u64, .-_subborrow_u64


// u64 __shiftleft128(u64 low, u64 high, u8 shift).
// Shifts the 128-bit value (high:low) left by shift bits and returns the high 64 bits.
.global __shiftleft128
.type __shiftleft128, @function
__shiftleft128:
    // x0 = low, x1 = high, x2 = shift.
    and     x2, x2, #63     // Limit shift to 0–63.
    cbz     x2, 2f          // If shift is zero, return high unchanged.

    mov     x3, #64
    sub     x3, x3, x2      // Compute 64 − shift.

    lsl     x4, x1, x2      // Shift high left.
    lsr     x5, x0, x3      // Carry bits from low.
    orr     x0, x4, x5      // Combine partial results.
    ret

2:
    mov     x0, x1          // shift == 0 case.
    ret
.size __shiftleft128, .-__shiftleft128


// u64 __shiftright128(u64 low, u64 high, u8 shift).
// Shifts the 128-bit value (high:low) right by shift bits and returns the low 64 bits.
.global __shiftright128
.type __shiftright128, @function
__shiftright128:
    // x0 = low, x1 = high, x2 = shift.
    and     x2, x2, #63     // Limit shift to 0–63.
    cbz     x2, 1f          // If shift is zero, return low unchanged.

    mov     x3, #64
    sub     x3, x3, x2      // Compute 64 − shift.

    lsr     x4, x0, x2      // Shift low right.
    lsl     x5, x1, x3      // Carry bits from high.
    orr     x0, x4, x5      // Combine partial results.
    ret

1:
    ret
.size __shiftright128, .-__shiftright128


// void _BitScanReverse64(u32* index, u64 mask).
// Stores the index of the most significant set bit in mask.
.global _BitScanReverse64
.type _BitScanReverse64, @function
_BitScanReverse64:
    // x0 = index pointer, x1 = mask.
    cbz     x1, 1f          // If mask is zero, return index 0.
    clz     x2, x1          // Count leading zeros.
    mov     x3, #63
    sub     x2, x3, x2      // Compute MSB index.
    str     w2, [x0]        // Store index.
    ret

1:
    str     wzr, [x0]       // mask == 0 case.
    ret
.size _BitScanReverse64, .-_BitScanReverse64


// void _BitScanForward64(u32* index, u64 mask).
// Stores the index of the least significant set bit in mask.
.global _BitScanForward64
.type _BitScanForward64, @function
_BitScanForward64:
    // x0 = index pointer, x1 = mask.
    cbz     x1, 1f          // If mask is zero, return index 0.
    rbit    x2, x1          // Reverse bit order.
    clz     x2, x2          // Count leading zeros (trailing zeros originally).
    str     w2, [x0]        // Store index.
    ret

1:
    str     wzr, [x0]       // mask == 0 case.
    ret
.size _BitScanForward64, .-_BitScanForward64
