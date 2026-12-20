set -ex
gcc -g -O0 -Wall -Wextra -c main.c -o main.o
as -g matrix.s -o matrix.o
gcc main.o matrix.o -o matrix
./matrix 2 3 2 -5 5 7
gdb -q -batch -x debug.gdb ./matrix
