namespace template_sandbox_core;

import std;

inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}
inline fn is_blocked_ident(name: const u8[:]) -> bool {
    return name == "__proto__" || name == "env" || name == "exec" || starts_with(name, "__");
}
