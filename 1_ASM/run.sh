set -ex
as -g symmetry.s -o symmetry.o
ld symmetry.o -o symmetry
./symmetry
gdb -q -batch -x debug.gdb ./symmetry
