#include <errno.h>
#include <inttypes.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

typedef __int128 wide;
extern void multiply(const int32_t *a, const int32_t *b, wide *c,
                     size_t m, size_t n, size_t l);

static void fail(const char *msg) {
    fprintf(stderr, "%s\n", msg);
    exit(EXIT_FAILURE);
}

static int64_t number(const char *s, int64_t min, int64_t max) {
    char *end;
    errno = 0;
    intmax_t v = strtoimax(s, &end, 10);
    if (errno || end == s || *end || v < min || v > max)
        fail("Invalid integer or out of range");
    return v;
}

static void *matrix(size_t rows, size_t cols, size_t bytes) {
    if (rows > SIZE_MAX / bytes / cols)
        fail("Matrix size overflow");
    void *p = malloc(rows * cols * bytes);
    if (!p) fail("Insufficient memory");
    return p;
}

static void fill(int32_t *p, size_t count, int64_t lo, int64_t hi) {
    uint64_t span = hi - lo + 1;
    // Two 31-bit rand() values on Linux/glibc.
    uint64_t range = UINT64_C(1) << 62;
    uint64_t limit = range - range % span;
    for (size_t i = 0; i < count; ++i) {
        uint64_t x;
        do {
            x = (uint64_t)rand() << 31;
            x |= (uint64_t)rand();
        } while (x >= limit);
        p[i] = lo + (int64_t)(x % span);
    }
}

static void show(const int32_t *p, size_t rows, size_t cols) {
    for (size_t i = 0; i < rows; ++i) {
        for (size_t j = 0; j < cols; ++j)
            printf("%" PRId32 "%c", *p++, j+1 == cols ? '\n' : ' ');
    }
}

// printf has no standard format specifier for a 128-bit integer.
static void print_wide(wide v) {
    char buf[42];
    char *s = buf + sizeof buf;
    *--s = '\0';
    unsigned __int128 u = v;
    if (v < 0) u = -u;
    do {
        *--s = '0' + u % 10;
        u /= 10;
    } while (u);
    if (v < 0) *--s = '-';
    fputs(s, stdout);
}

int main(int argc, char **argv) {
    if (argc != 6 && argc != 7)
        fail("Usage: ./matrix m n l min max [seed]");
    size_t m = number(argv[1], 1, INT64_MAX);
    size_t n = number(argv[2], 1, INT64_MAX);
    size_t l = number(argv[3], 1, INT64_MAX);
    int32_t lo = number(argv[4], INT32_MIN, INT32_MAX);
    int32_t hi = number(argv[5], lo, INT32_MAX);
    unsigned seed = argc == 7 ? (unsigned)number(argv[6], 0, UINT32_MAX)
                              : (unsigned)time(NULL);
    int32_t *a = matrix(m, n, sizeof *a);
    int32_t *b = matrix(n, l, sizeof *b);
    wide *c = matrix(m, l, sizeof *c);
    srand(seed);
    fill(a, m*n, lo, hi);
    fill(b, n*l, lo, hi);
    printf("seed=%u\nA:\n", seed);
    show(a, m, n);
    puts("B:");
    show(b, n, l);
    multiply(a, b, c, m, n, l);
    puts("C:");
    for (size_t i = 0; i < m; ++i) {
        for (size_t j = 0; j < l; ++j) {
            print_wide(c[i*l+j]);
            putchar(j+1 == l ? '\n' : ' ');
        }
    }
    free(c);
    free(b);
    free(a);
    return 0;
}
