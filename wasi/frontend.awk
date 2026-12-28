# Build the stdin-only compiler from the shared Level G source.
$0 == "import rxfs" { next }
$0 == "sourcefile = ''" { print "sourcefile = 'stdin'"; next }
/^  option = argv\[i\]/ {
    print
    print "  if wordpos(option,'--crexx --lib --relink') > 0 then call usage"
    next
}
/^call appendenv librarypath/ { next }
/^say 'usage: simc / { print "say 'usage: wasmtime simc.wasm [options] < source.sim > output.rxas'"; next }
/^say '       simc / { next }
/^appendenv: procedure/ { skip = 1; print; print "  return"; next }
/^locate: procedure/ { print; print "  arg dirs = .string[], filename = .string"; print "  return ''"; next }
/^memberpath: procedure/ { skip = 0 }
/^loadclasslib: procedure/ {
    skip = 1
    print
    print "  arg lib = .string, localfile = .string"
    print "  call fail 'SIM908','cREXX imports require native simc'"
    print "  return ''"
    next
}
/^sdksignature: procedure/ { skip = 0 }
!skip { print }
