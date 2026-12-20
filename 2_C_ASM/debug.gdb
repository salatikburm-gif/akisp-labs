set pagination off
set disable-randomization off
set disassembly-flavor intel
break multiply
run 2 3 2 -5 5 7
printf "m=%lu n=%lu l=%lu\n", $rcx, $r8, $r9
break accumulated
commands
silent
printf "rows_left=%lu j=%lu k=%lu product=%ld high=%ld low=%ld\n", $r13, $rbx, $rcx, $rax, $r11, $r10
continue
end
continue
