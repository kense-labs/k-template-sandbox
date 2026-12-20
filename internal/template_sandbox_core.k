namespace template_sandbox_core;

import std;

fn is_blocked_ident(name: const u8[:]) -> bool {
    return name == "__proto__" || name == "env" || name == "exec" || starts_with(name, "__");
}
