"""Independent reference check, run after building ./matrix."""
from subprocess import check_output, run

for m, n, l, lo, hi in [
    (2, 3, 2, -5, 5), (1, 1, 1, 0, 0), (3, 1, 4, -10, 10),
    (1, 3, 1, -2**31, -2**31), (5, 7, 3, -2**31, 2**31-1)
]:
    args = list(map(str, [m, n, l, lo, hi, 7]))
    lines = check_output(['./matrix', *args], text=True).splitlines()
    rows = [list(map(int, row.split())) for row in lines[2:] if ':' not in row]
    a, b, c = rows[:m], rows[m:m+n], rows[m+n:]
    assert all(lo <= x <= hi for row in a+b for x in row)
    assert c == [[sum(x*y for x, y in zip(row, col)) for col in zip(*b)]
                 for row in a]
    assert len(c) == m and all(len(row) == l for row in c)
    print('OK', *args, 'C[0][0] =', c[0][0])

for args in ['0 2 3 1 4', '2 3 4 5 1', '9223372036854775807 2 2 0 1']:
    p = run(['./matrix', *args.split()], capture_output=True, text=True)
    assert p.returncode == 1
    print('Rejected:', args, p.stderr.strip())
