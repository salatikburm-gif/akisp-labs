set pagination off
set disable-randomization off
set disassembly-flavor intel
break pair_loop
commands
silent
printf "left=%u right=%u pairs_left=%u\n", *(unsigned int*)$rsi, *(unsigned int*)$rdi, $ecx
continue
end
break show_result
commands
silent
printf "AL=%u result=%u\n", $al, *(unsigned char*)&result
continue
end
run
starti
set {unsigned int}((char*)&array+36) = 8
continue
